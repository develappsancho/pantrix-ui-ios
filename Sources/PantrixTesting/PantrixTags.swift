import Foundation
import PantrixFoundation

/// Finds the components of a kind by their automation tag, in a query of XCUITest:
/// `app.descendants(matching: .any).matching(hasPantrixTag("Button"))`.
///
/// One component is found by its whole tag: `app.buttons[pantrixTestTagOf("Button", tagKey: "save")]`.
///
/// - Parameters:
///   - component: The component's name without `Pantrix`, such as `Button`.
///   - tagKey: The key the component was given, or nil for a component of any key.
///   - scope: The scopes it stands in, such as `Checkout.PaymentForm`, or nil for one that stands in none.
public func hasPantrixTag(_ component: String, tagKey: String? = nil, scope: String? = nil) -> NSPredicate {
    if let tagKey {
        return NSPredicate(format: "identifier == %@", pantrixTestTagOf(component, tagKey: tagKey, scope: scope))
    }
    let start = NSRegularExpression.escapedPattern(for: scope.map { "\($0).\(component)" } ?? component)
    // A part of a component has a tag of its own under the component's, after a point.
    return NSPredicate(format: "identifier MATCHES %@", "\(start)[_#][^.]*")
}

/// The automation tags of Pantrix's components among a screen's identifiers, for a test that failed to say what was
/// there: `pantrixTags(in: app.descendants(matching: .any).allElementsBoundByIndex.map(\.identifier))`.
///
/// - Parameter identifiers: The accessibility identifiers on the screen.
public func pantrixTags(in identifiers: [String]) -> [String] {
    identifiers.filter { $0.contains(/(^|\.)[A-Z][A-Za-z0-9]*[_#]/) }
}

extension PantrixFindings {
    /// What the diagnostics found, once they have had the time to look at the screen as it stands:
    /// `#expect(await findings.settled().isEmpty)`.
    public func settled() async -> [PantrixFinding] {
        // Longer than the longest time a finding has to last before it is reported.
        try? await Task.sleep(for: .milliseconds(1_600))
        return all
    }
}
