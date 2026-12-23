import PantrixFoundation
import SwiftUI

/// `PantrixAccordion`'s geometry: the room in a section's header and round what the header opens, and the edge.
public struct PantrixAccordionStyle: PantrixStyleKey {
    /// The corners of the edge round the set in a bordered accordion, and round each section in a separated one.
    public var shape: PantrixShapeSpec?
    /// The least height of a header, where a finger does not need more.
    public var headerMinHeight: CGFloat?
    /// The room between a header's sides and what it holds.
    public var horizontalPadding: CGFloat?
    /// The room over and under a header's lines, where they need more than the least height.
    public var verticalPadding: CGFloat?
    /// The room at the sides of what an open section shows, and under it.
    public var contentPadding: CGFloat?
    /// The room between a header's icon, its title, what it has at its end and its chevron.
    public var iconGap: CGFloat?
    /// The size of a header's icon and of its chevron.
    public var iconSize: PantrixIconSizeSpec?
    /// How thick the lines between sections and the edges are. Nought draws none.
    public var borderWidth: CGFloat?
    /// The room between one section and the next in a separated accordion.
    public var sectionGap: CGFloat?

    /// A style that sets what it is given of `shape`, `headerMinHeight`, `horizontalPadding`, `verticalPadding`,
    /// `contentPadding`, `iconGap`, `iconSize`, `borderWidth` and `sectionGap`.
    public init(
        shape: PantrixShapeSpec? = nil,
        headerMinHeight: CGFloat? = nil,
        horizontalPadding: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        contentPadding: CGFloat? = nil,
        iconGap: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        borderWidth: CGFloat? = nil,
        sectionGap: CGFloat? = nil
    ) {
        self.shape = shape
        self.headerMinHeight = headerMinHeight
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.contentPadding = contentPadding
        self.iconGap = iconGap
        self.iconSize = iconSize
        self.borderWidth = borderWidth
        self.sectionGap = sectionGap
    }

    public static let name = "accordion"

    public static let preset = PantrixAccordionStyle(
        shape: .large,
        headerMinHeight: 44,
        horizontalPadding: 16,
        verticalPadding: 10,
        contentPadding: 16,
        iconGap: 12,
        iconSize: .extraLarge,
        borderWidth: 1,
        sectionGap: 8
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixAccordionStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixAccordionStyle(
            shape: overrides.shape("accordion.shape"),
            headerMinHeight: overrides.dimension("accordion.headerMinHeight"),
            horizontalPadding: overrides.dimension("accordion.horizontalPadding"),
            verticalPadding: overrides.dimension("accordion.verticalPadding"),
            contentPadding: overrides.dimension("accordion.contentPadding"),
            iconGap: overrides.dimension("accordion.iconGap"),
            iconSize: overrides.iconSize("accordion.iconSize"),
            borderWidth: overrides.dimension("accordion.borderWidth"),
            sectionGap: overrides.dimension("accordion.sectionGap")
        )
    }

    public func merged(with other: PantrixAccordionStyle?) -> PantrixAccordionStyle {
        PantrixAccordionStyle(
            shape: other?.shape ?? shape,
            headerMinHeight: other?.headerMinHeight ?? headerMinHeight,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            contentPadding: other?.contentPadding ?? contentPadding,
            iconGap: other?.iconGap ?? iconGap,
            iconSize: other?.iconSize ?? iconSize,
            borderWidth: other?.borderWidth ?? borderWidth,
            sectionGap: other?.sectionGap ?? sectionGap
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixAccordionStyle {
        var style = self
        style.headerMinHeight = headerMinHeight.scaled(by: scale)
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.verticalPadding = verticalPadding.scaled(by: scale)
        style.contentPadding = contentPadding.scaled(by: scale)
        style.iconGap = iconGap.scaled(by: scale)
        style.sectionGap = sectionGap.scaled(by: scale)
        return style
    }
}

/// What a `PantrixAccordion` is painted with, for one that does not take the theme's colours: a colour that is set is
/// used, and one that is left out stays the theme's.
public struct PantrixAccordionColors: Hashable, Sendable {
    /// The fill behind the sections: none in a plain and in a bordered accordion, which stand on what is behind them,
    /// and the theme's `surface` under each section of a separated one.
    public var container: Color?
    /// A header's title and its icon, and what a section shows where that gives no colour of its own: the theme's
    /// `textPrimary`, or on a fill the colour that reads there.
    public var content: Color?
    /// The lines between sections, and the edges: the theme's `divider`, or on a fill a share of `content`.
    public var divider: Color?

    /// Colours that set what they are given of `container`, `content` and `divider`.
    public init(container: Color? = nil, content: Color? = nil, divider: Color? = nil) {
        self.container = container
        self.content = content
        self.divider = divider
    }
}

/// What an accordion is painted with, every colour of it.
struct AccordionPaint: Hashable {
    let container: Color
    let title: Color
    let quiet: Color
    let disabled: Color
    let divider: Color
    /// What a section's slots and its content are drawn in, or nil where each has a colour of its own.
    let slots: Color?
    let ring: Color

    /// - Parameters:
    ///   - own: The colours the accordion was given.
    ///   - variant: How its sections are told apart.
    ///   - around: The content colour where the accordion stands, or nil.
    ///   - theme: The theme's colours.
    init(
        _ own: PantrixAccordionColors?,
        _ variant: PantrixAccordionVariant,
        around: Color?,
        in theme: PantrixColors
    ) {
        // A fill of its own covers what is behind it. Without one the accordion stands on that, and is written as what
        // stands there is.
        let isFilled = own?.container != nil || variant == .separated
        let isOnAGround = (own?.container.map(theme.isGround) ?? true) && (isFilled || around == nil)
        let written = isFilled ? theme.textPrimary : around ?? theme.textPrimary
        let content =
            own?.content ?? theme.contentColor(on: own?.container, usual: theme.surface, otherwise: written)
        let isTheThemes = isOnAGround && own?.content == nil
        container = own?.container ?? (isFilled ? theme.surface : .clear)
        title = content
        quiet = isTheThemes ? theme.textSecondary : content
        disabled = isOnAGround ? theme.textDisabled : content.disabledOnAFill
        divider = own?.divider ?? (isOnAGround ? theme.divider : content.asLineOnAFill)
        slots = isTheThemes ? nil : content
        ring = isOnAGround ? theme.focusRing : content
    }
}
