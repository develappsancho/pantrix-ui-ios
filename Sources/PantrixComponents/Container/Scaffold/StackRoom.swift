import SwiftUI
import UIKit

/// Gives a navigation stack inside a scaffold the room of the scaffold's bars.
///
/// What stands in a `NavigationStack` or a `NavigationSplitView` hears of the window's own safe area alone: the room a
/// bar takes with `safeAreaInset` is kept from it, and a page would end behind the bar. UIKit has a place for the rest,
/// the stack's `additionalSafeAreaInsets`, and what it holds hears of that, as deep as it goes. What a page presents
/// over the app does not, as it covers the bars too.
@MainActor
final class StackRoom {
    private weak var host: UIViewController?
    private weak var content: UIView?
    private var insets = UIEdgeInsets.zero

    /// Gives the stacks their room: as the bars change, and as a page comes that may be the first of its stack.
    func fit() {
        guard let host, let content, content.window != nil else { return }
        let room = content.convert(content.bounds, to: nil).insetBy(dx: -1, dy: -1)
        for stack in host.children where stack is UINavigationController || stack is UISplitViewController {
            guard let view = stack.viewIfLoaded, view.window != nil, stack.additionalSafeAreaInsets != insets else {
                continue
            }
            // Another stack of the screen may stand beside the scaffold.
            if room.contains(view.convert(view.bounds, to: nil)) { stack.additionalSafeAreaInsets = insets }
        }
    }

    fileprivate func stand(in controller: UIViewController, taking insets: UIEdgeInsets) {
        host = controller.parent
        content = controller.view
        self.insets = insets
        fit()
    }
}

extension EnvironmentValues {
    /// The room of the scaffold around, for a stack that a page finds itself in.
    @Entry var stackRoom: StackRoom?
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
        controller.stand = { [room, insets] in room.stand(in: $0, taking: insets) }
        controller.stand(controller)
    }

    final class Controller: UIViewController {
        var stand: (UIViewController) -> Void = { _ in }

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
        }
    }
}
