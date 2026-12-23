import PantrixFoundation
import SwiftUI

/// Puts the snackbars of a state on the screen: short messages about what the app has just done, each with at most one
/// action, one at a time.
///
/// Put the host over the app, as the last child of a `ZStack` that fills the window; `PantrixScaffold`, given the
/// state, does that itself. The host fills the room it is given, places each snackbar in it by the style, and leaves
/// every press beside a snackbar to what is under it. A snackbar is swiped away to either side, and stays while a
/// finger or a pointer is on it.
///
/// ```swift
/// @State private var snackbars = PantrixSnackbarState()
///
/// ZStack {
///     Screen()
///     PantrixSnackbarHost(snackbars)
/// }
///
/// let result = await snackbars.show(String(localized: "Archived"), actionLabel: String(localized: "Undo"))
/// if result == .actionPerformed { restore() }
/// ```
public struct PantrixSnackbarHost: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.layoutDirection) private var direction
    /// The snackbar that is drawn: the one on the screen, or the one before it while that leaves.
    @State private var shown: PantrixSnackbarData?
    @State private var isInPlace = false
    private let state: PantrixSnackbarState
    private let style: PantrixSnackbarStyle?
    private let colors: PantrixSnackbarColors?

    /// - Parameters:
    ///   - state: The snackbars to show: its `show` asks for one.
    ///   - style: This host's own changes to the theme's `PantrixSnackbarStyle`.
    ///   - colors: The colours of every snackbar this host shows, where they are not their tones'.
    public init(
        _ state: PantrixSnackbarState,
        style: PantrixSnackbarStyle? = nil,
        colors: PantrixSnackbarColors? = nil
    ) {
        self.state = state
        self.style = style
        self.colors = colors
    }

    public var body: some View {
        let resolved = theme.style(PantrixSnackbarStyle.self, override: style)
        let placement = resolved.placement ?? .top
        PantrixFoldsReader { folds in
            GeometryReader { room in
                ZStack(alignment: placement.alignment) {
                    // As large as the room it is given, with nothing on it.
                    Color.clear.allowsHitTesting(false).accessibilityHidden(true)
                    if let shown {
                        SnackbarBar(
                            snackbar: shown,
                            style: resolved,
                            paint: SnackbarPaint(colors, tone: shown.tone, in: theme.colors),
                            isInPlace: isInPlace,
                            isAtTheTop: placement == .top
                        )
                        .id(ObjectIdentifier(shown))
                    }
                }
                .padding(emptyHalf(of: folds, width: room.size.width, atTheEnd: placement == .bottomEnd))
            }
        }
        .task(id: state.current.map(ObjectIdentifier.init)) { await turn(to: state.current) }
    }

    /// Lets the snackbar on the screen leave, and brings the next one in.
    private func turn(to next: PantrixSnackbarData?) async {
        if shown != nil, shown !== next {
            isInPlace = false
            let leaving = theme.motion.duration(theme.motion.fast)
            if leaving > 0 { try? await Task.sleep(for: .seconds(leaving)) }
            guard !Task.isCancelled else { return }
        }
        shown = next
        await Task.yield()
        isInPlace = next != nil
    }

    /// What is left empty beside the snackbars where a fold parts the host: they stand in one half of it.
    private func emptyHalf(of folds: [PantrixWindowFold], width: CGFloat, atTheEnd: Bool) -> EdgeInsets {
        guard let fold = folds.first(where: { $0.isSeparating && $0.orientation == .vertical }) else {
            return EdgeInsets()
        }
        let isRightToLeft = direction == .rightToLeft
        let isOnTheLeft = atTheEnd == isRightToLeft
        let empty = isOnTheLeft ? width - fold.clearance.minX : fold.clearance.maxX
        return isOnTheLeft == isRightToLeft
            ? EdgeInsets(top: 0, leading: empty, bottom: 0, trailing: 0)
            : EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: empty)
    }
}
