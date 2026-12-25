import PantrixFoundation
import SwiftUI

/// A time of day to choose from columns: the hours, the minutes, and by a clock of twelve hours the half of the day,
/// each a column of five rows that scrolls through the rest, the chosen value filled in the middle of it.
///
/// The picker is the choice itself, and stands where it is put: in the page, or in a popover, a dialog or a sheet that
/// a button opens. It paints no ground of its own. A press on a value chooses the whole time it makes, the other
/// columns kept as they are. With nothing chosen, an hour comes with its first minute, and a minute with the first hour
/// the picker takes.
///
/// The values it cannot take are drawn faint and cannot be pressed: the minutes before `minTime` and after `maxTime`,
/// and the hours none of whose minutes are between them. With nothing chosen, each column is shown from the first value
/// it takes. A keyboard walks each column with the arrows, and types its values.
///
/// ```swift
/// PantrixTimePicker(
///     selected: $appointment,
///     minTime: PantrixTime(hour: 9, minute: 0),
///     maxTime: PantrixTime(hour: 17, minute: 45),
///     minuteStep: 15,
///     tagKey: "appointment"
/// )
/// ```
public struct PantrixTimePicker: View {
    @Binding private var selected: PantrixTime?
    @Kept private var options: TimeOptions

    /// - Parameters:
    ///   - selected: The chosen time, or nil while none is. Its seconds are kept in every time a press makes of it.
    ///   - minTime: The first time that can be chosen, or nil for none so early.
    ///   - maxTime: The last time that can be chosen, or nil for none so late. Where it comes before `minTime` the
    ///     times run past midnight, a night's, and by a clock of 24 hours the column of the hours starts at
    ///     `minTime`'s: 22, 23, 00.
    ///   - minuteStep: How far apart the minutes in their column are, 1 to 60. A chosen minute between them is shown
    ///     all the same.
    ///   - is24Hour: Whether the hours are counted by twenty-four, in two columns, or by twelve, with a third column of
    ///     the half of the day.
    ///   - style: This picker's own changes to the theme's `PantrixTimePickerStyle`.
    ///   - colors: The picker's own colours, in place of the theme's.
    ///   - tagKey: The picker's automation key: it is `TimePicker_<tagKey>`, and its values are
    ///     `TimePicker_<tagKey>.Hour_14`, `.Minute_30` and `.Period_pm`. Without one they have no tag.
    public init(
        selected: Binding<PantrixTime?>,
        minTime: PantrixTime? = nil,
        maxTime: PantrixTime? = nil,
        minuteStep: Int = 1,
        is24Hour: Bool = true,
        style: PantrixTimePickerStyle? = nil,
        colors: PantrixTimePickerColors? = nil,
        tagKey: String? = nil
    ) {
        _selected = selected
        options = TimeOptions(
            first: minTime,
            last: maxTime,
            step: minuteStep,
            is24Hour: is24Hour,
            style: style,
            colors: colors,
            tagKey: tagKey
        )
    }

    public var body: some View { TimePickerView(selected: selected, options: options) { selected = $0 } }
}
