import PantrixFoundation
import SwiftUI

/// `PantrixElasticDatePicker`'s field: how tall it is, its corners, the room inside it, the gap between it and the
/// button beside it, and how wide it gets.
///
/// The field is as tall as a text field and has its corners, since it stands beside a form's fields and a screen's
/// search. What it opens is drawn with the styles of a popover, a sheet, a calendar and tabs.
public struct PantrixElasticDatePickerStyle: PantrixStyleKey {
    /// How tall the field is.
    public var height: CGFloat?
    /// The field's corners.
    public var shape: PantrixShapeSpec?
    /// The room between the field's edge and what is in it, at either end.
    public var padding: CGFloat?
    /// The room between the field and the button beside it, and between the parts in the field.
    public var gap: CGFloat?
    /// The widest the field and its button get. `.infinity` is as wide as they are given.
    public var maxWidth: CGFloat?
    /// Whether the field fills the width it is given, up to `maxWidth`: yes unless told. Set to false, the field is as
    /// wide as what it shows, and grows and shrinks with it: a pill among a filter bar's others.
    public var fillsWidth: Bool?

    /// A style that sets what it is given of `height`, `shape`, `padding`, `gap`, `maxWidth` and `fillsWidth`.
    public init(
        height: CGFloat? = nil,
        shape: PantrixShapeSpec? = nil,
        padding: CGFloat? = nil,
        gap: CGFloat? = nil,
        maxWidth: CGFloat? = nil,
        fillsWidth: Bool? = nil
    ) {
        self.height = height
        self.shape = shape
        self.padding = padding
        self.gap = gap
        self.maxWidth = maxWidth
        self.fillsWidth = fillsWidth
    }

    public static let name = "elasticDatePicker"

    public static let preset = PantrixElasticDatePickerStyle(
        height: 44,
        shape: .medium,
        padding: 8,
        gap: 8,
        maxWidth: 560
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixElasticDatePickerStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixElasticDatePickerStyle(
            height: overrides.dimension("elasticDatePicker.height"),
            shape: overrides.shape("elasticDatePicker.shape"),
            padding: overrides.dimension("elasticDatePicker.padding"),
            gap: overrides.dimension("elasticDatePicker.gap"),
            maxWidth: overrides.dimension("elasticDatePicker.maxWidth"),
            fillsWidth: overrides.flag("elasticDatePicker.fillsWidth")
        )
    }

    public func merged(with other: PantrixElasticDatePickerStyle?) -> PantrixElasticDatePickerStyle {
        PantrixElasticDatePickerStyle(
            height: other?.height ?? height,
            shape: other?.shape ?? shape,
            padding: other?.padding ?? padding,
            gap: other?.gap ?? gap,
            maxWidth: other?.maxWidth ?? maxWidth,
            fillsWidth: other?.fillsWidth ?? fillsWidth
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixElasticDatePickerStyle {
        var style = self
        style.height = height.scaled(by: scale)
        style.padding = padding.scaled(by: scale)
        style.gap = gap.scaled(by: scale)
        return style
    }
}

/// What a `PantrixElasticDatePicker`'s field is painted with, for one that does not take the theme's colours: a colour
/// that is set is used, and one that is left out stays the theme's.
public struct PantrixElasticDatePickerColors: Hashable, Sendable {
    /// The field's ground: the theme's `surface`, as a text field's.
    public var container: Color?
    /// The field's edge, and the line between the quick menu's button and the range: the theme's `border`.
    public var border: Color?
    /// The words of the range and of its ends: the theme's `textPrimary`.
    public var content: Color?
    /// The field's icons: the quick menu's calendar and the arrow between the ends: the theme's `textSecondary`.
    public var icon: Color?
    /// The edge drawn round the end whose panel is open: the primary role's `color`.
    public var active: Color?
    /// The field's ground while an edit waits for Update: the success role's `container`.
    public var pendingContainer: Color?
    /// The words, the arrow and the mark on it: the success role's `onContainer`.
    public var pendingContent: Color?
    /// The field's ground while its end comes before its start: the danger role's `container`.
    public var invalidContainer: Color?
    /// The words, the arrow and the mark on it: the danger role's `onContainer`.
    public var invalidContent: Color?
    /// The words and icons of a field that takes no choice: the theme's `textDisabled`.
    public var disabled: Color?

    /// Colours that set what they are given of `container`, `border`, `content`, `icon`, `active`, `pendingContainer`,
    /// `pendingContent`, `invalidContainer`, `invalidContent` and `disabled`.
    public init(
        container: Color? = nil,
        border: Color? = nil,
        content: Color? = nil,
        icon: Color? = nil,
        active: Color? = nil,
        pendingContainer: Color? = nil,
        pendingContent: Color? = nil,
        invalidContainer: Color? = nil,
        invalidContent: Color? = nil,
        disabled: Color? = nil
    ) {
        self.container = container
        self.border = border
        self.content = content
        self.icon = icon
        self.active = active
        self.pendingContainer = pendingContainer
        self.pendingContent = pendingContent
        self.invalidContainer = invalidContainer
        self.invalidContent = invalidContent
        self.disabled = disabled
    }
}

/// What an elastic date picker's field is painted with, every colour of it.
struct ElasticPaint: Hashable {
    let container: Color
    let border: Color
    let content: Color
    let icon: Color
    let active: Color
    let pendingContainer: Color
    let pendingContent: Color
    let invalidContainer: Color
    let invalidContent: Color
    let disabled: Color
    let disabledContainer: Color
    let pendingButton: Color
    let onPendingButton: Color

    init(_ own: PantrixElasticDatePickerColors?, in theme: PantrixColors) {
        container = own?.container ?? theme.surface
        border = own?.border ?? theme.border
        content = own?.content ?? theme.textPrimary
        icon = own?.icon ?? theme.textSecondary
        active = own?.active ?? theme.primary.color
        pendingContainer = own?.pendingContainer ?? theme.success.container
        pendingContent = own?.pendingContent ?? theme.success.onContainer
        invalidContainer = own?.invalidContainer ?? theme.danger.container
        invalidContent = own?.invalidContent ?? theme.danger.onContainer
        disabled = own?.disabled ?? theme.textDisabled
        disabledContainer = theme.disabledContainer
        pendingButton = theme.success.color
        onPendingButton = theme.success.onColor
    }

    /// What a field in these colours is read by.
    var pairs: [PantrixContrastPair] {
        [
            .init("content on container", content, on: container, need: .text),
            .init("icon on container", icon, on: container, need: .mark),
            .init("active on container", active, on: container, need: .text),
            .init("pendingContent on pendingContainer", pendingContent, on: pendingContainer, need: .text),
            .init("invalidContent on invalidContainer", invalidContent, on: invalidContainer, need: .text),
            .init("onPendingButton on pendingButton", onPendingButton, on: pendingButton, need: .text)
        ]
    }
}
