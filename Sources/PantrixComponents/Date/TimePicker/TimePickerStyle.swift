import PantrixFoundation
import SwiftUI

/// `PantrixTimePicker`'s geometry: the room of a value in a column, the pill a chosen value is drawn in, how wide a
/// column is, and the room around the columns.
///
/// A value's room is as wide as its column and as tall as a row, and the rows touch: a press anywhere in the room is
/// the value's. A column shows five rows and scrolls through the rest.
public struct PantrixTimePickerStyle: PantrixStyleKey {
    /// The height of a value's room: a row.
    public var cellSize: CGFloat?
    /// The height of the pill a chosen value and the value under a pointer are drawn in, in the middle of its room. It
    /// is most of the column wide.
    public var markHeight: CGFloat?
    /// The width of a column of values.
    public var columnWidth: CGFloat?
    /// The room between the picker's edge and its columns.
    public var padding: CGFloat?
    /// The room between the columns' names and their values.
    public var gap: CGFloat?

    /// A style that sets what it is given of `cellSize`, `markHeight`, `columnWidth`, `padding` and `gap`.
    public init(
        cellSize: CGFloat? = nil,
        markHeight: CGFloat? = nil,
        columnWidth: CGFloat? = nil,
        padding: CGFloat? = nil,
        gap: CGFloat? = nil
    ) {
        self.cellSize = cellSize
        self.markHeight = markHeight
        self.columnWidth = columnWidth
        self.padding = padding
        self.gap = gap
    }

    public static let name = "timePicker"

    public static let preset = PantrixTimePickerStyle(
        cellSize: 44,
        markHeight: 40,
        columnWidth: 66,
        padding: 12,
        gap: 4
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixTimePickerStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixTimePickerStyle(
            cellSize: overrides.dimension("timePicker.cellSize"),
            markHeight: overrides.dimension("timePicker.markHeight"),
            columnWidth: overrides.dimension("timePicker.columnWidth"),
            padding: overrides.dimension("timePicker.padding"),
            gap: overrides.dimension("timePicker.gap")
        )
    }

    public func merged(with other: PantrixTimePickerStyle?) -> PantrixTimePickerStyle {
        PantrixTimePickerStyle(
            cellSize: other?.cellSize ?? cellSize,
            markHeight: other?.markHeight ?? markHeight,
            columnWidth: other?.columnWidth ?? columnWidth,
            padding: other?.padding ?? padding,
            gap: other?.gap ?? gap
        )
    }

    /// The room around the columns and the gap under their names follow the density. A row does not, as a touch target
    /// does not.
    public func scaled(by scale: CGFloat) -> PantrixTimePickerStyle {
        var style = self
        style.padding = padding.scaled(by: scale)
        style.gap = gap.scaled(by: scale)
        return style
    }
}

/// What a `PantrixTimePicker` is painted with, for one that does not take the theme's colours: a colour that is set is
/// used, and one that is left out stays the theme's.
///
/// A `selectedContainer` that is one of the theme's role colours brings the colour the theme pairs with it for the
/// chosen value's number, unless `selectedContent` is given too. The picker paints no ground of its own.
public struct PantrixTimePickerColors: Hashable, Sendable {
    /// The values' numbers and the mark between the hours and the minutes: the theme's `textPrimary`.
    public var content: Color?
    /// The columns' names over them: the theme's `textSecondary`.
    public var heading: Color?
    /// The pill of a chosen value: the primary role's `color`.
    public var selectedContainer: Color?
    /// The number on it: the primary role's `onColor`.
    public var selectedContent: Color?
    /// The pill under a pointer: a share of `content`.
    public var hover: Color?
    /// The values that cannot be chosen, and everything of a picker that takes no choice: the theme's `textDisabled`.
    public var disabled: Color?

    /// Colours that set what they are given of `content`, `heading`, `selectedContainer`, `selectedContent`, `hover`
    /// and `disabled`.
    public init(
        content: Color? = nil,
        heading: Color? = nil,
        selectedContainer: Color? = nil,
        selectedContent: Color? = nil,
        hover: Color? = nil,
        disabled: Color? = nil
    ) {
        self.content = content
        self.heading = heading
        self.selectedContainer = selectedContainer
        self.selectedContent = selectedContent
        self.hover = hover
        self.disabled = disabled
    }
}

/// What a time picker is painted with, every colour of it.
struct TimePickerPaint: Hashable {
    let content: Color
    let heading: Color
    let selectedContainer: Color
    let selectedContent: Color
    let hover: Color
    let disabled: Color
    let disabledContainer: Color

    init(_ own: PantrixTimePickerColors?, in theme: PantrixColors) {
        let primary = theme.primary
        content = own?.content ?? theme.textPrimary
        heading = own?.heading ?? theme.textSecondary
        selectedContainer = own?.selectedContainer ?? primary.color
        selectedContent =
            own?.selectedContent
            ?? theme.contentColor(on: own?.selectedContainer, usual: primary.color, otherwise: primary.onColor)
        hover = own?.hover ?? content.opacity(PantrixOpacity.hover)
        disabled = own?.disabled ?? theme.textDisabled
        disabledContainer = theme.disabledContainer
    }

    /// What a value is drawn in: its pill's fill and its number.
    func ink(isChosen: Bool, _ state: DatePickerPaint.State) -> DatePickerPaint.Ink {
        DatePickerPaint.Ink(
            fill: isChosen
                ? (state.isEnabled ? selectedContainer : disabledContainer)
                : state.isHovered && state.isChoosable ? hover : .clear,
            number: !state.isEnabled
                ? disabled : isChosen ? selectedContent : state.isChoosable ? content : disabled
        )
    }

    /// What a picker in these colours is read by.
    var pairs: [PantrixContrastPair] {
        [
            .init("content on its ground", content, on: .clear, need: .text),
            .init("heading on its ground", heading, on: .clear, need: .text),
            .init("selectedContent on selectedContainer", selectedContent, on: selectedContainer, need: .text)
        ]
    }
}
