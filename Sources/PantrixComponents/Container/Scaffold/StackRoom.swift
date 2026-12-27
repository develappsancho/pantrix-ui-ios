import SwiftUI
import UIKit

/// Gives a navigation stack inside a scaffold the room of the scaffold's bars.
///
/// What stands in a `NavigationStack` or a `NavigationSplitView` hears of the window's own safe area alone: the room a
/// bar takes with `safeAreaInset` is kept from it, and a page would end behind the bar. UIKit has a place for the rest,
/// the stack's `additionalSafeAreaInsets`, and what it holds hears of that, as deep as it goes. What a page presents
/// over the app does not, as it covers the bars too.
@MainActor
final class StackRoom: Equatable {
    private weak var host: UIViewController?
    private weak var content: UIView?
    private var insets = UIEdgeInsets.zero

    nonisolated static func == (one: StackRoom, other: StackRoom) -> Bool { one === other }

    /// Gives the stacks that stand in the scaffold their room, those that have not got it.
    ///
    /// - Parameter isLooking: Whether it is asked over and over: then one that has come and has none yet alone is given
    ///   it, so that two scaffolds that take one stack for their own do not change it by turns.
    /// - Returns: Whether there was one.
    @discardableResult
    func fit(isLooking: Bool = false) -> Bool {
        guard let host, content?.window != nil, !isLooking || insets != .zero else { return false }
        var hasFitted = false
        for stack in host.children where stack is UINavigationController || stack is UISplitViewController {
            let own = stack.additionalSafeAreaInsets
            guard isLooking ? own == .zero : own != insets, holds(stack) else { continue }
            stack.additionalSafeAreaInsets = insets
            hasFitted = true
        }
        return hasFitted
    }

    /// Whether iOS tells a stack what is in the environment around it: 27 does, and an earlier one where it is seen to.
    private static var tellsStacks = if #available(iOS 27, *) { true } else { false }

    /// Whether a stack stands in the scaffold: another one of the screen may be beside it, over it, or in a scaffold
    /// inside this one.
    private func holds(_ stack: UIViewController) -> Bool {
        if let room = stack.traitCollection.stackRoom {
            Self.tellsStacks = true
            return room === self
        }
        guard !Self.tellsStacks, let content, let view = stack.viewIfLoaded, view.window != nil else { return false }
        let room = content.convert(content.bounds, to: nil).insetBy(dx: -1, dy: -1)
        return room.contains(view.convert(view.bounds, to: nil))
    }

    fileprivate func stand(in controller: UIViewController, taking insets: UIEdgeInsets) {
        host = controller.parent
        content = controller.view
        self.insets = insets
        fit()
    }
}

/// The room of the scaffold around, for a stack and for a page that finds itself in one.
private struct StackRoomKey: EnvironmentKey, UITraitDefinition, UITraitBridgedEnvironmentKey {
    static let defaultValue: StackRoom? = nil

    static func read(from traits: UITraitCollection) -> StackRoom? { traits.stackRoom }
    static func write(to traits: inout any UIMutableTraits, value: StackRoom?) { traits[StackRoomKey.self] = value }
}

extension UITraitCollection {
    fileprivate var stackRoom: StackRoom? { self[StackRoomKey.self] }
}

extension EnvironmentValues {
    fileprivate var stackRoom: StackRoom? {
        get { self[StackRoomKey.self] }
        set { self[StackRoomKey.self] = newValue }
    }
}

extension View {
    /// Gives the stacks in the view the room that bars take of it.
    ///
    /// - Parameter outside: The safe area there is without the bars.
    func givingStacksRoom(outside: EdgeInsets) -> some View { modifier(StackRoomGiver(outside: outside)) }

    /// Tells the scaffold around that a page has come, whose stack may not have its room yet.
    func askingForStackRoom() -> some View { modifier(StackRoomAsker()) }
}

private struct StackRoomGiver: ViewModifier {
    let outside: EdgeInsets
    @State private var room = StackRoom()
    @State private var inside = EdgeInsets()
    @Environment(\.layoutDirection) private var direction

    func body(content: Content) -> some View {
        content
            .environment(\.stackRoom, room)
            .background {
                Color.clear
                    .onGeometryChange(for: EdgeInsets.self, of: \.safeAreaInsets) { inside = $0 }
                    .accessibilityHidden(true)
            }
            .background { StackRoomReader(room: room, insets: taken).ignoresSafeArea().accessibilityHidden(true) }
    }

    /// What the bars take of each edge.
    private var taken: UIEdgeInsets {
        let leading = max(0, inside.leading - outside.leading)
        let trailing = max(0, inside.trailing - outside.trailing)
        let isLeftToRight = direction == .leftToRight
        return UIEdgeInsets(
            top: max(0, inside.top - outside.top),
            left: isLeftToRight ? leading : trailing,
            bottom: max(0, inside.bottom - outside.bottom),
            right: isLeftToRight ? trailing : leading
        )
    }
}

private struct StackRoomAsker: ViewModifier {
    @Environment(\.stackRoom) private var room

    func body(content: Content) -> some View { content.onAppear { room?.fit() } }
}

private struct StackRoomReader: UIViewControllerRepresentable {
    let room: StackRoom
    let insets: UIEdgeInsets

    func makeUIViewController(context: Context) -> Controller { Controller() }

    func updateUIViewController(_ controller: Controller, context: Context) {
        controller.room = room
        controller.stand = { [room, insets] in room.stand(in: $0, taking: insets) }
        controller.stand(controller)
    }

    final class Controller: UIViewController {
        var stand: (UIViewController) -> Void = { _ in }
        weak var room: StackRoom?
        private var watch: CFRunLoopObserver?

        override func viewDidLoad() {
            super.viewDidLoad()
            view.isUserInteractionEnabled = false
        }

        override func viewDidLayoutSubviews() {
            super.viewDidLayoutSubviews()
            stand(self)
        }

        override func viewIsAppearing(_ animated: Bool) {
            super.viewIsAppearing(animated)
            stand(self)
            startWatching()
        }

        override func viewDidDisappear(_ animated: Bool) {
            super.viewDidDisappear(animated)
            stopWatching()
        }

        /// Looks for a stack that has come each time the main thread has done its work. SwiftUI puts one beside this
        /// controller, in the screen they are both in, and tells no one of it.
        private func startWatching() {
            guard watch == nil else { return }
            // After Core Animation's own, which lays out and draws what has changed: by then the stack is there.
            let afterDrawing = 2_000_001
            let activity = CFRunLoopActivity.beforeWaiting.rawValue
            watch = CFRunLoopObserverCreateWithHandler(nil, activity, true, afterDrawing) { [weak self] observer, _ in
                MainActor.assumeIsolated {
                    guard let self else { return CFRunLoopObserverInvalidate(observer) }
                    // What has changed after the drawing is drawn as the loop goes round once more.
                    if self.room?.fit(isLooking: true) == true { CFRunLoopWakeUp(CFRunLoopGetMain()) }
                }
            }
            CFRunLoopAddObserver(CFRunLoopGetMain(), watch, .commonModes)
        }

        private func stopWatching() {
            if let watch { CFRunLoopObserverInvalidate(watch) }
            watch = nil
        }
    }
}
