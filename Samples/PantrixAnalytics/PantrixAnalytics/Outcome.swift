import PantrixFoundation

/// What `ProductAnalytics` did, as its log shows it: with one of the screen's events, or with what waited.
enum Outcome: Hashable {
    /// The event was not collected: the user has not said yes.
    case notCollected(PantrixUIEvent)
    /// One of the screen's events became this one, which waits to be sent.
    case waiting(ProductEvent)
    /// The batch got to the product.
    case sent([ProductEvent])
    /// So many events could not be sent: they wait, and are tried again after a while.
    case failed(Int, retryIn: Duration)
    /// The event, the oldest that waited, was dropped: as many waited as are kept.
    case overflowed(ProductEvent)
    /// So many events were dropped: the user said no.
    case withdrawn(Int)
}

/// A line of the connector's log.
struct LogEntry: Identifiable {
    /// Its place among all that was ever logged: two outcomes may be the same, and a list tells its rows apart by this.
    let id: Int
    /// What the connector did.
    let outcome: Outcome
}
