import SwiftUI

/// Whether the components put their automation tags where tests and automation tools find them.
public enum PantrixTestTagPolicy: CaseIterable, Hashable, Sendable {
    /// Each component carries its tag as its accessibility identifier.
    case stable
    /// No component does. It still knows its tag, and its analytics events carry it: a release build that keeps its
    /// tags out of the tree still tells its events apart. An identifier the app sets itself is left as it is.
    case off
}

/// The most letters and digits of a key that a tag carries.
public let maxTagKeyLength = 32

/// The automation tag a component given a key carries: what a test, or a flow of an automation tool, finds it by.
///
/// A `Button` given `save` is `Button_save`, and inside `PantrixTestScope("Checkout")` it is `Checkout.Button_save`.
/// Visible text is never the source of a tag: it changes with the language, and breaks every flow the day a second one
/// ships.
///
/// - Parameters:
///   - component: The component's name, such as `Button`.
///   - tagKey: The key the component was given. The tag writes it in small letters and digits.
///   - scope: The scopes the component stands in, such as `Checkout.PaymentForm`, or nil outside one.
public func pantrixTestTagOf(_ component: String, tagKey: String, scope: String? = nil) -> String {
    (scope.map { "\($0)." } ?? "") + "\(component)_\(slug(tagKey))"
}

/// The key of a part of a component that has a key of its own: `order` and `clear` are `order_clear`.
///
/// The part's name is kept whole: where the two are longer than a tag carries, the component's key is cut.
///
/// - Parameters:
///   - tagKey: The component's key.
///   - part: The part's name.
public func derivedTagKey(_ tagKey: String, part: String) -> String {
    let name = slug(part)
    let own = slug(tagKey).prefix(max(0, maxTagKeyLength - name.count - 1)).trimming("_")
    return own.isEmpty ? name : "\(own)_\(name)"
}

private func slug(_ key: String) -> String {
    // Code points and not letters: `İ` in small letters is an `i` and a dot of its own, which no tag has.
    let isKept: (Unicode.Scalar) -> Bool = { ("a"..."z").contains($0) || ("0"..."9").contains($0) }
    let words = key.lowercased().unicodeScalars.split { !isKept($0) }.map(String.init).joined(separator: "_")
    return words.prefix(maxTagKeyLength).trimming("_")
}

extension Substring {
    fileprivate func trimming(_ mark: Character) -> String {
        var rest = drop { $0 == mark }
        while rest.last == mark { rest.removeLast() }
        return String(rest)
    }
}

extension EnvironmentValues {
    /// The scopes a view stands in, such as `Checkout.PaymentForm`, or nil outside one.
    @Entry public var pantrixTestScope: String?
}

/// Names a screen or a section, so that the tags inside it say where they stand: `PantrixTestScope("Checkout") { … }`.
///
/// A scope inside another is named after both, which makes a tag readable in a test that failed.
public struct PantrixTestScope<Content: View>: View {
    @Environment(\.pantrixTestScope) private var around
    private let name: String
    private let content: Content

    /// - Parameters:
    ///   - name: The screen's or the section's name.
    ///   - content: The screen or the section.
    public init(_ name: String, @ViewBuilder content: () -> Content) {
        self.name = name
        self.content = content()
    }

    public var body: some View {
        content.environment(\.pantrixTestScope, around.map { "\($0).\(name)" } ?? name)
    }
}

extension View {
    /// Puts an automation tag on the view, as its accessibility identifier, while the theme's policy is `stable`.
    ///
    /// While the theme's diagnostics are on, a tag that two views on a screen carry is reported: a test that looks for
    /// it finds them both.
    ///
    /// - Parameter tag: The tag, as `pantrixTestTagOf(_:tagKey:scope:)` makes it, or nil for none.
    public func pantrixTestTag(_ tag: String?) -> some View { modifier(TestTagModifier(tag: tag)) }
}

private struct TestTagModifier: ViewModifier {
    let tag: String?
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixTestScope) private var scope

    func body(content: Content) -> some View {
        let carried = theme.testTagPolicy == .stable ? tag : nil
        content
            .accessibilityIdentifier(carried ?? "", isEnabled: carried != nil)
            .modifier(DuplicateTagCheck(tag: carried, screen: scope))
            .environment(\.pantrixTestTag, carried)
    }
}

extension EnvironmentValues {
    /// The tag of the nearest component around, which a finding names.
    @Entry package var pantrixTestTag: String?
}
