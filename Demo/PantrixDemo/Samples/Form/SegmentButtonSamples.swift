import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A few options side by side in one control, one of them selected. It is a radio group drawn as one control, and a
/// choice changes the screen around it at once: a list's order, a chart's span, a map's layer.
///
/// It is for two to five options of a word or two. For more options, or longer ones, a radio group is used; for actions
/// rather than a choice, buttons. The control selects nothing by itself: whichever value the `selected` binding holds
/// is the one selected; a press and the arrow keys write the wanted value there.
///
/// - **The sliding pill.** The pill slides under the segment that is selected, and that segment's label is written in
///   the `primary` colour. Pressing the selected segment again does nothing.
/// - **Width.** `fullWidth` (the default) spans the control across the width it is given and gives the segments equal
///   shares: the segments stay where they are whatever their labels say in another language. `fullWidth: false` makes
///   each segment as wide as its label.
/// - **Icons.** `PantrixSegmentOption(icon:)` puts an icon before the label, in the label's colour; VoiceOver passes
///   over it.
/// - **Slots.** `leading` puts a piece of the app's own in place of the icon, and `trailing` after the label: a count,
///   a coloured dot. Both take the label's colour and type, and VoiceOver reads what is written in them with the label.
/// - **A segment that cannot be selected.** `PantrixSegmentOption(enabled: false)` disables a single segment: a press
///   on it does nothing and the arrow keys skip it. `.disabled(true)` on the control disables them all; the pill stays
///   where it is and the selection can still be read.
/// - **With none selected.** If `selected` is not the value of any option, and nil is such a value, no segment is
///   selected and no pill is drawn.
/// - **Keyboard.** With Full Keyboard Access, while a segment has the focus the arrow keys select the next or the
///   previous one, go round from the last to the first and skip one that cannot be selected; in a right-to-left layout
///   the directions swap.
/// - **VoiceOver.** It is read as a group of buttons: each segment is named by its label, and one of them is selected.
///   `accessibilityLabel` is the group's name.
/// - **Its own colours and style.** `PantrixSegmentButtonColors` gives the colour of the track, of the pill, and of the
///   selected and the unselected labels; `PantrixSegmentButtonStyle` gives the track's shape, its height and its
///   paddings. `labelStyle` changes the labels' type; their colours come from the segment's state.
/// - **Size.** The track is a rectangle with medium rounded corners, 32 points tall, and the 44 points a finger needs
///   are reserved around it. When Dynamic Type makes the text larger, a label taller than the track makes the track
///   taller too.
enum SegmentButtonSamples: DemoSamples {
    static let api = [
        "PantrixSegmentButton", "PantrixSegmentOption", "PantrixSegmentButtonStyle", "PantrixSegmentButtonColors"
    ]

    static let examples = [
        DemoExample("Segments that share the width equally") { SegmentButtonFullWidthSample() },
        DemoExample("As wide as its labels") { SegmentButtonAsWideAsItsLabelsSample() },
        DemoExample("Icons and a segment that cannot be selected") { SegmentButtonIconsSample() },
        DemoExample("Counts and coloured dots") { SegmentButtonSlotsSample() },
        DemoExample("With none selected") { SegmentButtonNothingSelectedSample() },
        DemoExample("Its own colours") { SegmentButtonOwnColorsSample() },
        DemoExample("Disabled") { SegmentButtonDisabledSample() },
        DemoExample("Style") { SegmentButtonOwnStyleSample() },
        DemoExample("In a type of its own") { SegmentButtonOwnLabelStyleSample() }
    ]
}

/// At its plainest: the options and a binding to the selected value. The control spans the width it is given and the
/// three segments share it equally (`fullWidth`, the default). The choice is applied at once: the line under the
/// control changes with what is chosen.
///
/// The pill slides under the segment that is selected, and that segment's label is written in the `primary` colour.
/// With Full Keyboard Access the arrow keys move the selection to the next segment or to the previous one.
private struct SegmentButtonFullWidthSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var sort = Sort.newest

    var body: some View {
        PantrixSegmentButton(options: Sort.options, selected: $sort, tagKey: "sort")
            .frame(maxWidth: 480)
        PantrixText(
            String(localized: "Sort order: \(sort.name)"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary,
            tagKey: "sort_result"
        )
    }
}

/// How a list is sorted. Its key for tests is the same in every language, and its name is not.
private enum Sort: String, CaseIterable {
    case newest, cheapest, nearest

    var name: String {
        switch self {
        case .newest: String(localized: "Newest")
        case .cheapest: String(localized: "Cheapest")
        case .nearest: String(localized: "Nearest")
        }
    }

    static var options: [PantrixSegmentOption<Sort>] {
        allCases.map { PantrixSegmentOption(value: $0, label: $0.name, tagKey: $0.rawValue) }
    }
}

/// `fullWidth: false` makes each segment as wide as its label: in a toolbar or beside a heading the control takes only
/// the room it needs. If there is not room for them all, the short labels stay whole and the long ones share what is
/// left.
///
/// Both controls are like this: a time span with four options and a choice of platform with three.
private struct SegmentButtonAsWideAsItsLabelsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var span = Span.week
    @State private var platform = "web"

    var body: some View {
        PantrixSegmentButton(options: Span.options, selected: $span, fullWidth: false, tagKey: "span")
        PantrixText(
            String(localized: "Showing: the last \(span.name.lowercased())"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary,
            tagKey: "span_result"
        )
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: "android", label: "Android", tagKey: "android"),
                PantrixSegmentOption(value: "ios", label: "iOS", tagKey: "ios"),
                PantrixSegmentOption(value: "web", label: "Web", tagKey: "web")
            ],
            selected: $platform,
            fullWidth: false,
            tagKey: "platform"
        )
    }
}

/// The span of time a page shows.
private enum Span: String, CaseIterable {
    case day, week, month, year

    var name: String {
        switch self {
        case .day: String(localized: "Day")
        case .week: String(localized: "Week")
        case .month: String(localized: "Month")
        case .year: String(localized: "Year")
        }
    }

    static var options: [PantrixSegmentOption<Span>] {
        allCases.map { PantrixSegmentOption(value: $0, label: $0.name, tagKey: $0.rawValue) }
    }
}

/// `PantrixSegmentOption(icon:)` puts an icon before the label: the icon is in the label's colour, and VoiceOver passes
/// over it.
///
/// "Folders" is not open yet (`enabled: false`): it is written in the disabled colour, a press on it does nothing and
/// the arrow keys skip it.
///
/// `accessibilityLabel` is the group's name: before the segments VoiceOver says "View", what the choice is of.
private struct SegmentButtonIconsSample: View {
    @State private var view = "list"

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: "list", label: String(localized: "List"), icon: .menu, tagKey: "list"),
                PantrixSegmentOption(
                    value: "search",
                    label: String(localized: "Search"),
                    icon: .search,
                    tagKey: "search"
                ),
                PantrixSegmentOption(
                    value: "folders",
                    label: String(localized: "Folders"),
                    icon: .folder,
                    enabled: false,
                    tagKey: "folders"
                )
            ],
            selected: $view,
            accessibilityLabel: String(localized: "View"),
            tagKey: "view"
        )
        .frame(maxWidth: 480)
    }
}

/// An option's two slots put a piece of the app's own on either side of the label: `leading` before it, in place of the
/// icon and no larger than one; `trailing` after it. Both are given the label's colour of the segment's state and its
/// type: the counts here are in the primary colour on the chosen segment and quiet on the others. A slot may choose its
/// own colour: each status group's dot is in its own.
///
/// VoiceOver reads the count after the label: "4xx, 30". Four labels with their counts are as much as an iPhone's card
/// has room for: `PantrixSegmentButtonStyle(segmentPadding:)` leaves less room on each side of them than the theme
/// does.
private struct SegmentButtonSlotsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var status = "all"

    private var options: [PantrixSegmentOption<String>] {
        let all = PantrixSegmentOption(
            value: "all",
            label: String(localized: "All"),
            tagKey: "all",
            trailing: { PantrixText(theme.strings.number(214)) }
        )
        return [all]
            + groups.map { group in
                PantrixSegmentOption(value: group.key, label: group.key, tagKey: group.key) {
                    Circle().fill(group.dot).frame(width: 8, height: 8)
                } trailing: {
                    PantrixText(theme.strings.number(group.count))
                }
            }
    }

    /// The groups of status codes: what went well in green, a client's errors in yellow and a server's in red.
    private var groups: [(key: String, count: Int, dot: Color)] {
        let colors = theme.colors
        return [
            ("2xx", 180, colors.success.color), ("4xx", 30, colors.warning.color), ("5xx", 4, colors.danger.color)
        ]
    }

    var body: some View {
        PantrixSegmentButton(
            options: options,
            selected: $status,
            fullWidth: false,
            style: PantrixSegmentButtonStyle(segmentPadding: 8),
            accessibilityLabel: String(localized: "Status codes"),
            tagKey: "status"
        )
    }
}

/// If `selected` is not the value of any option, no segment is selected and no pill is drawn; nil is such a value too.
/// It is used where an answer must not be chosen in advance.
///
/// Press one: the pill appears there. From then on the selection slides between the two segments; the control does not
/// clear the selection by itself.
private struct SegmentButtonNothingSelectedSample: View {
    @State private var isHelpful: Bool?

    var body: some View {
        PantrixText(
            isHelpful == nil ? String(localized: "Was this page helpful?") : String(localized: "Your answer was saved")
        )
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: true, label: String(localized: "Yes"), tagKey: "yes"),
                PantrixSegmentOption(value: false, label: String(localized: "No"), tagKey: "no")
            ],
            selected: $isHelpful,
            fullWidth: false,
            tagKey: "helpful"
        )
    }
}

/// `colors` changes only the fields that are given: here the pill is in the app's own purple (`pill`), and the label on
/// it in the colour that reads on that purple (`selectedContent`); the track and the unselected labels stay in the
/// theme's colour.
///
/// The app's purple is in none of the theme's roles: the colour that reads on such a pill is the caller's to give too.
/// A disabled control's track and a segment that cannot be selected are drawn in the theme's colours, even when colours
/// are given.
private struct SegmentButtonOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var span = Span.week

    var body: some View {
        let own = theme.ownColor
        PantrixSegmentButton(
            options: Span.options,
            selected: $span,
            colors: PantrixSegmentButtonColors(pill: own.color, selectedContent: own.onColor),
            tagKey: "span_own"
        )
        .frame(maxWidth: 480)
    }
}

/// `.disabled(true)` disables every segment: the track and the labels are drawn in the disabled colours, and the
/// control takes no press and no focus. The pill stays where it is: which option is selected can still be read.
///
/// This control's options are the same as those of the first example. The segments are named inside the control's test
/// tag, so they do not clash: the one there is `SegmentButton_sort.Segment_newest`, and the one here
/// `SegmentButton_locked.Segment_newest`.
private struct SegmentButtonDisabledSample: View {
    var body: some View {
        PantrixSegmentButton(options: Sort.options, selected: .constant(.newest), tagKey: "locked")
            .disabled(true)
            .frame(maxWidth: 480)
    }
}

/// `style` changes the geometry of a single control: the track's shape (`shape`) and its height (`height`), the room
/// between the track's edge and the pill (`trackPadding`), and the room on each side of a label (`segmentPadding`).
/// Only the fields that are given change; the rest comes from the theme's style.
///
/// The pill has no shape of its own: it is the track's shape, with each corner made smaller by `trackPadding`. That way
/// the corners of the two curve around the same centre.
private struct SegmentButtonOwnStyleSample: View {
    @State private var size = "m"

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: "s", label: String(localized: "Small"), tagKey: "s"),
                PantrixSegmentOption(value: "m", label: String(localized: "Medium"), tagKey: "m"),
                PantrixSegmentOption(value: "l", label: String(localized: "Large"), tagKey: "l")
            ],
            selected: $size,
            fullWidth: false,
            style: PantrixSegmentButtonStyle(shape: .small, height: 48, trackPadding: 6, segmentPadding: 20),
            tagKey: "size"
        )
    }
}

/// In a narrow column, in a type of its own: three options fit in the theme's `footnote` type (`labelStyle`). The
/// colour is the segment's: the chosen one's the primary colour, the others' quieter.
private struct SegmentButtonOwnLabelStyleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var mode = "auto"

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: "light", label: String(localized: "Light"), tagKey: "light"),
                PantrixSegmentOption(value: "dark", label: String(localized: "Dark"), tagKey: "dark"),
                PantrixSegmentOption(value: "auto", label: String(localized: "System"), tagKey: "auto")
            ],
            selected: $mode,
            labelStyle: theme.typography.footnote,
            tagKey: "mode"
        )
        .frame(maxWidth: 220)
    }
}
