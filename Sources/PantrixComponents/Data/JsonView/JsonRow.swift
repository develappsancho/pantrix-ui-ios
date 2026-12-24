import PantrixFoundation
import SwiftUI

/// One line of the document: its number, the chevron of a value that folds, and its words, set in by its level.
struct JsonRow: View {
    let line: JsonLine
    let words: AttributedString
    let look: JsonViewLook
    let isSelected: Bool
    /// Whether the keyboard's keys are on the line, and shown to be.
    let isWalked: Bool
    let isSelectable: Bool
    /// Room left free at the line's end, for what stands over it there.
    let endRoom: CGFloat
    /// What the lines are scrolled sideways by, or nil where they go on under themselves.
    let scroll: SidewaysScroll?
    /// How wide the widest line is, where they are scrolled: no line is narrower, so that a press reaches as far on
    /// each.
    let widest: CGFloat
    let toggle: () -> Void
    /// What selecting the line asks for, or nil where lines are not selected.
    let select: (() -> Void)?
    @Environment(\.pantrixTheme) private var theme

    /// What a press on the line does, or nil where it is not pressed.
    private var press: (() -> Void)? {
        guard line.isWalked else { return nil }
        return select ?? (line.folds ? toggle : nil)
    }

    var body: some View {
        if let scroll {
            Color.clear
                .frame(height: look.type.lineHeight + (look.style.linePadding ?? 0) * 2)
                .overlay(alignment: .topLeading) {
                    row.frame(width: max(widest, scroll.window)).offset(x: -scroll.offset)
                }
                .clipped()
        } else {
            row
        }
    }

    private var row: some View {
        let paint = isSelected ? look.paint.forTheSelected : look.paint
        let start = look.start(of: line)
        return HStack(alignment: .top, spacing: 0) {
            if let digits = look.digits {
                LineSign(sign: "\(line.number)", width: digits, ink: paint.punctuation, type: look.type)
            }
            ZStack {
                if line.folds {
                    PantrixIcon(
                        line.kind == .open ? .chevronDown : .chevronForward,
                        size: look.chevron,
                        tint: paint.punctuation
                    )
                }
            }
            .frame(width: look.chevron, height: look.type.lineHeight)
            .padding(.leading, start - (look.digits ?? 0))
            .padding(.trailing, look.style.chevronGap)
            PantrixText(
                words,
                style: look.type.style,
                color: paint.punctuation,
                selectable: isSelectable && press == nil
            )
            .lineLimit(scroll == nil ? nil : 1)
            .fixedSize(horizontal: scroll != nil, vertical: true)
            .frame(maxWidth: .infinity, minHeight: look.type.lineHeight, alignment: .leading)
            .allowsHitTesting(press == nil)
        }
        .padding(.leading, look.side)
        .padding(.trailing, look.side + endRoom)
        .padding(.vertical, look.style.linePadding ?? 0)
        .background { guides(paint) }
        .modifier(SilentPress(press: press, fill: isSelected ? paint.selectedContainer : nil, ink: paint.key))
        .overlay(alignment: .leading) {
            if select != nil, line.folds {
                // The chevron is drawn small, and the room before it is room for a finger.
                Color.clear.contentShape(.rect)
                    .frame(width: look.side + start + look.chevron + (look.style.chevronGap ?? 0) / 2)
                    .onTapGesture(perform: toggle)
            }
        }
        .focusRing(
            isWalked,
            shape: .rectangle,
            color: paint.ring,
            width: theme.platform.focusRingWidth,
            inset: true
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(said)
        .accessibilityValue(line.folds ? line.kind == .open ? theme.strings.expanded : theme.strings.collapsed : "")
        .accessibilityAddTraits(press == nil ? .isStaticText : .isButton)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityAction { press?() }
        .accessibilityActions {
            if select != nil, line.folds {
                Button(line.kind == .open ? theme.strings.collapsed : theme.strings.expanded, action: toggle)
            }
        }
        // The bracket that closes a value says nothing of its own: the value was read where it opens.
        .accessibilityHidden(line.kind == .close)
        .pantrixTestTag(tag)
    }

    private var tag: String? {
        guard let tag = look.tag, line.kind != .raw else { return nil }
        let path = line.path.isEmpty ? "root" : line.path
        return "\(tag).\(line.kind == .close ? "End" : "Row")_\(path)"
    }

    /// A line is read as it is written. One that folds says its name, how many things a folded one holds, and how deep
    /// it is, which the eye is told by the indent.
    private var said: String {
        guard line.folds else { return String(words.characters) }
        let strings = theme.strings
        return strings.listed(
            line.said,
            line.kind == .folded ? strings.itemCount(line.count) : nil,
            strings.level(line.level + 1)
        )
    }

    /// The lines that run down from the open values that hold this one, under the chevron of the line that opened each.
    @ViewBuilder
    private func guides(_ paint: JsonViewPaint) -> some View {
        let width = look.style.guideWidth ?? 0
        if line.level > 0, width > 0 {
            Canvas { canvas, size in
                let first = look.side + look.gutter + look.chevron / 2
                for level in 0..<line.level {
                    let further = CGFloat(level) * look.indent
                    guard further <= look.furthest else { break }
                    let line = CGRect(x: first + further - width / 2, y: 0, width: width, height: size.height)
                    canvas.fill(Path(line), with: .color(paint.guide))
                }
            }
            .allowsHitTesting(false)
        }
    }
}

extension JsonLine {
    /// How many things what is folded holds, as it stands after its brackets.
    var counted: String { kind == .folded ? "  (\(count))" : "" }

    /// The line as it is written: its name and a colon, its value, the comma that ends it, and after a folded value how
    /// many things it holds. What a search looks for is marked wherever a name or a value has it, and a folded value
    /// that holds some of it is marked whole.
    func written(in paint: JsonViewPaint, _ search: JsonSearch) -> AttributedString {
        var text = AttributedString()
        if let name {
            text += name.written(in: paint.key, search, paint)
            text += AttributedString(": ")
        }
        if holdsMatch {
            text += value.written(in: nil, isFound: true, paint)
        } else if isSearched {
            text += value.written(in: scalar.map(paint.color), search, paint)
        } else {
            text += AttributedString(value)
        }
        return text + AttributedString((comma ? "," : "") + counted)
    }
}

extension String {
    fileprivate func written(in ink: Color?, isFound: Bool, _ paint: JsonViewPaint) -> AttributedString {
        var text = AttributedString(self)
        text.swiftUI.foregroundColor = isFound ? paint.onMatch ?? ink : ink
        if isFound { text.swiftUI.backgroundColor = paint.match }
        return text
    }

    /// The text in a colour, with what a search found in it marked.
    fileprivate func written(in ink: Color?, _ search: JsonSearch, _ paint: JsonViewPaint) -> AttributedString {
        let places = search.places(in: self)
        guard !places.isEmpty else { return written(in: ink, isFound: false, paint) }
        var text = AttributedString()
        var at = startIndex
        for place in places {
            let start = index(startIndex, offsetBy: place)
            let end = index(start, offsetBy: search.length)
            text += String(self[at..<start]).written(in: ink, isFound: false, paint)
            text += String(self[start..<end]).written(in: ink, isFound: true, paint)
            at = end
        }
        return text + String(self[at...]).written(in: ink, isFound: false, paint)
    }
}
