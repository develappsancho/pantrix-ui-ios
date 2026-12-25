import Foundation
import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing
import UIKit

@testable import PantrixAnalytics

/// The sample as a user meets it: what the checkout's components report reaches the product under the plan's names,
/// what is typed in the promo code goes nowhere, and the app, which keeps its tags out of the accessibility tree as a
/// release build does, still tells its components apart.
struct SampleScreenTests {
    @Test func `the checkout's presses reach the product by the plan's names`() async throws {
        let product = Product()
        let analytics = product.connector()
        let screen = try await HostedView {
            PantrixTestTheme(analytics: analytics) { SampleScreen(analytics: analytics, network: SampleNetwork()) }
        }
        try await screen.activate("Checkout.IconButton_more")
        try await screen.activate("Checkout.SegmentButton_shipping.Segment_express")
        let promo = try #require(screen.fields.first)
        let before = analytics.waitingEvents
        #expect(promo.becomeFirstResponder())
        // The focus is told once SwiftUI has heard of it.
        try await until("the focus is told") { analytics.waitingEvents > before }
        promo.insertText(promoCode)
        try await screen.settle { promo.text == promoCode }
        try await screen.activate("Checkout.Button_pay")
        try await screen.activate("Analytics.Button_send_now")
        try await until("the events are there") { !product.sent.isEmpty }
        let planned = product.sent.filter { $0.name != TrackingPlan.genericName }
        #expect(
            planned.map(\.name) == [
                "quantity_increased", "shipping_chosen", "promo_code_focused", "checkout_pay_tapped"
            ]
        )
        #expect(planned.map(\.properties) == [[:], ["segment": "express"], [:], ["variant": "Solid"]])
        let json = try Payload(events: product.sent).json()
        #expect(!json.contains(promoCode), "the promo code was sent: \(json)")
    }

    /// The app's theme keeps Pantrix's tags out of the tree, and its pay button still reaches the product as the
    /// plan's event: the tags its components know go with their events either way.
    @Test func `the app keeps its tags out of the tree and still names its events`() async throws {
        let product = Product()
        let analytics = product.connector()
        let screen = try await HostedView {
            PantrixTestTheme {
                SampleTheme(analytics: analytics) { SampleScreen(analytics: analytics, network: SampleNetwork()) }
            }
        }
        #expect(pantrixTags(in: screen.elements.map(\.tag)).isEmpty, "a component was tagged in the tree")
        try await screen.activate(button: "Pay €49")
        try await screen.activate(button: "Send now")
        try await until("the events are there") { !product.sent.isEmpty }
        #expect(product.sent.map(\.name).filter { $0 != TrackingPlan.genericName } == ["checkout_pay_tapped"])
    }
}

/// A product that takes whatever it is sent.
@MainActor
private final class Product: Transport {
    private(set) var sent: [ProductEvent] = []

    func send(_ batch: [ProductEvent]) async throws { sent += batch }

    /// A connector to it with consent given, which sends when it is told to and not before.
    func connector() -> ProductAnalytics {
        let analytics = ProductAnalytics(
            plan: .checkout,
            transport: self,
            policy: SendPolicy(batch: 50, every: .seconds(3600), capacity: 100),
            time: TestTime()
        )
        analytics.consent = .granted
        return analytics
    }
}

/// What is typed in the promo code: in nothing that is sent.
private let promoCode = "SPRING-4093"
