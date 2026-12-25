# Pantrix analytics sample

An app that connects Pantrix's UI events to an analytics product. Its one screen is a checkout, and beside it a panel
that shows what the product hears: the connector's log and the JSON of the last batch it sent.

Pantrix's components report what the user does as `PantrixUIEvent`s, to the `PantrixAnalytics` the theme is given.
What reaches a product, under which name, when and with what, is the app's decision. This sample makes those decisions
in one class, `ProductAnalytics`, and tests each of them. No analytics product is a dependency: a `Transport` hands the
batches over, and the sample's own, `LogTransport`, writes them out as the JSON a product's servers would receive.

## Running it

Open [`PantrixAnalytics.xcodeproj`](./PantrixAnalytics.xcodeproj) in Xcode and run its `PantrixAnalytics` scheme on a
simulator with iOS 18 or later. It takes the library from this repository, so there is nothing to download.

Turn on the analytics consent, change the order, type a promo code and pay: the log shows each event as the product
receives it, and the batch goes when five events wait, after ten seconds, or with "Send now". Turn the network off to
see a send fail and be tried again. In a wide window, an iPad's or a phone's on its side, the panel stands beside the
checkout; in a narrow one it stands under it.

The app has one language, English, and says its texts as they are. An app with more of them writes them as
`String(localized:)`; the tags and the product's names stay as they are in every language.

## The files

| File | What it decides |
| :--- | :--- |
| `TrackingPlan.swift` | Which events the product hears under a name of its own, and with which values; every other event is the generic `ui_interaction` |
| `CheckoutPlan.swift` | The checkout's plan: five events, each told by the tag of the component that reports it |
| `ProductAnalytics.swift` | Consent, the queue, batches, the timer, `flush()` and the try again |
| `SendPolicy.swift` | How many events go in a batch, how long one waits, how many are kept, how long a try again waits |
| `Transport.swift`, `LogTransport.swift` | What hands a batch to the product; the sample's own writes it as JSON, for a network that the panel's switch turns off |
| `ProductEvent.swift`, `Consent.swift`, `Outcome.swift` | An event as the product receives it, what the user said, and what the connector did with an event |
| `SampleScreen.swift`, `AnalyticsSampleApp.swift` | The checkout, the panel beside it, and the app that wires them to the connector |

## The decisions

- **Names.** A Pantrix event the plan names, by its component's automation tag and its action, goes under the plan's
  name with the values the plan keeps. Any other goes as `ui_interaction`, with the component, the action, the screen,
  the tag, and of its values only Pantrix's own words and numbers. A component without a `tagKey` has no tag, and no
  plan can name it: give one to what the product counts.
- **Personal data.** Text the user types is never in a Pantrix event. A key the app gave a component, such as a table's
  row, reaches the product only where the plan says it is no personal data. A plan that keeps such a key as if it were
  Pantrix's own stops the app where the plan is written.
- **Consent.** Nothing is collected until the user says yes. When they take it back, what waits is dropped, and so is a
  batch that is on its way and does not get there. A yes after that is for what comes after it.
- **When.** `track` stamps the event with the connector's clock, queues it and returns. A batch goes when it is full,
  when its first event has waited long enough, and when the app calls `flush()`. One batch is on its way at a time, and
  nothing wakes while nothing waits.
- **In the background.** The app flushes when its last window leaves the screen, and asks iOS for the time that takes.
  `flush()` returns once the events got there or a send failed, and the time is given back then.
- **Offline.** The events wait, the oldest dropped past what is kept. A send that failed is tried again after a second,
  then after twice as long each time, up to five minutes, and the events reach the product in the order they happened.
  The queue is in memory: when iOS ends the app, what waits in it is gone.
- **On which actor.** The queue is the main actor's, where the components report, so nothing about it is locked. The
  transport is called off it: `Transport.send` is `@concurrent`, and only a `ProductEvent`, a value, goes across.
- **Release builds.** The app is themed with `testTagPolicy: .off`: Pantrix puts no tags in the accessibility tree, and
  its components' events still carry their tags, so the plan still tells them apart.

## Your own product

Write a `Transport` of your own and give it to `ProductAnalytics` in `AnalyticsSampleApp`. It returns once the batch got
there and throws where it did not:

```swift
nonisolated struct ProductTransport: Transport {
    let address: URL  // https://analytics.example.com/events

    @concurrent func send(_ batch: [ProductEvent]) async throws {
        var request = URLRequest(url: address)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body = try Data(Payload(events: batch).json().utf8)
        let (_, response) = try await URLSession.shared.upload(for: request, from: body)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
    }
}
```

An SDK that keeps a queue of its own is handed each event at once, with `SendPolicy(batch: 1)`. The plan and the consent
stay here, and the batches, the tries and the background are the SDK's. Its own consent is set together with this one.

## Tests

Run them with `⌘U`, or from the repository's root:

```bash
xcodebuild test -project Samples/PantrixAnalytics/PantrixAnalytics.xcodeproj -scheme PantrixAnalytics \
  -destination "platform=iOS Simulator,name=iPhone 18 Pro Max"
```

`ProductAnalyticsTests` holds the connector's decisions, one to a test, on time that stands still until the test moves
it (`TestTime`); `TrackingPlanTests` holds the plan's, and `LogTransportTests` the JSON; `SampleScreenTests` presses the
checkout's components and checks what reaches the product, and that the promo code typed is in nothing that is sent.

The sample is not part of the package: an app that takes the library does not take it along.
