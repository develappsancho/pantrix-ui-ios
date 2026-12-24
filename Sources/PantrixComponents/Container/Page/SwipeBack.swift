import SwiftUI
import UIKit

extension View {
    /// Keeps the pages in the view from being left with a swipe from the edge, which a `PantrixPageScaffold` that is
    /// given `onBack` goes back with in a navigation stack.
    ///
    /// The swipe is the stack's own, and `onBack` does not hear of it: this is for a page that asks something first, as
    /// a form with changes that are not saved does.
    ///
    /// ```swift
    /// PantrixPageScaffold(String(localized: "Profile"), onBack: askOrLeave) { ProfileForm(profile: $draft) }
    ///     .swipeBackDisabled(draft != profile)
    /// ```
    ///
    /// - Parameter isDisabled: Whether the swipe is kept from the pages. One that is around another says so for both.
    public func swipeBackDisabled(_ isDisabled: Bool = true) -> some View {
        transformEnvironment(\.isSwipeBackDisabled) { $0 = $0 || isDisabled }
    }
}

extension EnvironmentValues {
    @Entry fileprivate var isSwipeBackDisabled = false
}

extension View {
    /// Has a swipe from the edge go back from the page in a navigation stack.
    ///
    /// UIKit keeps that swipe for a stack whose own bar is on the screen, and a page's bar stands in the place of that
    /// one.
    ///
    /// - Parameter goesBack: Whether the page has a way back.
    func swipesBack(_ goesBack: Bool) -> some View { modifier(SwipesBack(goesBack: goesBack)) }
}

private struct SwipesBack: ViewModifier {
    let goesBack: Bool
    @Environment(\.isSwipeBackDisabled) private var isDisabled

    func body(content: Content) -> some View {
        content.background { PageMark(goesBack: goesBack && !isDisabled).accessibilityHidden(true) }
    }
}

/// Marks the page among the stack's view controllers, for the rule of the stack to find it.
private struct PageMark: UIViewControllerRepresentable {
    let goesBack: Bool

    func makeUIViewController(context: Context) -> Controller { Controller() }

    func updateUIViewController(_ controller: Controller, context: Context) { controller.goesBack = goesBack }

    final class Controller: UIViewController {
        var goesBack = false

        override func viewDidLoad() {
            super.viewDidLoad()
            view.isUserInteractionEnabled = false
        }

        override func viewIsAppearing(_ animated: Bool) {
            super.viewIsAppearing(animated)
            if let navigationController { SwipeBackRule.stand(in: navigationController) }
        }
    }
}

/// When a stack is swiped back: from a page that has a way back, and as UIKit has it from everything else.
@MainActor
private final class SwipeBackRule: NSObject, UIGestureRecognizerDelegate {
    /// One for each stack, as long as the stack is there: a gesture left without a rule begins on the first page too,
    /// and the stack hears nothing more.
    private static let rules = NSMapTable<UINavigationController, SwipeBackRule>.weakToStrongObjects()

    private weak var stack: UINavigationController?
    /// UIKit's own rule.
    private weak var usual: (any UIGestureRecognizerDelegate)?

    static func stand(in stack: UINavigationController) {
        guard let gesture = stack.interactivePopGestureRecognizer else { return }
        let rule = rules.object(forKey: stack) ?? SwipeBackRule()
        guard gesture.delegate !== rule else { return }
        rule.stack = stack
        rule.usual = gesture.delegate
        rules.setObject(rule, forKey: stack)
        gesture.delegate = rule
    }

    /// Whether the page on top is swiped back, or nil where that is UIKit's to say: its bar is on the screen, or the
    /// page is no `PantrixPageScaffold`. Of two pages side by side it is enough that one has a way back.
    private var goesBack: Bool? {
        guard let stack, stack.isNavigationBarHidden, let top = stack.topViewController else { return nil }
        let pages = Self.pages(in: top)
        return pages.isEmpty ? nil : pages.contains(where: \.goesBack)
    }

    private static func pages(in controller: UIViewController) -> [PageMark.Controller] {
        controller.children.filter { !($0 is UINavigationController) }.flatMap { child in
            (child as? PageMark.Controller).map { [$0] } ?? pages(in: child)
        }
    }

    func gestureRecognizerShouldBegin(_ gesture: UIGestureRecognizer) -> Bool {
        guard let stack, stack.viewControllers.count > 1, stack.transitionCoordinator == nil else { return false }
        return goesBack ?? usual?.gestureRecognizerShouldBegin?(gesture) ?? false
    }

    func gestureRecognizer(_ gesture: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        goesBack ?? usual?.gestureRecognizer?(gesture, shouldReceive: touch) ?? true
    }

    func gestureRecognizer(
        _ gesture: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
    ) -> Bool {
        goesBack.map { _ in false }
            ?? usual?.gestureRecognizer?(gesture, shouldRecognizeSimultaneouslyWith: other) ?? false
    }

    /// What is moved sideways under the finger waits: from the edge the page goes back.
    func gestureRecognizer(
        _ gesture: UIGestureRecognizer,
        shouldBeRequiredToFailBy other: UIGestureRecognizer
    ) -> Bool {
        goesBack ?? usual?.gestureRecognizer?(gesture, shouldBeRequiredToFailBy: other) ?? false
    }
}
