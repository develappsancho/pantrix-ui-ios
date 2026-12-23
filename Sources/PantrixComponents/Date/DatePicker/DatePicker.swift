import PantrixFoundation
import SwiftUI

/// A calendar to choose a day or a stretch of days from, a month at a time: the month's title between the arrows that
/// turn it, the days of the week over its columns, and its days.
///
/// The calendar is the choice itself, and stands where it is put: in the page, or in a popover, a dialog or a sheet
/// that a button opens. It paints no ground of its own. The month on show starts at the chosen day's, or today's, and
/// goes to the chosen day's when one is chosen elsewhere.
///
/// The days it cannot take are drawn faint and cannot be chosen: those before `minDate` and after `maxDate`, which the
/// arrows do not turn to either, and those between that `isDateEnabled` leaves out. Pressing the title shows the years
/// in place of the days.
///
/// It is as wide as its place, up to `PantrixDatePickerStyle.maxCellWidth` a column. `.fixedSize(horizontal: true,
/// vertical: false)` keeps it to its own width. A keyboard walks it as calendars are: the arrows a day or a week, Page
/// Up and Page Down a month, with Shift a year, Home and End the week's first and last day.
///
/// ```swift
/// PantrixDatePicker(
///     selected: $delivery,
///     minDate: today.adding(days: 1),
///     maxDate: today.adding(months: 1),
///     isDateEnabled: { $0.dayOfWeek <= 5 },
///     tagKey: "delivery"
/// )
/// ```
public struct PantrixDatePicker: View {
    private let choosing: Choosing
    @Kept private var options: CalendarOptions

    /// Makes a calendar that chooses a day.
    ///
    /// - Parameters:
    ///   - selected: The chosen day, or nil while none is.
    ///   - minDate: The first day that can be chosen, or nil for none so early. Not after `maxDate`.
    ///   - maxDate: The last day that can be chosen, or nil for none so late.
    ///   - isDateEnabled: Whether a day between them can be chosen, or nil where every one can.
    ///   - firstDayOfWeek: The day the weeks start on, 1 for Monday to 7 for Sunday: the language's unless given.
    ///   - today: The day marked as today: the one the screen's clock shows unless given, which turns at midnight.
    ///   - style: This calendar's own changes to the theme's `PantrixDatePickerStyle`.
    ///   - colors: The calendar's own colours, in place of the theme's.
    ///   - tagKey: The calendar's automation key: it is `DatePicker_<tagKey>`, and its days are
    ///     `DatePicker_<tagKey>.Day_2026_10_17`. Without one they have no tag.
    public init(
        selected: Binding<PantrixDate?>,
        minDate: PantrixDate? = nil,
        maxDate: PantrixDate? = nil,
        isDateEnabled: ((PantrixDate) -> Bool)? = nil,
        firstDayOfWeek: Int? = nil,
        today: PantrixDate? = nil,
        style: PantrixDatePickerStyle? = nil,
        colors: PantrixDatePickerColors? = nil,
        tagKey: String? = nil
    ) {
        choosing = .day(selected.wrappedValue) { selected.wrappedValue = $0 }
        options = CalendarOptions(
            bounds: DayBounds(first: minDate, last: maxDate, isEnabled: isDateEnabled),
            firstDayOfWeek: firstDayOfWeek,
            today: today,
            style: style,
            colors: colors,
            tagKey: tagKey
        )
    }

    /// Makes a calendar that chooses a stretch of days: a stay, a leave, the days a report is of.
    ///
    /// The first press chooses the first day of the stretch and the second the last, or the first again for a stretch
    /// of one day. One before the first day starts the stretch again from there. A stretch may run over days that
    /// cannot be chosen; its first and its last are ones that can.
    ///
    /// - Parameters:
    ///   - selectedRange: The chosen stretch, or nil while none is. It is set once both of its days are chosen.
    ///   - minDate: The first day that can be chosen, or nil for none so early. Not after `maxDate`.
    ///   - maxDate: The last day that can be chosen, or nil for none so late.
    ///   - isDateEnabled: Whether a day between them can be the first or the last of a stretch, or nil where every one
    ///     can.
    ///   - firstDayOfWeek: The day the weeks start on, 1 for Monday to 7 for Sunday: the language's unless given.
    ///   - today: The day marked as today: the one the screen's clock shows unless given.
    ///   - style: This calendar's own changes to the theme's `PantrixDatePickerStyle`.
    ///   - colors: The calendar's own colours, in place of the theme's.
    ///   - tagKey: The calendar's automation key, as for one that chooses a day.
    public init(
        selectedRange: Binding<PantrixDateRange?>,
        minDate: PantrixDate? = nil,
        maxDate: PantrixDate? = nil,
        isDateEnabled: ((PantrixDate) -> Bool)? = nil,
        firstDayOfWeek: Int? = nil,
        today: PantrixDate? = nil,
        style: PantrixDatePickerStyle? = nil,
        colors: PantrixDatePickerColors? = nil,
        tagKey: String? = nil
    ) {
        choosing = .stretch(selectedRange.wrappedValue) { selectedRange.wrappedValue = $0 }
        options = CalendarOptions(
            bounds: DayBounds(first: minDate, last: maxDate, isEnabled: isDateEnabled),
            firstDayOfWeek: firstDayOfWeek,
            today: today,
            style: style,
            colors: colors,
            tagKey: tagKey
        )
    }

    public var body: some View { CalendarView(choosing: choosing, options: options) }
}
