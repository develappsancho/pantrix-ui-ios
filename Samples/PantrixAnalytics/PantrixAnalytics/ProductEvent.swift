import Foundation

/// An event as the analytics product receives it: its name, what it tells and when it happened. The `TrackingPlan`
/// makes it out of one of the screen's Pantrix events, and only the plan decides what goes into it.
///
/// It leaves the main actor with the batch it is sent in.
nonisolated struct ProductEvent: Hashable, Encodable, Sendable {
    /// The product's name for it, as `checkout_pay_tapped`, or `TrackingPlan.genericName` for an event the plan does
    /// not name.
    let name: String
    /// What it tells, under the product's names for each value.
    let properties: [String: String]
    /// When it happened, by the connector's clock.
    let at: Date
}
