import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What a place shows while it has nothing to show: a list before its first item, a search that found nothing, a pane
/// that waits for a document. It says what the place is for and what to do there, and gives the way to do it.
///
/// - **Its parts.** An `icon` in a circle of the theme's neutral fill, a title in the `title` type, a `description`
///   under it in the `callout` type, and an `action` under them all: the app's own button, which the app tags and whose
///   press it hears. Only the title is needed.
/// - **A tile and a type.** `PantrixEmptyStateStyle`'s `iconShape` gives a tile in place of the circle; `titleRole`,
///   `titleWeight`, `descriptionRole` and `descriptionWeight` move the title's and the description's type to another
///   step of the theme's scale and another weight.
/// - **Its place.** It fills the width it is given and stands in the middle of it. In a wide room the title and the
///   description run no wider than the style's `maxTextWidth`, 360 points: a line that runs across a whole window is
///   not read.
/// - **Screen reader.** VoiceOver reads the title and the description as one, the action after them, as a button. The
///   icon is not read: the title says what it shows.
/// - **Measures.** The circle is 64 points, the icon 32 and the room around them all 24 (`PantrixEmptyStateStyle`).
/// - **Its own colours.** `PantrixEmptyStateColors` gives the colours of the circle, the icon, the title and the
///   description; what is not given stays the theme's.
/// - **Automation.** With `tagKey` the empty state is `EmptyState_<tagKey>`; the action's button carries its own tag.
enum EmptyStateSamples: DemoSamples {
    static let api = ["PantrixEmptyState", "PantrixEmptyStateStyle", "PantrixEmptyStateColors"]

    static let examples = [
        DemoExample("A list that is still empty") { EmptyStateListSample() },
        DemoExample("A search that found nothing") { EmptyStateSearchSample() },
        DemoExample("A page's state") { EmptyStatePageStateSample() },
        DemoExample("Inside a card, with its own style and colours") { EmptyStateInACardSample() }
    ]
}

/// A list that has nothing yet: the icon says what the list holds, the title what is not there, and the description
/// what will come there. A long description goes on to a second line at 360 points at the latest, and stays centred.
private struct EmptyStateListSample: View {
    var body: some View {
        PantrixEmptyState(
            String(localized: "Nothing opened yet"),
            description: String(
                localized: "Paste a document or open a file; it is kept here, the last one opened first."
            ),
            icon: .folder,
            tagKey: "recent"
        )
    }
}

/// A search that found nothing: the action takes the reader back to something to find. The button is the app's: the
/// empty state puts it under the description, and the app gives its tag and hears its press. Here clearing the filter
/// brings the orders back, and "Search again" shows the empty state again.
private struct EmptyStateSearchSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var query = String(localized: "red")

    var body: some View {
        if query.isEmpty {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                ForEach(["4821", "4822", "4823"], id: \.self) { number in
                    PantrixText(String(localized: "Order \(number)"))
                }
                PantrixButton(String(localized: "Search again"), variant: .text, tagKey: "search_again") {
                    query = String(localized: "red")
                }
            }
        } else {
            PantrixEmptyState(
                String(localized: "No orders match"),
                description: String(
                    localized: "\"\(query)\" is in no order. Try another word, or clear the filter."
                ),
                icon: .search,
                tagKey: "orders"
            ) {
                PantrixButton(String(localized: "Clear the filter"), variant: .outline, tagKey: "clear_filter") {
                    query = ""
                }
            }
        }
    }
}

/// A page's state: the card that stands in a dashboard's place while there is no key to collect by. The icon stands not
/// in a circle but, with `iconShape`, on a tile with the theme's `.medium` corners, in the warning's soft colour. The
/// title is set in a heavier weight, and the description smaller, in the theme's `footnote`.
private struct EmptyStatePageStateSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let warning = theme.colors.warning
        PantrixCard {
            PantrixEmptyState(
                String(localized: "This project has no active SDK key"),
                description: String(
                    localized: "Analytics are collected per key. Create a key in the project and add it to the app."
                ),
                icon: .warning,
                style: PantrixEmptyStateStyle(
                    iconShape: .medium,
                    titleWeight: .heavy,
                    descriptionRole: .footnote
                ),
                colors: PantrixEmptyStateColors(icon: warning.color, iconContainer: warning.container),
                tagKey: "no_key"
            ) {
                PantrixButton(String(localized: "Open project"), tagKey: "open_project") {}
            }
        }
    }
}

/// Inside a card, on the card's own fill: a smaller circle and less room (`PantrixEmptyStateStyle`), and the circle and
/// the icon in the app's own colour (`PantrixEmptyStateColors`). The second card has a title alone: neither a circle
/// nor a description is needed.
private struct EmptyStateInACardSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let own = theme.ownColor
        PantrixCard(variant: .filled) {
            PantrixEmptyState(
                String(localized: "No notifications"),
                description: String(localized: "Something new shows here when it comes."),
                icon: .inbox,
                style: PantrixEmptyStateStyle(iconSize: .large, iconContainerSize: 40, padding: 8, iconGap: 8),
                colors: PantrixEmptyStateColors(icon: own.onContainer, iconContainer: own.container),
                tagKey: "notifications"
            )
        }
        PantrixCard(variant: .filled) {
            PantrixEmptyState(
                String(localized: "No messages"),
                colors: PantrixEmptyStateColors(title: theme.colors.textSecondary),
                tagKey: "messages"
            )
        }
    }
}
