import Foundation
import Observation
import PantrixFoundation

/// The app's connector between Pantrix's events and its analytics product: what `PantrixTheme(analytics:)` is given.
/// Each decision an app makes about its analytics is made here, in one place:
///
/// - **What is sent, and under which name:** the `TrackingPlan`. A planned event goes by the plan's name with the
///   values the plan keeps; any other goes as the one `TrackingPlan.genericName`.
/// - **Whether anything is collected:** the user's `consent`. Until it is `granted` no event is kept, and when it is
///   taken back what waits is dropped.
/// - **When it is sent:** `track` keeps the event and returns. Batches of `SendPolicy.batch` go when that many wait,
///   when an event has waited `SendPolicy.every`, and when the app calls `flush()`, as it does when it goes into the
///   background. Nothing wakes while nothing waits. The transport works off the main actor, one batch at a time.
/// - **What happens while it cannot be sent:** the events wait, `SendPolicy.capacity` of them at most, the oldest
///   dropped past it. A send that failed is tried again after `SendPolicy.firstRetry`, doubled after each failure up to
///   `SendPolicy.longestRetry`, and the events reach the product in the order they happened.
///
/// Text the user typed is never in a Pantrix event, so nothing this sends holds it either; the keys an app gave its
/// components go only where the plan says they are no personal data.
///
/// The queue is the main actor's, where the components report: nothing of it is touched from anywhere else.
@Observable
final class ProductAnalytics: PantrixAnalytics {
    /// How many entries the log keeps.
    private static let logLength = 50

    @ObservationIgnored private let plan: TrackingPlan
    @ObservationIgnored private let transport: any Transport
    @ObservationIgnored private let clock: PantrixClock
    @ObservationIgnored private let time: any Clock<Duration>
    @ObservationIgnored private let policy: SendPolicy

    /// What it did, the latest last: the last fifty outcomes at most.
    private(set) var log: [LogEntry] = []

    /// The events that wait to be sent, the oldest first.
    private var waiting: [ProductEvent] = []

    /// How many events wait to be sent.
    var waitingEvents: Int { waiting.count }

    /// What the user said of analytics. Anything but `granted` drops what waits, and collects nothing more.
    var consent = Consent.unknown { didSet { if consent != .granted { withdraw() } } }

    /// The batches on their way, one at a time so that the events reach the product in their order, or nil while none
    /// is.
    @ObservationIgnored private var sending: Task<Void, Never>?
    /// What sends the events that wait once the first of them has waited long enough, or nil while none waits.
    @ObservationIgnored private var timer: Task<Void, Never>?
    /// The try again that waits after a send that failed, or nil while none does.
    @ObservationIgnored private var retry: Task<Void, Never>?
    /// How many sends in a row have failed: what the next try again waits by.
    @ObservationIgnored private var failures = 0
    /// How often consent was taken back: what tells a batch that left before it from one that left after.
    @ObservationIgnored private var withdrawals = 0
    /// How many outcomes were ever logged: the next entry's id.
    @ObservationIgnored private var logged = 0

    /// - Parameters:
    ///   - plan: Which events are sent, under which names and with which values.
    ///   - transport: What hands a batch to the product.
    ///   - policy: When it sends, how many events it keeps and how long it waits after a failure.
    ///   - clock: What stamps each event with the moment it happened.
    ///   - time: What the timer and the try again wait by. Unless told it goes on while the device sleeps, as the
    ///     events' own time does.
    init(
        plan: TrackingPlan,
        transport: any Transport,
        policy: SendPolicy = SendPolicy(),
        clock: PantrixClock = .system,
        time: any Clock<Duration> = ContinuousClock()
    ) {
        self.plan = plan
        self.transport = transport
        self.policy = policy
        self.clock = clock
        self.time = time
    }

    /// Takes one of the screen's events: stamps it, keeps it and returns, whatever the network does.
    func track(_ event: PantrixUIEvent) {
        guard consent == .granted else {
            record(.notCollected(event))
            return
        }
        let product = plan.productEvent(of: event, at: clock.now())
        if waiting.count >= policy.capacity { record(.overflowed(waiting.removeFirst())) }
        waiting.append(product)
        record(.waiting(product))
        if waiting.count >= policy.batch { sendWhatWaits() } else { startTimer() }
    }

    /// Sends what waits now, a batch at a time, without waiting for the timer or for a try again: what an app calls
    /// when it goes into the background, where it may not get another chance.
    ///
    /// It returns once the events got to the product or a send failed, those of a batch that was on its way already
    /// among them: until then the app has to be kept running.
    func flush() async {
        sendWhatWaits(now: true)
        await sending?.value
    }

    /// Begins to send, unless a batch is on its way, which takes the rest along. A try again that waits is left to its
    /// time, unless `now`: a flush does not wait for it.
    private func sendWhatWaits(now: Bool = false) {
        guard sending == nil, !waiting.isEmpty, now || retry == nil else { return }
        sending = Task {
            await sendBatches()
            sending = nil
        }
    }

    /// Sends batches until nothing waits or a send fails.
    private func sendBatches() async {
        while !waiting.isEmpty {
            // What they were to send goes now, and what comes after it waits from its own first event.
            stopTimers()
            let batch = Array(waiting.prefix(policy.batch))
            waiting.removeFirst(batch.count)
            let withdrawalsBefore = withdrawals
            do {
                try await transport.send(batch)
                failures = 0
                record(.sent(batch))
            } catch {
                // The user took their consent back while the batch was on its way. It is dropped, a yes since then or
                // not: that one is for what came after it.
                guard withdrawals == withdrawalsBefore else {
                    record(.withdrawn(batch.count))
                    continue
                }
                tryAgainLater(batch)
                return
            }
        }
    }

    /// Puts a batch back before what waits, in its order, and tries again after the wait its failures come to.
    private func tryAgainLater(_ batch: [ProductEvent]) {
        stopTimers()
        waiting.insert(contentsOf: batch, at: 0)
        while waiting.count > policy.capacity { record(.overflowed(waiting.removeFirst())) }
        failures += 1
        let wait = policy.retry(after: failures)
        record(.failed(batch.count, retryIn: wait))
        retry = wake(after: wait) { analytics in
            analytics.retry = nil
            analytics.sendWhatWaits()
        }
    }

    /// Sends what waits once it has waited `SendPolicy.every`, unless a timer or a try again is on its way already.
    private func startTimer() {
        guard timer == nil, retry == nil else { return }
        timer = wake(after: policy.every) { analytics in
            analytics.timer = nil
            analytics.sendWhatWaits()
        }
    }

    /// Does something after a while, unless it is cancelled first. The wait does not keep the connector alive.
    private func wake(
        after wait: Duration,
        then work: @escaping (ProductAnalytics) -> Void
    ) -> Task<Void, Never> {
        Task { [weak self, time] in
            try? await time.sleep(for: wait)
            // Cancelled after its sleep was over and before it had its turn here, it would send all the same.
            guard !Task.isCancelled, let self else { return }
            work(self)
        }
    }

    /// Stops the timer and the try again: what they were to send is being sent now, or is gone.
    private func stopTimers() {
        timer?.cancel()
        timer = nil
        retry?.cancel()
        retry = nil
    }

    /// Drops what waits: the user did not say yes, or no longer does.
    private func withdraw() {
        withdrawals += 1
        guard !waiting.isEmpty else { return }
        record(.withdrawn(waiting.count))
        waiting.removeAll()
        stopTimers()
    }

    private func record(_ outcome: Outcome) {
        log.append(LogEntry(id: logged, outcome: outcome))
        logged += 1
        if log.count > Self.logLength { log.removeFirst() }
    }
}
