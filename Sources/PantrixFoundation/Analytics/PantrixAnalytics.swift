/// Something a person did with a component, as it is told to an analytics product.
///
/// It says which component and what was done, and never what was typed or read: a text of the screen does not go into
/// an event.
public struct PantrixUIEvent: Hashable, Sendable {
    /// The component, by its name: `Button`.
    public var component: String
    /// What was done with it: `click`.
    public var action: String
    /// The component's automation tag, which tells one button from another in every language.
    public var testTag: String?
    /// The screen or the section it stands in, as `PantrixTestScope` names it.
    public var screen: String?
    /// What more there is to say, such as the key of the option that was chosen.
    public var props: [String: String]

    /// - Parameters:
    ///   - component: The component, by its name.
    ///   - action: What was done with it.
    ///   - testTag: The component's automation tag.
    ///   - screen: The screen or the section it stands in.
    ///   - props: What more there is to say.
    public init(
        component: String,
        action: String,
        testTag: String? = nil,
        screen: String? = nil,
        props: [String: String] = [:]
    ) {
        self.component = component
        self.action = action
        self.testTag = testTag
        self.screen = screen
        self.props = props
    }
}

/// Where the components tell what a person did with them: the one place an app connects its analytics product at.
///
/// Make it a class, or a structure without closures: a theme that is given another one each time it is drawn draws
/// everything inside it again.
@MainActor
public protocol PantrixAnalytics: Sendable {
    /// Takes an event.
    ///
    /// - Parameter event: What was done.
    func track(_ event: PantrixUIEvent)
}

/// Tells nobody: what a theme does unless it is given an analytics product.
public struct PantrixNoAnalytics: PantrixAnalytics {
    /// Makes one.
    nonisolated public init() {}

    /// Leaves the `event` be.
    public func track(_ event: PantrixUIEvent) {}
}

extension PantrixAnalytics where Self == PantrixNoAnalytics {
    /// Tells nobody.
    public static var noOp: PantrixNoAnalytics { PantrixNoAnalytics() }
}
