import PantrixFoundation
import SwiftUI

/// The frame of an app's screens: what is shown, with the bars around it and the snackbars over it.
///
/// The bars are part of the content's safe area: a `ScrollView` or a `List` scrolls behind them and ends above them,
/// and what does not scroll stands between them. Each bar's fill runs behind the status bar, the home indicator or
/// whatever else is at its edge, and the keyboard comes over the bar at the bottom.
///
/// Given a `navigation` the scaffold decides where it stands: along the bottom of a window as narrow as a phone, along
/// the leading edge of a wider one, and in the column a folding iPhone's outer screen keeps for bars. There the buttons
/// of a `PantrixTopBar` in the scaffold go to that column as well.
///
/// ```swift
/// PantrixScaffold(snackbars: snackbars) {
///     OrdersPage()
/// } navigation: { placement in
///     switch placement {
///     case .bottom: PantrixNavigationBar(items: destinations, selected: $destination)
///     case .start: PantrixNavigationRail(items: destinations, selected: $destination)
///     case .verticalBar:
///         PantrixNavigationBar(items: destinations, selected: $destination, orientation: .vertical)
///     }
/// }
/// ```
public struct PantrixScaffold<
    Content: View,
    TopBar: View,
    BottomBar: View,
    SideBar: View,
    Navigation: View,
    SnackbarHost: View
>: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @Environment(\.pantrixOverlayWindow) private var overlay
    @Environment(\.pantrixSnackbars) private var snackbarsAround
    @Environment(\.handsBarButtonsOver) private var isHeldAround
    @Environment(\.layoutDirection) private var direction
    /// The column the system keeps for bars, from the scaffold's own corner.
    @State private var column: PantrixWindowVerticalBar?
    private let snackbars: PantrixSnackbarState?
    private let containerColor: Color?
    private let contentColor: Color?
    private let style: PantrixScaffoldStyle?
    private let content: Content
    private let topBar: TopBar
    private let bottomBar: BottomBar
    private let sideBar: SideBar
    private let navigation: (PantrixScaffoldNavigationPlacement) -> Navigation
    private let snackbarHost: SnackbarHost

    public var body: some View {
        GeometryReader { room in
            let safe = room.safeAreaInsets
            let size = CGSize(
                width: room.size.width + safe.leading + safe.trailing,
                height: room.size.height + safe.top + safe.bottom
            )
            let upright = uprightBar(in: size)
            let placement = Navigation.self == EmptyView.self ? nil : placement(in: size, upright: upright)
            HStack(spacing: 0) {
                ZStack {
                    if SideBar.self != EmptyView.self {
                        sideBar
                    } else if placement == .start {
                        navigation(.start)
                    }
                }
                // A sidebar that narrows by itself asks how much room there is beside it: the scaffold's.
                .environment(\.pantrixWindow, window(of: size))
                .ignoresSafeArea(.keyboard)
                .accessibilitySortPriority(5)
                .zIndex(1)
                middle(placement, outside: safe)
                    .safeAreaPadding(besideTheColumn(size, safe))
                    .environment(\.handsBarButtonsOver, isHeldAround || upright != nil)
            }
            .overlayPreferenceValue(HandedButtons.self, alignment: .topLeading) { buttons in
                if let upright {
                    UprightBars(place: upright, buttons: buttons) {
                        if placement == .verticalBar { navigation(.verticalBar) }
                    }
                    .ignoresSafeArea()
                }
            }
            .background(containerColor ?? theme.colors.background)
        }
        .background {
            PantrixVerticalBarReader { bar in
                Color.clear.onChange(of: bar, initial: true) { column = bar }
            }
            .ignoresSafeArea()
            .accessibilityHidden(true)
        }
        // Given where there is none too: a scaffold paints over what is around it, whose colour stops here.
        .environment(
            \.pantrixContentColor,
            contentColor ?? theme.colors.contentColor(for: containerColor ?? theme.colors.background)
        )
        .environment(\.pantrixSnackbars, snackbars ?? snackbarsAround)
        .accessibilityElement(children: .contain)
    }

    private func middle(_ placement: PantrixScaffoldNavigationPlacement?, outside: EdgeInsets) -> some View {
        ZStack(alignment: .topLeading) { content }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .givingStacksRoom(outside: outside)
            .accessibilitySortPriority(3)
            .overlay {
                Group {
                    if SnackbarHost.self != EmptyView.self {
                        snackbarHost
                    } else if let snackbars {
                        PantrixSnackbarHost(snackbars)
                    }
                }
                .accessibilitySortPriority(1)
            }
            .safeAreaInset(edge: .top, spacing: 0) { VStack(spacing: 0) { topBar }.accessibilitySortPriority(4) }
            .footBar {
                if BottomBar.self != EmptyView.self || placement == .bottom {
                    VStack(spacing: 0) {
                        bottomBar
                        if placement == .bottom { navigation(.bottom) }
                    }
                    .accessibilitySortPriority(2)
                }
            }
    }

    /// The window around, as large as the scaffold.
    private func window(of size: CGSize) -> PantrixWindow {
        var own = window
        own.size = size
        return own
    }

    /// Where bars stand upright beside the scaffold, or nil where the system keeps no column for them, a scaffold
    /// around this one has it, or the device is opened or on its side.
    private func uprightBar(in size: CGSize) -> CGRect? {
        let whole = overlay.window
        guard !isHeldAround, let column, whole.size.height > whole.size.width, whole.posture.folds.isEmpty else {
            return nil
        }
        let place = column.barBounds.intersection(CGRect(origin: .zero, size: size))
        return place.isEmpty ? nil : place
    }

    private func placement(in size: CGSize, upright: CGRect?) -> PantrixScaffoldNavigationPlacement {
        if upright != nil { return .verticalBar }
        let least = theme.style(PantrixScaffoldStyle.self, override: style).sideNavigationMinWidth ?? 0
        return size.width >= least && !isAcrossATableFold(size.height) ? .start : .bottom
    }

    /// Whether the scaffold runs over a fold the device stands on a table by: its navigation is then below the fold,
    /// under a thumb.
    private func isAcrossATableFold(_ height: CGFloat) -> Bool {
        guard
            let fold = window.posture.folds.first(where: { $0.isHalfOpened && $0.orientation == .horizontal })
        else { return false }
        return height > max(fold.bounds.minY, window.size.height - fold.bounds.maxY)
    }

    /// The room of the system's column, where the safe area does not have it: in a frame that stands in for a window.
    private func besideTheColumn(_ size: CGSize, _ safe: EdgeInsets) -> EdgeInsets {
        guard let bounds = column?.bounds else { return EdgeInsets() }
        let isOnTheRight = bounds.midX >= size.width / 2
        let width = isOnTheRight ? size.width - bounds.minX : bounds.maxX
        return isOnTheRight == (direction == .leftToRight)
            ? EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: max(0, width - safe.trailing))
            : EdgeInsets(top: 0, leading: max(0, width - safe.leading), bottom: 0, trailing: 0)
    }
}

extension PantrixScaffold where Navigation == EmptyView {
    /// Makes a scaffold whose bars stand where they are given.
    ///
    /// - Parameters:
    ///   - snackbars: The snackbars shown over the content, which a screen inside reads as `pantrixSnackbars`.
    ///   - containerColor: What the scaffold is filled with: the theme's `background` unless given.
    ///   - contentColor: The colour of what stands on it: the one the theme pairs with `containerColor` unless given.
    ///   - content: The screen, between the bars.
    ///   - topBar: The bar at the top: a `PantrixTopBar`.
    ///   - bottomBar: The bar at the bottom.
    ///   - sideBar: The bar along the leading edge: a `PantrixNavigationRail` or a `PantrixSidebar`.
    ///   - snackbarHost: What shows the snackbars: a `PantrixSnackbarHost` of `snackbars` unless given.
    public init(
        snackbars: PantrixSnackbarState? = nil,
        containerColor: Color? = nil,
        contentColor: Color? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder topBar: () -> TopBar = { EmptyView() },
        @ViewBuilder bottomBar: () -> BottomBar = { EmptyView() },
        @ViewBuilder sideBar: () -> SideBar = { EmptyView() },
        @ViewBuilder snackbarHost: () -> SnackbarHost = { EmptyView() }
    ) {
        self.snackbars = snackbars
        self.containerColor = containerColor
        self.contentColor = contentColor
        style = nil
        self.content = content()
        self.topBar = topBar()
        self.bottomBar = bottomBar()
        self.sideBar = sideBar()
        navigation = { _ in EmptyView() }
        self.snackbarHost = snackbarHost()
    }
}

extension PantrixScaffold where BottomBar == EmptyView, SideBar == EmptyView {
    /// Makes a scaffold that stands the app's navigation where the window has room for it.
    ///
    /// - Parameters:
    ///   - snackbars: The snackbars shown over the content, which a screen inside reads as `pantrixSnackbars`.
    ///   - containerColor: What the scaffold is filled with: the theme's `background` unless given.
    ///   - contentColor: The colour of what stands on it: the one the theme pairs with `containerColor` unless given.
    ///   - style: This scaffold's own changes to the theme's `PantrixScaffoldStyle`.
    ///   - content: The screen, between the bars.
    ///   - navigation: The app's destinations, drawn for where they stand.
    ///   - topBar: The bar at the top: a `PantrixTopBar`.
    ///   - snackbarHost: What shows the snackbars: a `PantrixSnackbarHost` of `snackbars` unless given.
    public init(
        snackbars: PantrixSnackbarState? = nil,
        containerColor: Color? = nil,
        contentColor: Color? = nil,
        style: PantrixScaffoldStyle? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder navigation: @escaping (_ placement: PantrixScaffoldNavigationPlacement) -> Navigation,
        @ViewBuilder topBar: () -> TopBar = { EmptyView() },
        @ViewBuilder snackbarHost: () -> SnackbarHost = { EmptyView() }
    ) {
        self.snackbars = snackbars
        self.containerColor = containerColor
        self.contentColor = contentColor
        self.style = style
        self.content = content()
        self.topBar = topBar()
        bottomBar = EmptyView()
        sideBar = EmptyView()
        self.navigation = navigation
        self.snackbarHost = snackbarHost()
    }
}

/// The bars in the column the system keeps for them, wherever the text reads from: a top bar's buttons at its top, and
/// the navigation at its foot.
private struct UprightBars<Navigation: View>: View {
    let place: CGRect
    let buttons: AnyView?
    @ViewBuilder let navigation: Navigation
    @Environment(\.layoutDirection) private var direction

    var body: some View {
        VStack(spacing: 0) {
            // The navigation has the height it needs, and the buttons fold into their menu in what is left.
            Group { buttons }.accessibilitySortPriority(1).environment(\.layoutDirection, direction)
            Spacer(minLength: 0)
            navigation.layoutPriority(1).environment(\.layoutDirection, direction)
        }
        .frame(width: place.width, height: place.height)
        .padding(.leading, place.minX)
        .padding(.top, place.minY)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .contain)
        .accessibilitySortPriority(3.5)
    }
}
