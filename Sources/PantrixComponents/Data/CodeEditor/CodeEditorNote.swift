import PantrixFoundation
import SwiftUI

/// The message of a mark under the line it is about and over the lines after it, so that no line moves: the tone's
/// icon, the message and what said so, on the soft fill of the tone's role, and under them the mark's actions. Where it
/// has no room under the line, it stands over it.
struct CodeEditorNote: View {
    let shown: ShownNote
    let look: EditorLook
    /// Told whether a pointer is over the message.
    let hold: (Bool) -> Void
    /// Runs after an action has: the text takes the focus back.
    let done: () -> Void
    @Environment(\.pantrixTheme) private var theme

    /// The message's widest, its room at the sides and over and under, and between its icon, its words and its source.
    private static let widest: CGFloat = 480
    private static let side: CGFloat = 8
    private static let over: CGFloat = 4
    private static let gap: CGFloat = 6

    var body: some View {
        let mark = shown.mark
        let role = mark.tone.role(in: theme.colors)
        VStack(alignment: .leading, spacing: Self.gap) {
            HStack(spacing: Self.gap) {
                if let icon = mark.tone.icon { PantrixIcon(icon, size: look.iconSize, tint: role.color) }
                PantrixText(mark.message ?? "", style: theme.typography.footnote, color: role.onContainer)
                if let source = mark.source {
                    PantrixText(source, style: theme.typography.caption, color: role.onContainer, maxLines: 1)
                        .layoutPriority(1)
                }
            }
            .accessibilityElement(children: .combine)
            if !mark.actions.isEmpty {
                NoteActions(actions: mark.actions, role: role) { place in
                    look.tag.map { "\($0).NoteAction_\(place)" }
                } done: {
                    done()
                }
            }
        }
        .padding(.horizontal, Self.side)
        .padding(.vertical, Self.over)
        .background(role.container, in: theme.shapes.sm)
        .onHover(perform: hold)
        .frame(maxWidth: Self.widest, alignment: .leading)
        .accessibilityElement(children: .contain)
        .pantrixTestTag(look.tag.map { "\($0).Note_\(shown.line + 1)" })
        .onChange(of: shown, initial: true) {
            announce(theme.strings.listed(mark.message, mark.source), isUrgent: false)
        }
    }
}

/// Places a note at its line in the room of the code.
struct NoteLayout: Layout {
    /// Where the note's row starts, and how far along it the place the note is about is.
    let at: CGPoint
    let rowHeight: CGFloat
    let codeStart: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let note = subviews.first else { return }
        let size = note.sizeThatFits(ProposedViewSize(width: max(0, bounds.width - codeStart), height: nil))
        let x = max(codeStart, min(at.x, bounds.width - size.width))
        let under = at.y + rowHeight
        let y = under + size.height <= bounds.height ? under : at.y - size.height
        note.place(at: CGPoint(x: bounds.minX + x, y: bounds.minY + y), proposal: ProposedViewSize(size))
    }
}
