import PantrixFoundation
import SwiftUI

/// The button beside an elastic date picker's field.
public enum PantrixElasticDatePickerUpdateButton: CaseIterable, Hashable, Sendable {
    /// Refresh, or Update while an edit waits, in words with an icon; its icon alone where the field is narrow.
    case text
    /// The icon alone, named for a screen reader.
    case icon
    /// No button: every edit is set at once.
    case none
}

/// What an elastic date picker's field shows.
public enum PantrixElasticDatePickerLayout: CaseIterable, Hashable, Sendable {
    /// The quick menu's button, the range and the button beside it.
    case full
    /// The quick menu's button alone, with the button beside it: the range is shown somewhere else.
    case quickSelectOnly
    /// The refresh by itself alone, "Auto refresh" and how often or off, which opens a menu that sets it.
    case autoRefreshOnly
}

/// A range of time that can move with the clock, as a dashboard is filtered by: "the last 15 minutes" is still the last
/// 15 minutes at the next refresh. It is Elastic UI's super date picker, built again.
///
/// A field holds the range and a button beside it refreshes it or takes an edit. Every part opens a panel:
///
/// - The quick menu's button, the calendar at the field's start: the last or the next amount of a unit, buttons that
///   move the range by its own length, the ranges offered by name, and those used lately. A choice there is set at
///   once.
/// - The range's name, "Last 15 minutes" or "Today", which stands in the field while the range has one. A press on it
///   shows the two ends and opens the start's panel.
/// - An end: a moment on a calendar with the times of the day beside it; an amount of time from now; or now itself. An
///   edit waits: the field is painted in the success colour and the button beside it says Update, which sets the range.
///   An end before the start paints it in the danger colour, and Update takes nothing.
///
/// Refresh reads the range again where no edit waits: by `onRefresh`, or by setting the same range again.
///
/// ```swift
/// @State private var range = PantrixTimeRange(start: .relative(-15, .minutes), end: .now)
/// @State private var recent = PantrixRecentRanges()
///
/// PantrixElasticDatePicker(range: $range, recentlyUsed: recent, tagKey: "dashboard")
/// ```
public struct PantrixElasticDatePicker<Menu: View>: View {
    @Binding private var range: PantrixTimeRange
    @Kept private var options: ElasticOptions
    @Kept private var calls: ElasticCalls

    /// - Parameters:
    ///   - range: The range on show. Its ends can be relative to now. One that is set drops an edit that waits.
    ///   - commonlyUsed: The ranges the quick menu offers by name: Elastic UI's eight unless given. A range on show
    ///     that is one of these is called by its name.
    ///   - recentlyUsed: The ranges the person chose lately, which the quick menu lists and each range the person
    ///     applies is recorded in, or nil for none.
    ///   - updateButton: The button beside the field: its words and icon, its icon alone, or none, every edit then set
    ///     at once.
    ///   - presentation: What the panels open in: a sheet in a window as narrow as a phone and a popover beside the
    ///     part that was pressed in a wider one, unless told.
    ///   - loading: Whether what the range filters loads: the button beside the field spins and takes no press.
    ///   - minDate: The first day an end's calendar offers, or nil for none so early.
    ///   - maxDate: The last day it offers, or nil for none so late.
    ///   - onRefresh: What Refresh does where no edit waits, the button spinning while it runs, or nil to set the same
    ///     range again. What it throws stops the spinning and goes no further: what went wrong is the app's to tell.
    ///   - roundRelativeUnits: Whether an end that is an amount from now is put in the unit that reads best, "~ 2 hours
    ///     ago" for 90 minutes, or keeps its own.
    ///   - firstDayOfWeek: The day the calendar's weeks start on and a week is rounded to, 1 for Monday to 7 for
    ///     Sunday: the language's unless given.
    ///   - is24Hour: Whether a moment is written and chosen by a clock of twenty-four hours, or of twelve.
    ///   - style: This field's own changes to the theme's `PantrixElasticDatePickerStyle`.
    ///   - colors: The field's own colours, in place of the theme's.
    ///   - autoRefresh: How often the range is read again by itself, or nil for never. While it is not paused the field
    ///     ends in how often, written short, and Refresh is done at each turn.
    ///   - onAutoRefreshChange: Is given the refresh by itself as the person sets it in the quick menu, where it has a
    ///     part of its own, and paused where an `onRefresh` failed; nil for no such part.
    ///   - minAutoRefresh: The shortest refresh by itself the person can set.
    ///   - layout: What the field shows: the range, the quick menu's button alone, or the refresh by itself alone.
    ///   - timeWindowButtons: Buttons that move the range by its length and zoom it, beside the field or under a narrow
    ///     one, or nil for none.
    ///   - customQuickPanels: Panels of the app's own in the quick menu, after the ranges used lately.
    ///   - timeZoneName: The time zone the moments are in, named in the ends' panels with its difference from UTC. It
    ///     names, and changes nothing. Nil for no such line.
    ///   - utcOffset: How far the clock the moments are read and written by is ahead of UTC: the screen's clock's
    ///     unless given.
    ///   - disabledText: What a picker that takes no choice shows in place of its range, or nil for the range.
    ///   - tagKey: The picker's automation key: it is `ElasticDatePicker_<tagKey>`, its parts are named inside it,
    ///     `.Button_quick_menu`, `.Button_name`, `.Button_start`, `.Button_end` and `.Button_auto_refresh`, and the
    ///     button beside the field is `Button_<tagKey>_update`, or `IconButton_<tagKey>_update` as its icon alone.
    ///   - quickMenu: The quick menu's parts in an order of the app's own, some left out or panels of its own put in
    ///     among them: Elastic UI's order unless given.
    public init(
        range: Binding<PantrixTimeRange>,
        commonlyUsed: [PantrixQuickRange]? = nil,
        recentlyUsed: PantrixRecentRanges? = nil,
        updateButton: PantrixElasticDatePickerUpdateButton = .text,
        presentation: PantrixDatePickerPresentation = .adaptive,
        loading: Bool = false,
        minDate: PantrixDate? = nil,
        maxDate: PantrixDate? = nil,
        onRefresh: (() async throws -> Void)? = nil,
        roundRelativeUnits: Bool = true,
        firstDayOfWeek: Int? = nil,
        is24Hour: Bool = true,
        style: PantrixElasticDatePickerStyle? = nil,
        colors: PantrixElasticDatePickerColors? = nil,
        autoRefresh: PantrixAutoRefresh? = nil,
        onAutoRefreshChange: ((PantrixAutoRefresh) -> Void)? = nil,
        minAutoRefresh: Duration = .zero,
        layout: PantrixElasticDatePickerLayout = .full,
        timeWindowButtons: PantrixElasticTimeWindowButtons? = nil,
        customQuickPanels: [PantrixElasticQuickPanel] = [],
        timeZoneName: String? = nil,
        utcOffset: PantrixUTCOffset? = nil,
        disabledText: String? = nil,
        tagKey: String? = nil,
        @ViewBuilder quickMenu: @escaping (_ menu: PantrixElasticQuickMenu) -> Menu = { emptySlot($0) }
    ) {
        precondition(
            firstDayOfWeek.map { (1...7).contains($0) } ?? true,
            "A week starts on one of its days, 1 for Monday to 7 for Sunday: \(firstDayOfWeek ?? 0)"
        )
        _range = range
        calls = ElasticCalls(
            change: { range.wrappedValue = $0 },
            refresh: onRefresh,
            changeAutoRefresh: onAutoRefreshChange
        )
        options = ElasticOptions(
            commonlyUsed: commonlyUsed,
            recentlyUsed: recentlyUsed,
            updateButton: updateButton,
            presentation: presentation,
            isLoading: loading,
            minDate: minDate,
            maxDate: maxDate,
            roundsUnits: roundRelativeUnits,
            firstDayOfWeek: firstDayOfWeek,
            is24Hour: is24Hour,
            autoRefresh: autoRefresh,
            minAutoRefresh: minAutoRefresh,
            layout: layout,
            timeWindowButtons: timeWindowButtons,
            quickPanels: customQuickPanels,
            quickMenu: Menu.self == EmptyView.self ? nil : { AnyView(quickMenu($0)) },
            timeZoneName: timeZoneName,
            utcOffset: utcOffset,
            disabledText: disabledText,
            style: style,
            colors: colors,
            tagKey: tagKey
        )
    }

    public var body: some View { ElasticDatePicker(range: range, options: options, calls: calls) }
}

/// The picker on the screen's clock, whose time it reads again as it passes.
private struct ElasticDatePicker: View {
    let range: PantrixTimeRange
    @Kept var options: ElasticOptions
    @Kept var calls: ElasticCalls
    private var around = Surroundings()
    @Environment(\.pantrixClock) private var clock
    @Environment(\.pantrixWindowRoot) private var root
    @State private var desk = ElasticDesk()
    /// How many steps of the clock have passed: what is written of a moment that moves stays true on a screen that is
    /// left open.
    @State private var passed = 0

    init(range: PantrixTimeRange, options: ElasticOptions, calls: ElasticCalls) {
        self.range = range
        self.options = options
        self.calls = calls
    }

    var body: some View {
        let _ = passed
        let model = model
        desk.latest = model
        desk.presses = root?.presses
        return ElasticField(model: model)
            .onChange(of: range) { desk.dropTheEdit() }
            .task(id: step) { await askTheTime() }
            .task(id: every) { await refreshByItself() }
    }

    private var model: ElasticModel {
        let theme = around.theme
        let tag = around.tag("ElasticDatePicker", options.tagKey)
        return ElasticModel(
            range: range,
            desk: desk,
            options: options,
            calls: calls,
            isEnabled: around.isEnabled,
            wording: TimeWording(
                strings: theme.strings,
                now: clock.now(),
                offsetAt: options.utcOffset ?? clock.utcOffset,
                firstDayOfWeek: options.firstDayOfWeek ?? theme.locale.firstDayOfWeek,
                roundsUnits: options.roundsUnits,
                is24Hour: options.is24Hour
            ),
            style: theme.style(PantrixElasticDatePickerStyle.self, override: options.style),
            paint: ElasticPaint(options.colors, in: around.colors),
            tag: tag,
            track: { around.track("ElasticDatePicker", $0, tag: tag) }
        )
    }

    /// How often it asks what time it is: each second while a panel is open that writes the moment an end falls on,
    /// each minute where an end of the range moves with the clock, and not again where nothing in it does.
    private var step: TimeInterval? {
        func moves(_ point: PantrixTimePoint) -> Bool { if case .relative = point { true } else { false } }
        return desk.panel != nil ? 1 : moves(range.start) || moves(range.end) ? 60 : nil
    }

    private func askTheTime() async {
        guard let step else { return }
        while !Task.isCancelled {
            let into = clock.now().timeIntervalSince1970.truncatingRemainder(dividingBy: step)
            guard (try? await Task.sleep(for: .seconds(max(step - into, step / 10)))) != nil else { return }
            // A clock that stands still, as a test's does, draws nothing again.
            let now = Int(clock.now().timeIntervalSince1970 / step)
            if now != passed { passed = now }
        }
    }

    /// The refresh by itself, counted anew as its interval changes, and stopped while it is paused.
    private var every: Duration? {
        around.isEnabled ? options.autoRefresh.flatMap { $0.paused ? nil : $0.interval } : nil
    }

    private func refreshByItself() async {
        guard let every else { return }
        while (try? await Task.sleep(for: every)) != nil { await desk.latest?.refreshByItself() }
    }
}
