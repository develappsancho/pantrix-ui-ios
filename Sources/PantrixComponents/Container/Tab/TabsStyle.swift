import PantrixFoundation
import SwiftUI

/// How `PantrixTabs` marks the selected tab.
public enum PantrixTabIndicator: CaseIterable, Hashable, Sendable {
    /// A line along the selected tab's bottom edge, over the hairline under the row.
    case underline
    /// The same line along the tab's top edge, for a row that stands below what it switches.
    case top
    /// A pill in the primary role's `container` behind the selected tab. A row of pills draws no hairline.
    case pill
    /// Nothing: the selected tab is marked by its colour alone.
    case none
}

/// How wide a line under or over the selected tab is.
public enum PantrixTabIndicatorWidth: CaseIterable, Hashable, Sendable {
    /// As wide as the tab.
    case tab
    /// As wide as what the tab holds: its icon, its label and its badge.
    case content
}

/// `PantrixTabs`' geometry, and how it marks the selected tab.
public struct PantrixTabsStyle: PantrixStyleKey {
    /// The least a tab is tall, where a finger does not need more.
    public var height: CGFloat?
    /// The room inside a tab, before its icon or label and after its label.
    public var horizontalPadding: CGFloat?
    /// How thick the line that marks a tab is.
    public var indicatorHeight: CGFloat?
    /// The least a tab of a row that scrolls is wide.
    public var minTabWidth: CGFloat?
    /// The room before the first tab of a row that scrolls and after the last.
    public var edgePadding: CGFloat?
    /// The size of a tab's icon.
    public var iconSize: PantrixIconSizeSpec?
    /// The room between a tab's icon and its label, and between its label and its badge.
    public var iconGap: CGFloat?
    /// What marks the selected tab.
    public var indicator: PantrixTabIndicator?
    /// The room between a pill and the edges of the tab it marks.
    public var indicatorPadding: CGFloat?
    /// How thick the hairline under the row is. Nought draws none.
    public var dividerWidth: CGFloat?
    /// How wide the line that marks a tab is: the tab's width unless given.
    public var indicatorWidth: PantrixTabIndicatorWidth?
    /// The role of the type scale a tab's label is set in: `label` unless given.
    public var labelRole: PantrixTypeRole?
    /// The weight of a label of a tab that is not selected: its role's own unless given.
    public var labelWeight: Font.Weight?
    /// The weight of the selected tab's label: `labelWeight` unless given.
    public var selectedLabelWeight: Font.Weight?
    /// The room between two tabs: none unless given.
    public var gap: CGFloat?

    /// A style that sets what it is given of `height`, `horizontalPadding`, `indicatorHeight`, `minTabWidth`,
    /// `edgePadding`, `iconSize`, `iconGap`, `indicator`, `indicatorPadding`, `dividerWidth`, `indicatorWidth`,
    /// `labelRole`, `labelWeight`, `selectedLabelWeight` and `gap`.
    public init(
        height: CGFloat? = nil,
        horizontalPadding: CGFloat? = nil,
        indicatorHeight: CGFloat? = nil,
        minTabWidth: CGFloat? = nil,
        edgePadding: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        iconGap: CGFloat? = nil,
        indicator: PantrixTabIndicator? = nil,
        indicatorPadding: CGFloat? = nil,
        dividerWidth: CGFloat? = nil,
        indicatorWidth: PantrixTabIndicatorWidth? = nil,
        labelRole: PantrixTypeRole? = nil,
        labelWeight: Font.Weight? = nil,
        selectedLabelWeight: Font.Weight? = nil,
        gap: CGFloat? = nil
    ) {
        self.height = height
        self.horizontalPadding = horizontalPadding
        self.indicatorHeight = indicatorHeight
        self.minTabWidth = minTabWidth
        self.edgePadding = edgePadding
        self.iconSize = iconSize
        self.iconGap = iconGap
        self.indicator = indicator
        self.indicatorPadding = indicatorPadding
        self.dividerWidth = dividerWidth
        self.indicatorWidth = indicatorWidth
        self.labelRole = labelRole
        self.labelWeight = labelWeight
        self.selectedLabelWeight = selectedLabelWeight
        self.gap = gap
    }

    public static let name = "tabs"

    public static let preset = PantrixTabsStyle(
        height: 44,
        horizontalPadding: 12,
        indicatorHeight: 2,
        minTabWidth: 72,
        edgePadding: 16,
        iconSize: .extraLarge,
        iconGap: 6,
        indicator: .underline,
        indicatorPadding: 3,
        dividerWidth: 1
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixTabsStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixTabsStyle(
            height: overrides.dimension("tabs.height"),
            horizontalPadding: overrides.dimension("tabs.horizontalPadding"),
            indicatorHeight: overrides.dimension("tabs.indicatorHeight"),
            minTabWidth: overrides.dimension("tabs.minTabWidth"),
            edgePadding: overrides.dimension("tabs.edgePadding"),
            iconSize: overrides.iconSize("tabs.iconSize"),
            iconGap: overrides.dimension("tabs.iconGap"),
            indicatorPadding: overrides.dimension("tabs.indicatorPadding"),
            dividerWidth: overrides.dimension("tabs.dividerWidth"),
            gap: overrides.dimension("tabs.gap")
        )
    }

    public func merged(with other: PantrixTabsStyle?) -> PantrixTabsStyle {
        PantrixTabsStyle(
            height: other?.height ?? height,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            indicatorHeight: other?.indicatorHeight ?? indicatorHeight,
            minTabWidth: other?.minTabWidth ?? minTabWidth,
            edgePadding: other?.edgePadding ?? edgePadding,
            iconSize: other?.iconSize ?? iconSize,
            iconGap: other?.iconGap ?? iconGap,
            indicator: other?.indicator ?? indicator,
            indicatorPadding: other?.indicatorPadding ?? indicatorPadding,
            dividerWidth: other?.dividerWidth ?? dividerWidth,
            indicatorWidth: other?.indicatorWidth ?? indicatorWidth,
            labelRole: other?.labelRole ?? labelRole,
            labelWeight: other?.labelWeight ?? labelWeight,
            selectedLabelWeight: other?.selectedLabelWeight ?? selectedLabelWeight,
            gap: other?.gap ?? gap
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixTabsStyle {
        var style = self
        style.height = height.scaled(by: scale)
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.edgePadding = edgePadding.scaled(by: scale)
        style.iconGap = iconGap.scaled(by: scale)
        style.indicatorPadding = indicatorPadding.scaled(by: scale)
        style.gap = gap.scaled(by: scale)
        return style
    }

    func label(isSelected: Bool, in typography: PantrixTypography) -> PantrixTextStyle {
        let weight = isSelected ? selectedLabelWeight ?? labelWeight : labelWeight
        return typography[labelRole ?? .label].merged(with: PantrixTextStyle(weight: weight))
    }
}

/// What `PantrixTabs` is painted with, for a row that does not take the theme's colours: a colour that is set is used,
/// and one that is left out stays the theme's.
public struct PantrixTabsColors: Hashable, Sendable {
    /// The label and the icon of the selected tab: the theme's `primary`, and on a pill the primary role's
    /// `onContainer`.
    public var selectedContent: Color?
    /// The label and the icon of the other tabs: the theme's `textSecondary`.
    public var unselectedContent: Color?
    /// What marks the selected tab: the theme's `primary`, and for a pill the primary role's `container`.
    public var indicator: Color?
    /// The hairline under the row: the theme's `divider`, or on a fill a share of what is written there.
    public var divider: Color?

    /// Colours that set what they are given of `selectedContent`, `unselectedContent`, `indicator` and `divider`.
    public init(
        selectedContent: Color? = nil,
        unselectedContent: Color? = nil,
        indicator: Color? = nil,
        divider: Color? = nil
    ) {
        self.selectedContent = selectedContent
        self.unselectedContent = unselectedContent
        self.indicator = indicator
        self.divider = divider
    }
}

/// What a row of tabs is painted with, every colour of it.
struct TabsPaint: Hashable {
    let selectedContent: Color
    let unselectedContent: Color
    let indicator: Color
    let divider: Color

    /// - Parameters:
    ///   - own: The colours the row was given.
    ///   - isPill: Whether a pill marks the selected tab.
    ///   - around: What the row stands on.
    @MainActor
    init(_ own: PantrixTabsColors?, isPill: Bool, _ around: Surroundings) {
        let (theme, written) = (around.colors, around.written)
        let primary = theme.primary
        selectedContent =
            own?.selectedContent
            ?? (isPill
                ? theme.contentColor(on: own?.indicator, usual: primary.container, otherwise: primary.onContainer)
                : written ?? primary.color)
        unselectedContent =
            own?.unselectedContent ?? written?.opacity(PantrixOpacity.quietOnFill) ?? theme.textSecondary
        indicator = own?.indicator ?? (isPill ? primary.container : written ?? primary.color)
        divider = own?.divider ?? around.line
    }
}
