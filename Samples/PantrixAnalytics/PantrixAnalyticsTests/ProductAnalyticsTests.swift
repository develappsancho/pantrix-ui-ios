import Foundation
import PantrixFoundation
import PantrixTesting
import Testing

@testable import PantrixAnalytics

/// The connector's decisions: nothing is collected without consent; a batch goes when it is full, when its first event
/// has waited long enough and when the app flushes, one at a time; a send that failed is tried again later and later
/// with the order kept, and one that got through starts the waits over; the oldest is dropped past what is kept, and
/// consent taken back drops what waits.
struct ProductAnalyticsTests {
    private let time = TestTime()
    private let clock = PantrixTestClock(now: start)

    @Test func `nothing is collected before the user says yes`() async throws {
        let product = FakeProduct()
        let analytics = connector(product, consent: .unknown)
        analytics.track(.pay)
        await analytics.flush()
        #expect(product.calls == 0)
        #expect(analytics.waitingEvents == 0)
        #expect(analytics.outcomes == [.notCollected(.pay)])
    }

    @Test func `a batch goes when as many wait as it holds`() async throws {
        let product = FakeProduct()
        let analytics = connector(product)
        for _ in 1..<policy.batch { analytics.track(.more) }
        try await settle()
        #expect(product.calls == 0, "a batch went before it was full")
        analytics.track(.pay)
        try await until("the batch is there") { product.batches.count == 1 }
        #expect(product.names == [Array(repeating: "quantity_increased", count: 4) + ["checkout_pay_tapped"]])
        #expect(analytics.waitingEvents == 0)
    }

    @Test func `what waits goes once its first event has waited long enough`() async throws {
        let product = FakeProduct()
        let analytics = connector(product)
        analytics.track(.more)
        analytics.track(.pay)
        try await until("one timer waits, for both") { time.waits == [policy.every] }
        time.advance(by: policy.every - .milliseconds(1))
        try await settle()
        #expect(product.calls == 0, "sent before its time")
        time.advance(by: .milliseconds(2))
        try await until("both are there") { product.batches.count == 1 }
        #expect(product.names == [["quantity_increased", "checkout_pay_tapped"]])
    }

    @Test func `a flush sends what waits now`() async throws {
        let product = FakeProduct()
        let analytics = connector(product)
        analytics.track(.more)
        await analytics.flush()
        #expect(product.names == [["quantity_increased"]])
    }

    /// The app is kept running until a flush returns: a batch that is on its way by then has to get there too.
    @Test func `a flush waits for the batch that is on its way`() async throws {
        let product = SlowProduct()
        let analytics = connector(product)
        for _ in 0..<policy.batch { analytics.track(.more) }
        try await until("the batch is on its way") { product.calls == 1 }
        var isOver = false
        let flush = Task {
            await analytics.flush()
            isOver = true
        }
        try await settle()
        #expect(!isOver, "the flush was over before the batch was there")
        product.answer()
        await flush.value
        #expect(analytics.outcomes.last?.isSent == true)
    }

    /// Nothing waits, so nothing wakes: no timer runs on a screen nobody touches.
    @Test func `nothing wakes while nothing waits`() async throws {
        let product = FakeProduct(isOnline: false)
        let analytics = connector(product)
        try await settle()
        #expect(time.waits.isEmpty)
        #expect(product.calls == 0)
        #expect(analytics.outcomes.isEmpty)
    }

    /// A send that failed is tried again after a second, then after two, and the events reach the product in order.
    @Test func `a send that failed is tried again later and later in the events' order`() async throws {
        let product = FakeProduct(isOnline: false)
        let analytics = connector(product)
        for event in [PantrixUIEvent.more, .less, .more, .more, .pay] { analytics.track(event) }
        try await until("the first try again waits") { time.waits == [.seconds(1)] }
        #expect(analytics.outcomes.last == .failed(5, retryIn: .seconds(1)))
        time.advance(by: .seconds(1))
        try await until("the second waits twice as long") { time.waits == [.seconds(2)] }
        #expect(analytics.outcomes.last == .failed(5, retryIn: .seconds(2)))
        product.isOnline = true
        time.advance(by: .seconds(2) - .milliseconds(1))
        try await settle()
        #expect(product.calls == 2, "tried before its wait was over")
        time.advance(by: .milliseconds(2))
        try await until("the batch is there") { product.batches.count == 1 }
        #expect(
            product.names == [
                [
                    "quantity_increased", "quantity_decreased", "quantity_increased", "quantity_increased",
                    "checkout_pay_tapped"
                ]
            ]
        )
        #expect(product.calls == 3)
    }

    @Test func `a try again waits five minutes at the most`() {
        let policy = SendPolicy()
        #expect((1...4).map(policy.retry) == [.seconds(1), .seconds(2), .seconds(4), .seconds(8)])
        #expect(policy.retry(after: 9) == .seconds(256))
        #expect(policy.retry(after: 10) == .seconds(300))
        #expect(policy.retry(after: 10_000) == .seconds(300))
    }

    /// A send that got through starts the waits over: the next failure is tried again after a second.
    @Test func `a send that gets through starts the waits over`() async throws {
        let product = FakeProduct(isOnline: false)
        let analytics = connector(product)
        for _ in 0..<policy.batch { analytics.track(.more) }
        try await until("the try again waits") { time.waits == [.seconds(1)] }
        product.isOnline = true
        time.advance(by: .seconds(1))
        try await until("the batch is there") { product.batches.count == 1 }
        product.isOnline = false
        for _ in 0..<policy.batch { analytics.track(.more) }
        try await until("another try again waits") { !time.waits.isEmpty }
        #expect(analytics.outcomes.last == .failed(policy.batch, retryIn: .seconds(1)))
    }

    /// One batch is on its way at a time: the next goes once the product has answered for the one before.
    @Test func `one batch is on its way at a time`() async throws {
        let product = SlowProduct()
        let analytics = connector(product)
        for _ in 0..<policy.batch * 2 { analytics.track(.more) }
        try await until("the first is on its way") { product.calls == 1 }
        try await settle()
        #expect(product.calls == 1, "a second batch went while the first was on its way")
        #expect(analytics.waitingEvents == policy.batch)
        product.answer()
        try await until("the second is on its way") { product.calls == 2 }
        product.answer()
        await analytics.flush()
    }

    /// A batch that went because it was full takes its timer along: what comes next waits from its own first event.
    @Test func `what comes after a full batch waits from its own first event`() async throws {
        let product = FakeProduct()
        let analytics = connector(product)
        for _ in 0..<policy.batch { analytics.track(.more) }
        try await until("the full batch is there") { product.batches.count == 1 }
        time.advance(by: policy.every / 2)
        analytics.track(.pay)
        try await until("the timer starts over") { time.waits == [policy.every] }
        time.advance(by: policy.every)
        try await until("the next is there") { product.batches.count == 2 }
        #expect(product.names.last == ["checkout_pay_tapped"])
    }

    /// What is tracked while a batch is on its way goes right after it, and takes its timer along as well.
    @Test func `no timer is left behind by what went with the batch before it`() async throws {
        let product = SlowProduct()
        let analytics = connector(product)
        for _ in 0..<policy.batch { analytics.track(.more) }
        try await until("the batch is on its way") { product.calls == 1 }
        analytics.track(.pay)
        try await until("a timer waits") { time.waits == [policy.every] }
        product.answer()
        try await until("what came after is on its way") { product.calls == 2 }
        product.answer()
        await analytics.flush()
        #expect(analytics.waitingEvents == 0)
        try await until("nothing wakes any more") { time.waits.isEmpty }
    }

    /// A flush does not wait for the try again: the app may not get another chance.
    @Test func `a flush does not wait for a try again`() async throws {
        let product = FakeProduct(isOnline: false)
        let analytics = connector(product)
        for _ in 0..<policy.batch { analytics.track(.more) }
        try await until("the try again waits") { time.waits == [.seconds(1)] }
        product.isOnline = true
        await analytics.flush()
        #expect(product.batches.count == 1)
        try await until("the try again is gone") { time.waits.isEmpty }
        time.advance(by: .seconds(3600))
        try await settle()
        #expect(product.calls == 2, "the try again sent once more")
    }

    /// Past what is kept the oldest event is dropped and told; the rest go in their order.
    @Test func `past what is kept the oldest event is dropped`() async throws {
        let product = FakeProduct(isOnline: false)
        let policy = SendPolicy(batch: 3, every: .seconds(30), capacity: 4)
        let analytics = connector(product, policy: policy)
        for second in 0..<6 {
            clock.now = start + TimeInterval(second)
            analytics.track(.more)
        }
        #expect(analytics.waitingEvents == policy.capacity, "more were kept than the policy keeps")
        try await until("the try again waits") { time.waits == [.seconds(1)] }
        let dropped = analytics.outcomes.compactMap { outcome -> Date? in
            guard case .overflowed(let event) = outcome else { return nil }
            return event.at
        }
        #expect(dropped == [start, start + 1])
        product.isOnline = true
        await analytics.flush()
        #expect(product.batches.joined().map(\.at) == [2, 3, 4, 5].map { start + $0 })
    }

    @Test func `consent taken back drops what waits and collects no more`() async throws {
        let product = FakeProduct()
        let analytics = connector(product)
        for _ in 0..<3 { analytics.track(.more) }
        try await until("the timer waits") { time.waits == [policy.every] }
        analytics.consent = .denied
        #expect(analytics.outcomes.last == .withdrawn(3))
        #expect(analytics.waitingEvents == 0)
        analytics.track(.pay)
        await analytics.flush()
        #expect(product.calls == 0)
        #expect(analytics.outcomes.last == .notCollected(.pay))
        try await until("the timer is gone") { time.waits.isEmpty }
    }

    /// A timer that was stopped does nothing any more: what comes after another yes waits its own time.
    @Test func `what comes after consent given again waits from its own first event`() async throws {
        let product = FakeProduct()
        let analytics = connector(product)
        analytics.track(.more)
        try await until("the timer waits") { time.waits == [policy.every] }
        time.advance(by: policy.every / 2)
        analytics.consent = .denied
        analytics.consent = .granted
        analytics.track(.pay)
        try await until("another timer waits, and it alone") { time.waits == [policy.every] }
        try await settle()
        #expect(product.calls == 0, "the timer that was stopped has sent")
        #expect(analytics.waitingEvents == 1)
    }

    /// A batch on its way when consent is taken back, which then fails, is dropped and not put back to wait.
    @Test func `a batch on its way when consent is taken back is not kept`() async throws {
        let product = SlowProduct()
        let analytics = connector(product)
        for _ in 0..<policy.batch { analytics.track(.more) }
        try await until("the batch is on its way") { product.calls == 1 }
        analytics.consent = .denied
        product.answer(URLError(.timedOut))
        try await until("the batch is dropped") { analytics.outcomes.last == .withdrawn(policy.batch) }
        #expect(analytics.waitingEvents == 0)
        try await settle()
        #expect(time.waits.isEmpty, "a batch the user took back is to be tried again")
        #expect(product.calls == 1)
    }

    /// A yes that comes before such a batch has failed is for what comes after it, and does not bring the batch back.
    @Test func `consent given again does not bring back a batch from before`() async throws {
        let product = SlowProduct()
        let analytics = connector(product)
        for _ in 0..<policy.batch { analytics.track(.more) }
        try await until("the batch is on its way") { product.calls == 1 }
        analytics.consent = .denied
        analytics.consent = .granted
        analytics.track(.pay)
        product.answer(URLError(.timedOut))
        try await until("what came after the yes is on its way") { product.calls == 2 }
        #expect(product.last.map(\.name) == ["checkout_pay_tapped"])
        product.answer()
        await analytics.flush()
        #expect(analytics.outcomes.contains(.withdrawn(policy.batch)))
        #expect(analytics.waitingEvents == 0)
    }

    /// A product's call that throws, whatever it throws, has not got there: its batch waits and is tried again.
    @Test func `a send that throws is one that failed`() async throws {
        struct OfTheProductsOwn: Error {}
        let product = SlowProduct()
        let analytics = connector(product)
        for _ in 0..<policy.batch { analytics.track(.more) }
        try await until("the batch is on its way") { product.calls == 1 }
        product.answer(OfTheProductsOwn())
        try await until("the try again waits") { time.waits == [.seconds(1)] }
        #expect(analytics.outcomes.last == .failed(policy.batch, retryIn: .seconds(1)))
        #expect(analytics.waitingEvents == policy.batch)
    }

    @Test func `each event is stamped with when it happened`() async throws {
        let product = FakeProduct()
        let analytics = connector(product)
        analytics.track(.more)
        clock.advance(by: 3)
        analytics.track(.pay)
        await analytics.flush()
        #expect(product.batches.map { $0.map(\.at) } == [[start, start + 3]])
    }

    /// The connector, with consent given unless told, waiting on the test's own time.
    private func connector(
        _ product: any Transport,
        policy: SendPolicy = policy,
        consent: Consent = .granted
    ) -> ProductAnalytics {
        let analytics = ProductAnalytics(
            plan: .checkout,
            transport: product,
            policy: policy,
            clock: clock.clock,
            time: time
        )
        analytics.consent = consent
        return analytics
    }
}

/// A product behind the connector: it keeps what it is sent, and fails while it is offline.
@MainActor
private final class FakeProduct: Transport {
    var isOnline: Bool
    private(set) var batches: [[ProductEvent]] = []
    private(set) var calls = 0

    init(isOnline: Bool = true) { self.isOnline = isOnline }

    /// The names of what each batch held.
    var names: [[String]] { batches.map { $0.map(\.name) } }

    func send(_ batch: [ProductEvent]) async throws {
        calls += 1
        guard isOnline else { throw URLError(.notConnectedToInternet) }
        batches.append(batch)
    }
}

/// A product that answers for a batch when the test says so.
@MainActor
private final class SlowProduct: Transport {
    private(set) var calls = 0
    /// The batch it was handed last.
    private(set) var last: [ProductEvent] = []
    private var asked: [CheckedContinuation<Void, any Error>] = []

    func send(_ batch: [ProductEvent]) async throws {
        try await withCheckedThrowingContinuation {
            asked.append($0)
            last = batch
            calls += 1
        }
    }

    /// Answers for the batch that is on its way: it got there, or did not.
    func answer(_ error: (any Error)? = nil) {
        let next = asked.removeFirst()
        if let error { next.resume(throwing: error) } else { next.resume() }
    }
}

extension ProductAnalytics {
    /// What it did, the latest last, without the places in the log.
    fileprivate var outcomes: [Outcome] { log.map(\.outcome) }
}

extension Outcome {
    fileprivate var isSent: Bool { if case .sent = self { true } else { false } }
}

extension PantrixUIEvent {
    fileprivate static let pay = checkout("Button", "pay", variant: "Solid")
    fileprivate static let more = checkout("IconButton", "more", variant: "text")
    fileprivate static let less = checkout("IconButton", "less", variant: "text")

    /// A press as a component of the checkout reports it.
    private static func checkout(_ component: String, _ key: String, variant: String) -> PantrixUIEvent {
        PantrixUIEvent(
            component: component,
            action: "click",
            testTag: "Checkout.\(component)_\(key)",
            screen: "Checkout",
            props: ["variant": variant]
        )
    }
}

private let policy = SendPolicy(batch: 5, every: .seconds(30), capacity: 50)

/// The 24th of October 2026, at nine in the morning.
private let start = Date(timeIntervalSince1970: 1_792_832_400)
