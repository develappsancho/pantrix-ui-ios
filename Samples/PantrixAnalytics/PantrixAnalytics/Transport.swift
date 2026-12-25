/// What hands a batch of events to the analytics product: its SDK's call, or a request to its servers.
///
/// It returns once the batch got there. An error it throws, whichever, keeps the batch to be sent again. It is called
/// off the main actor, one batch at a time, in the order the events happened.
///
/// An SDK that keeps a queue of its own is given each event as it is, and nothing is waited for:
///
/// ```swift
/// for event in batch { Analytics.logEvent(event.name, parameters: event.properties) }
/// ```
nonisolated protocol Transport: Sendable {
    /// Hands a batch to the product, or throws where it did not get there.
    @concurrent func send(_ batch: [ProductEvent]) async throws
}
