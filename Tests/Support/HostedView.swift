import SwiftUI
import UIKit

/// A view on a screen, as an app shows it, for a test to find things in and to act on.
///
/// The accessibility tree is what a test reads: the same tree a screen reader and an automation tool get. SwiftUI
/// builds it only while something asks for it, so the first hosted view turns on what an automation tool turns on.
@MainActor
final class HostedView {
    private let window: UIWindow

    /// Shows a view in a window of its own.
    ///
    /// - Parameters:
    ///   - size: The window's size in points: an iPhone's unless told.
    ///   - content: The view.
    init(size: CGSize = CGSize(width: 402, height: 874), @ViewBuilder content: @escaping () -> some View) async throws {
        try Automation.turnOn()
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { throw Missing.scene }
        window = UIWindow(windowScene: scene)
        window.frame = CGRect(origin: .zero, size: size)
        window.rootViewController = UIHostingController(rootView: Hosted(content: content))
        window.isHidden = false
        window.layoutIfNeeded()
        await settle()
    }

    isolated deinit {
        window.isHidden = true
        window.rootViewController = nil
    }

    /// How dark the system draws what is its own over the view: the status bar, the keyboard, its sheets.
    var appearance: UIUserInterfaceStyle {
        window.rootViewController?.traitCollection.userInterfaceStyle ?? .unspecified
    }

    /// What UIKit shows over the view: the share sheet, a window of files.
    var presented: UIViewController? { window.rootViewController?.presentedViewController }

    /// What stops a test before it can look at anything.
    enum Missing: Error {
        case scene
        case automation
        case element(String)
        case change
    }

    /// Lets SwiftUI draw what changed.
    func settle() async {
        for _ in 0..<3 {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(20))
        }
    }

    /// Lets SwiftUI draw until something holds, for two seconds at the most.
    ///
    /// - Parameter condition: What is waited for.
    func settle(until condition: () -> Bool) async throws {
        for _ in 0..<100 where !condition() { try await Task.sleep(for: .milliseconds(20)) }
        guard condition() else { throw Missing.change }
    }

    /// Everything a screen reader would find, in the order it would read it.
    ///
    /// What an overlay shows is in it too: the library puts it on the window, over the view.
    var elements: [Element] { window.subviews.flatMap { Element.all(under: $0) } }

    /// The navigation stacks on the screen, as UIKit has them.
    var stacks: [UINavigationController] {
        func stacks(under controller: UIViewController) -> [UINavigationController] {
            ((controller as? UINavigationController).map { [$0] } ?? []) + controller.children.flatMap(stacks)
        }
        return window.rootViewController.map(stacks) ?? []
    }

    /// What scrolls on the screen.
    var scrolls: [UIScrollView] {
        func scrolls(under view: UIView) -> [UIScrollView] {
            ([view as? UIScrollView]).compactMap(\.self) + view.subviews.flatMap { scrolls(under: $0) }
        }
        return scrolls(under: window)
    }

    /// The text fields under SwiftUI's own, in the order they stand.
    var fields: [UITextField] {
        func fields(under view: UIView) -> [UITextField] {
            (view as? UITextField).map { [$0] } ?? view.subviews.flatMap(fields)
        }
        return window.rootViewController.map { fields(under: $0.view) } ?? []
    }

    /// Everything a person can type into, of one line and of several, in the order it stands.
    var inputs: [any TypedInto] {
        func inputs(under view: UIView) -> [any TypedInto] {
            (view as? any TypedInto).map { [$0] } ?? view.subviews.flatMap(inputs)
        }
        return window.rootViewController.map { inputs(under: $0.view) } ?? []
    }

    /// The one element that carries a tag.
    ///
    /// - Parameter tag: The automation tag, such as `Button_save`.
    func element(tagged tag: String) throws -> Element {
        guard let element = elements.first(where: { $0.tag == tag }) else { throw Missing.element(tag) }
        return element
    }

    /// Does what a tap on an element does, as a screen reader does it.
    ///
    /// - Parameter tag: The automation tag of the element.
    func activate(_ tag: String) async throws {
        guard try element(tagged: tag).object.accessibilityActivate() else { throw Missing.element(tag) }
        await settle()
    }

    /// Does what a tap on the button of a name does: what is left to find one by where the tags are kept out of the
    /// tree.
    ///
    /// - Parameter label: What a screen reader calls the button.
    func activate(button label: String) async throws {
        let button = elements.first { $0.label == label && $0.traits.contains(.button) }
        guard button?.object.accessibilityActivate() == true else { throw Missing.element(label) }
        await settle()
    }

    /// Does one of the things an element offers besides being pressed, as a screen reader does it.
    ///
    /// - Parameters:
    ///   - name: What the action is called.
    ///   - tag: The automation tag of the element.
    func act(_ name: String, on tag: String) async throws {
        let actions = try element(tagged: tag).object.accessibilityCustomActions ?? []
        guard let action = actions.first(where: { $0.name == name }) else { throw Missing.element("\(tag): \(name)") }
        if let handler = action.actionHandler {
            guard handler(action) else { throw Missing.change }
        } else {
            _ = action.target?.perform(action.selector, with: action)
        }
        await settle()
    }

    /// Makes an element that is adjusted, a handle or a slider, larger or smaller by a step.
    ///
    /// - Parameters:
    ///   - tag: The automation tag of the element.
    ///   - isLarger: Which way it is adjusted.
    func adjust(_ tag: String, larger isLarger: Bool) async throws {
        let object = try element(tagged: tag).object
        if isLarger { object.accessibilityIncrement() } else { object.accessibilityDecrement() }
        await settle()
    }

    /// Does what a screen reader's own way out does: closes what stands over the view last.
    func escape() async throws {
        guard window.subviews.last?.accessibilityPerformEscape() == true else { throw Missing.change }
        await settle()
    }

    /// Does the same from an element of the view, for what is left by its own.
    ///
    /// - Parameter tag: The automation tag of the element.
    func escape(_ tag: String) async throws {
        guard try element(tagged: tag).object.accessibilityPerformEscape() else { throw Missing.change }
        await settle()
    }

    /// Gives the window another size, as a device that is turned or opened does.
    func resize(to size: CGSize) async {
        window.frame = CGRect(origin: .zero, size: size)
        window.layoutIfNeeded()
        await settle()
    }

    /// An element of the accessibility tree.
    struct Element {
        fileprivate let object: NSObject

        var label: String { object.accessibilityLabel ?? "" }
        var value: String { object.accessibilityValue ?? "" }
        var traits: UIAccessibilityTraits { object.accessibilityTraits }
        var isEnabled: Bool { !traits.contains(.notEnabled) }
        /// Where it is on the screen.
        var frame: CGRect { object.accessibilityFrame }

        /// The automation tag. SwiftUI's elements have the property without being declared to.
        var tag: String {
            guard object.responds(to: #selector(getter: UIAccessibilityIdentification.accessibilityIdentifier)) else {
                return ""
            }
            return object.value(forKey: "accessibilityIdentifier") as? String ?? ""
        }

        fileprivate static func all(under root: NSObject, depth: Int = 0) -> [Element] {
            guard depth < 100 else { return [] }
            let element = Element(object: root)
            var found = root.isAccessibilityElement || !element.tag.isEmpty ? [element] : []
            let count = root.accessibilityElementCount()
            if count != NSNotFound, count > 0 {
                for index in 0..<count {
                    guard let child = root.accessibilityElement(at: index) as? NSObject else { continue }
                    found += all(under: child, depth: depth + 1)
                }
            } else if let view = root as? UIView {
                for child in view.subviews { found += all(under: child, depth: depth + 1) }
            }
            return found
        }
    }
}

/// One of UIKit's own views that text is typed into, which SwiftUI's fields stand on.
protocol TypedInto: UIView, UITextInput {
    var typedText: String { get }
}

extension UITextField: TypedInto {
    var typedText: String { text ?? "" }
}

extension UITextView: TypedInto {
    var typedText: String { text }
}

/// The hosted content, read in a body of its own: what it reads of a test's `Box` is drawn again when that changes.
private struct Hosted<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View { content() }
}

/// The switch that makes the system build the accessibility tree while no screen reader runs.
///
/// Apple has no public one. It is flipped in tests alone; the lint rule `PrivateAPI` keeps it out of what an app ships.
/// It is the simulator's and not the app's, so it goes back to what it was when the tests end.
@MainActor
private enum Automation {
    private typealias Get = @convention(c) () -> Int32
    private typealias Set = @convention(c) (Int32) -> Void

    private static var isOn = false

    static func turnOn() throws {
        guard !isOn else { return }
        guard let library = dlopen("/usr/lib/libAccessibility.dylib", RTLD_NOW),
            let getter = dlsym(library, "_AXSAutomationEnabled"),
            let setter = dlsym(library, "_AXSSetAutomationEnabled")
        else { throw HostedView.Missing.automation }
        if unsafeBitCast(getter, to: Get.self)() == 0 {
            unsafeBitCast(setter, to: Set.self)(1)
            atexit {
                guard let library = dlopen("/usr/lib/libAccessibility.dylib", RTLD_NOW),
                    let setter = dlsym(library, "_AXSSetAutomationEnabled")
                else { return }
                unsafeBitCast(setter, to: (@convention(c) (Int32) -> Void).self)(0)
            }
        }
        isOn = true
    }
}
