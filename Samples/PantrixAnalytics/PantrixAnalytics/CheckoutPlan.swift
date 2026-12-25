import PantrixFoundation

/// The names of the screen's two parts, as their components' tags and events carry them.
enum SampleScope {
    static let checkout = "Checkout"
    static let panel = "Analytics"
}

extension TrackingPlan {
    /// The checkout's plan: five events the product has names for, each told by the tag of the component that reports
    /// it. Everything else on the screen reaches the product as the generic event.
    ///
    /// The shipping method goes with its event by its segment's key, which the plan says is no personal data:
    /// `standard` or `express`. The promo code's field is planned for its focus alone: what is typed in it is never in
    /// an event.
    static let checkout = TrackingPlan([
        PlannedEvent(tag: tag("IconButton", "more"), action: "click", name: "quantity_increased"),
        PlannedEvent(tag: tag("IconButton", "less"), action: "click", name: "quantity_decreased"),
        PlannedEvent(
            tag: tag("SegmentButton", "shipping"),
            action: "select",
            name: "shipping_chosen",
            notPersonal: ["segment"]
        ),
        PlannedEvent(tag: tag("TextField", "promo"), action: "focus", name: "promo_code_focused"),
        PlannedEvent(tag: tag("Button", "pay"), action: "click", name: "checkout_pay_tapped", keep: ["variant"])
    ])

    /// The tag a component of the checkout carries, made as the component makes it.
    private static func tag(_ component: String, _ key: String) -> String {
        pantrixTestTagOf(component, tagKey: key, scope: SampleScope.checkout)
    }
}

extension SendPolicy {
    /// When the sample sends: in batches of five and every ten seconds, smaller and sooner than a product's, so that a
    /// few presses show a send.
    static let sample = SendPolicy(batch: 5, every: .seconds(10), capacity: 50)
}
