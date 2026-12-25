import PantrixFoundation
import SwiftUI

extension View {
    /// Tells a pane its own room as its window, so that what it holds fits the pane. The folds stay the window's.
    func paneRoom() -> some View { modifier(PaneRoom()) }

    /// Closes something with the Escape key while it is open.
    ///
    /// The key is heard beside the view and not around it: what stands in the view has its own Escape, as a tooltip
    /// does, and the diagnostics would report that as one that never runs.
    fileprivate func closedByEscape(_ isOpen: Bool, close: @escaping () -> Void) -> some View {
        background {
            if isOpen {
                Color.clear.frame(width: 0, height: 0).onShortcut(PantrixShortcut(.escape), onTrigger: close)
            }
        }
    }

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
    /// Shows a sheet of a scaffold's own over it, inside its bounds. The Escape key, a screen reader's own way out and
    /// a swipe from the leading edge close it.
    ///
    /// - Parameters:
    ///   - isOpen: Whether it is open.
    ///   - sheet: What it is.
    ///   - insets: What the window's bars take of the scaffold.
    ///   - scrimTag: The tag of the scrim under it.
    ///   - focused: Where the keyboard's focus is in the scaffold.
    ///   - onClose: Closes it.
    ///   - content: What it holds.
    func scaffoldSheet(
        isOpen: Bool,
        sheet: SheetTraits,
        insets: EdgeInsets,
        scrimTag: String?,
        focused: FocusState<PaneLevel?>.Binding,
        onClose: @escaping () -> Void,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        modifier(
            ScaffoldSheet(
                isOpen: isOpen,
                sheet: sheet,
                insets: insets,
                scrimTag: scrimTag,
                focused: focused,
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
    let focused: FocusState<PaneLevel?>.Binding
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
                        titleTrailing: { EmptyView() }
                    ) {
                        // Read inside: the sheet itself is moved by how large the window is.
                        sheetContent()
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .paneRoom()
                    }
                    .focused(focused, equals: .sheet)
                    .accessibilityElement(children: .contain)
                    .modifier(PaneTitle(title: shown.title))
                    .accessibilityAction(.escape, onClose)
                    .pantrixTestTag(shown.tag)
                    .padding(shown.margin(style))
                    .transition(.move(edge: edge(shown.edge)))
                }
            }
            .environment(\.modalInsets, insets)
            .modifier(SwipedAway(isOn: isOpen, onBack: onClose))
            .ignoresSafeArea(.container)
            .animation(
                isOpen ? motion.animation(motion.slow, motion.emphasizedEasing) : motion.animation(motion.normal),
                value: isOpen
            )
        }
        .clippedPastTheBars()
        // From the edge the sheet goes, and not the page it is on.
        .swipeBackDisabled(isOpen)
        .closedByEscape(isOpen, close: onClose)
    }

    private func edge(_ edge: PantrixSheetEdge) -> Edge {
        switch edge {
        case .start: .leading
        case .end: .trailing
        case .bottom, .adaptive: .bottom
        }
    }
}

/// Has a finger that comes in from the leading edge close what the view shows, as it goes back from a page. What stands
/// at the edge keeps its presses and its scrolling.
private struct SwipedAway: ViewModifier {
    let isOn: Bool
    let onBack: () -> Void
    @Environment(\.layoutDirection) private var direction
    @State private var room = CGRect.zero

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: .global)
            } action: {
                room = $0
            }
            .simultaneousGesture(
                DragGesture(minimumDistance: 10, coordinateSpace: .global).onEnded { drag in
                    let swipe = EdgeSwipe(room: room, isRightToLeft: direction == .rightToLeft)
                    if swipe.goesBack(
                        from: drag.startLocation,
                        to: drag.location,
                        thrownBy: drag.predictedEndTranslation
                    ) {
                        onBack()
                    }
                },
                isEnabled: isOn
            )
    }
}

/// What a finger that comes in from the leading edge of a room asks for.
struct EdgeSwipe {
    /// Where the room is on the screen.
    let room: CGRect
    let isRightToLeft: Bool

    /// Whether a drag goes back: one that began at the edge, goes along the lines more than across them, and would come
    /// past the room's middle.
    func goesBack(from start: CGPoint, to end: CGPoint, thrownBy way: CGSize) -> Bool {
        let inside = isRightToLeft ? room.maxX - start.x : start.x - room.minX
        let along = isRightToLeft ? -way.width : way.width
        guard (0...edgeReach).contains(inside), abs(end.x - start.x) > abs(end.y - start.y) else { return false }
        return along > room.width / 2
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
    /// Moves a pane that slides over another in and out, and hears a screen reader's way back and the Escape key's.
    ///
    /// - Parameters:
    ///   - isOver: Whether a pane is over the other.
    ///   - isCovered: Whether a sheet is over them both, which is what Escape closes then.
    ///   - onBack: Takes it back.
    func slidesPanes(isOver: Bool, isCovered: Bool = false, onBack: @escaping () -> Void) -> some View {
        modifier(PaneSlide(isOver: isOver, isCovered: isCovered, onBack: onBack))
    }
}

private struct PaneSlide: ViewModifier {
    let isOver: Bool
    let isCovered: Bool
    let onBack: () -> Void
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        let motion = theme.motion
        content
            // From the edge the pane goes back, and not the page both are on.
            .swipeBackDisabled(isOver)
            .accessibilityAction(.escape) { if isOver { onBack() } }
            .closedByEscape(isOver && !isCovered, close: onBack)
            .animation(
                isOver ? motion.animation(motion.slow, motion.emphasizedEasing) : motion.animation(motion.slow),
                value: isOver
            )
    }
}

/// How far from the edge a finger may begin to pull a pane back, as iOS has it.
private let edgeReach: CGFloat = 20
