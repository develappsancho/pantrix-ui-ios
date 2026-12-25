import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A range of time that can move with the clock: a dashboard is filtered by it, and "the last 15 minutes" is still the
/// last 15 minutes at the next refresh. Elastic UI's `EuiSuperDatePicker`, built again on Pantrix.
///
/// - **Field.** The quick menu's calendar at the start, the range's name in the middle ("Last 15 minutes", "Today"),
///   Refresh beside it. A press on the name shows the two ends (start → end) and opens the start's panel. A range with
///   no name shows its two ends straight away.
/// - **Quick menu.** The last or the next amount of a unit, ‹ and › that move the range by its own length, the ranges
///   `commonlyUsed` offers by name (by default Elastic UI's eight) and those `recentlyUsed` holds. A choice there is
///   handed over at once.
/// - **An end.** Three tabs: Absolute (a calendar, the times by the half hour and a moment to type), Relative (an
///   amount, a unit, the moment it falls on, rounding to the unit), Now. Moving to Absolute or to Relative makes the
///   end what that tab shows. Apply at the end of the moment's field takes the edit and closes the panel; Now's button
///   makes the end now and does the same.
/// - **An edit that waits.** The field is painted in the success colour, a mark appears at its end and the button
///   beside it says Update. An end before the start paints the field in the danger colour and Update takes nothing.
///   With `updateButton: .none` each edit is handed over at once.
/// - **One press.** With a popover open, a press on the other end, on Update or anywhere else on the page closes it and
///   does what it presses, as in Elastic UI. A press on the open end's button closes its panel.
/// - **Popover, sheet or dialog.** `presentation` says what each panel opens in. The default is a sheet in a narrow
///   window and a popover in a wider one. The panels have no title over them.
/// - **Close-set panels.** As Elastic UI's: an end's panel is as wide as its calendar and the times beside it, the
///   quick menu 400 points; the fields, tabs and buttons in them are 8 points lower than a form's.
/// - **Auto refresh.** `autoRefresh` and `onAutoRefreshChange`: "Refresh every" in the quick menu, and how often at the
///   field's end; `minAutoRefresh` the shortest. Each turn waits for `onRefresh`, and one that fails stops the refresh.
/// - **Time window.** `timeWindowButtons`: ‹ and › move the range by its length, and zoom out, and zoom in where asked
///   for, widen and narrow it by `zoomFactor`.
/// - **The field's layout.** `layout`: the range, the quick menu's button alone, or auto refresh alone.
/// - **The quick menu's parts.** `customQuickPanels` for panels of its own, `quickMenu` for an order of its own.
/// - **Time zone and disabled words.** `utcOffset` is the moments' difference, `timeZoneName` the name in the panels;
///   `disabledText` the words of a picker that takes no choice.
/// - **VoiceOver.** Each end is a button by its name and its words ("Start date, ~ 15 minutes ago"); an edit that waits
///   is announced politely.
/// - **Time.** The ends are `PantrixTimePoint`s; `PantrixTimeRange.resolve()` makes them two moments by now, and
///   `toDateMath()` writes them in Elasticsearch's date math.
enum ElasticDatePickerSamples: DemoSamples {
    static let api = [
        "PantrixElasticDatePicker", "PantrixElasticDatePickerUpdateButton", "PantrixDatePickerPresentation",
        "PantrixElasticDatePickerStyle", "PantrixElasticDatePickerColors", "PantrixQuickRange", "PantrixRecentRanges",
        "PantrixAutoRefresh", "PantrixAutoRefreshUnit", "PantrixElasticDatePickerLayout",
        "PantrixElasticTimeWindowButtons", "PantrixElasticQuickPanel", "PantrixElasticQuickMenu", "PantrixTimeRange",
        "PantrixTimePoint", "PantrixTimeUnit"
    ]

    static let examples = [
        DemoExample("A dashboard with the ranges used lately") { ElasticDatePickerDashboardSample() },
        DemoExample("Update button: in words, icon alone, none") { ElasticDatePickerUpdateButtonsSample() },
        DemoExample("Popover, sheet or dialog", windowed: true) { DatePickerPresentationsSample() },
        DemoExample("The quick menu's own ranges") { ElasticDatePickerOwnRangesSample() },
        DemoExample("Width and height") { ElasticDatePickerSizesSample() },
        DemoExample("Loading and disabled") { ElasticDatePickerStatesSample() },
        DemoExample("The days that can be chosen") { ElasticDatePickerBoundsSample() },
        DemoExample("Clock, start of the week and units") { ElasticDatePickerClockSample() },
        DemoExample("Date math in an address") { ElasticDatePickerDateMathSample() },
        DemoExample("Colours of its own") { ElasticDatePickerColorsExampleSample() },
        DemoExample("Auto refresh") { ElasticDatePickerRefreshingSample() },
        DemoExample("Auto refresh only") { ElasticDatePickerRefreshOnlySample() },
        DemoExample("Quick select only") { ElasticDatePickerQuickSelectOnlySample() },
        DemoExample("Time window buttons") { ElasticDatePickerTimeWindowSample() },
        DemoExample("The quick menu's own panels and order") { ElasticDatePickerQuickPanelsSample() },
        DemoExample("Time zone") { ElasticDatePickerTimeZoneSample() },
        DemoExample("Disabled, with its own words") { ElasticDatePickerDisabledTextSample() },
        DemoExample("The KQL pattern") { ElasticDatePickerQueryBarSample() }
    ]
}

/// The last 15 minutes of a dashboard. The ranges chosen gather under the quick menu's "Recently used"; Refresh keeps a
/// load going for a second, and the button spins meanwhile. Under it, the two moments the range falls on now and the
/// time of the last refresh.
private struct ElasticDatePickerDashboardSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var range = PantrixTimeRange.last(15, .minutes)
    @State private var recent = PantrixRecentRanges()
    @State private var refreshed: Date?

    var body: some View {
        PantrixElasticDatePicker(
            range: Binding {
                range
            } set: {
                range = $0
                refreshed = Date()
                log(String(localized: "Range chosen"))
            },
            recentlyUsed: recent,
            onRefresh: {
                try await Task.sleep(for: .seconds(1))
                refreshed = Date()
                log(String(localized: "Refreshed"))
            },
            tagKey: "dashboard"
        )
        RangeNow(range: range)
        if let refreshed {
            PantrixText(
                String(localized: "Last refresh: \(theme.strings.moment(refreshed))"),
                style: theme.typography.footnote
            )
        }
    }
}

/// The button beside the field three ways. In words it says Update while an edit waits; the icon alone does the same in
/// less room; with no button each edit in an end is handed over at once. Change an end and see the difference.
///
/// Where the picker has less than 400 points, as on an iPhone held upright, the button in words is its icon alone too.
private struct ElasticDatePickerUpdateButtonsSample: View {
    @Environment(\.exampleLog) private var log
    @State private var button = PantrixElasticDatePickerUpdateButton.text
    @State private var range = PantrixTimeRange.last(15, .minutes)

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: .text, label: String(localized: "In words"), tagKey: "text"),
                PantrixSegmentOption(value: .icon, label: String(localized: "Icon alone"), tagKey: "icon"),
                PantrixSegmentOption(value: .none, label: String(localized: "No button"), tagKey: "none")
            ],
            selected: $button,
            fullWidth: false,
            accessibilityLabel: String(localized: "Update button"),
            tagKey: "update_button"
        )
        PantrixElasticDatePicker(
            range: Binding {
                range
            } set: {
                range = $0
                log(String(localized: "Range handed over"))
            },
            updateButton: button,
            tagKey: "update"
        )
        RangeNow(range: range)
    }
}

/// What the panels open in: with `presentation: .popover` a popover beside the part, with `.sheet` a sheet from the
/// bottom edge of the screen, with `.dialog` a dialog in the middle of the window, as wide as the panel. The default is
/// `.adaptive`: a sheet in a narrow window, a popover in a wider one; switch between "Narrow" and "Wide" in the card's
/// window selector. None has a title over it. The quick menu, the start and the end all open the way chosen.
private struct DatePickerPresentationsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var presentation = PantrixDatePickerPresentation.sheet
    @State private var range = PantrixTimeRange(
        start: .relative(0, .days, roundTo: .days),
        end: .relative(0, .days, roundTo: .days)
    )

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixSegmentButton(
                options: [
                    PantrixSegmentOption(value: .popover, label: String(localized: "Popover"), tagKey: "popover"),
                    PantrixSegmentOption(value: .sheet, label: String(localized: "Sheet"), tagKey: "sheet"),
                    PantrixSegmentOption(value: .dialog, label: String(localized: "Dialog"), tagKey: "dialog"),
                    PantrixSegmentOption(value: .adaptive, label: String(localized: "Adaptive"), tagKey: "adaptive")
                ],
                selected: $presentation,
                fullWidth: false,
                accessibilityLabel: String(localized: "Presentation"),
                tagKey: "presentation"
            )
            PantrixElasticDatePicker(range: $range, presentation: presentation, tagKey: "presentation")
        }
        // The card's window is as tall as the example: it is kept tall, so that a sheet has room in a narrow window.
        .frame(maxWidth: .infinity, minHeight: 480, alignment: .topLeading)
    }
}

/// The quick menu's ranges are the app's: here seven ranges from the last 15 minutes to the last year in place of
/// Elastic UI's eight. Switching "Recently used" shows or hides the list; a range with a name stands in the field by
/// it.
private struct ElasticDatePickerOwnRangesSample: View {
    @State private var range = PantrixTimeRange.last(30, .days)
    @State private var recent = PantrixRecentRanges(max: 5)
    @State private var showsRecent = true

    private var ranges: [PantrixQuickRange] {
        [
            PantrixQuickRange(label: String(localized: "Last 15 minutes"), range: .last(15, .minutes)),
            PantrixQuickRange(label: String(localized: "Last 1 hour"), range: .last(1, .hours)),
            PantrixQuickRange(label: String(localized: "Last 24 hours"), range: .last(24, .hours)),
            PantrixQuickRange(label: String(localized: "Last 7 days"), range: .last(7, .days)),
            PantrixQuickRange(label: String(localized: "Last 30 days"), range: .last(30, .days)),
            PantrixQuickRange(label: String(localized: "Last 90 days"), range: .last(90, .days)),
            PantrixQuickRange(label: String(localized: "Last 1 year"), range: .last(1, .years))
        ]
    }

    var body: some View {
        PantrixSwitchButton(checked: $showsRecent, label: String(localized: "Recently used"), tagKey: "show_recent")
        PantrixElasticDatePicker(
            range: $range,
            commonlyUsed: ranges,
            recentlyUsed: showsRecent ? recent : nil,
            tagKey: "own_ranges"
        )
    }
}

/// The picker fills the width it is given up to the style's `maxWidth` (560 points by default, Elastic UI's
/// "restricted"). `maxWidth: .infinity` gives the full width; in a narrow place the button in words is its icon alone;
/// `height` makes the field compressed. `fillsWidth: false` makes the field as wide as what it shows: the quick menu's
/// button and the range's name; it stands among a filter bar's other pills, and grows and shrinks with its name.
private struct ElasticDatePickerSizesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var range = PantrixTimeRange.sinceYesterday

    var body: some View {
        let label = theme.typography.footnote
        PantrixText(String(localized: "Default (up to 560 points)"), style: label)
        PantrixElasticDatePicker(range: $range, tagKey: "restricted")
        PantrixText(String(localized: "Full width"), style: label)
        PantrixElasticDatePicker(
            range: $range,
            style: PantrixElasticDatePickerStyle(maxWidth: .infinity),
            tagKey: "full"
        )
        PantrixText(String(localized: "In a narrow place (320 points)"), style: label)
        PantrixElasticDatePicker(range: $range, tagKey: "narrow").frame(width: 320)
        PantrixText(String(localized: "As wide as what it shows"), style: label)
        PantrixElasticDatePicker(
            range: $range,
            updateButton: .none,
            style: PantrixElasticDatePickerStyle(fillsWidth: false),
            tagKey: "hugging"
        )
        PantrixText(String(localized: "Compressed (32 points)"), style: label)
        PantrixElasticDatePicker(
            range: $range,
            style: PantrixElasticDatePickerStyle(height: 32),
            tagKey: "compressed"
        )
    }
}

/// A load and a picker that takes no choice. While loading, the button beside the field spins and takes no press; a
/// disabled picker is drawn faint and opens no panel.
private struct ElasticDatePickerStatesSample: View {
    @State private var range = PantrixTimeRange.last(1, .hours)
    @State private var isLoading = true
    @State private var isEnabled = true

    var body: some View {
        PantrixSwitchButton(checked: $isLoading, label: String(localized: "Loading"), tagKey: "loading")
        PantrixSwitchButton(checked: $isEnabled, label: String(localized: "Enabled"), tagKey: "enabled")
        PantrixElasticDatePicker(range: $range, loading: isLoading, tagKey: "states").disabled(!isEnabled)
    }
}

/// The calendar offers this month's days alone (`minDate` and `maxDate`): on an end's Absolute tab the days outside the
/// month are faint and cannot be chosen. A relative end is not bound by them.
private struct ElasticDatePickerBoundsSample: View {
    private static var firstOfTheMonth: PantrixDate {
        let today = PantrixDate.today()
        return PantrixDate(year: today.year, month: today.month, day: 1)
    }

    @State private var range = PantrixTimeRange(
        start: .absolute(firstOfTheMonth.at(PantrixTime(hour: 0, minute: 0))),
        end: .now
    )

    var body: some View {
        let first = Self.firstOfTheMonth
        PantrixElasticDatePicker(
            range: $range,
            minDate: first,
            maxDate: first.adding(months: 1).adding(days: -1),
            tagKey: "bounds"
        )
    }
}

/// How moments are written and read: 12 or 24 hours (`is24Hour`), the first day of the week (`firstDayOfWeek`, which
/// sets the `/w` rounding too), and whether a relative end is put in the unit that reads best (`roundRelativeUnits`: 90
/// minutes "~ 2 hours ago" or "90 minutes ago"). The language is the theme's: here the one chosen in the demo.
private struct ElasticDatePickerClockSample: View {
    @State private var is24Hour = true
    @State private var startsOnMonday = true
    @State private var roundsUnits = true
    @State private var range = PantrixTimeRange(start: .relative(-90, .minutes), end: .relative(-30, .minutes))

    var body: some View {
        PantrixSwitchButton(checked: $is24Hour, label: String(localized: "24 hours"), tagKey: "clock")
        PantrixSwitchButton(
            checked: $startsOnMonday,
            label: String(localized: "The week starts on Monday"),
            tagKey: "monday"
        )
        PantrixSwitchButton(checked: $roundsUnits, label: String(localized: "Round the units"), tagKey: "round")
        PantrixElasticDatePicker(
            range: $range,
            roundRelativeUnits: roundsUnits,
            firstDayOfWeek: startsOnMonday ? 1 : 7,
            is24Hour: is24Hour,
            tagKey: "clock"
        )
    }
}

/// The range stands in an address as date math: `from` and `to` are written again at each choice. With an end typed
/// into the fields and Apply pressed, the range is read from them; an end that cannot be read draws its field as wrong.
private struct ElasticDatePickerDateMathSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var range = PantrixTimeRange.sinceYesterday
    @State private var from = PantrixTimeRange.sinceYesterday.toDateMath().start
    @State private var to = PantrixTimeRange.sinceYesterday.toDateMath().end

    var body: some View {
        let written = range.toDateMath()
        let start = PantrixTimePoint.parseDateMath(from)
        let end = PantrixTimePoint.parseDateMath(to)
        PantrixElasticDatePicker(range: $range, tagKey: "url")
            .onChange(of: range) { (from, to) = (written.start, written.end) }
        PantrixText("?from=\(written.start)&to=\(written.end)", style: theme.typography.footnote)
        HStack(alignment: .bottom, spacing: theme.spacing.sm) {
            PantrixTextField(text: $from, label: "from", error: start == nil, tagKey: "from")
            PantrixTextField(text: $to, label: "to", error: end == nil, tagKey: "to")
        }
        .textInputAutocapitalization(.never)
        .autocorrectionDisabled()
        PantrixButton(String(localized: "Apply"), variant: .outline, tagKey: "read") {
            if let start, let end { range = PantrixTimeRange(start: start, end: end) }
        }
        .disabled(start == nil || end == nil)
    }
}

/// The field's own colours: its ground, edge, words and icons, the open end's edge, and the colours of an edit that
/// waits and of ends out of order. Each colour not given is the theme's. Change an end and look at the waiting colour.
private struct ElasticDatePickerColorsExampleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var range = PantrixTimeRange.last(15, .minutes)

    var body: some View {
        let colors = theme.colors
        PantrixElasticDatePicker(
            range: $range,
            colors: PantrixElasticDatePickerColors(
                container: colors.neutral.container,
                border: colors.neutral.color,
                active: colors.warning.color,
                pendingContainer: colors.info.container,
                pendingContent: colors.info.onContainer
            ),
            tagKey: "colors"
        )
    }
}

/// The dashboard refreshes itself every ten seconds: the field ends in how often, written short, and a press on it
/// opens the quick menu. The menu's "Refresh every" part turns it on and off and changes how often; nothing shorter
/// than five seconds is taken (`minAutoRefresh`). `onRefresh` runs at each turn, and the next turn waits for it to end.
private struct ElasticDatePickerRefreshingSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var range = PantrixTimeRange.last(15, .minutes)
    @State private var refresh = PantrixAutoRefresh(every: 10, paused: false)
    @State private var count = 0

    var body: some View {
        PantrixElasticDatePicker(
            range: $range,
            onRefresh: {
                count += 1
                log(String(localized: "Refreshed"))
            },
            autoRefresh: refresh,
            onAutoRefreshChange: {
                refresh = $0
                log($0.paused ? String(localized: "Auto refresh stopped") : String(localized: "Auto refresh changed"))
            },
            minAutoRefresh: .seconds(5),
            tagKey: "auto_refresh"
        )
        PantrixText(String(localized: "Refreshes: \(count)"), style: theme.typography.footnote)
    }
}

/// Auto refresh alone, for a page with no time data (`layout: .autoRefreshOnly`): the field says "Auto refresh" and how
/// often or off, and a press opens the menu that sets it alone. How often is given in minutes here (`unit: .minutes`):
/// once a minute. Given no `onRefresh`, each turn sets the same range again.
private struct ElasticDatePickerRefreshOnlySample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var refresh = PantrixAutoRefresh(every: 1, unit: .minutes)
    @State private var count = 0

    var body: some View {
        PantrixElasticDatePicker(
            range: Binding {
                .last(15, .minutes)
            } set: { _ in
                count += 1
            },
            autoRefresh: refresh,
            onAutoRefreshChange: { refresh = $0 },
            layout: .autoRefreshOnly,
            tagKey: "auto_refresh_only"
        )
        PantrixText(String(localized: "Refreshes: \(count)"), style: theme.typography.footnote)
    }
}

/// For a page that shows the range somewhere else, the quick menu's button alone with the button beside it (`layout:
/// .quickSelectOnly`). The range chosen is written under it.
private struct ElasticDatePickerQuickSelectOnlySample: View {
    @State private var range = PantrixTimeRange.last(15, .minutes)

    var body: some View {
        PantrixElasticDatePicker(range: $range, layout: .quickSelectOnly, tagKey: "quick_select_only")
        RangeNow(range: range)
    }
}

/// Elastic UI's time window buttons, beside the field or under a narrow one: ‹ and › move the range by its own length,
/// zoom out widens it by `zoomFactor` of its length and zoom in narrows it by as much; zoom in is there only when it is
/// asked for. The range they hand over is of moments.
private struct ElasticDatePickerTimeWindowSample: View {
    @State private var range = PantrixTimeRange.last(1, .hours)
    @State private var zoomsIn = false
    @State private var factor = 0.5

    var body: some View {
        PantrixSwitchButton(checked: $zoomsIn, label: String(localized: "Zoom in"), tagKey: "zoom_in")
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: 0.5, label: String(localized: "Half (0.5)"), tagKey: "half"),
                PantrixSegmentOption(value: 0.25, label: String(localized: "A quarter (0.25)"), tagKey: "quarter")
            ],
            selected: $factor,
            fullWidth: false,
            accessibilityLabel: String(localized: "Zoom factor"),
            tagKey: "zoom_factor"
        )
        PantrixElasticDatePicker(
            range: $range,
            timeWindowButtons: PantrixElasticTimeWindowButtons(zoomIn: zoomsIn, zoomFactor: factor),
            tagKey: "time_window"
        )
        RangeNow(range: range)
    }
}

/// A panel of the app's own in the quick menu (`customQuickPanels`), after the ranges used lately by default. "My own
/// order" builds the menu with `quickMenu`: the saved ranges first, then the quick select, and no ranges offered by
/// name. The menu's parts are in the `PantrixElasticQuickMenu` that `quickMenu` is given; the other order written out
/// here, Elastic UI's, is the one of a picker that is given no `quickMenu`.
private struct ElasticDatePickerQuickPanelsSample: View {
    @State private var range = PantrixTimeRange.last(15, .minutes)
    @State private var isInOwnOrder = false

    private var saved: [PantrixQuickRange] {
        [
            PantrixQuickRange(
                label: String(localized: "Night shift"),
                range: PantrixTimeRange(start: .relative(-1, .days, roundTo: .days), end: .relative(-16, .hours))
            ),
            PantrixQuickRange(label: String(localized: "Since the last deploy"), range: .last(3, .hours))
        ]
    }

    private var savedPanel: PantrixElasticQuickPanel {
        PantrixElasticQuickPanel(title: String(localized: "Saved ranges")) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(saved.enumerated()), id: \.offset) { place, kept in
                    PantrixLink(kept.label, tagKey: "saved_\(place)") { range = kept.range }
                }
            }
        }
    }

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: false, label: String(localized: "Elastic UI's order"), tagKey: "elastic"),
                PantrixSegmentOption(value: true, label: String(localized: "My own order"), tagKey: "own")
            ],
            selected: $isInOwnOrder,
            fullWidth: false,
            accessibilityLabel: String(localized: "The quick menu's order"),
            tagKey: "order"
        )
        PantrixElasticDatePicker(range: $range, customQuickPanels: [savedPanel], tagKey: "quick_panels") { menu in
            if isInOwnOrder {
                menu.customPanels
                menu.quickSelect
            } else {
                menu.quickSelect
                menu.commonlyUsed
                menu.recentlyUsed
                menu.customPanels
                menu.autoRefresh
            }
        }
        RangeNow(range: range)
    }
}

/// The moments are read and written in the chosen time zone's difference (`utcOffset`); the ends' panels name the zone
/// with its difference from UTC (`timeZoneName`). The name only names, and changes nothing.
private struct ElasticDatePickerTimeZoneSample: View {
    /// Three time zones of no summer time.
    private static let zones = [
        FixedZone(name: "Europe/Istanbul", hours: 3),
        FixedZone(name: "Asia/Tokyo", hours: 9),
        FixedZone(name: "UTC", hours: 0)
    ]

    @State private var range = PantrixTimeRange.sinceYesterday
    @State private var zone = zones[0]

    var body: some View {
        PantrixSegmentButton(
            options: Self.zones.enumerated().map { place, zone in
                PantrixSegmentOption(value: zone, label: zone.name, tagKey: "zone_\(place)")
            },
            selected: $zone,
            fullWidth: false,
            accessibilityLabel: String(localized: "Time zone"),
            tagKey: "zone"
        )
        PantrixElasticDatePicker(
            range: $range,
            timeZoneName: zone.name,
            utcOffset: { [hours = zone.hours] _ in hours * 3600 },
            tagKey: "time_zone"
        )
    }
}

/// A time zone by its name and how many hours it is ahead of UTC, the same all year.
private struct FixedZone: Hashable {
    let name: String
    let hours: Double
}

/// A picker that takes no choice can show its own words in the place of its range (`disabledText`), as Elastic UI's
/// `isDisabled.display` does: here "All time".
private struct ElasticDatePickerDisabledTextSample: View {
    @State private var hasOwnWords = true

    var body: some View {
        PantrixSwitchButton(checked: $hasOwnWords, label: String(localized: "Its own words"), tagKey: "words")
        PantrixElasticDatePicker(
            range: .constant(.last(15, .minutes)),
            disabledText: hasOwnWords ? String(localized: "All time") : nil,
            tagKey: "disabled_text"
        )
        .disabled(true)
    }
}

/// Elastic UI's KQL pattern: the picker beside a search field. While the search field has the focus the picker shrinks
/// to the quick menu's button (`layout: .quickSelectOnly`) and the room is the query's; when the focus leaves, the
/// range comes back. The picker is as wide as what it shows (`fillsWidth: false`), and the search field takes the rest.
private struct ElasticDatePickerQueryBarSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var range = PantrixTimeRange.last(15, .minutes)
    @State private var query = ""
    @FocusState private var isSearching: Bool

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixTextField(
                text: $query,
                placeholder: String(localized: "Search with KQL"),
                accessibilityLabel: String(localized: "Search query"),
                tagKey: "query"
            )
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .submitLabel(.search)
            .focused($isSearching)
            .frame(minWidth: 96)
            PantrixElasticDatePicker(
                range: $range,
                updateButton: .icon,
                style: PantrixElasticDatePickerStyle(fillsWidth: false),
                layout: isSearching ? .quickSelectOnly : .full,
                tagKey: "query_range"
            )
            .layoutPriority(1)
        }
    }
}

/// The two moments a range falls on now, or that it is out of order. They are read again whenever the example is drawn.
private struct RangeNow: View {
    @Environment(\.pantrixTheme) private var theme
    let range: PantrixTimeRange
    var now = Date()

    var body: some View {
        let strings = theme.strings
        let moments = range.resolve(now: now, firstDayOfWeek: theme.locale.firstDayOfWeek)
        PantrixText(
            moments.map { "\(strings.moment($0.lowerBound)) – \(strings.moment($0.upperBound))" }
                ?? String(localized: "The end comes before the start"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
    }
}

extension PantrixStrings {
    /// A moment as a day and a time of the device's clock, to the second.
    fileprivate func moment(_ moment: Date) -> String {
        let day = PantrixDate(moment)
        let time = PantrixTime(moment)
        let written = date(day: day.day, month: day.month, year: day.year)
        return "\(written) \(clock(hour: time.hour, minute: time.minute, second: time.second))"
    }
}

extension PantrixTimeRange {
    /// The last of an amount of time, up to now.
    fileprivate static func last(_ amount: Int, _ unit: PantrixTimeUnit) -> PantrixTimeRange {
        PantrixTimeRange(start: .relative(-amount, unit), end: .now)
    }
}

extension PantrixTimeRange {
    /// From yesterday's first moment to now.
    fileprivate static let sinceYesterday = PantrixTimeRange(start: .relative(-1, .days, roundTo: .days), end: .now)
}
