import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The components' events: a press, a change, a menu that opened. An event is told by identity, not by content: which
/// component, what happened, the automation tag, the screen's name. A text typed or read does not go into the event;
/// something chosen goes in by the key the app gave it.
///
/// - **Event.** A `PantrixUIEvent` has a `component`, an `action`, a `testTag`, a `screen` and `props`, the values that
///   say more. A component given no `tagKey` has no tag, and `screen` is the `PantrixTestScope` it stands in.
/// - **Where it goes.** `PantrixTheme(analytics:)` is given an object of the app's that conforms to `PantrixAnalytics`,
///   and its `track(_:)` gets every event: for the app's analytics product, or for a log. A theme inside another tells
///   the outer one's; where no theme is given one, the events are dropped (`.noOp`).
/// - **One object, kept.** Make it a class and keep it, in a `@State` or in the app itself: a theme that is given
///   another one each time it is drawn draws everything inside it again.
/// - **The app's own event.** `theme.analytics` is the same place: the app sends its own event there too.
/// - **The app's keys.** A table's row, an option's value, a tree's node goes into the event by its key: the key must
///   not be personal data. What a component reports is said on its own page, under "Automation".
enum AnalyticsSamples: DemoSamples {
    static let api = ["PantrixAnalytics", "PantrixUIEvent", "PantrixThemeValues.analytics"]

    static let examples = [
        DemoExample("The components' events") { AnalyticsOfComponentsSample() },
        DemoExample("The app's own event") { AnalyticsOfTheAppSample() }
    ]
}

/// The components' events. The inner theme gives the events to a list: press the button and turn the switch, the last
/// events are written underneath, the newest on top. An event has the component's name, what happened and the
/// automation tag, and Pantrix's own values too, such as the button's variant and whether the switch was turned on.
private struct AnalyticsOfComponentsSample: View {
    @State private var events = EventList()
    @State private var notifies = true

    var body: some View {
        PantrixTheme(analytics: events) {
            PantrixButton(String(localized: "Save"), tagKey: "save") {}
            PantrixSwitchButton(checked: $notifies, label: String(localized: "Notifications"), tagKey: "notify")
        }
        EventLines(events: events.all)
    }
}

/// The app's own event. The share button reads the theme's event sink with `theme.analytics` and sends its own event
/// there: its component, what happened, its screen and some `props`. It goes to the same place as the components'
/// events: under it stands the event of the button itself.
private struct AnalyticsOfTheAppSample: View {
    @State private var events = EventList()

    var body: some View {
        PantrixTheme(analytics: events) { ShareButton() }
        EventLines(events: events.all)
    }
}

/// A button that sends an event of its own to the theme's sink.
private struct ShareButton: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixButton(String(localized: "Share the link"), variant: .outline, tagKey: "share") {
            theme.analytics.track(
                PantrixUIEvent(
                    component: "ShareSheet",
                    action: "share",
                    screen: "Product",
                    props: ["channel": "link"]
                )
            )
        }
    }
}

/// Keeps the events it is told, the newest first.
@Observable
private final class EventList: PantrixAnalytics {
    private(set) var all: [PantrixUIEvent] = []

    func track(_ event: PantrixUIEvent) { all.insert(event, at: 0) }
}

/// The last five events, the newest on top.
private struct EventLines: View {
    @Environment(\.pantrixTheme) private var theme
    let events: [PantrixUIEvent]

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            if events.isEmpty {
                PantrixText(String(localized: "No events yet"), style: theme.typography.footnote)
            }
            ForEach(Array(events.prefix(5).enumerated()), id: \.offset) { _, event in
                PantrixText(
                    line(of: event),
                    style: theme.typography.footnote,
                    color: theme.colors.textSecondary
                )
            }
        }
    }

    private func line(of event: PantrixUIEvent) -> String {
        let props = event.props.sorted { $0.key < $1.key }.map { "\($0.key)=\($0.value)" }
        let parts = [event.component, event.action, event.testTag ?? "-", event.screen].compactMap(\.self)
        return (parts + (props.isEmpty ? [] : [props.joined(separator: ", ")])).joined(separator: " · ")
    }
}
