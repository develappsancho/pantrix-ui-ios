import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The building blocks the library's components are built on: an app that writes its own layer, its own hint or its own
/// control uses them too.
///
/// - **Modal layer.** `PantrixModalLayer { … }` says its content is a layer that takes the keys and the presses until
///   it closes: the focus rings under it are hidden, and what stands there reads it as `isUnderPantrixModal`. The layer
///   itself is the app's to show, with `fullScreenCover` for one. `pantrixModal` is a layer the library shows, and says
///   so by itself.
/// - **Comes up by itself.** `pantrixTransient(_:onDismiss:)` says something came up that no one opened, as a hint
///   does. There is one at a time: when another comes up in the window, a tooltip among them, this one goes; and Escape
///   puts it away wherever the focus is.
/// - **Press indication.** `PantrixPressIndication` is the button style of the app's own buttons: while pressed, a
///   light veil covers what is pressed, black in a light theme and white in a dark one. `pressColor` gives another
///   colour, `pressAlpha` how strong it is, and `shape` the outline of what is pressed.
enum BuildingBlocksSamples: DemoSamples {
    static let api = [
        "PantrixModalLayer", "EnvironmentValues.isUnderPantrixModal", "View.pantrixTransient", "PantrixPressIndication"
    ]

    static let examples = [
        DemoExample("Your own layer") { BuildingBlocksOwnLayerSample() },
        DemoExample("A hint that comes up by itself") { BuildingBlocksTransientSample() },
        DemoExample("Press indications and a border by a condition") { BuildingBlocksPressAndModifierSample() }
    ]
}

/// Your own layer: the button opens a card of the app's own in the middle of the window, in a `fullScreenCover` of
/// SwiftUI's with a clear ground. Its content is a modal layer (`PantrixModalLayer`): while it is open the page's focus
/// rings under it are not shown, and the line under the button writes that the page is under a modal
/// (`isUnderPantrixModal`). The layer's own content is not under it. Escape, VoiceOver's escape gesture and a press
/// outside the card close it, each of them by the app's own code.
///
/// The cover takes the page's environment along: the theme, the language and the section of the tags are the same in
/// it, and a Maestro flow finds the "Close" button as `Button_close_layer`.
private struct BuildingBlocksOwnLayerSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.isUnderPantrixModal) private var isUnderModal
    @State private var isOpen = false

    var body: some View {
        PantrixButton(String(localized: "Open the layer"), variant: .outline, tagKey: "open_layer") { show(true) }
            .fullScreenCover(isPresented: $isOpen) {
                PantrixModalLayer {
                    ZStack {
                        theme.colors.scrim
                            .ignoresSafeArea()
                            .onTapGesture { show(false) }
                            .accessibilityHidden(true)
                        LayerCard { show(false) }
                    }
                }
                .onShortcut(PantrixShortcut(.escape)) { show(false) }
                .accessibilityAction(.escape) { show(false) }
                .presentationBackground(.clear)
            }
        PantrixText(
            isUnderModal
                ? String(localized: "Is the page under a modal: yes")
                : String(localized: "Is the page under a modal: no"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary,
            tagKey: "under_modal"
        )
    }

    /// Opens or closes the layer where it stands: a cover slides in from below unless it is told not to.
    private func show(_ isShown: Bool) {
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) { isOpen = isShown }
    }
}

/// What the layer holds.
private struct LayerCard: View {
    @Environment(\.pantrixTheme) private var theme
    let close: () -> Void

    var body: some View {
        PantrixSurface(elevation: theme.elevation.xl) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                PantrixText(String(localized: "The app's own layer"), style: theme.typography.title)
                PantrixText(String(localized: "Escape or a press outside closes the layer."))
                PantrixButton(String(localized: "Close"), tagKey: "close_layer", action: close)
            }
            .padding(theme.spacing.lg)
            .frame(maxWidth: 280)
        }
    }
}

/// A hint that comes up by itself. "Show the hint" brings up a hint, and `pantrixTransient` tells the window it is up:
/// with a keyboard attached press Escape, and the hint goes wherever the focus is. A tooltip that comes up on the page
/// takes it away too: a window shows one of them at a time.
private struct BuildingBlocksTransientSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isShown = false

    var body: some View {
        PantrixButton(
            isShown ? String(localized: "Hide the hint") : String(localized: "Show the hint"),
            variant: .outline,
            tagKey: "show_hint"
        ) {
            isShown.toggle()
        }
        .pantrixTransient(isShown) { isShown = false }
        if isShown {
            PantrixSurface(color: theme.colors.info.container) {
                PantrixText(
                    String(localized: "Press Escape on a keyboard: the hint goes."),
                    color: theme.colors.info.onContainer,
                    tagKey: "hint"
                )
                .padding(theme.spacing.sm)
            }
        }
    }
}

/// Press indications and a border by a condition. The three squares are pressed with three indications: the theme's own
/// (`PantrixPressIndication()`), one in the brand's colour (`pressColor`), and a red one that is stronger (`pressAlpha:
/// 0.3`). Press a square: it is selected and its border thickens. The border is one modifier whose width and colour go
/// by a condition; none is put on or taken off.
private struct BuildingBlocksPressAndModifierSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var selected = 0

    private var indications: [PantrixPressIndication] {
        let shape = theme.shapes.md
        return [
            PantrixPressIndication(shape: shape),
            PantrixPressIndication(pressColor: theme.colors.primary.color, shape: shape),
            PantrixPressIndication(pressColor: theme.colors.danger.color, pressAlpha: 0.3, shape: shape)
        ]
    }

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            ForEach(Array(indications.enumerated()), id: \.offset) { index, indication in
                let isSelected = index == selected
                Button {
                    selected = index
                } label: {
                    PantrixText("\(index + 1)", style: theme.typography.title)
                        .frame(width: 72, height: 72)
                        .overlay {
                            theme.shapes.md.inset(by: isSelected ? 1 : 0.5)
                                .stroke(
                                    isSelected ? theme.colors.primary.color : theme.colors.border,
                                    lineWidth: isSelected ? 2 : 1
                                )
                        }
                }
                .buttonStyle(indication)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .pantrixTestTag("Square_\(index + 1)")
            }
        }
    }
}
