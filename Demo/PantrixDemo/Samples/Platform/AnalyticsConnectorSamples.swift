import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The class with which an app connects Pantrix's events to its analytics product: the connector given to
/// `PantrixTheme(analytics:)`. Under which name the events go, when they are sent, what happens while there is no
/// network and what is never in them are its decisions. The connector on this page is `ProductAnalytics`, whose code is
/// under the last two examples; the sample app in Samples/PantrixAnalytics puts one like it under a checkout screen.
///
/// - **Tracking plan.** `TrackingPlan` gives the product's names to the events told by a component's tag and action,
///   and says which values each of them carries.
/// - **Generic event.** Every event the plan does not name goes as one `ui_interaction`: with its component, its
///   action, its screen, its tag and Pantrix's own values. The keys the app gave its components do not go in.
/// - **Consent.** Until the user says yes, no event is collected; when consent is taken back, what waits is dropped.
/// - **Sending.** `track(_:)` puts the event in the queue and returns. The events go in batches, off the main actor:
///   when a batch is full, when its first event has waited long enough, or when the app calls `flush()`.
/// - **Offline.** The events wait; the send is tried again at ever longer intervals, and the events reach the product
///   in the order they happened. When the queue is full the oldest is dropped.
/// - **No text.** A text that was typed goes into no Pantrix event, nor into anything the connector sends.
enum AnalyticsConnectorSamples: DemoSamples {
    static let api = ["PantrixAnalytics"]

    static let examples = [
        DemoExample("Tracking plan") { AnalyticsConnectorPlanSample() },
        DemoExample("The generic event") { AnalyticsConnectorGenericEventSample() },
        DemoExample("Consent") { AnalyticsConnectorConsentSample() },
        DemoExample("Offline") { AnalyticsConnectorOfflineSample() }
    ]
}

/// The events the plan names. A press of the pay button becomes `checkout_pay_tapped` and carries only the button's
/// variant. A choice of shipping becomes `shipping_chosen` and carries the key of the shipping chosen: the plan says it
/// is no personal data. Make a choice or press the button: the events the product heard are written underneath, the
/// newest on top.
private struct AnalyticsConnectorPlanSample: View {
    @State private var product = PlanListener(
        plan: TrackingPlan([
            PlannedEvent(
                tag: pantrixTestTagOf("Button", tagKey: "pay", scope: "Checkout"),
                action: "click",
                name: "checkout_pay_tapped",
                keep: ["variant"]
            ),
            PlannedEvent(
                tag: pantrixTestTagOf("SegmentButton", tagKey: "shipping", scope: "Checkout"),
                action: "select",
                name: "shipping_chosen",
                notPersonal: ["segment"]
            )
        ])
    )

    var body: some View {
        PantrixTheme(analytics: product) {
            PantrixTestScope("Checkout") {
                ShippingChoice(tagKey: "shipping")
                PantrixButton(String(localized: "Pay"), tagKey: "pay") {}
            }
        }
        HeardEvents(events: product.heard)
    }
}

/// Every event the plan does not name goes as `ui_interaction`: with its component, its action, its screen, its tag and
/// Pantrix's own values, such as whether the switch is on. The plan is empty: the shipping choice's key does not go in,
/// as it is the app's key and may be personal data. The last button was given no `tagKey`: it has no tag, and its event
/// does not tell which button of the screen it was.
private struct AnalyticsConnectorGenericEventSample: View {
    @State private var product = PlanListener(plan: TrackingPlan([]))
    @State private var isGift = false

    var body: some View {
        PantrixTheme(analytics: product) {
            PantrixTestScope("Cart") {
                ShippingChoice(tagKey: "shipping")
                PantrixSwitchButton(checked: $isGift, label: String(localized: "Gift wrap"), tagKey: "gift")
                // lint:allow UntaggedControl: On purpose: the example shows an event that has no tag.
                PantrixButton(String(localized: "Back to shopping"), variant: .outline) {}
            }
        }
        HeardEvents(events: product.heard)
    }
}

/// Until the user says yes, the connector collects no event. Once they do, the events wait in the queue and go when
/// five of them wait, a minute after the first of them, or with "Send now". When consent is taken back, what waits is
/// dropped. Underneath is the connector's log, the newest on top.
private struct AnalyticsConnectorConsentSample: View {
    @State private var connector = ProductAnalytics(
        plan: TrackingPlan([]),
        transport: PageTransport(network: PageNetwork(isOn: true)),
        policy: SendPolicy(batch: 5, every: .seconds(60))
    )

    var body: some View {
        PantrixSwitchButton(checked: isAllowed, label: String(localized: "Allow analytics"), tagKey: "consent")
        PantrixTheme(analytics: connector) {
            PantrixButton(String(localized: "Like"), tagKey: "like") {}
        }
        PantrixButton(String(localized: "Send now"), variant: .outline, tagKey: "send_now") {
            Task { await connector.flush() }
        }
        ConnectorLog(connector: connector)
    }

    private var isAllowed: Binding<Bool> {
        Binding {
            connector.consent == .granted
        } set: { isAllowed in
            connector.consent = isAllowed ? .granted : .denied
        }
    }
}

/// The network is off as the example opens. Press the button a few times: a send is tried when three events wait,
/// fails, and is tried again after one, two, four and then every eight seconds. The queue keeps six events; when it is
/// full the oldest is dropped. Turn the network on: what waits goes at the next try, in the order it happened.
private struct AnalyticsConnectorOfflineSample: View {
    @State private var network: PageNetwork
    @State private var connector: ProductAnalytics

    init() {
        let network = PageNetwork(isOn: false)
        let connector = ProductAnalytics(
            plan: TrackingPlan([]),
            transport: PageTransport(network: network),
            policy: SendPolicy(batch: 3, every: .seconds(60), capacity: 6, longestRetry: .seconds(8)),
            consent: .granted
        )
        _network = State(initialValue: network)
        _connector = State(initialValue: connector)
    }

    var body: some View {
        PantrixSwitchButton(checked: $network.isOn, label: String(localized: "Network"), tagKey: "network")
        PantrixTheme(analytics: connector) {
            PantrixButton(String(localized: "Share"), tagKey: "share") {}
        }
        ConnectorLog(connector: connector)
    }
}

// MARK: - The plan

/// Which of the screen's events the analytics product hears under a name of its own, and which of their values go with
/// them: the app's tracking plan, written in one place.
private struct TrackingPlan {
    /// The values of Pantrix's events that are its own words and numbers, whatever the app. The keys an app gave its
    /// components are not here, as a table's `row` or a select's `option`: they may be personal data.
    private static let pantrixValues: Set = [
        "action", "block", "cell", "checked", "collapsed", "copied", "count", "destructive", "direction", "duration",
        "external", "folded", "format", "index", "level", "lines", "part", "rejected", "reselected", "revealed", "rows",
        "selected", "shown", "size", "state", "to", "tone", "variant", "via"
    ]

    private let events: [PlannedEvent]

    init(_ events: [PlannedEvent]) { self.events = events }

    /// What the product hears for an event of the screen, as it happened at a moment.
    func productEvent(of event: PantrixUIEvent, at moment: Date) -> ProductEvent {
        if let planned = events.first(where: { $0.tag == event.testTag && $0.action == event.action }) {
            let kept = planned.keep.union(planned.notPersonal)
            return ProductEvent(
                name: planned.name,
                properties: event.props.filter { kept.contains($0.key) },
                at: moment
            )
        }
        var properties = event.props.filter { Self.pantrixValues.contains($0.key) }
        properties["ui_component"] = event.component
        properties["ui_action"] = event.action
        properties["ui_screen"] = event.screen
        properties["ui_tag"] = event.testTag
        return ProductEvent(name: "ui_interaction", properties: properties, at: moment)
    }
}

/// One event of the plan.
private struct PlannedEvent {
    /// The tag of the component it is told by, as `pantrixTestTagOf` builds it: `Checkout.Button_pay`.
    let tag: String
    /// What the component reports: `click`.
    let action: String
    /// The product's name for it.
    let name: String
    /// The values of Pantrix's own it keeps, such as `variant`.
    var keep: Set<String> = []
    /// The app's own keys it keeps: the plan says that they are no personal data.
    var notPersonal: Set<String> = []
}

/// An event as the analytics product receives it.
private nonisolated struct ProductEvent: Sendable {
    let name: String
    let properties: [String: String]
    let at: Date
}

// MARK: - The connector

/// The app's connector between the screen's events and its analytics product: what `PantrixTheme(analytics:)` is given.
@Observable
private final class ProductAnalytics: PantrixAnalytics {
    private let plan: TrackingPlan
    private let transport: any Transport
    private let policy: SendPolicy
    private var waiting: [ProductEvent] = []
    /// One batch is on its way at a time, so that the events reach the product in their order.
    @ObservationIgnored private var isSending = false
    @ObservationIgnored private var failures = 0
    /// Sends what waits once the first of it has waited long enough.
    @ObservationIgnored private var timer: Task<Void, Never>?
    /// Tries again after a send that failed.
    @ObservationIgnored private var retry: Task<Void, Never>?

    /// What it did, the latest last: the last fifty.
    private(set) var log: [Outcome] = []

    /// What the user said of analytics. Anything but a yes drops what waits, and collects nothing more.
    var consent: Consent {
        didSet {
            guard consent != .granted, !waiting.isEmpty else { return }
            record(.withdrawn(count: waiting.count))
            waiting = []
            stopTimers()
        }
    }

    init(plan: TrackingPlan, transport: any Transport, policy: SendPolicy, consent: Consent = .unknown) {
        self.plan = plan
        self.transport = transport
        self.policy = policy
        self.consent = consent
    }

    /// How many events wait to be sent.
    var waitingCount: Int { waiting.count }

    func track(_ event: PantrixUIEvent) {
        guard consent == .granted else {
            record(.notCollected(event))
            return
        }
        if waiting.count >= policy.capacity { record(.overflowed(waiting.removeFirst())) }
        let product = plan.productEvent(of: event, at: .now)
        waiting.append(product)
        record(.waiting(product))
        if waiting.count < policy.batch { startTimer() } else if retry == nil { Task { await sendWhatWaits() } }
    }

    /// Sends what waits now: what an app calls as it goes into the background, where it may get no other chance.
    func flush() async { await sendWhatWaits() }

    /// Sends a batch after another, until nothing waits or a send fails.
    private func sendWhatWaits() async {
        guard !isSending else { return }
        isSending = true
        defer { isSending = false }
        while !waiting.isEmpty {
            stopTimers()
            let batch = Array(waiting.prefix(policy.batch))
            waiting.removeFirst(batch.count)
            do {
                try await transport.send(batch)
                failures = 0
                record(.sent(count: batch.count))
            } catch {
                return tryAgainLater(batch)
            }
        }
    }

    /// Puts a batch back before what waits, and tries again after a while that grows with each failure.
    private func tryAgainLater(_ batch: [ProductEvent]) {
        // The user may have taken their consent back while it was on its way.
        guard consent == .granted else { return record(.withdrawn(count: batch.count)) }
        waiting = batch + waiting
        while waiting.count > policy.capacity { record(.overflowed(waiting.removeFirst())) }
        failures += 1
        let wait = policy.retry(after: failures)
        record(.failed(count: batch.count, retryIn: wait))
        retry = Task { [weak self] in
            try? await Task.sleep(for: wait)
            guard !Task.isCancelled, let self else { return }
            retry = nil
            await sendWhatWaits()
        }
    }

    private func startTimer() {
        guard timer == nil, retry == nil else { return }
        timer = Task { [weak self, every = policy.every] in
            try? await Task.sleep(for: every)
            guard !Task.isCancelled, let self else { return }
            timer = nil
            await sendWhatWaits()
        }
    }

    private func stopTimers() {
        timer?.cancel()
        retry?.cancel()
        (timer, retry) = (nil, nil)
    }

    private func record(_ outcome: Outcome) { log = (log + [outcome]).suffix(50) }
}

/// What the user said of analytics.
private enum Consent {
    /// Not asked yet: nothing is collected.
    case unknown
    case granted
    case denied
}

/// When the connector sends, how many events it keeps while it cannot, and how long it waits after a failure.
private struct SendPolicy {
    /// How many events go in one send, and how many wait before they are sent.
    var batch = 20
    /// The longest an event waits before it is sent with what waits beside it.
    var every = Duration.seconds(30)
    /// How many events are kept while they cannot be sent.
    var capacity = 500
    var firstRetry = Duration.seconds(1)
    var longestRetry = Duration.seconds(300)

    /// The wait after some failures in a row: twice as long after each, and no longer than the longest.
    func retry(after failures: Int) -> Duration {
        (1..<max(failures, 1)).reduce(firstRetry) { wait, _ in min(wait * 2, longestRetry) }
    }
}

/// What hands a batch of events to the analytics product: the call of its SDK, or a request to its servers. It returns
/// once the batch is there; an error it throws keeps the batch to be sent again. It is called off the main actor.
private nonisolated protocol Transport: Sendable {
    func send(_ batch: [ProductEvent]) async throws
}

/// What the connector did, as its log shows it.
private enum Outcome {
    /// The user has not said yes.
    case notCollected(PantrixUIEvent)
    case waiting(ProductEvent)
    case sent(count: Int)
    case failed(count: Int, retryIn: Duration)
    /// The oldest was dropped: as many waited as are kept.
    case overflowed(ProductEvent)
    /// What waited was dropped: the user said no.
    case withdrawn(count: Int)
}

// MARK: - The page around it

/// A product that is this page: every batch reaches it while the page's network is on.
private nonisolated struct PageTransport: Transport {
    let network: PageNetwork

    func send(_ batch: [ProductEvent]) async throws {
        guard await network.isOn else { throw URLError(.notConnectedToInternet) }
    }
}

/// A network that is turned on and off by a switch.
@Observable
private final class PageNetwork {
    var isOn: Bool

    init(isOn: Bool) { self.isOn = isOn }
}

/// A product that hears each event at once: to look at what the plan makes of it.
@Observable
private final class PlanListener: PantrixAnalytics {
    private let plan: TrackingPlan
    /// What it heard, the newest first.
    private(set) var heard: [ProductEvent] = []

    init(plan: TrackingPlan) { self.plan = plan }

    func track(_ event: PantrixUIEvent) { heard.insert(plan.productEvent(of: event, at: .now), at: 0) }
}

/// The choice of shipping: its options' keys are `standard` and `express`.
private struct ShippingChoice: View {
    @State private var shipping = "standard"
    let tagKey: String

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: "standard", label: String(localized: "Standard"), tagKey: "standard"),
                PantrixSegmentOption(value: "express", label: String(localized: "Express"), tagKey: "express")
            ],
            selected: $shipping,
            tagKey: tagKey
        )
    }
}

/// The last five events the product heard, the newest on top: its name and what it carries.
private struct HeardEvents: View {
    @Environment(\.pantrixTheme) private var theme
    let events: [ProductEvent]

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            if events.isEmpty {
                PantrixText(String(localized: "The product has heard nothing yet"), style: theme.typography.footnote)
            }
            ForEach(Array(events.prefix(5).enumerated()), id: \.offset) { _, event in
                let properties = event.properties.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }
                PantrixText(
                    ([event.name] + (properties.isEmpty ? [] : [properties.joined(separator: ", ")]))
                        .joined(separator: " · "),
                    style: theme.typography.footnote,
                    color: theme.colors.textSecondary
                )
            }
        }
    }
}

/// The connector's log: how many events wait, and the last six things it did, the newest on top.
private struct ConnectorLog: View {
    @Environment(\.pantrixTheme) private var theme
    let connector: ProductAnalytics

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            PantrixText(String(localized: "Waiting: \(connector.waitingCount)"), style: theme.typography.footnote)
            ForEach(Array(connector.log.suffix(6).reversed().enumerated()), id: \.offset) { _, outcome in
                PantrixText(line(of: outcome), style: theme.typography.footnote, color: theme.colors.textSecondary)
            }
        }
    }

    private func line(of outcome: Outcome) -> String {
        switch outcome {
        case .notCollected(let event):
            String(localized: "not collected · \(event.component) \(event.action) · no consent")
        case .waiting(let event): String(localized: "waiting · \(event.name)")
        case .sent(let count): String(localized: "sent · events: \(count)")
        case .failed(let count, let wait):
            String(localized: "not sent · events: \(count) · again in \(Int(wait.components.seconds)) s")
        case .overflowed: String(localized: "dropped · the queue is full, the oldest")
        case .withdrawn(let count): String(localized: "dropped · events: \(count) · consent taken back")
        }
    }
}
