import PantrixFoundation
import SwiftUI

extension View {
    /// Tells a pane its own room as its window, so that what it holds fits the pane. The folds stay the window's.
    func paneRoom() -> some View { modifier(PaneRoom()) }

    /// Makes the view one of a scaffold's panes: read by itself, under its name, and passed over while a sheet covers
    /// it.
    func scaffoldPane(tag: String?, title: String?, isCovered: Bool = false) -> some View {
        paneRoom()
            .accessibilityElement(children: .contain)
            .modifier(PaneTitle(title: title))
            .pantrixTestTag(tag)
            .accessibilityHidden(isCovered)
    }
}

private struct PaneRoom: ViewModifier {
    @Environment(\.pantrixWindow) private var window
    @State private var size: CGSize?

    func body(content: Content) -> some View {
        var pane = window
        if let size { pane.size = size }
        return
            content
            .environment(\.pantrixWindow, pane)
            .onGeometryChange(for: CGSize.self, of: \.size) { size = $0 }
    }
}

extension View {
    /// Clips the view at its edges, and where it reaches the status bar or the home indicator behind them: what slides
    /// in and out of a scaffold is not seen beside it, and what is behind the bars is not cut off.
    fileprivate func clippedPastTheBars() -> some View { modifier(ClippedPastTheBars()) }
}

private struct ClippedPastTheBars: ViewModifier {
    @State private var insets = EdgeInsets()

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: EdgeInsets.self, of: \.safeAreaInsets) { insets = $0 }
            .clipShape(Outset(insets: insets))
    }

    private struct Outset: Shape {
        let insets: EdgeInsets

        func path(in rect: CGRect) -> Path {
            Path(
                CGRect(
                    x: rect.minX - insets.leading,
                    y: rect.minY - insets.top,
                    width: rect.width + insets.leading + insets.trailing,
                    height: rect.height + insets.top + insets.bottom
                )
            )
        }
    }
}

extension View {
    /// Shows a sheet of a scaffold's own over it, inside its bounds.
    ///
    /// - Parameters:
    ///   - isOpen: Whether it is open.
    ///   - sheet: What it is.
    ///   - insets: What the window's bars take of the scaffold.
    ///   - scrimTag: The tag of the scrim under it.
    ///   - onClose: Closes it.
    ///   - content: What it holds.
    func scaffoldSheet(
        isOpen: Bool,
        sheet: SheetTraits,
        insets: EdgeInsets,
        scrimTag: String?,
        onClose: @escaping () -> Void,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        modifier(
            ScaffoldSheet(
                isOpen: isOpen,
                sheet: sheet,
                insets: insets,
                scrimTag: scrimTag,
                onClose: onClose,
                sheetContent: content
            )
        )
    }
}

private struct ScaffoldSheet<SheetContent: View>: ViewModifier {
    let isOpen: Bool
    let sheet: SheetTraits
    let insets: EdgeInsets
    let scrimTag: String?
    let onClose: () -> Void
    @ViewBuilder let sheetContent: () -> SheetContent
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        let shown = sheet.pane
        let style = theme.style(PantrixSheetStyle.self, override: sheet.style)
        let paint = SheetPaint(sheet.colors, in: theme.colors)
        let motion = theme.motion
        content.overlay {
            ZStack(alignment: shown.placement.alignment) {
                if isOpen {
                    paint.scrim
                        .contentShape(.rect)
                        .onTapGesture(perform: onClose)
                        .accessibilityElement()
                        .accessibilityLabel(theme.strings.close)
                        .accessibilityAddTraits(.isButton)
                        .accessibilitySortPriority(-1)
                        .pantrixTestTag(scrimTag)
                        .transition(.opacity)
                    SheetSurface(
                        isShown: isOpen,
                        sheet: shown,
                        style: style,
                        paint: paint,
                        onDismiss: { _ in onClose() },
                        titleTrailing: { EmptyView() },
                        content: sheetContent
                    )
                    .accessibilityElement(children: .contain)
                    .modifier(PaneTitle(title: shown.title))
                    .pantrixTestTag(shown.tag)
                    .padding(shown.margin(style))
                    .transition(.move(edge: edge(shown.edge)))
                }
            }
            .environment(\.modalInsets, insets)
            .ignoresSafeArea(.container)
            .animation(
                isOpen ? motion.animation(motion.slow, motion.emphasizedEasing) : motion.animation(motion.normal),
                value: isOpen
            )
        }
        .clippedPastTheBars()
    }

    private func edge(_ edge: PantrixSheetEdge) -> Edge {
        switch edge {
        case .start: .leading
        case .end: .trailing
        case .bottom, .adaptive: .bottom
        }
    }
}

/// Makes a pane one that stands in another's place: it has a ground of its own, and a finger that comes in from the
/// leading edge takes it back.
///
/// While `isOn` is false the pane is one like any other. It is the same view then: a window that grows has it beside
/// the other pane, and it keeps what it remembers.
struct SlidesOver: ViewModifier {
    let isOn: Bool
    /// How wide the room is.
    let width: CGFloat
    let onBack: () -> Void
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.layoutDirection) private var direction
    @State private var pulled: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .background(isOn ? theme.colors.background : .clear)
            .offset(x: isOn ? pulled : 0)
            .overlay(alignment: .leading) {
                if isOn {
                    Color.clear.frame(width: edgeReach).contentShape(.rect).gesture(back).accessibilityHidden(true)
                }
            }
            .onChange(of: isOn) { pulled = 0 }
    }

    private var back: some Gesture {
        func along(_ size: CGSize) -> CGFloat { direction == .rightToLeft ? -size.width : size.width }
        return DragGesture(minimumDistance: 10, coordinateSpace: .global)
            .onChanged { pulled = max(0, along($0.translation)) }
            .onEnded { drag in
                if along(drag.predictedEndTranslation) > width / 2 {
                    onBack()
                } else {
                    withAnimation(theme.motion.animation(theme.motion.normal)) { pulled = 0 }
                }
            }
    }
}

extension View {
    /// Moves a pane that slides over another in and out, and hears a screen reader's way back.
    ///
    /// - Parameters:
    ///   - isOver: Whether a pane is over the other.
    ///   - onBack: Takes it back.
    func slidesPanes(isOver: Bool, onBack: @escaping () -> Void) -> some View {
        modifier(PaneSlide(isOver: isOver, onBack: onBack))
    }
}

private struct PaneSlide: ViewModifier {
    let isOver: Bool
    let onBack: () -> Void
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        let motion = theme.motion
        content
            // From the edge the pane goes back, and not the page both are on.
            .swipeBackDisabled(isOver)
            .accessibilityAction(.escape) { if isOver { onBack() } }
            .animation(
                isOver ? motion.animation(motion.slow, motion.emphasizedEasing) : motion.animation(motion.slow),
                value: isOver
            )
    }
}

/// How far from the edge a finger may begin to pull a pane back, as iOS has it.
private let edgeReach: CGFloat = 20
