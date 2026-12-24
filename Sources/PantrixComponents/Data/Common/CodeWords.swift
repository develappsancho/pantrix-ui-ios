import PantrixFoundation
import SwiftUI

extension PantrixCodeLine {
    /// The line as it is written: its text, with each token's colour over the letters it holds.
    ///
    /// Where two tokens lie over the same letters the later one colours them. A comment's colour is a quiet one, which
    /// alone does not tell it from the code: it is slanted too.
    func written(in paint: CodeBlockPaint, _ type: CodeType) -> AttributedString {
        guard !tokens.isEmpty else { return AttributedString(CodeType.shown(text)) }
        let letters = text as NSString
        var kinds = [PantrixCodeTokenKind?](repeating: nil, count: letters.length)
        for token in tokens {
            let start = min(max(0, token.start), letters.length)
            for place in start..<min(max(start, token.end), letters.length) { kinds[place] = token.kind }
        }
        var written = AttributedString()
        var start = 0
        while start < kinds.count {
            let end = kinds[start...].firstIndex { $0 != kinds[start] } ?? kinds.count
            var run = AttributedString(
                CodeType.shown(letters.substring(with: NSRange(location: start, length: end - start)))
            )
            if let kind = kinds[start], kind != .plain { run.swiftUI.foregroundColor = paint.color(of: kind) }
            if kinds[start] == .comment { run.swiftUI.font = type.slanted }
            written += run
            start = end
        }
        return written
    }
}

/// The words of a line of a document: on one line, and scrolled sideways with the others in the room they are given; or
/// going on under themselves in it.
struct LineWords: View {
    let words: AttributedString
    let ink: Color
    let type: CodeType
    let isSelectable: Bool
    /// What the lines are scrolled by, or nil for words that go on under themselves.
    let scroll: SidewaysScroll?

    var body: some View {
        let text = PantrixText(words, style: type.style, color: ink, selectable: isSelectable)
        if let scroll {
            text.lineLimit(1).frame(height: type.lineHeight).modifier(SidewaysWindow(scroll: scroll))
                .frame(height: type.lineHeight)
        } else {
            text.fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, type.lead)
                .frame(maxWidth: .infinity, minHeight: type.lineHeight, alignment: .leading)
        }
    }
}

/// The number before a line, or the sign a mark puts there. A screen reader is told nothing by a count before each
/// line.
struct LineSign: View {
    let sign: String
    let width: CGFloat
    let ink: Color
    let type: CodeType
    var alignment: Alignment = .trailing

    var body: some View {
        PantrixText(sign, style: type.style, color: ink, maxLines: 1)
            .fixedSize()
            .frame(width: width, height: type.lineHeight, alignment: alignment)
            .accessibilityHidden(true)
    }
}

/// The band of a mark behind a line and what is under it, and the bar down its left edge.
struct MarkBand: ViewModifier {
    let mark: PantrixCodeMark?
    let barWidth: CGFloat
    /// Whether the band is drawn: a line of a comparison that has a fill of its own keeps it, and has the bar alone.
    var hasBand = true
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        content.background(alignment: .leading) {
            if let mark {
                (hasBand ? mark.tone.role(in: theme.colors).container : .clear).overlay(alignment: .leading) {
                    if mark.showBar, barWidth > 0 {
                        (mark.bar ?? mark.tone).role(in: theme.colors).color.frame(width: barWidth)
                    }
                }
            }
        }
    }
}

/// Where a mark's message stands under its line, and how much room it has.
struct NotePlace: Hashable {
    /// How far from the line's left side the message starts: where the line's code starts.
    let start: CGFloat
    /// The room after it.
    let end: CGFloat
    /// The room under the line: half of it stands over the message, all of it under.
    let room: CGFloat
    let iconSize: CGFloat
    /// Whether what said so stands under the message rather than at its end: in a narrow column.
    var isStacked = false
}

/// The room between a note's icon, its words and its source, and between its words and its actions.
private let noteGap: CGFloat = 8

/// The message of a mark under the line it is about: the tone's icon, the message, and what said so at its end; and
/// under them what can be done about it, where the view offers that.
///
/// The message is the app's own words, read in the app's direction: only its place is the code's.
struct CodeNote<Actions: View>: View {
    let mark: PantrixCodeMark
    let message: String
    let place: NotePlace
    let reading: LayoutDirection
    let tag: String?
    @ViewBuilder var actions: Actions
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let role = mark.tone.role(in: theme.colors)
        VStack(alignment: .leading, spacing: noteGap) {
            HStack(alignment: place.isStacked ? .top : .center, spacing: noteGap) {
                if let icon = mark.tone.icon { PantrixIcon(icon, size: place.iconSize, tint: role.color) }
                if place.isStacked {
                    VStack(alignment: .leading, spacing: 0) { words(role) }
                } else {
                    words(role)
                }
            }
            .accessibilityElement(children: .combine)
            .pantrixTestTag(tag)
            actions
        }
        .padding(EdgeInsets(top: place.room / 2, leading: place.start, bottom: place.room, trailing: place.end))
    }

    @ViewBuilder
    private func words(_ role: PantrixColor) -> some View {
        PantrixText(message, style: theme.typography.footnote, color: role.onContainer)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .environment(\.layoutDirection, reading)
        if let source = mark.source {
            PantrixText(source, style: theme.typography.caption, color: role.onContainer, maxLines: 1)
                .layoutPriority(1)
        }
    }
}

extension CodeNote where Actions == EmptyView {
    init(mark: PantrixCodeMark, message: String, place: NotePlace, reading: LayoutDirection, tag: String?) {
        self.init(mark: mark, message: message, place: place, reading: reading, tag: tag) { EmptyView() }
    }
}

/// What can be done about a mark, as small buttons outlined in what the mark's band pairs with.
struct NoteActions: View {
    let actions: [PantrixCodeMarkAction]
    let role: PantrixColor
    /// The tag of the action at a place, from one.
    let tag: (Int) -> String?
    /// Runs after an action has.
    var done: () -> Void = {}
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: noteGap) {
            ForEach(actions.indices, id: \.self) { place in
                PantrixButton(
                    actions[place].label,
                    variant: .outline,
                    size: .extraSmall,
                    colors: PantrixButtonColors(container: .clear, content: role.onContainer, border: role.onContainer)
                ) {
                    actions[place].action()
                    done()
                }
                .pantrixTestTag(tag(place + 1))
            }
        }
    }
}
