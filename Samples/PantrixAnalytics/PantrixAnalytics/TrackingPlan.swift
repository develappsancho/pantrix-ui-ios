import Foundation
import PantrixFoundation

/// Which of the screen's events the analytics product hears under a name of its own, and which of their values go with
/// them: the app's tracking plan, written in one place and read by `ProductAnalytics`.
///
/// A Pantrix event the plan names, by its component's automation tag and its action, becomes the product event of the
/// plan's name, with only the values the plan keeps. Any other becomes the one `genericName`, which tells the
/// component, the action, the screen and the tag, and of the event's values only Pantrix's own words and numbers
/// (`pantrixValues`).
///
/// A key the app gave a component, as a table's `row` or a select's `option`, may be personal data. It never reaches
/// the product unless the plan says it is none (`PlannedEvent.notPersonal`).
struct TrackingPlan {
    /// The name every event the plan does not name goes by. One name for all of them leaves the product's own limit of
    /// names to the plan.
    static let genericName = "ui_interaction"

    private let planned: [Source: PlannedEvent]

    /// What a planned event is told by.
    private struct Source: Hashable {
        let tag: String?
        let action: String
    }

    /// Makes a plan of its events. One with a flaw stops the app where the plan is written: sent for a day, a wrong
    /// name or a key that is personal data cannot be taken back.
    init(_ events: [PlannedEvent]) {
        let flaws = Self.flaws(in: events)
        precondition(flaws.isEmpty, flaws.joined(separator: "\n"))
        planned = Dictionary(events.map { (Source(tag: $0.tag, action: $0.action), $0) }) { first, _ in first }
    }

    /// What is wrong with the events of a plan, or nothing: two of them told by one tag and action, and a key of the
    /// app's kept as if it were Pantrix's own value.
    static func flaws(in events: [PlannedEvent]) -> [String] {
        let twice = Dictionary(grouping: events) { Source(tag: $0.tag, action: $0.action) }.values
            .filter { $0.count > 1 }
            .map { "\($0.map(\.name).sorted().joined(separator: " and ")) are told by one tag and action" }
        let foreign = events.compactMap { event -> String? in
            let keys = event.keep.subtracting(pantrixValues).sorted()
            guard !keys.isEmpty else { return nil }
            return "\(event.name) keeps \(keys.joined(separator: ", ")) as Pantrix's own values: an app's key is kept "
                + "with notPersonal, where the plan says it is no personal data"
        }
        return twice.sorted() + foreign
    }

    /// The product event one of the screen's events becomes, as it happened at a moment.
    func productEvent(of event: PantrixUIEvent, at moment: Date) -> ProductEvent {
        guard let planned = planned[Source(tag: event.testTag, action: event.action)] else {
            return ProductEvent(name: Self.genericName, properties: genericProperties(of: event), at: moment)
        }
        let kept = planned.keep.union(planned.notPersonal)
        return ProductEvent(name: planned.name, properties: event.props.filter { kept.contains($0.key) }, at: moment)
    }

    /// What the generic event tells: who and what, and of the event's values only Pantrix's own. A component without a
    /// `tagKey` has no tag to tell.
    private func genericProperties(of event: PantrixUIEvent) -> [String: String] {
        var properties = event.props.filter { Self.pantrixValues.contains($0.key) }
        properties["ui_component"] = event.component
        properties["ui_action"] = event.action
        properties["ui_screen"] = event.screen
        properties["ui_tag"] = event.testTag
        return properties
    }

    /// The values of Pantrix's events that are its own words and numbers, whatever the app: what a generic event keeps.
    ///
    /// The app's own keys are not here, as a table's `row`, a select's `option`, a tree's `node`, a chart's `series`.
    /// Nor is `page`, which is a pager's number but a breadcrumb's key.
    static let pantrixValues: Set = [
        "action", "block", "cell", "checked", "collapsed", "copied", "count", "destructive", "direction", "duration",
        "external", "folded", "format", "index", "level", "lines", "part", "rejected", "reselected", "revealed", "rows",
        "selected", "shown", "size", "state", "to", "tone", "variant", "via"
    ]
}

/// One event of the `TrackingPlan`.
struct PlannedEvent {
    /// The automation tag of the component it is told by, as `pantrixTestTagOf(_:tagKey:scope:)` makes it:
    /// `Checkout.Button_pay`.
    let tag: String
    /// What the component reports, as `click`.
    let action: String
    /// The product's name for the event, as `checkout_pay_tapped`.
    let name: String
    /// Pantrix's own words and numbers the event keeps, as `variant` or `via`: each one of
    /// `TrackingPlan.pantrixValues`.
    var keep: Set<String> = []
    /// The app's own keys the event keeps, as a segment's `segment`: keys the plan says are no personal data.
    var notPersonal: Set<String> = []
}
