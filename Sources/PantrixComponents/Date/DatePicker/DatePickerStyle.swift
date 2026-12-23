import PantrixFoundation
import SwiftUI

/// `PantrixDatePicker`'s geometry: the room of a day, the round mark a chosen day is drawn in, and the room around the
/// month.
///
/// A day's room is as wide as a column of the week and as tall as a row of it, and the days touch: a press anywhere in
/// the room is the day's. A place too narrow for the month makes every day's room narrower, and its mark with it. One
/// that is wider makes the columns wider, up to `maxCellWidth`; the rows and the marks keep their size.
public struct PantrixDatePickerStyle: PantrixStyleKey {
    /// The width and the height of a day's room: the column and the row. The title and the years are as tall.
    public var cellSize: CGFloat?
    /// The width and the height of the round mark a chosen day, today and the day under a pointer are drawn in, in the
    /// middle of its room. A stretch of days is a band as tall.
    public var daySize: CGFloat?
    /// The room between the calendar's edge and what it holds.
    public var padding: CGFloat?
    /// The room between the title and the days of the week over the month.
    public var gap: CGFloat?
    /// The widest a column grows to where the calendar is given more width than seven days' rooms.
    public var maxCellWidth: CGFloat?

    /// A style that sets what it is given of `cellSize`, `daySize`, `padding`, `gap` and `maxCellWidth`.
    public init(
        cellSize: CGFloat? = nil,
        daySize: CGFloat? = nil,
        padding: CGFloat? = nil,
        gap: CGFloat? = nil,
        maxCellWidth: CGFloat? = nil
    ) {
        self.cellSize = cellSize
        self.daySize = daySize
        self.padding = padding
        self.gap = gap
        self.maxCellWidth = maxCellWidth
    }

    public static let name = "datePicker"

    public static let preset = PantrixDatePickerStyle(cellSize: 44, daySize: 40, padding: 12, gap: 4, maxCellWidth: 66)

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixDatePickerStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixDatePickerStyle(
            cellSize: overrides.dimension("datePicker.cellSize"),
            daySize: overrides.dimension("datePicker.daySize"),
            padding: overrides.dimension("datePicker.padding"),
            gap: overrides.dimension("datePicker.gap"),
            maxCellWidth: overrides.dimension("datePicker.maxCellWidth")
        )
    }

    public func merged(with other: PantrixDatePickerStyle?) -> PantrixDatePickerStyle {
        PantrixDatePickerStyle(
            cellSize: other?.cellSize ?? cellSize,
            daySize: other?.daySize ?? daySize,
            padding: other?.padding ?? padding,
            gap: other?.gap ?? gap,
            maxCellWidth: other?.maxCellWidth ?? maxCellWidth
        )
    }

    /// The room around the month and the gap under its title follow the density. A day's room does not, as a touch
    /// target does not.
    public func scaled(by scale: CGFloat) -> PantrixDatePickerStyle {
        var style = self
        style.padding = padding.scaled(by: scale)
        style.gap = gap.scaled(by: scale)
        return style
    }

    /// How wide the calendar is by itself: seven days' rooms and the room either side.
    var width: CGFloat { (cellSize ?? 0) * 7 + (padding ?? 0) * 2 }

    /// How wide it grows.
    var widest: CGFloat { max(maxCellWidth ?? 0, cellSize ?? 0) * 7 + (padding ?? 0) * 2 }

    /// How much of its room's height a day's mark has.
    var share: CGFloat { (daySize ?? 0) / max(1, cellSize ?? 1) }
}

/// What a `PantrixDatePicker` is painted with, for one that does not take the theme's colours: a colour that is set is
/// used, and one that is left out stays the theme's.
///
/// A `selectedContainer` that is one of the theme's role colours brings the colour the theme pairs with it for the
/// chosen day's number, unless `selectedContent` is given too, and a `rangeContainer` brings its pair for the days of a
/// stretch, unless `rangeContent` is given. The calendar paints no ground of its own.
public struct PantrixDatePickerColors: Hashable, Sendable {
    /// The days' numbers, the title and the arrows: the theme's `textPrimary`.
    public var content: Color?
    /// The days of the week over the columns: the theme's `textSecondary`.
    public var weekday: Color?
    /// The round mark of a chosen day, and of a stretch's first and last: the primary role's `color`.
    public var selectedContainer: Color?
    /// The number on it: the primary role's `onColor`.
    public var selectedContent: Color?
    /// The band under the days between a stretch's first and last: the primary role's `container`. While the last is
    /// being chosen, the band to the day under a pointer is drawn in half of it.
    public var rangeContainer: Color?
    /// The numbers on the band: the primary role's `onContainer`.
    public var rangeContent: Color?
    /// The ring around today, and its number: the primary role's `color`.
    public var today: Color?
    /// The round mark under a pointer: a share of `content`.
    public var hover: Color?
    /// The numbers of the days that cannot be chosen, and everything of a calendar that takes no choice: the theme's
    /// `textDisabled`.
    public var disabled: Color?

    /// Colours that set what they are given of `content`, `weekday`, `selectedContainer`, `selectedContent`,
    /// `rangeContainer`, `rangeContent`, `today`, `hover` and `disabled`.
    public init(
        content: Color? = nil,
        weekday: Color? = nil,
        selectedContainer: Color? = nil,
        selectedContent: Color? = nil,
        rangeContainer: Color? = nil,
        rangeContent: Color? = nil,
        today: Color? = nil,
        hover: Color? = nil,
        disabled: Color? = nil
    ) {
        self.content = content
        self.weekday = weekday
        self.selectedContainer = selectedContainer
        self.selectedContent = selectedContent
        self.rangeContainer = rangeContainer
        self.rangeContent = rangeContent
        self.today = today
        self.hover = hover
        self.disabled = disabled
    }
}

/// What a calendar is painted with, every colour of it.
struct DatePickerPaint: Hashable {
    let content: Color
    let weekday: Color
    let selectedContainer: Color
    let selectedContent: Color
    let rangeContainer: Color
    let rangeContent: Color
    let today: Color
    let hover: Color
    let disabled: Color
    let disabledContainer: Color

    init(_ own: PantrixDatePickerColors?, in theme: PantrixColors) {
        let primary = theme.primary
        content = own?.content ?? theme.textPrimary
        weekday = own?.weekday ?? theme.textSecondary
        selectedContainer = own?.selectedContainer ?? primary.color
        selectedContent =
            own?.selectedContent
            ?? theme.contentColor(on: own?.selectedContainer, usual: primary.color, otherwise: primary.onColor)
        rangeContainer = own?.rangeContainer ?? primary.container
        rangeContent =
            own?.rangeContent
            ?? theme.contentColor(on: own?.rangeContainer, usual: primary.container, otherwise: primary.onContainer)
        today = own?.today ?? primary.color
        hover = own?.hover ?? content.opacity(PantrixOpacity.hover)
        disabled = own?.disabled ?? theme.textDisabled
        disabledContainer = theme.disabledContainer
    }

    /// What a day is drawn in: its mark's fill, its number, the ring round it and the band under its room.
    struct Ink: Equatable {
        var fill = Color.clear
        var number: Color
        var ring = Color.clear
        var band = Color.clear
    }

    /// What a day or a year is, besides its place in what is chosen.
    struct State: Equatable {
        /// Whether the calendar takes a choice.
        var isEnabled = true
        /// Whether this one can be chosen.
        var isChoosable = true
        /// Whether it is today, or this year.
        var isToday = false
        var isHovered = false
    }

    func ink(of marks: DayMarks, _ state: State) -> Ink {
        var ink = Ink(number: content)
        if marks.isChosen {
            ink.fill = state.isEnabled ? selectedContainer : disabledContainer
        } else {
            if state.isHovered, state.isChoosable { ink.fill = hover }
            if state.isToday { ink.ring = state.isEnabled ? today : disabled }
        }
        ink.number =
            !state.isEnabled
            ? disabled
            : marks.isChosen
                ? selectedContent
                : !state.isChoosable
                    ? disabled : marks.isBanded && !marks.isPreview ? rangeContent : state.isToday ? today : content
        // In a calendar that takes no choice the days between the two ends are fainter than the ends.
        ink.band =
            !state.isEnabled
            ? disabledContainer.opacity(0.5) : marks.isPreview ? rangeContainer.opacity(0.5) : rangeContainer
        return ink
    }

    /// What a calendar in these colours is read by.
    var pairs: [PantrixContrastPair] {
        [
            .init("content on its ground", content, on: .clear, need: .text),
            .init("weekday on its ground", weekday, on: .clear, need: .text),
            .init("selectedContent on selectedContainer", selectedContent, on: selectedContainer, need: .text),
            .init("rangeContent on rangeContainer", rangeContent, on: rangeContainer, need: .text),
            .init("today on its ground", today, on: .clear, need: .mark)
        ]
    }
}
