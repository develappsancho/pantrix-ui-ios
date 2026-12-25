import PantrixFoundation
import SwiftUI
import UIKit

/// The lines of an editor: a text view of UIKit's, over a canvas that draws what stands behind the code, and under the
/// line numbers, which stay where they are as the code passes under them.
///
/// The state is the truth. What is typed in the text view becomes a change of the state's text as it is made, and a
/// change made anywhere else, by an undo, by the app, by a key the editor runs itself, is written into the text view
/// after it.
final class CodeEditorView: UIView {
    let state: PantrixCodeEditorState
    let screen: CodeEditorScreen
    let text: CodeTextView
    /// The text view's own storage, which nothing else holds.
    private let storage = NSTextStorage()
    private let canvas = CodeCanvas()
    private let gutter = CodeCanvas()
    private let ticks = CodeCanvas()

    private(set) var look: EditorLook
    private(set) var marks: EditorMarks
    private var aids: CodeAids
    private var highlights: CodeHighlights?
    private var closers = CodeClosers()
    var isEditable = true
    /// The lines whose words are coloured as they are now.
    private var coloured: [Bool]
    /// Whether the text view is being written, and not typed in.
    private var isWriting = false
    /// Whether what is changed in the state was typed in the text view, which has it already.
    private var isTyping = false
    /// How wide the widest line is, where no line goes on under itself.
    private var widest: CGFloat = 0
    private var reading: Task<Void, Never>?
    private var searching: Task<Void, Never>?
    /// The place in the text a pointer is over, or was before it came to the message that opened there.
    private var hover: Int?
    /// Whether a pointer is over the message that is shown.
    private var isNoteHeld = false
    /// What has the message go a moment after the pointer left the words it is about.
    private var leaving: Task<Void, Never>?
    /// The bracket by the caret and the one it pairs with.
    private var match: (near: Int, far: Int)?
    /// Whether Escape was the last key: a Tab after it leaves the editor instead of indenting.
    private var isLeaving = false
    /// The column Up and Down keep to, with the caret they left.
    private var goal: (caret: Int, column: Int)?

    init(
        state: PantrixCodeEditorState,
        screen: CodeEditorScreen,
        look: EditorLook,
        aids: CodeSyntaxAids,
        marks: EditorMarks
    ) {
        self.state = state
        self.screen = screen
        self.look = look
        self.marks = marks
        highlights = aids.highlighter.map { CodeHighlights($0, of: state.document) }
        self.aids = aids.made(with: highlights, in: state.document)
        coloured = Array(repeating: false, count: state.document.lineCount)
        let layout = NSLayoutManager()
        layout.allowsNonContiguousLayout = true
        let container = NSTextContainer(size: CGSize(width: 1, height: CGFloat.greatestFiniteMagnitude))
        container.lineFragmentPadding = 0
        layout.addTextContainer(container)
        storage.addLayoutManager(layout)
        text = CodeTextView(frame: .zero, textContainer: container)
        super.init(frame: .zero)
        clipsToBounds = true
        for part in [canvas, text, gutter, ticks] { addSubview(part) }
        canvas.draws = { [weak self] in self?.drawBehind($0, $1) }
        gutter.draws = { [weak self] in self?.drawGutter($0, $1) }
        ticks.draws = { [weak self] in self?.drawTicks($0, $1) }
        text.owner = self
        text.delegate = self
        text.addGestureRecognizer(UIHoverGestureRecognizer(target: self, action: #selector(hovered)))
        storage.delegate = self
        state.editor = self
        screen.view = self
        write()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    deinit {
        reading?.cancel()
        searching?.cancel()
        leaving?.cancel()
    }

    // MARK: What it is given

    /// Takes what the editor is drawn with and helped by now.
    func take(_ look: EditorLook, _ marks: EditorMarks, _ aids: CodeSyntaxAids, isEnabled: Bool, isEditable: Bool) {
        let isSetAnew = !look.isSetAs(self.look)
        let isColouredAnew =
            look.paint != self.look.paint || marks.lines.mapValues(\.tone) != self.marks.lines.mapValues(\.tone)
            || marks.descriptions != self.marks.descriptions
        self.look = look
        self.marks = marks
        self.isEditable = isEnabled && isEditable
        text.isEditable = self.isEditable
        text.isSelectable = isEnabled
        text.tintColor = look.paint.cursor.inUIKit
        text.keyboardAppearance = .default
        if highlights?.highlighter != aids.highlighter {
            highlights = aids.highlighter.map { CodeHighlights($0, of: state.document) }
            colourAgain()
        }
        self.aids = aids.made(with: highlights, in: state.document)
        if isSetAnew { write() } else if isColouredAnew { colourAgain() }
        setNeedsLayout()
        refresh()
    }

    /// Writes the whole text anew, in the type the lines are set in now.
    private func write() {
        isWriting = true
        text.typingAttributes = look.attributes
        storage.setAttributedString(NSAttributedString(string: state.document.text, attributes: look.attributes))
        text.selectedRange = NSRange(state.selection)
        isWriting = false
        measure()
        colourAgain()
        setNeedsLayout()
    }

    private func measure() {
        guard !look.isWrapped else { return }
        let document = state.document
        widest = look.type.widest(of: (0..<document.lineCount).lazy.map { (0, document.line($0)) })
    }

    // MARK: Layout

    override func layoutSubviews() {
        super.layoutSubviews()
        let isFirst = canvas.frame.isEmpty
        for part in [canvas, text] { part.frame = bounds }
        gutter.frame = CGRect(x: 0, y: 0, width: hasGutter ? look.codeStart : 0, height: bounds.height)
        ticks.frame = CGRect(x: bounds.width - 9, y: 0, width: 6, height: bounds.height)
        setRoom()
        if isFirst {
            colourVisible()
            readOn()
        }
        reveal()
        refresh()
    }

    /// What passes under the numbers is covered by the view's fill: a block without one lets it be seen.
    private var hasGutter: Bool { look.digits != nil || look.signs != nil }

    /// Gives the text the room it is set in: as wide as its widest line, or as the editor.
    private func setRoom() {
        let insets = UIEdgeInsets(top: look.over, left: look.codeStart, bottom: look.over, right: look.side)
        if text.textContainerInset != insets { text.textContainerInset = insets }
        let room = max(0, bounds.width - insets.left - insets.right)
        // A caret after the last letter of the widest line stands in it.
        let wide = look.isWrapped ? room : max(room, widest + 4)
        if text.textContainer.size.width != wide {
            text.textContainer.size = CGSize(width: wide, height: .greatestFiniteMagnitude)
        }
        text.wide = look.isWrapped ? nil : wide + insets.left + insets.right
    }

    /// How tall the lines are, for an editor that is told no height.
    func height(for width: CGFloat) -> CGFloat {
        guard look.isWrapped else { return CGFloat(state.document.lineCount) * look.rowHeight + look.over * 2 }
        return text.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude)).height
    }

    /// Draws again what stands round the code.
    func refresh() {
        let brackets = screen.isFocused && state.selection.isEmpty ? aids.match(at: state.selection.upperBound) : nil
        match = brackets
        for part in [canvas, gutter, ticks] { part.setNeedsDisplay() }
        note()
    }

    // MARK: Where the lines are

    /// The top of a line, or of the row of it a place is on, in the editor's own room.
    private func top(of line: Int, row place: Int? = nil) -> CGFloat {
        guard look.isWrapped else {
            return look.over + CGFloat(line) * look.rowHeight - text.contentOffset.y
        }
        let place = place ?? state.document.starts[line]
        let layout = text.layoutManager
        if place >= storage.length {
            return (storage.length == 0 ? 0 : layout.extraLineFragmentRect.minY) + look.over - text.contentOffset.y
        }
        let glyph = layout.glyphIndexForCharacter(at: place)
        return layout.lineFragmentRect(forGlyphAt: glyph, effectiveRange: nil).minY + look.over - text.contentOffset.y
    }

    private func height(of line: Int) -> CGFloat {
        guard look.isWrapped, line + 1 < state.document.lineCount else { return look.rowHeight }
        return max(look.rowHeight, top(of: line + 1) - top(of: line))
    }

    /// The lines on the screen.
    var visibleLines: ClosedRange<Int> {
        let last = state.document.lineCount - 1
        let (top, bottom) = (text.contentOffset.y - look.over, text.contentOffset.y - look.over + bounds.height)
        guard look.isWrapped else {
            let first = min(max(0, Int(top / look.rowHeight)), last)
            return first...min(max(first, Int(bottom / look.rowHeight)), last)
        }
        let room = CGRect(
            x: 0,
            y: max(0, top),
            width: text.textContainer.size.width,
            height: max(1, bottom - max(0, top))
        )
        let glyphs = text.layoutManager.glyphRange(forBoundingRect: room, in: text.textContainer)
        let letters = text.layoutManager.characterRange(forGlyphRange: glyphs, actualGlyphRange: nil)
        let first = state.document.line(at: letters.lowerBound)
        return first...max(first, state.document.line(at: letters.upperBound))
    }

    /// Where a stretch of the text is drawn, in the editor's own room: a box for each row it lies on.
    private func boxes(of range: Range<Int>) -> [CGRect] {
        let layout = text.layoutManager
        let (start, end) = (min(range.lowerBound, storage.length), min(range.upperBound, storage.length))
        let shift = CGPoint(x: look.codeStart - text.contentOffset.x, y: look.over - text.contentOffset.y)
        guard start < end else {
            let caret = text.caretRect(
                for: text.position(from: text.beginningOfDocument, offset: start) ?? text.endOfDocument
            )
            return [
                CGRect(
                    x: caret.minX - text.contentOffset.x,
                    y: top(of: state.document.line(at: start), row: start),
                    width: 6,
                    height: look.rowHeight
                )
            ]
        }
        var boxes: [CGRect] = []
        let glyphs = layout.glyphRange(forCharacterRange: NSRange(start..<end), actualCharacterRange: nil)
        layout.enumerateLineFragments(forGlyphRange: glyphs) { row, used, container, fragment, _ in
            let part = NSIntersectionRange(fragment, glyphs)
            guard part.length > 0 else { return }
            var box = layout.boundingRect(forGlyphRange: part, in: container)
            // A stretch that goes on in the next row ends with the words of this one.
            box.size = CGSize(width: max(0, min(box.maxX, used.maxX) - box.minX), height: row.height)
            box.origin.y = row.minY
            boxes.append(box.offsetBy(dx: shift.x, dy: shift.y))
        }
        return boxes
    }

    /// The place in the text under a point of the editor, or nil over the line numbers and past a line's end.
    private func place(at point: CGPoint) -> Int? {
        guard point.x >= look.codeStart, storage.length > 0 else { return nil }
        let inside = CGPoint(
            x: point.x + text.contentOffset.x - look.codeStart,
            y: point.y + text.contentOffset.y - look.over
        )
        var share: CGFloat = 0
        let glyph = text.layoutManager.glyphIndex(
            for: inside,
            in: text.textContainer,
            fractionOfDistanceThroughGlyph: &share
        )
        let box = text.layoutManager.boundingRect(
            forGlyphRange: NSRange(location: glyph, length: 1),
            in: text.textContainer
        )
        guard box.contains(inside) else { return nil }
        return text.layoutManager.characterIndexForGlyph(at: glyph)
    }

    // MARK: Colours

    private func colourAgain() {
        coloured = Array(repeating: false, count: state.document.lineCount)
        if !bounds.isEmpty { colourVisible() }
        readOn()
    }

    /// Colours the words of the lines on the screen and a few round them that are not as they should be.
    private func colourVisible() {
        guard text.markedTextRange == nil, !bounds.isEmpty else { return }
        let visible = visibleLines
        let document = state.document
        let near = max(0, visible.lowerBound - 20)...min(document.lineCount - 1, visible.upperBound + 20)
        guard coloured[near].contains(false) else { return }
        isWriting = true
        storage.beginEditing()
        let base = look.attributes
        for line in near where !coloured[line] {
            coloured[line] = true
            let range = document.range(ofLine: line)
            guard !range.isEmpty else { continue }
            storage.setAttributes(base, range: NSRange(range))
            let ink = marks.lines[line].map { $0.tone.role(in: look.theme).onContainer.inUIKit }
            if let ink { storage.addAttribute(.foregroundColor, value: ink, range: NSRange(range)) }
            for token in highlights?.tokens(of: line) ?? [] {
                let start = min(max(0, token.start), range.count) + range.lowerBound
                let end = min(max(0, token.end), range.count) + range.lowerBound
                guard start < end else { continue }
                let run = NSRange(start..<end)
                // A line with a mark of its own is written in the one colour the theme pairs with its band.
                if ink == nil {
                    storage.addAttribute(
                        .foregroundColor,
                        value: look.paint.code.color(of: token.kind).inUIKit,
                        range: run
                    )
                }
                let font = token.kind == .comment ? look.type.slantedFont : look.type.font
                storage.addAttribute(.font, value: font, range: run)
            }
            // A screen reader says what a mark means after the words it reads of the line.
            for told in marks.descriptions[line] ?? [] {
                // The marks are those of the text before the last change, until the app gives them anew.
                let part = told.range.clamped(to: 0..<range.count)
                let place = (range.lowerBound + part.lowerBound)..<(range.lowerBound + part.upperBound)
                storage.addAttribute(.accessibilityTextCustom, value: told.words, range: NSRange(place))
            }
        }
        storage.endEditing()
        isWriting = false
    }

    /// Reads the lines that a highlighter has not read yet, a little between two frames.
    private func readOn() {
        reading?.cancel()
        guard let highlights, !highlights.isDone else { return }
        func step() {
            let read = highlights.readOn()
            for line in read where line < coloured.count { coloured[line] = false }
            colourVisible()
        }
        step()
        guard !highlights.isDone else { return }
        reading = Task { [weak self] in
            while !highlights.isDone, !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(8))
                guard let self, !Task.isCancelled else { return }
                let read = highlights.readOn()
                for line in read where line < self.coloured.count { self.coloured[line] = false }
                self.colourVisible()
            }
        }
    }

    // MARK: Finding

    /// Looks for the find bar's matches: at once in a short text, and away from the main actor in a long one.
    func look(for search: PantrixCodeSearch?) {
        searching?.cancel()
        guard let search, let finder = CodeFinder(search) else {
            screen.matches = nil
            return refresh()
        }
        let revision = state.revision
        let document = state.document
        if document.length <= 256 * 1024 {
            let found = finder.all(in: document, limit: CodeMatches.most)
            screen.matches = CodeMatches(search: search, revision: revision, ranges: found)
            return refresh()
        }
        let text = document.text
        searching = Task { [weak self] in
            let work = Task.detached(priority: .userInitiated) {
                var start = 0
                let lines = text.split(separator: "\n", omittingEmptySubsequences: false).lazy.map { line in
                    defer { start += line.utf16.count + 1 }
                    return (start: start, text: String(line))
                }
                return finder.all(lines: lines, limit: CodeMatches.most)
            }
            let found = await withTaskCancellationHandler {
                await work.value
            } onCancel: {
                work.cancel()
            }
            guard let self, !Task.isCancelled, self.state.revision == revision else { return }
            self.screen.matches = CodeMatches(search: search, revision: revision, ranges: found)
            self.refresh()
        }
    }

    // MARK: What is shown of the marks

    /// The message of the mark the caret is in or a pointer is over, and where it stands.
    private func note() {
        let document = state.document
        let caret = state.selection.upperBound
        guard let shown = marks.note(at: caret, hover: hover, isFocused: screen.isFocused, in: document),
            !bounds.isEmpty,
            visibleLines.contains(shown.line)
        else {
            isNoteHeld = false
            if screen.note != nil { screen.note = nil }
            return
        }
        let along = boxes(of: shown.anchor..<min(shown.anchor + 1, document.length)).first?.minX ?? look.codeStart
        let at = CGPoint(x: max(look.codeStart, along), y: top(of: shown.line, row: shown.anchor))
        if screen.note?.shown != shown || screen.note?.at != at { screen.note = (shown, at) }
    }

    @objc private func hovered(_ pointer: UIHoverGestureRecognizer) {
        let isOver = pointer.state == .began || pointer.state == .changed
        point(at: isOver ? place(at: pointer.location(in: self)) : nil)
    }

    /// Takes the place a pointer came to. Its message shows at once, and the one it left stays for a moment: on its way
    /// there the pointer passes over other words, or over none.
    func point(at place: Int?) {
        guard !isNoteHeld else { return }
        leaving?.cancel()
        guard place != hover else { return }
        let document = state.document
        func hasMessage(_ place: Int?) -> Bool {
            place.flatMap { marks.stretch(at: $0, in: document) }?.mark.message != nil
        }
        guard hasMessage(hover), !hasMessage(place) else {
            hover = place
            return note()
        }
        leaving = Task { [weak self] in
            guard (try? await Task.sleep(for: .milliseconds(300))) != nil, let self else { return }
            self.hover = place
            self.note()
        }
    }

    /// Has the message stay while a pointer is over it, for its actions to be pressed. One that slips off it has the
    /// same moment to come back.
    func holdNote(_ isHeld: Bool) {
        guard isHeld != isNoteHeld else { return }
        isNoteHeld = isHeld
        leaving?.cancel()
        if !isHeld { point(at: nil) }
    }

    /// Brings the lines the state asks for onto the screen, as little as that takes.
    func reveal() {
        guard let wanted = state.wanted, !bounds.isEmpty else { return }
        let last = state.document.lineCount - 1
        let first = min(max(0, wanted.lines.lowerBound), last)
        let end = wanted.lines.isEmpty ? first : min(max(first, wanted.lines.upperBound - 1), last)
        let offset = text.contentOffset.y
        let (start, foot) = (top(of: first) + offset, top(of: end) + height(of: end) + offset)
        var to = offset
        if start - look.over < offset || foot - start > bounds.height - look.over * 2 {
            to = start - look.over
        } else if foot + look.over > offset + bounds.height {
            to = foot + look.over - bounds.height
        }
        text.setContentOffset(CGPoint(x: text.contentOffset.x, y: to), animated: false)
        Task { [state] in if state.wanted == wanted { state.wanted = nil } }
    }

    /// Brings the caret onto the editor's screen, and the editor's part with it into what the editor stands in.
    private func showCaret() {
        guard !bounds.isEmpty, let end = text.selectedTextRange?.end else { return }
        var caret = text.caretRect(for: end)
        guard caret.minX.isFinite, caret.minY.isFinite else { return }
        // The numbers cover the start of the editor's screen.
        let left = caret.insetBy(dx: -8, dy: 0)
        caret = CGRect(
            x: left.minX - look.codeStart,
            y: left.minY,
            width: left.width + look.codeStart,
            height: left.height
        )
        text.scrollRectToVisible(caret, animated: false)
        guard text.isFirstResponder else { return }
        var around = superview
        while let next = around {
            if let page = next as? UIScrollView {
                var row = text.convert(text.caretRect(for: end).insetBy(dx: 0, dy: -look.rowHeight), to: page)
                row.origin.x = page.contentOffset.x
                row.size.width = 1
                page.scrollRectToVisible(row, animated: false)
            }
            around = next.superview
        }
    }
}

// MARK: - What is drawn

extension CodeEditorView {
    /// What stands behind the code: the bands of the caret's line and of the marks, the matches of a search, the
    /// stretches that are marked, the brackets that pair, and the selection while the find bar has the focus.
    private func drawBehind(_ canvas: CGContext, _ size: CGSize) {
        let document = state.document
        let visible = visibleLines
        for line in visible { drawBand(canvas, line, size.width) }
        canvas.clip(to: CGRect(x: hasGutter ? look.codeStart : 0, y: 0, width: size.width, height: size.height))
        let shown = document.starts[visible.lowerBound]..<(document.range(ofLine: visible.upperBound).upperBound + 1)
        if let matches = screen.matches, matches.revision == state.revision {
            canvas.setFillColor(look.paint.match.inUIKit.cgColor)
            for match in matches.ranges[matches.first(from: shown.lowerBound)...] {
                if match.lowerBound >= shown.upperBound { break }
                for box in boxes(of: match) { canvas.fill(box) }
            }
        }
        if !text.isFirstResponder, !state.selection.isEmpty, state.selection.overlaps(shown) {
            canvas.setFillColor(look.paint.selection.inUIKit.cgColor)
            for box in boxes(of: state.selection.clamped(to: shown)) { canvas.fill(box) }
        }
        for line in visible { for mark in marks.ranges[line] ?? [] { draw(mark, on: line, canvas) } }
        if let match {
            canvas.setStrokeColor(look.paint.matchingBracket.inUIKit.cgColor)
            canvas.setLineWidth(1)
            for place in [match.near, match.far] where shown.contains(place) {
                for box in boxes(of: place..<(place + 1)) { canvas.stroke(box.insetBy(dx: 0.5, dy: 0.5)) }
            }
        }
    }

    /// The band behind a line: its mark's, or the one of the caret's line while the editor has the focus.
    private func drawBand(_ canvas: CGContext, _ line: Int, _ width: CGFloat) {
        let mark = marks.lines[line]
        let isCurrent = screen.isFocused && state.document.line(at: state.selection.upperBound) == line
        guard mark != nil || isCurrent else { return }
        let row = CGRect(x: 0, y: top(of: line), width: width, height: height(of: line))
        let fill = mark.map { $0.tone.role(in: look.theme).container } ?? look.paint.currentLine
        canvas.setFillColor(fill.inUIKit.cgColor)
        canvas.fill(row)
        guard let mark, mark.showBar, look.barWidth > 0 else { return }
        canvas.setFillColor((mark.bar ?? mark.tone).role(in: look.theme).color.inUIKit.cgColor)
        canvas.fill(CGRect(x: 0, y: row.minY, width: look.barWidth, height: row.height))
    }

    private func draw(_ mark: PantrixCodeRangeMark, on line: Int, _ canvas: CGContext) {
        let row = state.document.range(ofLine: line)
        let part =
            max(mark.range.lowerBound, row.lowerBound)..<max(row.lowerBound, min(mark.range.upperBound, row.upperBound))
        let color = mark.mark.tone.role(in: look.theme).color.inUIKit
        for var box in boxes(of: part) {
            box.size.width = max(box.width, 6)
            guard mark.style != .underline else {
                wave(under: box, color, canvas)
                continue
            }
            let fill = box.insetBy(dx: 0, dy: look.style.linePadding ?? 0)
            canvas.addPath(UIBezierPath(roundedRect: fill, cornerRadius: 2).cgPath)
            canvas.setFillColor(color.withAlphaComponent(color.cgColor.alpha * 0.28).cgColor)
            canvas.fillPath()
            if mark.style == .current {
                canvas.addPath(UIBezierPath(roundedRect: fill.insetBy(dx: 0.75, dy: 0.75), cornerRadius: 2).cgPath)
                canvas.setStrokeColor(color.cgColor)
                canvas.setLineWidth(1.5)
                canvas.strokePath()
            }
        }
    }

    /// A wavy line at the foot of a box.
    private func wave(under box: CGRect, _ color: UIColor, _ canvas: CGContext) {
        let y = box.maxY - 2
        canvas.move(to: CGPoint(x: box.minX, y: y))
        var (x, isUp) = (box.minX, true)
        while x < box.maxX {
            let next = min(x + 2, box.maxX)
            canvas.addQuadCurve(to: CGPoint(x: next, y: y), control: CGPoint(x: (x + next) / 2, y: y + (isUp ? -2 : 2)))
            (x, isUp) = (next, !isUp)
        }
        canvas.setStrokeColor(color.cgColor)
        canvas.setLineWidth(1)
        canvas.strokePath()
    }

    /// The signs, the numbers and the dots before the lines, on the view's own fill and the lines' bands.
    private func drawGutter(_ canvas: CGContext, _ size: CGSize) {
        guard hasGutter else { return }
        if let fill = look.paint.code.container {
            canvas.setFillColor(fill.inUIKit.cgColor)
            canvas.fill(CGRect(origin: .zero, size: size))
        }
        for line in visibleLines {
            let mark = marks.lines[line]
            let y = top(of: line)
            drawBand(canvas, line, size.width)
            let ink = mark.map { $0.tone.role(in: look.theme).onContainer } ?? look.paint.code.lineNumber
            var attributes = look.attributes
            attributes[.foregroundColor] = ink.inUIKit
            if let sign = mark?.gutter {
                (sign as NSString).draw(at: CGPoint(x: look.side, y: y), withAttributes: attributes)
            }
            if look.digits != nil {
                let number = "\(line + 1)"
                let x = look.numbersEnd - look.type.width(of: number)
                (number as NSString).draw(at: CGPoint(x: x, y: y), withAttributes: attributes)
            }
            if let tone = marks.dot(on: line) {
                let x = look.codeStart - look.gap / 2
                canvas.setFillColor(tone.role(in: look.theme).color.inUIKit.cgColor)
                canvas.fillEllipse(in: CGRect(x: x - 3, y: y + look.rowHeight / 2 - 3, width: 6, height: 6))
            }
        }
    }

    /// A tick for each line with a match, where it stands in the whole text.
    private func drawTicks(_ canvas: CGContext, _ size: CGSize) {
        guard let matches = screen.matches, matches.revision == state.revision else { return }
        canvas.setFillColor(
            look.paint.match.inUIKit.withAlphaComponent(1).cgColor
        )
        var last: CGFloat = -1
        for match in matches.ranges {
            let line = CGFloat(state.document.line(at: match.lowerBound))
            let y = (line / CGFloat(state.document.lineCount) * (size.height - 2)).rounded(.down)
            // Lines that fall on the same point take one tick.
            if y != last { canvas.fill(CGRect(x: 0, y: y, width: size.width, height: 2)) }
            last = y
        }
    }
}

// MARK: - What changes the text

extension CodeEditorView: CodeEditing {
    func follows(_ changes: [CodeChange], _ lines: [CodeLineChange], selection: Range<Int>) {
        for change in lines {
            highlights?.change(change)
            coloured.replaceSubrange(
                change.line..<(change.line + change.removed + 1),
                with: Array(repeating: false, count: change.added + 1)
            )
        }
        if !isTyping {
            isWriting = true
            text.typingAttributes = look.attributes
            storage.beginEditing()
            for change in changes {
                storage.replaceCharacters(
                    in: NSRange(change.removedRange),
                    with: NSAttributedString(string: change.inserted, attributes: look.attributes)
                )
            }
            storage.endEditing()
            text.selectedRange = NSRange(selection)
            isWriting = false
            closers.follow(changes, closed: nil, caret: selection.upperBound, in: state.document)
            changed(lines)
            showCaret()
        }
    }

    func follows(selection: Range<Int>) {
        guard !isTyping else { return }
        isWriting = true
        text.selectedRange = NSRange(selection)
        isWriting = false
        closers.stay(on: selection.upperBound, in: state.document)
        showCaret()
        refresh()
    }

    /// The text changed and the text view has it: its lines are measured, coloured and searched again.
    private func changed(_ lines: [CodeLineChange]) {
        if !look.isWrapped {
            let document = state.document
            for change in lines {
                for line in change.line...min(change.line + change.added, document.lineCount - 1) {
                    widest = max(widest, look.type.width(of: document.line(line)))
                }
            }
            setRoom()
        }
        colourVisible()
        readOn()
        if state.find.isOpen { look(for: state.find.search) }
        refresh()
    }

    /// Runs a command, and says whether it was one to run now.
    @discardableResult
    func run(_ command: CodeCommand) -> Bool {
        let wasLeaving = isLeaving
        isLeaving = command == .escape
        let before = (state.revision, state.selection)
        switch command {
        case .escape:
            if state.find.isOpen { state.find.close() }
        case .indent, .outdent:
            guard isEditable, !wasLeaving else {
                text.resignFirstResponder()
                return true
            }
            if command == .indent { state.indent(by: aids.indent) } else { state.outdent(by: aids.indent) }
        case .goToBracket:
            guard let match = aids.match(at: state.selection.upperBound) else { return false }
            let closes = state.document.character(at: match.far).flatMap(aids.syntax.opener) != nil
            let caret = match.far + (closes ? 1 : 0)
            state.selection = caret..<caret
        case .find, .replace:
            guard command == .find || isEditable else { return false }
            let selected = state.selection
            if !selected.isEmpty,
                state.document.line(at: selected.lowerBound) == state.document.line(at: selected.upperBound)
            {
                state.find.search.text = state.document.substring(selected)
            }
            state.find.open(replacing: command == .replace)
        case .findNext: state.findNext(state.find.search)
        case .findPrevious: state.findNext(state.find.search, backwards: true)
        case .act:
            guard let action = screen.note?.shown.mark.actions.first else { return false }
            action.action()
        case .stepBack, .stepOn: step(command == .stepOn ? 1 : -1)
        case .up, .down: stepLine(command == .down)
        default:
            guard isEditable else { return false }
            change(command)
        }
        return before != (state.revision, state.selection)
    }

    private func change(_ command: CodeCommand) {
        switch command {
        case .undo: state.undo()
        case .redo: state.redo()
        case .moveLines(let down): state.moveLines(down: down)
        case .copyLines(let down): state.duplicateLines(down: down)
        case .deleteLines: state.deleteLines()
        case .comment: state.toggleComment(aids.syntax)
        case .type(let words):
            let range = state.selection
            if !help(words, range) { state.edit(kind: .typing) { $0.replace(range, with: words) } }
        default: break
        }
    }

    /// Moves the caret a character on, or back; a selection gives the caret its end, or its start.
    private func step(_ by: Int) {
        goal = nil
        let selected = state.selection
        var caret = by > 0 ? selected.upperBound : selected.lowerBound
        if selected.isEmpty {
            let whole = (state.document.text as NSString)
            let next = by > 0 ? caret : caret - 1
            guard next >= 0, next < whole.length else { return }
            // What is one character to a reader is stepped over whole.
            let letter = whole.rangeOfComposedCharacterSequence(at: next)
            caret = by > 0 ? letter.upperBound : letter.lowerBound
        }
        state.selection = caret..<caret
    }

    /// Moves the caret a line up or down, into the column it was in where the line is long enough; from the first line
    /// to the text's start, and from the last to its end.
    private func stepLine(_ isDown: Bool) {
        let document = state.document
        let from = isDown ? state.selection.upperBound : state.selection.lowerBound
        let line = document.line(at: from)
        let column = goal.flatMap { $0.caret == from ? $0.column : nil } ?? from - document.starts[line]
        let to = isDown ? line + 1 : line - 1
        let caret: Int
        if to < 0 {
            caret = 0
        } else if to >= document.lineCount {
            caret = document.length
        } else {
            caret = document.starts[to] + min(column, document.range(ofLine: to).count)
        }
        state.selection = caret..<caret
        goal = (caret, column)
    }

    /// Whether the editor put in something of its own for what is typed at the selection, or for a character taken out
    /// before it.
    func helped(with typed: String) -> Bool {
        guard isEditable, text.markedTextRange == nil else { return false }
        let selected = state.selection
        guard typed.isEmpty else { return help(typed, selected) }
        return selected.isEmpty && selected.lowerBound > 0 && help("", (selected.lowerBound - 1)..<selected.lowerBound)
    }

    /// Puts in what the editor helps with in place of what was typed, and says whether it did.
    private func help(_ typed: String, _ range: Range<Int>) -> Bool {
        let aid = aids.aid(for: typed, in: range, selection: state.selection) { closers.has($0) }
        guard let aid else { return false }
        if aid.range.isEmpty, aid.text.isEmpty {
            // A closing one that was put in is typed over: the caret steps past it.
            state.selection = aid.selection
            return true
        }
        state.edit(kind: typed.isEmpty ? .deleting : .typing) {
            $0.replace(aid.range, with: aid.text)
            $0.selection = aid.selection
        }
        if let closed = aid.closed { closers.follow([], closed: closed, caret: closed, in: state.document) }
        return true
    }
}

extension CodeEditorView: UITextViewDelegate, @preconcurrency NSTextStorageDelegate {
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText typed: String) -> Bool {
        isLeaving = false
        guard !isWriting, textView.markedTextRange == nil else { return true }
        let place = range.lowerBound..<range.upperBound
        if help(typed, place) { return false }
        guard typed.utf8.contains(13) else { return true }
        state.replace(place, with: typed)
        return false
    }

    /// Makes what was typed in the text view a change of the state's text, as it is made.
    func textStorage(
        _ storage: NSTextStorage,
        didProcessEditing edited: NSTextStorage.EditActions,
        range: NSRange,
        changeInLength grown: Int
    ) {
        guard !isWriting, edited.contains(.editedCharacters) else { return }
        let old = range.lowerBound..<(range.upperBound - grown)
        let put = storage.mutableString.substring(with: range)
        // A keyboard may write a word again with each letter: only the letters that are new are the change.
        let taken = state.document.substring(old)
        let start = zip(taken.utf16, put.utf16).prefix { $0 == $1 }.count
        let (left, right) = (taken.utf16.count - start, put.utf16.count - start)
        let end = zip(taken.utf16.reversed(), put.utf16.reversed()).prefix { $0 == $1 }.prefix(min(left, right)).count
        let place = (old.lowerBound + start)..<(old.upperBound - end)
        let words = (put as NSString).substring(with: NSRange(location: start, length: right - end))
        guard !place.isEmpty || !words.isEmpty else { return }
        isTyping = true
        let isOneWord = !words.contains("\n") || words.utf16.count == 1
        let kind: CodeHistory.Kind = place.isEmpty && isOneWord ? .typing : words.isEmpty ? .deleting : .other
        state.edit(kind: kind) { $0.replace(place, with: words) }
        isTyping = false
        let change = CodeChange(
            start: place.lowerBound,
            removed: String(repeating: " ", count: place.count),
            inserted: words
        )
        closers.follow([change], closed: nil, caret: state.selection.upperBound, in: state.document)
    }

    func textViewDidChange(_ textView: UITextView) {
        let line = state.document.line(at: state.selection.upperBound)
        changed([(line, 0, 0)])
        showCaret()
    }

    func textViewDidChangeSelection(_ textView: UITextView) {
        guard !isWriting, let range = Range(textView.selectedRange), range != state.selection else { return }
        isTyping = true
        state.selection = range
        isTyping = false
        closers.stay(on: range.upperBound, in: state.document)
        refresh()
    }

    func scrollViewDidScroll(_ scroll: UIScrollView) {
        colourVisible()
        refresh()
    }

    func textViewDidBeginEditing(_ textView: UITextView) { focused(true) }

    func textViewDidEndEditing(_ textView: UITextView) { focused(false) }

    private func focused(_ isFocused: Bool) {
        isLeaving = false
        guard screen.isFocused != isFocused else { return }
        screen.isFocused = isFocused
        refresh()
    }
}

/// A part of an editor that draws itself.
private final class CodeCanvas: UIView {
    var draws: ((CGContext, CGSize) -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        isOpaque = false
        backgroundColor = .clear
        contentMode = .redraw
        isAccessibilityElement = false
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func draw(_ rect: CGRect) {
        guard let canvas = UIGraphicsGetCurrentContext() else { return }
        draws?(canvas, bounds.size)
    }
}
