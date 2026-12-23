import PantrixFoundation
import SwiftUI

/// What closed a modal, as its analytics event says it.
enum ModalDismissal: String {
    /// A press on the scrim.
    case scrim
    /// The Escape key, or a screen reader's own way out.
    case back
}

/// What every modal is told: what stands behind it, where it stands, and what closes it.
struct ModalTraits {
    var scrim: Color
    var placement = ModalPlacement.center
    /// The room left between the modal and the edges of its part of the window.
    var margin = EdgeInsets()
    var dismissOnScrim = true
    var dismissOnBack = true
    /// What a screen reader calls the modal, or nil.
    var paneTitle: String?
    var tag: String?
}

extension View {
    /// Shows a modal over the window.
    ///
    /// - Parameters:
    ///   - isShown: Whether it is open.
    ///   - traits: What it is.
    ///   - onDismiss: Asks for it to be closed.
    ///   - content: What it holds, placed and moved in by its traits.
    func modalHost(
        isShown: Bool,
        traits: ModalTraits,
        onDismiss: @escaping (ModalDismissal) -> Void,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        modifier(ModalHost(isShown: isShown, traits: traits, onDismiss: onDismiss, modal: content))
    }
}

private struct ModalHost<Modal: View>: ViewModifier {
    let isShown: Bool
    let traits: ModalTraits
    let onDismiss: (ModalDismissal) -> Void
    @ViewBuilder let modal: () -> Modal
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        content.overlayLayer(
            isShown: isShown,
            leaving: ModalMotion(placement: traits.placement, motion: theme.motion).leaving,
            behaviour: OverlayBehaviour(
                presses: .all,
                onEscape: traits.dismissOnBack ? { onDismiss(.back) } : nil
            )
        ) { isInPlace in
            ModalStage(isInPlace: isInPlace, traits: traits, onDismiss: onDismiss, modal: modal)
        }
    }
}

/// The scrim over the window, and the modal in its part of it.
private struct ModalStage<Modal: View>: View {
    let isInPlace: Bool
    let traits: ModalTraits
    let onDismiss: (ModalDismissal) -> Void
    @ViewBuilder let modal: () -> Modal
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixOverlayWindow) private var overlay
    @Environment(\.layoutDirection) private var direction
    /// Where the modal was opened from. It stays in that half of a fold until it has closed.
    @State private var openedFrom: CGPoint?
    @State private var isOpened = false

    var body: some View {
        GeometryReader { place in
            // The room is told without the bars and the keyboard. The modal's window is all of it.
            let insets = place.safeAreaInsets
            let safe = place.frame(in: .global)
            let left = direction == .rightToLeft ? insets.trailing : insets.leading
            let window = CGRect(
                x: safe.minX - left,
                y: safe.minY - insets.top,
                width: safe.width + insets.leading + insets.trailing,
                height: safe.height + insets.top + insets.bottom
            )
            let frame = overlay.frame
            let room = frame ?? window
            let halves = FoldHalves(of: room, folds: overlay.folds)
            let part = traits.placement.part(
                of: room,
                halves: halves,
                openedFrom: isOpened ? openedFrom : overlay.openedFrom(),
                direction: direction
            )
            ZStack(alignment: .topLeading) {
                scrim(over: frame)
                ModalRoom(overlay: overlay, room: room) {
                    inPart(
                        part,
                        reached: ReachedInsets(
                            insets,
                            of: window,
                            by: frame == nil ? part : nil,
                            direction: direction
                        ),
                        // A side sheet in its half of a book is that half: the half beside it is all scrim.
                        fillsThePart: traits.placement.isAlongASide && halves?.isUpright == true,
                        in: room
                    )
                }
            }
            .frame(width: window.width, height: window.height, alignment: .topLeading)
            // Its places are the screen's own, whichever way the language runs.
            .environment(\.layoutDirection, .leftToRight)
            .ignoresSafeArea()
        }
        .onAppear {
            openedFrom = overlay.openedFrom()
            isOpened = true
        }
    }

    private func inPart(
        _ part: CGRect,
        reached: ReachedInsets,
        fillsThePart: Bool,
        in room: CGRect
    ) -> some View {
        let scale = overlay.scale
        let clear = reached.insets(at: traits.placement.clearEdges)
        let margin = fillsThePart ? EdgeInsets() : traits.margin
        return
            modal()
            .frame(maxWidth: fillsThePart ? .infinity : nil, maxHeight: fillsThePart ? .infinity : nil)
            .background {
                // A press on the modal is the modal's, and does not reach the scrim.
                Color.clear.contentShape(.rect).onTapGesture {}.accessibilityHidden(true)
            }
            .accessibilityElement(children: .contain)
            .modifier(PaneTitle(title: traits.paneTitle))
            .pantrixTestTag(traits.tag)
            .padding(margin)
            .modifier(ModalEntrance(placement: traits.placement, isInPlace: isInPlace))
            .padding(clear)
            .frame(width: part.width / scale, height: part.height / scale, alignment: traits.placement.alignment)
            .environment(\.modalInsets, reached.insets(at: .all.subtracting(traits.placement.clearEdges)))
            .environment(\.layoutDirection, direction)
            .offset(x: (part.minX - room.minX) / scale, y: (part.minY - room.minY) / scale)
    }

    private func scrim(over frame: CGRect?) -> some View {
        traits.scrim
            .frame(width: frame?.width, height: frame?.height)
            .offset(x: frame?.minX ?? 0, y: frame?.minY ?? 0)
            .opacity(isInPlace ? 1 : 0)
            .animation(
                ModalMotion(placement: traits.placement, motion: theme.motion).scrim(isInPlace: isInPlace),
                value: isInPlace
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .contentShape(.rect)
            .onTapGesture { if traits.dismissOnScrim { onDismiss(.scrim) } }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(theme.strings.close)
            .accessibilityAddTraits(.isButton)
            // Read after the modal: it is the way out once that has been read.
            .accessibilitySortPriority(-1)
            .accessibilityHidden(!traits.dismissOnScrim)
    }
}

/// Names what a screen reader enters, where it has a name.
struct PaneTitle: ViewModifier {
    let title: String?

    func body(content: Content) -> some View {
        content.accessibilityLabel(title ?? "", isEnabled: title.map { !$0.isBlank } ?? false)
    }
}

extension String {
    /// Whether there is nothing in it to read.
    var isBlank: Bool { allSatisfy(\.isWhitespace) }
}

/// The room a modal is shown over, drawn as much smaller as the frame that stands in for it, and told to what the
/// modal holds as its window.
private struct ModalRoom<Content: View>: View {
    let overlay: PantrixOverlayWindow
    let room: CGRect
    @ViewBuilder let content: Content

    var body: some View {
        let isFramed = overlay.frame != nil
        ZStack(alignment: .topLeading) { content }
            .frame(width: room.width / overlay.scale, height: room.height / overlay.scale, alignment: .topLeading)
            .modifier(Told(window: told, isFramed: isFramed))
            .scaleEffect(overlay.scale, anchor: .topLeading)
            .offset(x: isFramed ? room.minX : 0, y: isFramed ? room.minY : 0)
    }

    private var told: PantrixWindow {
        var window = overlay.window
        let scale = overlay.scale
        window.posture.folds = overlay.folds.map { fold in
            var seen = fold
            seen.bounds = fold.bounds.seen(from: room.origin, at: scale)
            seen.clearance = fold.clearance.seen(from: room.origin, at: scale)
            return seen
        }
        if overlay.frame != nil { window.verticalBar = nil }
        return window
    }
}

/// Tells what stands in a modal the window it is shown over.
private struct Told: ViewModifier {
    let window: PantrixWindow
    let isFramed: Bool

    func body(content: Content) -> some View {
        if isFramed {
            PantrixWindowFrame(window) { content }
        } else {
            // Not the room of a pane the modal was opened in.
            content.environment(\.pantrixWindow, window)
        }
    }
}

extension CGRect {
    /// A place in the window as what stands in a room there sees it, which is drawn at a scale.
    fileprivate func seen(from origin: CGPoint, at scale: CGFloat) -> CGRect {
        CGRect(
            x: (minX - origin.x) / scale,
            y: (minY - origin.y) / scale,
            width: width / scale,
            height: height / scale
        )
    }
}

/// The room the bars and the keyboard take at the edges of the window, along the edges a part of it reaches.
struct ReachedInsets: Equatable {
    private var insets = EdgeInsets()

    /// - Parameters:
    ///   - insets: What the bars and the keyboard take of the window.
    ///   - window: The window.
    ///   - part: The part of it, or nil for one that reaches no edge: a frame inside the window.
    ///   - direction: The direction the insets are told in.
    init(_ insets: EdgeInsets, of window: CGRect, by part: CGRect?, direction: LayoutDirection) {
        guard let part else { return }
        let reachesLeft = part.minX <= window.minX + 0.5
        let reachesRight = part.maxX >= window.maxX - 0.5
        let isRightToLeft = direction == .rightToLeft
        self.insets = EdgeInsets(
            top: part.minY <= window.minY + 0.5 ? insets.top : 0,
            leading: (isRightToLeft ? reachesRight : reachesLeft) ? insets.leading : 0,
            bottom: part.maxY >= window.maxY - 0.5 ? insets.bottom : 0,
            trailing: (isRightToLeft ? reachesLeft : reachesRight) ? insets.trailing : 0
        )
    }

    /// The insets at some of the edges, and nothing at the others.
    func insets(at edges: Edge.Set) -> EdgeInsets {
        EdgeInsets(
            top: edges.contains(.top) ? insets.top : 0,
            leading: edges.contains(.leading) ? insets.leading : 0,
            bottom: edges.contains(.bottom) ? insets.bottom : 0,
            trailing: edges.contains(.trailing) ? insets.trailing : 0
        )
    }
}

extension EnvironmentValues {
    /// The room the bars and the keyboard take of a modal that reaches the window's edges: what it holds keeps clear
    /// of them.
    @Entry var modalInsets = EdgeInsets()
}
