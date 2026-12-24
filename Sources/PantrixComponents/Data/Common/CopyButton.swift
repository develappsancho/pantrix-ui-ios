import PantrixFoundation
import SwiftUI

/// What the button that copies is drawn in.
struct CopyInks: Hashable {
    /// The fill behind the button, the view's own, so that what passes under it is covered. Nil for none.
    var container: Color?
    /// What a press is drawn in.
    let ink: Color
    /// The icon's colour.
    let mark: Color
    let ring: Color
}

/// The button of a view that copies what the view shows. For a moment after a copy it shows a tick, and a screen reader
/// says so.
struct CopyButton: View {
    /// The view's name, as its presses are reported.
    let component: String
    /// The view's own tag.
    let tag: String?
    let inks: CopyInks
    let iconSize: CGFloat
    /// Told whether the text got to the clipboard.
    var onCopy: ((Bool) -> Void)?
    /// What is copied, asked for at the press.
    let text: () -> String
    private var around = Surroundings()
    @Environment(\.pantrixClipboard) private var clipboard
    /// Which copy the tick is of: its moment starts again with each.
    @State private var copy = 0
    @State private var isCopied = false

    /// How wide and how tall the button is.
    static let size: CGFloat = 28
    /// How far it stands from the view's edge, and what is beside it from it.
    static let inset: CGFloat = 4
    /// How far past its edges it is pressed: what a finger needs, over what stands beside it.
    private static let reach: CGFloat = 8
    /// The room it takes from a view's corner, down and across.
    static var room: CGFloat { size + inset }

    init(
        _ component: String,
        tag: String?,
        inks: CopyInks,
        iconSize: CGFloat,
        onCopy: ((Bool) -> Void)? = nil,
        text: @escaping () -> String
    ) {
        self.component = component
        self.tag = tag
        self.inks = inks
        self.iconSize = iconSize
        self.onCopy = onCopy
        self.text = text
    }

    var body: some View {
        let theme = around.theme
        let label = isCopied ? theme.strings.copied : theme.strings.words.copy
        PantrixTooltip(label) {
            Button {
                Task { await run() }
            } label: {
                PantrixIcon(isCopied ? .check : .copy, size: iconSize, tint: inks.mark)
                    .frame(width: Self.size, height: Self.size)
            }
            .buttonStyle(
                PressStyle { button, state in
                    button
                        .background(inks.container ?? .clear, in: theme.shapes.sm)
                        .overlay { PressCover(state: state, ink: inks.ink, shape: theme.shapes.sm) }
                        .focusRing(
                            state.isFocused,
                            shape: theme.shapes.sm,
                            color: inks.ring,
                            width: theme.platform.focusRingWidth,
                            inset: true
                        )
                        .pressReach(
                            min: theme.platform.minTouchTarget,
                            beyond: CGSize(width: Self.reach, height: Self.reach)
                        )
                }
            )
            .accessibilityLabel(label)
            .pantrixTestTag(tag.map { "\($0).\(pantrixTestTagOf("Button", tagKey: "copy"))" })
        }
        .task(id: copy) {
            guard isCopied else { return }
            try? await Task.sleep(for: .seconds(2))
            if !Task.isCancelled { isCopied = false }
        }
    }

    private func run() async {
        let isDone = await clipboard.copyText(text())
        around.track(component, "copy", tag: tag, props: ["copied": "\(isDone)"])
        isCopied = isDone
        if isDone {
            copy += 1
            if !clipboard.traits.announcedBySystem { announce(around.theme.strings.copied, isUrgent: false) }
        }
        onCopy?(isDone)
    }
}
