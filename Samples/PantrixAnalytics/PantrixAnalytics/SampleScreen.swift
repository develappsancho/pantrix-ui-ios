import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The sample's screen: a checkout, and beside it what its connector made of the events the checkout's components
/// reported. In a narrow window the two stand one under the other.
struct SampleScreen: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    /// Kept here and not in the checkout, which is another view once the window is turned or resized: the order stays.
    @State private var order = Order()
    /// The connector the screen's theme reports to: its log is shown here, and its consent is set here.
    let analytics: ProductAnalytics
    /// The network the connector sends to.
    let network: SampleNetwork

    var body: some View {
        parts
            .scrollDismissesKeyboard(.interactively)
            .background(theme.colors.surface)
    }

    @ViewBuilder
    private var parts: some View {
        let spacing = theme.spacing
        if window.isNarrow {
            ScrollView {
                VStack(alignment: .leading, spacing: spacing.xl) {
                    Checkout(order: $order)
                    WhatTheProductHears(analytics: analytics, network: network)
                }
                .padding(spacing.xl)
            }
        } else {
            // Half of the room at the sides is inside each part: a focus ring there is not cut by the scrolling.
            HStack(alignment: .top, spacing: 0) {
                ScrollView { Checkout(order: $order).padding(.vertical, spacing.xl).padding(.horizontal, spacing.md) }
                ScrollView {
                    WhatTheProductHears(analytics: analytics, network: network)
                        .padding(.vertical, spacing.xl)
                        .padding(.horizontal, spacing.md)
                }
            }
            .padding(.horizontal, spacing.md)
        }
    }
}

/// What is being bought: how many, how it is shipped, and a promo code, which this shop never looks at.
private struct Order {
    static let price = 49

    var quantity = 1
    var shipping = Shipping.standard
    var promoCode = ""

    var total: Int { quantity * Self.price + shipping.price }
}

/// How the product is shipped. The name is the segment's key, which goes with the plan's event: the product's reports
/// know it, so it stays when the label changes.
private enum Shipping: String, CaseIterable {
    case standard, express

    var price: Int { self == .express ? 9 : 0 }

    var label: String {
        switch self {
        case .standard: "Standard · free"
        case .express: "Express · €\(price)"
        }
    }
}

/// A checkout of one product: how many, how it is shipped, a promo code and the pay button.
private struct Checkout: View {
    @Environment(\.pantrixTheme) private var theme
    @Binding var order: Order

    var body: some View {
        PantrixTestScope(SampleScope.checkout) {
            VStack(alignment: .leading, spacing: theme.spacing.lg) {
                PantrixText("Checkout", style: theme.typography.headline, role: .heading(level: 1))
                PantrixCard(variant: .outlined) { product }
                PantrixSegmentButton(
                    options: Shipping.allCases.map {
                        PantrixSegmentOption(value: $0, label: $0.label, tagKey: $0.rawValue)
                    },
                    selected: $order.shipping,
                    accessibilityLabel: "Shipping",
                    tagKey: "shipping"
                )
                PantrixTextField(text: $order.promoCode, label: "Promo code", tagKey: "promo")
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                // It takes no money: the press is all the sample is about.
                PantrixButton("Pay €\(order.total)", fullWidth: true, tagKey: "pay") {}
            }
        }
    }

    private var product: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                PantrixText("Pantrix Starter Kit")
                PantrixText(
                    "€\(Order.price) each",
                    style: theme.typography.footnote,
                    color: theme.colors.textSecondary
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            PantrixIconButton(.minus, accessibilityLabel: "One fewer", tagKey: "less") { order.quantity -= 1 }
                .disabled(order.quantity == 1)
            PantrixText("\(order.quantity)")
                .accessibilityLabel("Quantity: \(order.quantity)")
                .padding(.horizontal, theme.spacing.sm)
            PantrixIconButton(.plus, accessibilityLabel: "One more", tagKey: "more") { order.quantity += 1 }
        }
    }
}

/// What the product hears: the user's consent, the sample's network, what waits to be sent and a button that sends it,
/// the connector's log, and the last batch that got to the product, as the JSON its servers receive.
private struct WhatTheProductHears: View {
    @Environment(\.pantrixTheme) private var theme
    @Bindable var analytics: ProductAnalytics
    @Bindable var network: SampleNetwork

    var body: some View {
        PantrixTestScope(SampleScope.panel) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                PantrixText("What the product hears", style: theme.typography.title, role: .heading(level: 2))
                PantrixSwitchButton(checked: $analytics.isAllowed, label: "Analytics consent", tagKey: "consent")
                PantrixSwitchButton(checked: $network.isOnline, label: "Network", tagKey: "network")
                HStack(spacing: theme.spacing.sm) {
                    PantrixText("\(analytics.waitingEvents) waiting")
                        .frame(maxWidth: .infinity, alignment: .leading)
                    PantrixButton("Send now", variant: .outline, tagKey: "send_now") {
                        Task { await analytics.flush() }
                    }
                }
                LogLines(analytics: analytics)
                if let payload = network.lastPayload { LastBatch(json: payload) }
            }
        }
    }
}

extension ProductAnalytics {
    /// The consent as a switch has it. One that is turned off is a no, and not a question that is still open.
    fileprivate var isAllowed: Bool {
        get { consent == .granted }
        set { consent = newValue ? .granted : .denied }
    }
}

/// The connector's log, the latest first.
private struct LogLines: View {
    @Environment(\.pantrixTheme) private var theme
    let analytics: ProductAnalytics

    var body: some View {
        ForEach(analytics.log.suffix(12).reversed()) { entry in
            PantrixText(entry.outcome.line, style: theme.typography.footnote)
        }
    }
}

/// The last batch that got to the product. A view of its own, so that the JSON is laid out again only when another
/// batch comes, and not with every line of the log.
private struct LastBatch: View {
    let json: String

    var body: some View {
        PantrixCodeBlock(laidOut, title: "Last batch sent", language: "json", tagKey: "payload")
    }

    /// The JSON on lines, as a person reads it.
    private var laidOut: String {
        guard let object = try? JSONSerialization.jsonObject(with: Data(json.utf8)),
            let data = try? JSONSerialization.data(
                withJSONObject: object,
                options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
            )
        else { return json }
        return String(decoding: data, as: UTF8.self)
    }
}

extension Outcome {
    /// The outcome in one line of the log.
    fileprivate var line: String {
        switch self {
        case .notCollected(let event): "not collected · \(event.component) \(event.action) · no consent"
        case .waiting(let event): "waiting · \(event.written)"
        case .sent(let batch): "sent · \(batch.count) \(batch.count == 1 ? "event" : "events")"
        case .failed(let count, let wait): "send failed · \(count) waiting · again in \(wait.written)"
        case .overflowed(let event): "dropped, the oldest of a full queue · \(event.name)"
        case .withdrawn(let count): "dropped · \(count) waiting · consent taken back"
        }
    }
}

extension ProductEvent {
    /// The event's name and what it tells, in an order that stays: a dictionary has none.
    fileprivate var written: String {
        guard !properties.isEmpty else { return name }
        let values = properties.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }
        return "\(name) {\(values.joined(separator: ", "))}"
    }
}

extension Duration {
    /// The wait as `4m 16s`.
    fileprivate var written: String { formatted(.units(allowed: [.minutes, .seconds], width: .narrow)) }
}
