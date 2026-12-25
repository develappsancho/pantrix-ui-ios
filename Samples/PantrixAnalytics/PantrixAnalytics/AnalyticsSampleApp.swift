import PantrixFoundation
import SwiftUI
import UIKit

/// The sample's app: `SampleScreen` in a Pantrix theme whose analytics is a `ProductAnalytics` with the checkout's
/// plan.
///
/// The connector is the app's and not a window's: two windows on an iPad report to one queue. What waits is sent when
/// the last of them leaves the screen, where there may be no other chance.
@main
struct AnalyticsSampleApp: App {
    /// The app's phase, which is in the background once every window is.
    @Environment(\.scenePhase) private var phase
    @State private var network: SampleNetwork
    @State private var analytics: ProductAnalytics

    init() {
        let network = SampleNetwork()
        _network = State(initialValue: network)
        _analytics = State(
            initialValue: ProductAnalytics(
                plan: .checkout,
                transport: LogTransport(network: network),
                policy: .sample
            )
        )
    }

    var body: some Scene {
        WindowGroup {
            SampleTheme(analytics: analytics) { SampleScreen(analytics: analytics, network: network) }
        }
        .onChange(of: phase) { if phase == .background { flushInTheBackground() } }
    }

    /// Sends what waits in the time iOS gives an app that has left the screen. Not asked for, the time is over within
    /// seconds, a request still on its way or not.
    private func flushInTheBackground() {
        let time = BackgroundTime("Send the analytics")
        Task {
            await analytics.flush()
            time.end()
        }
    }
}

/// The sample's theme: Pantrix's, reporting to the connector, and keeping its tags out of the accessibility tree as a
/// release build does. The plan still tells the components apart by them: their events carry them either way.
struct SampleTheme<Content: View>: View {
    let analytics: ProductAnalytics
    @ViewBuilder let content: Content

    var body: some View {
        PantrixTheme(testTagPolicy: .off, analytics: analytics) { content }
    }
}

/// The time an app asks iOS for to finish something in the background. It is given back once, when the work is done or
/// when iOS wants it back: an app that keeps it is stopped.
private final class BackgroundTime {
    private var id = UIBackgroundTaskIdentifier.invalid

    init(_ name: String) {
        id = UIApplication.shared.beginBackgroundTask(withName: name) { [weak self] in self?.end() }
    }

    func end() {
        guard id != .invalid else { return }
        UIApplication.shared.endBackgroundTask(id)
        id = .invalid
    }
}
