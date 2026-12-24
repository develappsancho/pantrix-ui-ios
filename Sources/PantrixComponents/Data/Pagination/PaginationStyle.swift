import PantrixFoundation
import SwiftUI

/// How a `PantrixPagination` lays out its pages.
public enum PantrixPaginationLayout: CaseIterable, Hashable, Sendable {
    /// Previous, the pages by their numbers with the far ones folded into gaps, and next: where people jump between
    /// pages. A row too narrow for it is laid out as the compact one.
    case numbered
    /// Previous, "Page 3 of 10", and next: where people step from one page to the one after it.
    case compact
}

/// `PantrixPagination`'s layout and geometry.
///
/// Each item, a page's number, previous and next, is a square at the least, and the platform's touch target is kept
/// free round it.
public struct PantrixPaginationStyle: PantrixStyleKey {
    /// How the pages are laid out, in a row that has the room.
    public var layout: PantrixPaginationLayout?
    /// How large a page's number, previous and next are. A number too long for it makes its item wider, and the icons
    /// are half of it and 4 points.
    public var itemSize: CGFloat?
    /// The corners of an item, of its fill where it is the page on screen and of its ring.
    public var itemShape: PantrixShapeSpec?
    /// The room between two neighbours of the row.
    public var itemGap: CGFloat?

    /// A style that sets what it is given of `layout`, `itemSize`, `itemShape` and `itemGap`.
    public init(
        layout: PantrixPaginationLayout? = nil,
        itemSize: CGFloat? = nil,
        itemShape: PantrixShapeSpec? = nil,
        itemGap: CGFloat? = nil
    ) {
        self.layout = layout
        self.itemSize = itemSize
        self.itemShape = itemShape
        self.itemGap = itemGap
    }

    public static let name = "pagination"

    public static let preset = PantrixPaginationStyle(
        layout: .numbered,
        itemSize: 36,
        itemShape: .full,
        itemGap: 4
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixPaginationStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixPaginationStyle(
            itemSize: overrides.dimension("pagination.itemSize"),
            itemShape: overrides.shape("pagination.itemShape"),
            itemGap: overrides.dimension("pagination.itemGap")
        )
    }

    public func merged(with other: PantrixPaginationStyle?) -> PantrixPaginationStyle {
        PantrixPaginationStyle(
            layout: other?.layout ?? layout,
            itemSize: other?.itemSize ?? itemSize,
            itemShape: other?.itemShape ?? itemShape,
            itemGap: other?.itemGap ?? itemGap
        )
    }

    /// The gap follows the density. The items do not.
    public func scaled(by scale: CGFloat) -> PantrixPaginationStyle {
        var style = self
        style.itemGap = itemGap.scaled(by: scale)
        return style
    }
}

/// What a `PantrixPagination` is painted with, for a row that does not take the theme's colours: a colour that is set
/// is used, and one that is left out stays the theme's.
///
/// A row has no fill of its own and stands on what is behind it. On a fill all of the row is written in what is written
/// there, and the page on screen is told by a share of the same colour.
public struct PantrixPaginationColors: Hashable, Sendable {
    /// The numbers of the pages that are not on screen, and the words of a row that has no room for numbers: the
    /// theme's `textPrimary`.
    public var content: Color?
    /// Previous and next, and the marks that stand for the pages folded away: the theme's `textSecondary`.
    public var control: Color?
    /// The fill of the page on screen: the primary role's `container`.
    public var selectedContainer: Color?
    /// The number of the page on screen: what the theme pairs with `selectedContainer`.
    public var selectedContent: Color?

    /// Colours that set what they are given of `content`, `control`, `selectedContainer` and `selectedContent`.
    public init(
        content: Color? = nil,
        control: Color? = nil,
        selectedContainer: Color? = nil,
        selectedContent: Color? = nil
    ) {
        self.content = content
        self.control = control
        self.selectedContainer = selectedContainer
        self.selectedContent = selectedContent
    }
}

/// What a row is drawn in where it stands, each colour settled.
struct PaginationPaint: Hashable {
    let content: Color
    let control: Color
    let selectedContainer: Color
    let selectedContent: Color

    /// - Parameter around: What is written on the fill the row stands on, or nil on the theme's own grounds.
    init(_ own: PantrixPaginationColors?, isEnabled: Bool, around: Color?, in theme: PantrixColors) {
        let primary = theme.primary
        let given = own?.content ?? around ?? theme.textPrimary
        guard isEnabled else {
            let faded = around.map { _ in given.disabledOnAFill }
            content = faded ?? theme.textDisabled
            control = content
            selectedContainer = faded?.opacity(Self.selectedOnAFill) ?? theme.disabledContainer
            selectedContent = faded ?? theme.disabledContent
            return
        }
        content = given
        control = own?.control ?? around ?? theme.textSecondary
        selectedContainer = own?.selectedContainer ?? around?.opacity(Self.selectedOnAFill) ?? primary.container
        // A share of what is written on the fill is no fill a role has: the number on it is written as the others.
        selectedContent =
            own?.selectedContent
            ?? (around != nil && own?.selectedContainer == nil
                ? given
                : theme.contentColor(
                    on: own?.selectedContainer,
                    usual: primary.container,
                    otherwise: primary.onContainer
                ))
    }

    /// How much of what is written on a fill the fill of the page on screen is, where the row stands on one.
    private static let selectedOnAFill = 0.16
}
