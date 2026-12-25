import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Case study: a part that shows only in some windows. A plain `if` is enough to show and to hide. The one thing to
/// watch is state: a part inside an `if` leaves the screen's views when it is hidden, and its `@State` goes with it.
///
/// The question is how much room the window gives, and not which device the app runs on. The card of an example that
/// looks at the window has a window selector: "Narrow", "Medium", "Short" and "Wide" give that example a fixed window,
/// and "Real" the app's; on examples that look at the fold, "Book", "Table" and "Cover" too. That is how a wide window
/// is seen on a phone, a narrow one on an iPad, and a folding one on a device that does not fold, without touching the
/// window.
///
/// - **How much room does the window give?** `window.isNarrow`, `window.isShort`, `window.widthClass >= .expanded`. The
///   answer is the same on a phone and in an iPad window made as narrow: this is what "the phone's view" most often is.
/// - **Not which device.** An iPad's window can be as narrow as a phone's, and a folding iPhone's screen changes while
///   the app runs: a layout that asks for the device is wrong in both. Nor does it ask for a finger or a mouse: an
///   iPhone and an iPad are always touched, whatever else is attached, and the components keep a finger's room,
///   `theme.platform.minTouchTarget`.
/// - **Changing instead of hiding.** Where the same component is in both layouts, it is not hidden and called from
///   another place; the value it is given changes. A modifier is given a value that says it is off:
///   `.frame(maxWidth: isNarrow ? .infinity : nil)`.
/// - **The state of what is hidden.** Where the same content is called from two separate places, SwiftUI counts it as
///   two separate views: when the window changes class, one goes and the other starts from zero. Call it from one
///   place, and give what changes as a parameter.
/// - **Moving.** Where what the content stands in has to change, one under another in a narrow window and side by side
///   in a wide one, `AnyLayout` changes the arrangement and the content stays the same views, with what they remember.
/// - **State that has to stay.** What has to outlive a part that is hidden is held above the `if`, by the view that
///   shows and hides it, and is handed down as a binding.
/// - **A window of its own for a part.** `PantrixWindowFrame` gives a part of the screen another window: the way to set
///   up a preview or a test at a given size, and what the cards' window selector does too.
enum AdaptiveVisibilitySamples: DemoSamples {
    static let api = [
        "EnvironmentValues.pantrixWindow", "PantrixWindow", "PantrixWindow.isNarrow", "PantrixWindow.isShort",
        "PantrixWindowWidthClass", "PantrixWindowFrame"
    ]

    static let examples = [
        DemoExample("By window", windowed: true) { AdaptiveVisibilityByWindowSample() },
        DemoExample("The same component, a value that changes", windowed: true) {
            AdaptiveVisibilitySameComponentSample()
        },
        DemoExample("What happens to state when a part is hidden", windowed: true) {
            AdaptiveVisibilityStateSample()
        },
        DemoExample("The same content, another arrangement", windowed: true) {
            AdaptiveVisibilityMovedContentSample()
        },
        DemoExample("A window of its own for a part", windowed: true) { AdaptiveVisibilityOwnWindowSample() }
    ]
}

/// Parts that come and go with the room the window gives. `isNarrow` holds only in a narrow window, `!isNarrow` in
/// every window that is not narrow. The classes are in order: `widthClass >= .expanded` holds from a class on, a range
/// of them between two classes. `isShort` holds only in a short window. A hidden part is not among the screen's views:
/// it takes no room, and VoiceOver does not read it.
///
/// On a phone held upright only the "in a narrow window" line appears; on most phones turned on their side, the other
/// four do. In an iPad window of 1200 points or wider the "not narrow" and "From expanded on" lines remain.
///
/// The card's window selector gives this example a window of its own: "Narrow" is a fixed window of 360 × 800 points,
/// "Medium" one of 768 × 1024, "Short" one of 880 × 400 and "Wide" one of 1280 × 800; "Real" is the app's. The line
/// under it says which window the example is looking at right now. "Medium" is a tablet held upright and is `medium`:
/// the "not narrow" and "in medium and expanded" lines appear. "Short" is a phone on its side, `expanded` at 880 points
/// and short at 400 points: all four lines but the "in a narrow window" one appear.
private struct AdaptiveVisibilityByWindowSample: View {
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        // Only in a narrow window: a phone held upright and every narrowed window.
        if window.isNarrow {
            PantrixText(
                String(localized: "Only in a narrow window: the \"Add to cart\" bar at the bottom of the page"),
                tagKey: "narrow_only"
            )
        }
        // In every window that is not narrow: a phone on its side, a tablet.
        if !window.isNarrow {
            PantrixText(
                String(localized: "In a window that is not narrow: the action is the button in the header"),
                tagKey: "not_narrow"
            )
        }
        // From a given class on: the classes are in order, so they can be compared.
        if window.widthClass >= .expanded {
            PantrixText(
                String(localized: "From expanded on: the detail pane beside the list"),
                tagKey: "from_expanded"
            )
        }
        // Between two classes: a range.
        if (PantrixWindowWidthClass.medium ... .expanded).contains(window.widthClass) {
            PantrixText(
                String(localized: "Only in medium and expanded: the labelled rail"),
                tagKey: "medium_to_expanded"
            )
        }
        // Only in a short window: a phone on its side.
        if window.isShort {
            PantrixText(String(localized: "Only in a short window: the smaller top bar"), tagKey: "short_only")
        }
    }
}

/// A single component that is not hidden but changes with the window: the button fills the row in a narrow window and
/// keeps its own width in a wide one. The component is the same call; only the value it is given changes, here
/// `fullWidth`. A modifier is turned off by a value in the same way: `.frame(maxWidth: isNarrow ? .infinity : nil)`.
///
/// Try "Narrow" and "Wide" in the card's window selector, or turn the phone: the button stays where it is and its width
/// changes.
private struct AdaptiveVisibilitySameComponentSample: View {
    @Environment(\.pantrixWindow.isNarrow) private var isNarrow

    var body: some View {
        PantrixButton(String(localized: "Continue"), fullWidth: isNarrow, tagKey: "continue") {}
    }
}

/// Two counters, the same job, written two ways. The first is called from two separate places, one for a narrow window
/// and one for a wide one: SwiftUI counts them as two separate views, and when the window changes class one goes and
/// the other starts from zero. The second is called from a single place and only its label changes: its count stays.
///
/// Pick "Narrow" in the card's window selector and increase both, then pick "Wide": the one called from two places goes
/// back to zero, and the other stays. For an extra, such as a hint or a banner, that is no problem; content that is in
/// both layouts is called from one place.
///
/// The counter remembers its count with `@State`, which lives as long as the view keeps its place. A count that has to
/// stay when its view goes is held above the `if`, in the `@State` of the view that shows and hides it, and is handed
/// down as a binding.
private struct AdaptiveVisibilityStateSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow.isNarrow) private var isNarrow

    var body: some View {
        // Counters that do not fit side by side go onto the next line: their labels change length with the window.
        FlowRow(spacing: theme.spacing.md) {
            // WRONG: the same content from two separate places. The count goes back to zero when the class changes.
            if isNarrow {
                PressCounter(label: String(localized: "From two places (narrow)"), tagKey: "two_sites")
            } else {
                PressCounter(label: String(localized: "From two places (wide)"), tagKey: "two_sites")
            }
            // RIGHT: from one place; the label that changes is a parameter. The count is kept.
            PressCounter(
                label: isNarrow
                    ? String(localized: "From one place (narrow)") : String(localized: "From one place (wide)"),
                tagKey: "one_site"
            )
        }
    }
}

/// A counter that goes up as it is pressed. It remembers its count itself: called from another place, it starts from
/// zero.
private struct PressCounter: View {
    @State private var count = 0
    let label: String
    let tagKey: String

    var body: some View {
        PantrixButton("\(label): \(count)", variant: .outline, tagKey: tagKey) { count += 1 }
    }
}

/// The same content in another arrangement: one under another in a narrow window, side by side in a wide one. A
/// `VStack` in one branch of an `if` and an `HStack` in the other are two separate places: content that passed from one
/// to the other would drop what it remembers. `AnyLayout` changes the arrangement around the content: the counters are
/// the same views in both, and keep their counts. It is for when a single call is not enough, that is, when what the
/// content stands in has to change.
///
/// Pick "Narrow" in the card's window selector and increase the counters, then pick "Wide": the arrangement changes,
/// the counts stay.
private struct AdaptiveVisibilityMovedContentSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow.isNarrow) private var isNarrow

    var body: some View {
        let arrangement =
            isNarrow
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: theme.spacing.sm))
            : AnyLayout(HStackLayout(spacing: theme.spacing.md))
        arrangement {
            PressCounter(label: String(localized: "Moved A"), tagKey: "moved_a")
            PressCounter(label: String(localized: "Moved B"), tagKey: "moved_b")
        }
    }
}

/// What the cards' window selector does, in its plainest form: `PantrixWindowFrame` gives a part of the screen another
/// window. Every view inside it that reads `\.pantrixWindow` asks that window. A fixed window is made with
/// `PantrixWindow(size:breakpoints:)` and is classed by the breakpoints of the window around: where a product has given
/// the theme breakpoints of its own, it follows them too.
///
/// The first line shows the window the example sees: the app's, or the one the card's selector has given it. Each of
/// the two parts under it is given a fixed window: one always picks the narrow layout and the other always the wide
/// one, whatever the window around them. Try "Narrow" and "Wide" in the card's window selector: the first line changes,
/// the two under it do not. The same technique is also used to set up a preview or a test at a given size.
///
/// The frame tells its content of a window and does not size it: an example of a whole screen is given its width and
/// height beside it, with `.frame(width:height:)`.
private struct AdaptiveVisibilityOwnWindowSample: View {
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        let widthClass = "\(window.widthClass)"
        PantrixText(String(localized: "The window the example sees: \(widthClass)"), tagKey: "theme_window")
        // Two fixed windows, classed by the breakpoints of the one around.
        PantrixWindowFrame(fixed(width: 360)) { PartInItsWindow(tagKey: "narrow_part") }
        PantrixWindowFrame(fixed(width: 1280)) { PartInItsWindow(tagKey: "wide_part") }
    }

    private func fixed(width: CGFloat) -> PantrixWindow {
        PantrixWindow(size: CGSize(width: width, height: 800), breakpoints: window.breakpoints)
    }
}

/// A part of a screen that lays itself out by the window it is told it is in.
private struct PartInItsWindow: View {
    @Environment(\.pantrixWindow) private var window
    let tagKey: String

    var body: some View {
        let size = "\(Int(window.size.width)) × \(Int(window.size.height))"
        let widthClass = "\(window.widthClass)"
        let layout = window.byWidth(
            compact: String(localized: "narrow layout"),
            expanded: String(localized: "wide layout")
        )
        PantrixText(String(localized: "A part given \(size) points: \(widthClass), \(layout)"), tagKey: tagKey)
    }
}
