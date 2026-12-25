import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Overlays on a folding iPhone: a dialog, a sheet, a popover, a menu, a command palette and a snackbar stay in one
/// half of the fold, and none lies across it.
///
/// The rules are in what the overlays share; the components need no parameter for them. They hold while the fold parts
/// the window in two, as it does on a folding iPhone held half open; one opened flat is a screen in one piece.
///
/// - **Dialog.** It is in the middle of the half it was opened from, which is the half of the last press. Before
///   anything has been pressed it is in the half a line of text starts at in a book, and in the lower half on a table:
///   that is where the hands are.
/// - **Sheets.** On a table a bottom sheet takes the lower half, and a full-screen sheet all of it. In a book a bottom
///   sheet is in the half it was opened from, as wide as that half; a side sheet at the end is exactly the end half,
///   from the fold's strip to the window's edge.
/// - **Anchored overlays.** A popover, a menu, a tooltip and a select's list stay in the half of the control they are
///   anchored to. A popover or a menu that does not fit there first takes the other side, then slides, and last gets
///   smaller and scrolls.
/// - **Command palette.** In a book it is in the half it was opened from, as a dialog is; on a table it is in the upper
///   half, no taller than it.
/// - **Snackbar.** In a book a snackbar keeps to a half: one in the corner at the end to the end half, the others to
///   the start half. A snackbar can be 600 points wide: in a corner too it would reach past the fold.
/// - **Overlays opened in a frame.** "Book" and "Table" on this page are a window frame drawn inside the card
///   (`PantrixWindowFrame`): an overlay opened inside it takes the frame for its window. The scrim covers the frame, a
///   sheet comes in from the frame's edges and the fold is the frame's; in a frame drawn smaller the overlay is drawn
///   smaller too.
/// - **A hinge that hides.** Where a fold hides the strip of the screen under it, `keepClearOfFolds()` keeps a view off
///   that strip: the view stands on the larger side of the fold, and the other side is left empty.
/// - **Your own overlay.** `pantrixOverlayWindow` in the environment tells an overlay its window, the folds and where
///   it was opened from: an app that shows an overlay of its own places it by the same rules.
enum AdaptiveFoldOverlaysSamples: DemoSamples {
    static let api = [
        "PantrixOverlayWindow", "EnvironmentValues.pantrixOverlayWindow", "View.keepClearOfFolds"
    ]

    static let examples = [
        DemoExample("A dialog in the half it was opened from", windowed: true, folds: true) {
            AdaptiveFoldOverlaysDialogSample()
        },
        DemoExample("A popover and a menu beside the fold", windowed: true, folds: true) {
            AdaptiveFoldOverlaysAnchoredSample()
        },
        DemoExample("Sheets at the fold", windowed: true, folds: true) { AdaptiveFoldOverlaysSheetsSample() },
        DemoExample("A command palette and a snackbar", windowed: true, folds: true) {
            AdaptiveFoldOverlaysPaletteSample()
        },
        DemoExample("Your own overlay at the fold", windowed: true, folds: true) {
            AdaptiveFoldOverlaysOwnSample()
        },
        DemoExample("keepClearOfFolds at a hinge between two screens") { AdaptiveFoldOverlaysKeepClearSample() }
    ]
}

/// A button in each of two corners opens the same dialog. In "Book" the left button opens it in the left half and the
/// right one in the right half; in "Table" the upper one in the upper half and the lower one in the lower half. In a
/// flat window the dialog is always in the middle.
///
/// In "Book" and "Table" the example is as tall as the window: the fold runs through it, and the dialog opens in a half
/// of the window.
private struct AdaptiveFoldOverlaysDialogSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @State private var isOpen = false

    var body: some View {
        VStack {
            PantrixButton(String(localized: "Open from here"), tagKey: "fold_dialog_start") { isOpen = true }
                .frame(maxWidth: .infinity, alignment: .leading)
            Spacer()
            PantrixButton(String(localized: "Open from here"), tagKey: "fold_dialog_end") { isOpen = true }
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(theme.spacing.md)
        .frame(height: window.exampleHeight)
        .pantrixDialog(
            visible: $isOpen,
            title: String(localized: "Delete this file?"),
            message: String(localized: "The file is removed from every device. This cannot be undone."),
            tagKey: "fold_dialog"
        ) {
            PantrixButton(String(localized: "Cancel"), variant: .outline, tagKey: "fold_dialog_cancel") {
                isOpen = false
            }
            PantrixButton(String(localized: "Delete"), tagKey: "fold_dialog_delete") { isOpen = false }
        }
    }
}

/// The popover of a button just before the fold asks to open past it (`side: .end`); in "Book" that is the other side
/// of the fold, so it opens before the button. The menu of a button just above the fold asks to open below it; in
/// "Table" below it is the other side of the fold, so it opens above.
private struct AdaptiveFoldOverlaysAnchoredSample: View {
    @Environment(\.pantrixWindow) private var window
    @State private var isDeliveryShown = false
    @State private var isMenuOpen = false

    var body: some View {
        ZStack {
            PantrixPopover(
                visible: $isDeliveryShown,
                side: .end,
                title: String(localized: "Delivery status"),
                tagKey: "fold_popover"
            ) {
                PantrixButton(String(localized: "Delivery"), tagKey: "fold_popover_anchor") {
                    isDeliveryShown.toggle()
                }
            } content: {
                PantrixText(
                    String(
                        localized: """
                            It arrives on Tuesday between nine and twelve; the courier calls ten minutes ahead.
                            """
                    )
                )
            }
            .offset(x: -72, y: -56)
            PantrixMenu(visible: $isMenuOpen, tagKey: "fold_menu") {
                PantrixButton(String(localized: "Actions"), variant: .outline, tagKey: "fold_menu_anchor") {
                    isMenuOpen.toggle()
                }
            } content: {
                PantrixMenuItem(String(localized: "Copy"), tagKey: "fold_menu_copy") {}
                PantrixMenuItem(String(localized: "Share"), tagKey: "fold_menu_share") {}
                PantrixMenuItem(String(localized: "Rename"), tagKey: "fold_menu_rename") {}
                PantrixMenuItem(String(localized: "Delete"), destructive: true, tagKey: "fold_menu_delete") {}
            }
            .offset(x: 96, y: -56)
        }
        .frame(maxWidth: .infinity)
        .frame(height: window.exampleHeight)
    }
}

/// Three buttons open three sheets. In "Table" the bottom sheet and the full-screen sheet both stay below the fold, and
/// so does the side sheet. In "Book" the bottom sheets open in the buttons' half, as wide as that half; the side sheet
/// is exactly the right half.
private struct AdaptiveFoldOverlaysSheetsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @State private var isOpen = false
    @State private var kind = FoldSheet.bottom

    private var orders: [String] {
        [
            String(localized: "Newest"), String(localized: "Oldest"), String(localized: "By name"),
            String(localized: "By size")
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Bottom sheet"), tagKey: "fold_sheet_bottom") { open(.bottom) }
            PantrixButton(String(localized: "Full-screen sheet"), variant: .outline, tagKey: "fold_sheet_full") {
                open(.fullScreen)
            }
            PantrixButton(String(localized: "Side sheet"), variant: .outline, tagKey: "fold_sheet_side") {
                open(.side)
            }
        }
        .padding(theme.spacing.md)
        .frame(height: window.exampleHeight, alignment: .top)
        .pantrixSheet(
            visible: $isOpen,
            title: String(localized: "Sort by"),
            edge: kind == .side ? .end : .bottom,
            fullScreen: kind == .fullScreen,
            tagKey: "fold_sheet"
        ) {
            VStack(spacing: theme.spacing.sm) {
                ForEach(Array(orders.enumerated()), id: \.offset) { place, order in
                    PantrixButton(order, variant: .subtle, fullWidth: true, tagKey: "order_\(place)") {
                        isOpen = false
                    }
                }
            }
            .padding(.horizontal, theme.spacing.lg)
        }
    }

    private func open(_ sheet: FoldSheet) {
        kind = sheet
        isOpen = true
    }
}

/// Which of the sheets is open.
private enum FoldSheet { case bottom, fullScreen, side }

/// In "Table" the command palette opens above the fold, no taller than the upper half: a long list scrolls. "Save"
/// shows a snackbar; here it is in the middle of the bottom edge (`placement: .bottomCenter`), and in "Book" it moves
/// to the middle of the left half.
private struct AdaptiveFoldOverlaysPaletteSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @State private var isPaletteOpen = false
    @State private var snackbars = PantrixSnackbarState()

    var body: some View {
        ZStack(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                PantrixButton(String(localized: "Command palette"), tagKey: "fold_palette_open") {
                    isPaletteOpen = true
                }
                PantrixButton(String(localized: "Save"), variant: .outline, tagKey: "fold_save") {
                    Task { await snackbars.show(String(localized: "Changes saved"), tagKey: "fold_saved") }
                }
            }
            .padding(theme.spacing.md)
            PantrixSnackbarHost(snackbars, style: PantrixSnackbarStyle(placement: .bottomCenter))
        }
        .frame(height: window.exampleHeight)
        .pantrixCommandPalette(
            visible: $isPaletteOpen,
            commands: FoldCommands.all,
            placeholder: String(localized: "Search for a command"),
            tagKey: "fold_palette"
        ) { _ in
            isPaletteOpen = false
        }
    }
}

/// The palette's commands: more than there is room for in half a window.
private enum FoldCommands {
    static var all: [PantrixCommand] {
        [
            PantrixCommand(key: "new", label: String(localized: "New file")),
            PantrixCommand(key: "open", label: String(localized: "Open file")),
            PantrixCommand(key: "save", label: String(localized: "Save")),
            PantrixCommand(key: "share", label: String(localized: "Share")),
            PantrixCommand(key: "print", label: String(localized: "Print")),
            PantrixCommand(key: "rename", label: String(localized: "Rename")),
            PantrixCommand(key: "duplicate", label: String(localized: "Duplicate")),
            PantrixCommand(key: "move", label: String(localized: "Move")),
            PantrixCommand(key: "archive", label: String(localized: "Archive")),
            PantrixCommand(key: "delete", label: String(localized: "Delete"))
        ]
    }
}

/// An app that shows an overlay of its own gets what Pantrix's overlays place themselves by from `pantrixOverlayWindow`
/// in the environment: the overlay's window (here the card's frame), the folds and where it was opened from. Press the
/// button in either corner: the text in the middle says which side of the fold the last press was on, and in which half
/// an overlay of your own opens. Left and right in "Book", upper and lower in "Table"; a flat window has no fold.
///
/// `openedFrom()` and the places of the folds are in the same coordinates, those of the app's window, which is
/// SwiftUI's `global` space: the two are compared directly.
private struct AdaptiveFoldOverlaysOwnSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @Environment(\.pantrixOverlayWindow) private var overlay
    @State private var said: String?

    var body: some View {
        VStack {
            PantrixButton(String(localized: "From here"), tagKey: "fold_own_start") { said = halfOpenedFrom }
                .frame(maxWidth: .infinity, alignment: .leading)
            Spacer()
            PantrixText(
                said ?? String(localized: "Press the button in a corner."),
                textAlign: .center,
                tagKey: "fold_own_said"
            )
            Spacer()
            PantrixButton(String(localized: "From here"), tagKey: "fold_own_end") { said = halfOpenedFrom }
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(theme.spacing.md)
        .frame(height: window.exampleHeight)
    }

    /// The half an overlay of your own opens in: which side of the fold that parts its window the last press was on.
    private var halfOpenedFrom: String {
        guard let from = overlay.openedFrom() else { return String(localized: "Nothing has been pressed yet.") }
        guard let fold = overlay.folds.first(where: \.isSeparating) else {
            return String(localized: "This window has no fold: the overlay opens in the middle of the window.")
        }
        return switch fold.orientation {
        case .vertical:
            from.x < fold.bounds.midX
                ? String(localized: "Pressed left of the fold: the overlay opens in the left half.")
                : String(localized: "Pressed right of the fold: the overlay opens in the right half.")
        case .horizontal:
            from.y < fold.bounds.midY
                ? String(localized: "Pressed above the fold: the overlay opens in the upper half.")
                : String(localized: "Pressed below the fold: the overlay opens in the lower half.")
        }
    }
}

/// A window over two screens side by side, with a hinge between them that hides what is under it. The order card is two
/// thirds of the window's width and runs over the hinge. With `keepClearOfFolds()` on, the card stays on the left
/// screen and the other side of the hinge is empty; with it off, part of the text is under the hinge.
private struct AdaptiveFoldOverlaysKeepClearSample: View {
    @Environment(\.pantrixTheme) private var theme
    @ScaledMetric private var height: CGFloat = 220
    @State private var keepsClear = true
    private let hinge: CGFloat = 16

    var body: some View {
        PantrixSwitchButton(checked: $keepsClear, label: "keepClearOfFolds()", tagKey: "fold_keep_clear")
        GeometryReader { room in
            let size = CGSize(width: min(room.size.width, 520), height: height)
            PantrixWindowFrame(.overTwoScreens(size, hinge: hinge)) {
                ZStack {
                    if keepsClear { order.keepClearOfFolds() } else { order }
                }
                .frame(width: size.width * 2 / 3, height: height)
                .frame(width: size.width, alignment: .leading)
                // The hinge is over what is drawn there: nothing under it is seen.
                .overlay { theme.colors.textPrimary.frame(width: hinge) }
                .border(theme.colors.border)
            }
        }
        .frame(height: height)
    }

    private var order: some View {
        PantrixCard(variant: .outlined) {
            PantrixText(String(localized: "Order 1042"), style: theme.typography.title)
            PantrixText(
                String(
                    localized: "Three items, delivered on Tuesday. No delivery charge; the invoice came by email."
                ),
                style: theme.typography.footnote
            )
            .frame(maxWidth: .infinity, alignment: .leading)
            Spacer(minLength: 0)
        }
    }
}

extension PantrixWindow {
    /// How tall an example is. A fold is in the middle of its window, and the example is as tall as the window for the
    /// fold to run through it: an overlay then opens in a half of the window.
    fileprivate var exampleHeight: CGFloat { posture.separatingFold == nil ? 280 : size.height }
}

extension PantrixWindow {
    /// A window over two screens side by side, with a hinge in its middle that hides what is drawn under it.
    fileprivate static func overTwoScreens(_ size: CGSize, hinge: CGFloat) -> PantrixWindow {
        let fold = PantrixWindowFold(
            bounds: CGRect(x: (size.width - hinge) / 2, y: 0, width: hinge, height: size.height),
            orientation: .vertical,
            isHalfOpened: false,
            isSeparating: true,
            isOccluding: true
        )
        return PantrixWindow(size: size, posture: PantrixWindowPosture(folds: [fold]))
    }
}
