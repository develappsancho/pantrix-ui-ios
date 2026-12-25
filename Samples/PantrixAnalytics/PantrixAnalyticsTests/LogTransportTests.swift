import Foundation
import Testing

@testable import PantrixAnalytics

/// What the sample sends in a product's place.
struct LogTransportTests {
    /// The panel shows the batch as the product's servers receive it, and nothing gets there without a network.
    @Test func `the sample's network takes a batch as JSON, and none while it is off`() async throws {
        let network = SampleNetwork()
        let transport = LogTransport(network: network)
        let at = Date(timeIntervalSince1970: 1_792_832_400.25)
        let event = ProductEvent(name: "checkout_pay_tapped", properties: ["variant": "Solid"], at: at)
        network.isOnline = false
        await #expect(throws: URLError.self) { try await transport.send([event]) }
        #expect(network.lastPayload == nil)
        network.isOnline = true
        try await transport.send([event])
        #expect(
            network.lastPayload == """
                {"events":[{"at":"2026-10-24T09:00:00.250Z","name":"checkout_pay_tapped",\
                "properties":{"variant":"Solid"}}]}
                """
        )
    }
}
