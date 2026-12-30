import PantrixFoundation
import SwiftUI

/// `PantrixSidebar`'s geometry: how wide it is as a column and as a rail, its rows, and the marks it draws.
public struct PantrixSidebarStyle: PantrixStyleKey {
    /// How wide the sidebar is.
    public var width: CGFloat?
    /// How wide it is as a rail.
    public var collapsedWidth: CGFloat?
    /// The least a row is tall, where a finger does not need more.
    public var rowHeight: CGFloat?
    /// The least a row inside a section is tall.
    public var childRowHeight: CGFloat?
    /// A row's corners.
    public var shape: PantrixShapeSpec?
    /// The room beside a row, and inside it before what it holds.
    public var horizontalPadding: CGFloat?
    /// The size of a row's icon.
    public var iconSize: PantrixIconSizeSpec?
    /// The size of a rail's icon.
    public var collapsedIconSize: PantrixIconSizeSpec?
    /// The room between a row's icon and its name.
    public var iconGap: CGFloat?
    /// How far a row inside a section stands in.
    public var childIndent: CGFloat?
    /// How thick the line is that ties a section's rows to it. Nought draws none.
    public var guideWidth: CGFloat?
    /// How thick the bar is that marks the current row at the sidebar's edge.
    public var markerSize: CGFloat?
    /// Whether the column marks the current row with that bar as the rail does.
    public var columnMarker: Bool?
    /// Whether a line parts the header from the rows under it, on the column and on the rail: it does unless this says
    /// no. The lines over the pinned rows and the footer are not told by it.
    public var headerDivider: Bool?

    /// A style that sets what it is given of `width`, `collapsedWidth`, `rowHeight`, `childRowHeight`, `shape`,
    /// `horizontalPadding`, `iconSize`, `collapsedIconSize`, `iconGap`, `childIndent`, `guideWidth`, `markerSize`,
    /// `columnMarker` and `headerDivider`.
    public init(
        width: CGFloat? = nil,
        collapsedWidth: CGFloat? = nil,
        rowHeight: CGFloat? = nil,
        childRowHeight: CGFloat? = nil,
        shape: PantrixShapeSpec? = nil,
        horizontalPadding: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        collapsedIconSize: PantrixIconSizeSpec? = nil,
        iconGap: CGFloat? = nil,
        childIndent: CGFloat? = nil,
        guideWidth: CGFloat? = nil,
        markerSize: CGFloat? = nil,
        columnMarker: Bool? = nil,
        headerDivider: Bool? = nil
    ) {
        self.width = width
        self.collapsedWidth = collapsedWidth
        self.rowHeight = rowHeight
        self.childRowHeight = childRowHeight
        self.shape = shape
        self.horizontalPadding = horizontalPadding
        self.iconSize = iconSize
        self.collapsedIconSize = collapsedIconSize
        self.iconGap = iconGap
        self.childIndent = childIndent
        self.guideWidth = guideWidth
        self.markerSize = markerSize
        self.columnMarker = columnMarker
        self.headerDivider = headerDivider
    }

    public static let name = "sidebar"

    public static let preset = PantrixSidebarStyle(
        width: 248,
        collapsedWidth: 76,
        rowHeight: 44,
        childRowHeight: 40,
        shape: .medium,
        horizontalPadding: 12,
        iconSize: .large,
        collapsedIconSize: .extraLarge,
        iconGap: 12,
        childIndent: 32,
        guideWidth: 1,
        markerSize: 4
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixSidebarStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixSidebarStyle(
            width: overrides.dimension("sidebar.width"),
            collapsedWidth: overrides.dimension("sidebar.collapsedWidth"),
            rowHeight: overrides.dimension("sidebar.rowHeight"),
            childRowHeight: overrides.dimension("sidebar.childRowHeight"),
            shape: overrides.shape("sidebar.shape"),
            horizontalPadding: overrides.dimension("sidebar.horizontalPadding"),
            iconSize: overrides.iconSize("sidebar.iconSize"),
            collapsedIconSize: overrides.iconSize("sidebar.collapsedIconSize"),
            iconGap: overrides.dimension("sidebar.iconGap"),
            childIndent: overrides.dimension("sidebar.childIndent"),
            guideWidth: overrides.dimension("sidebar.guideWidth"),
            markerSize: overrides.dimension("sidebar.markerSize"),
            columnMarker: overrides.flag("sidebar.columnMarker"),
            headerDivider: overrides.flag("sidebar.headerDivider")
        )
    }

    public func merged(with other: PantrixSidebarStyle?) -> PantrixSidebarStyle {
        PantrixSidebarStyle(
            width: other?.width ?? width,
            collapsedWidth: other?.collapsedWidth ?? collapsedWidth,
            rowHeight: other?.rowHeight ?? rowHeight,
            childRowHeight: other?.childRowHeight ?? childRowHeight,
            shape: other?.shape ?? shape,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            iconSize: other?.iconSize ?? iconSize,
            collapsedIconSize: other?.collapsedIconSize ?? collapsedIconSize,
            iconGap: other?.iconGap ?? iconGap,
            childIndent: other?.childIndent ?? childIndent,
            guideWidth: other?.guideWidth ?? guideWidth,
            markerSize: other?.markerSize ?? markerSize,
            columnMarker: other?.columnMarker ?? columnMarker,
            headerDivider: other?.headerDivider ?? headerDivider
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixSidebarStyle {
        var style = self
        style.rowHeight = rowHeight.scaled(by: scale)
        style.childRowHeight = childRowHeight.scaled(by: scale)
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.iconGap = iconGap.scaled(by: scale)
        return style
    }
}

/// What a `PantrixSidebar` is painted with, for one that does not take the theme's colours: a colour that is set is
/// used, and one that is left out stays the theme's.
public struct PantrixSidebarColors: Hashable, Sendable {
    /// The sidebar's fill: the theme's `surface`.
    public var container: Color?
    /// A section's name: the theme's `textPrimary`. On a fill of the caller's the other rows are drawn in it too.
    public var content: Color?
    /// The fill of the current row: the primary role's `container`.
    public var selectedContainer: Color?
    /// What is written on it: the primary role's `onContainer`.
    public var selectedContent: Color?
    /// The lines: the theme's `divider`.
    public var divider: Color?
    /// The bar that marks the current row at the edge: the primary role's `color`.
    public var marker: Color?

    /// Colours that set what they are given of `container`, `content`, `selectedContainer`, `selectedContent`,
    /// `divider` and `marker`.
    public init(
        container: Color? = nil,
        content: Color? = nil,
        selectedContainer: Color? = nil,
        selectedContent: Color? = nil,
        divider: Color? = nil,
        marker: Color? = nil
    ) {
        self.container = container
        self.content = content
        self.selectedContainer = selectedContainer
        self.selectedContent = selectedContent
        self.divider = divider
        self.marker = marker
    }
}

/// What a sidebar is painted with, every colour of it.
struct SidebarPaint: Hashable {
    let container: Color
    let content: Color
    let quiet: Color
    let selectedContainer: Color
    let selectedContent: Color
    let disabled: Color
    let divider: Color
    /// What stands in the header and the footer is drawn in, or nil where each thing has a colour of its own.
    let slots: Color?
    let disabledContainer: Color
    let disabledContent: Color
    let marker: Color
    private let ring: Color?
    private let selectedRing: Color?

    init(_ own: PantrixSidebarColors?, in theme: PantrixColors) {
        let primary = theme.primary
        let fill = own?.container ?? theme.surface
        let isOnAGround = theme.isGround(fill)
        let content =
            own?.content
            ?? theme.contentColor(on: own?.container, usual: theme.surface, otherwise: theme.textPrimary)
        container = fill
        self.content = content
        // The theme writes a second and a disabled text, and draws its line, for its own grounds alone.
        quiet = isOnAGround ? theme.textSecondary : content
        selectedContainer = own?.selectedContainer ?? primary.container
        selectedContent =
            own?.selectedContent
            ?? theme.contentColor(
                on: own?.selectedContainer,
                usual: primary.container,
                otherwise: primary.onContainer
            )
        disabled = isOnAGround ? theme.textDisabled : content.disabledOnAFill
        divider = own?.divider ?? (isOnAGround ? theme.divider : content.asLineOnAFill)
        slots = isOnAGround && own?.content == nil ? nil : content
        disabledContainer = theme.disabledContainer
        disabledContent = theme.disabledContent
        marker = own?.marker ?? (isOnAGround ? primary.color : content)
        ring = isOnAGround ? theme.focusRing : nil
        selectedRing = isOnAGround && selectedContainer == primary.container ? theme.focusRing : nil
    }

    /// The fill of a destination, or nil for none, and what is written on it.
    func destination(isCurrent: Bool, isEnabled: Bool) -> (fill: Color?, ink: Color) {
        switch (isCurrent, isEnabled) {
        case (true, true): (selectedContainer, selectedContent)
        case (true, false): (disabledContainer, disabledContent)
        case (false, true): (nil, quiet)
        case (false, false): (nil, disabled)
        }
    }

    func ring(isFilled: Bool, ink: Color) -> Color { (isFilled ? selectedRing : ring) ?? ink }
}
