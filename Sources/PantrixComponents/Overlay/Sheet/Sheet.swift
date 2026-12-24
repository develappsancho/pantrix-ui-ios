import PantrixFoundation
import SwiftUI

extension View {
    /// Shows a sheet over the window: a panel for a short task that belongs to the screen it is opened on, such as
    /// choosing how to sort, a field or two, or the details of what was pressed.
    ///
    /// It lies along the `edge` it is given. Along the bottom edge it is as wide as the window up to the style's
    /// `maxWidth` and as tall as what it holds, and a drag moves it. Along a side it is as tall as the window, with a
    /// button that closes it, and a drag towards the edge does too. It is modal either way. A press on the scrim,
    /// Escape, a screen reader's own way out and a drag close it, unless `dismissible` is false.
    ///
    /// ```swift
    /// .pantrixSheet(visible: $isSorting, title: String(localized: "Sort by"), tagKey: "sort") {
    ///     SortChoices(choice: $sort)
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - visible: Whether the sheet is shown. It is set to false as the person closes it; a binding of the app's own
    ///     can keep it open.
    ///   - title: What the sheet is for, as a short label. Nil or blank for none: no line is kept for it.
    ///   - edge: The edge of the window the sheet lies along.
    ///   - dismissible: Whether the person can close it other than by something in `content`.
    ///   - halfOpen: Whether the sheet first opens half, its top at the middle of the window, where what it holds is
    ///     taller than that. A drag up opens it fully, and so does typing in it. Along the bottom edge only.
    ///   - fullScreen: Whether the sheet is as tall as the window under the status bar however short its content. Along
    ///     the bottom edge only.
    ///   - coverStatusBar: Whether a `fullScreen` sheet reaches under the status bar too. Its handle and its title stay
    ///     below the bar.
    ///   - overscrollMovesSheet: Whether a drag down on content that is already at its top goes on to move the sheet.
    ///     Turn it off for a list that should only scroll; the handle and the title still drag the sheet.
    ///   - scrollContent: Whether the sheet scrolls `content` under the title. Turn it off for content that scrolls
    ///     itself, such as a `List`: it gets the height that is left then, and still moves the sheet past its top.
    ///   - style: This sheet's own changes to the theme's `PantrixSheetStyle`.
    ///   - colors: The sheet's own colours, in place of the theme's.
    ///   - tagKey: The sheet's automation key: it is `Sheet_<tagKey>`, and a side sheet's close button
    ///     `SheetClose_<tagKey>`. Without one they have no tag.
    ///   - content: What the sheet holds, one under the other, from edge to edge.
    public func pantrixSheet(
        visible: Binding<Bool>,
        title: String? = nil,
        edge: PantrixSheetEdge = .bottom,
        dismissible: Bool = true,
        halfOpen: Bool = false,
        fullScreen: Bool = false,
        coverStatusBar: Bool = false,
        overscrollMovesSheet: Bool = true,
        scrollContent: Bool = true,
        style: PantrixSheetStyle? = nil,
        colors: PantrixSheetColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        modifier(
            SheetModifier(
                visible: visible,
                sheet: SheetTraits(
                    title: title,
                    edge: edge,
                    isDismissible: dismissible,
                    isHalfOpen: halfOpen,
                    isFullScreen: fullScreen,
                    coversStatusBar: coverStatusBar,
                    followsContent: overscrollMovesSheet,
                    scrolls: scrollContent,
                    style: style,
                    colors: colors
                ),
                tagKey: tagKey,
                content: content
            )
        )
    }

    /// Shows a sheet, for the library's own components as well: a popover that is one in a narrow window.
    func sheetHost(
        isShown: Bool,
        sheet: SheetTraits,
        onDismiss: @escaping (_ via: String) -> Void,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        modifier(
            SheetHost(
                isShown: isShown,
                sheet: sheet,
                onDismiss: onDismiss,
                titleTrailing: { EmptyView() },
                sheetContent: content
            )
        )
    }
}

/// What a sheet is told.
struct SheetTraits {
    var title: String?
    /// What a screen reader calls it, where it has no title.
    var paneTitle: String?
    var edge = PantrixSheetEdge.bottom
    var isDismissible = true
    var isHalfOpen = false
    var isFullScreen = false
    var coversStatusBar = false
    var followsContent = true
    var scrolls = true
    /// Whether it is a pane of a scaffold's, which fills all the sheet may be, and has a cross wherever it comes from.
    var isPane = false
    var style: PantrixSheetStyle?
    var colors: PantrixSheetColors?
    var tag: String?
    var closeTag: String?

    /// The sheet as it is shown along an edge: what does not count there is off.
    func along(_ edge: PantrixSheetEdge) -> SheetTraits {
        var shown = self
        shown.edge = edge
        let isAtTheBottom = edge == .bottom
        // An adaptive sheet fills the window from the bottom.
        shown.isFullScreen = isAtTheBottom && (isFullScreen || self.edge == .adaptive)
        shown.isHalfOpen = isAtTheBottom && isHalfOpen
        shown.coversStatusBar = shown.isFullScreen && coversStatusBar
        return shown
    }

    /// This sheet as a pane of a scaffold's.
    var pane: SheetTraits {
        var pane = along(edge)
        pane.isPane = true
        pane.scrolls = false
        return pane
    }

    var isAtTheBottom: Bool { edge == .bottom }
    var isDraggable: Bool { isDismissible || isHalfOpen }
    /// Whether it is as tall as its place, however little it holds.
    var fillsTheHeight: Bool { !isAtTheBottom || isFullScreen || isPane }
    var hasCloseButton: Bool { (!isAtTheBottom || isPane) && isDismissible }
    var name: String? { title.flatMap { $0.isBlank ? nil : $0 } }

    var placement: ModalPlacement {
        switch edge {
        case .start: .leading
        case .end: .trailing
        case .bottom, .adaptive: coversStatusBar ? .bottomUnderStatusBar : .bottom
        }
    }

    /// The strip of scrim that is kept clear at the sheet's far side.
    func margin(_ style: PantrixSheetStyle) -> EdgeInsets {
        let strip = isFullScreen ? 0 : style.margin ?? 0
        return switch edge {
        case .start: EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: strip)
        case .end: EdgeInsets(top: 0, leading: strip, bottom: 0, trailing: 0)
        case .bottom, .adaptive: EdgeInsets(top: strip, leading: 0, bottom: 0, trailing: 0)
        }
    }

    /// The outline of the sheet: square at the window's edge.
    func outline(_ shape: PantrixShape) -> PantrixShape {
        switch edge {
        case .start: shape.part(isFirst: false, isLast: true, along: .horizontal)
        case .end: shape.part(isFirst: true, isLast: false, along: .horizontal)
        case .bottom, .adaptive: shape.part(isFirst: true, isLast: false, along: .vertical)
        }
    }
}

struct SheetModifier<SheetContent: View>: ViewModifier {
    @Binding var visible: Bool
    let sheet: SheetTraits
    let tagKey: String?
    @ViewBuilder let content: () -> SheetContent
    var around = Surroundings()

    func body(content: Content) -> some View {
        let tag = around.tag("Sheet", tagKey)
        var sheet = sheet
        sheet.tag = tag
        sheet.closeTag = around.tag("SheetClose", tagKey)
        return
            content
            .sheetHost(
                isShown: visible,
                sheet: sheet,
                onDismiss: { via in
                    around.track("Sheet", "dismiss", tag: tag, props: ["via": via])
                    visible = false
                },
                content: self.content
            )
            .onChange(of: visible, initial: true) { if visible { around.track("Sheet", "open", tag: tag) } }
    }
}

/// A sheet over the window, moved by a finger.
struct SheetHost<Trailing: View, SheetContent: View>: ViewModifier {
    let isShown: Bool
    let sheet: SheetTraits
    let onDismiss: (_ via: String) -> Void
    /// What the title's line holds at its end.
    @ViewBuilder let titleTrailing: () -> Trailing
    @ViewBuilder let sheetContent: () -> SheetContent
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixOverlayWindow) private var overlay
    @State private var kept = KeptWhileOpen<PantrixSheetEdge>()
    @State private var last = KeptWhileOpen<SheetTraits>()

    func body(content: Content) -> some View {
        let edge = kept.taking(overlay.window.isNarrow ? .bottom : .end, isOpen: isShown)
        // A sheet leaves as it was last asked for: a caller that uses one sheet for several things would see it change
        // its edge on the way out.
        let asked = last.last(sheet, isOpen: isShown)
        let shown = asked.along(asked.edge == .adaptive ? edge : asked.edge)
        let style = theme.style(PantrixSheetStyle.self, override: shown.style)
        let paint = SheetPaint(shown.colors, in: theme.colors)
        content.modalHost(
            isShown: isShown,
            traits: ModalTraits(
                scrim: paint.scrim,
                placement: shown.placement,
                margin: shown.margin(style),
                dismissOnScrim: shown.isDismissible,
                dismissOnBack: shown.isDismissible,
                paneTitle: shown.title ?? shown.paneTitle,
                tag: shown.tag
            ),
            onDismiss: { onDismiss($0.rawValue) }
        ) {
            SheetSurface(
                isShown: isShown,
                sheet: shown,
                style: style,
                paint: paint,
                onDismiss: onDismiss,
                titleTrailing: titleTrailing,
                content: sheetContent
            )
            .checkName("Sheet", name: shown.title ?? shown.paneTitle)
        }
    }
}

/// The sheet itself, in its place along the edge.
struct SheetSurface<Trailing: View, Content: View>: View {
    let isShown: Bool
    let sheet: SheetTraits
    let style: PantrixSheetStyle
    let paint: SheetPaint
    let onDismiss: (String) -> Void
    @ViewBuilder let titleTrailing: () -> Trailing
    @ViewBuilder let content: () -> Content
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @Environment(\.modalInsets) private var insets
    @Environment(\.layoutDirection) private var direction
    @State private var drag = SheetDrag()
    @State private var latest = Latest()

    /// Whether the sheet is still shown, for what asks later.
    private final class Latest {
        var isShown = true
    }

    var body: some View {
        latest.isShown = isShown
        return SheetPanel(
            sheet: sheet,
            style: style,
            paint: paint,
            topInset: overlap,
            insets: insets,
            headerPan: movesByItsHeader ? pan() : nil,
            contentPan: movesByItsHeader && sheet.isHalfOpen ? pan(ofContent: true) : nil,
            drag: drag,
            onClose: { onDismiss("close") },
            titleTrailing: titleTrailing,
            content: content
        )
        .frame(
            maxWidth: sheet.isAtTheBottom ? style.maxWidth : style.sideWidth,
            maxHeight: sheet.fillsTheHeight ? .infinity : nil
        )
        .onGeometryChange(for: CGSize.self, of: \.size) { size in
            configure()
            drag.measure(
                extent: sheet.isAtTheBottom ? size.height : size.width,
                window: sheet.isAtTheBottom ? window.size.height : window.size.width
            )
        }
        .modifier(MovedByPan(pan: sheet.isDraggable && !movesByItsHeader ? pan() : nil))
        .offset(offset)
        // What is typed into opens a half open sheet fully.
        .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
            if isShown, drag.stop == .half { move { drag.expand() } }
        }
    }

    private var movesByItsHeader: Bool { sheet.isDraggable && sheet.isAtTheBottom && !sheet.followsContent }

    private func pan(ofContent: Bool = false) -> SheetPan {
        SheetPan(
            drag: drag,
            edge: sheet.edge,
            isRightToLeft: direction == .rightToLeft,
            followsContent: sheet.followsContent,
            isOnlyUp: ofContent,
            onRelease: release
        )
    }

    private var offset: CGSize {
        // SwiftUI turns a movement round itself in a language written from the right.
        switch sheet.edge {
        case .bottom, .adaptive: CGSize(width: 0, height: drag.offset)
        case .end: CGSize(width: drag.offset, height: 0)
        case .start: CGSize(width: -drag.offset, height: 0)
        }
    }

    /// How much of the status bar the sheet lies under.
    private var overlap: CGFloat {
        guard sheet.coversStatusBar else { return 0 }
        return min(max(insets.top - drag.offset, 0), insets.top)
    }

    private func configure() {
        drag.isHalfOpen = sheet.isHalfOpen
        drag.isDismissible = sheet.isDismissible
        drag.isAlongTheBottom = sheet.isAtTheBottom
    }

    private func move(_ change: () -> Void) {
        withAnimation(theme.motion.animation(theme.motion.normal), change)
    }

    private func release(at speed: CGFloat) {
        guard drag.release(at: speed) == .dismiss else {
            move { drag.rest() }
            return
        }
        onDismiss("drag")
        // The sheet never closes itself. A caller that keeps it gets it back.
        Task {
            try? await Task.sleep(for: .milliseconds(60))
            if latest.isShown { move { drag.rest() } }
        }
    }

}
