import PantrixFoundation
import SwiftUI

/// `PantrixTreeView`'s geometry, and a `PantrixLazyTreeView`'s: how tall a row is, how far each level steps in, how
/// large the twisty is, and the type the labels are set in.
///
/// A row is a row of iOS's own list, which is what a tree is made of, and is never lower than the platform's touch
/// target.
public struct PantrixTreeViewStyle: PantrixStyleKey {
    /// The corners of a chosen row's fill.
    public var shape: PantrixShapeSpec?
    /// The least height of a row. A larger type makes it taller.
    public var rowHeight: CGFloat?
    /// How far a level steps in from the one it stands under.
    public var indent: CGFloat?
    /// How large the twisty, a node's own icon and the spinner of a branch that loads are.
    public var iconSize: PantrixIconSizeSpec?
    /// The room between the twisty, the checkbox, the icon, the label and what stands at the row's end.
    public var gap: CGFloat?
    /// The room between a row's sides and what it holds.
    public var horizontalPadding: CGFloat?
    /// How thick the lines are that run down from an open branch where the tree draws them.
    public var guideWidth: CGFloat?
    /// The type the rows' labels are set in: the body, or the code's for the keys of a document.
    public var labelRole: PantrixTypeRole?

    /// A style that sets what it is given of `shape`, `rowHeight`, `indent`, `iconSize`, `gap`, `horizontalPadding`,
    /// `guideWidth` and `labelRole`.
    public init(
        shape: PantrixShapeSpec? = nil,
        rowHeight: CGFloat? = nil,
        indent: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        gap: CGFloat? = nil,
        horizontalPadding: CGFloat? = nil,
        guideWidth: CGFloat? = nil,
        labelRole: PantrixTypeRole? = nil
    ) {
        self.shape = shape
        self.rowHeight = rowHeight
        self.indent = indent
        self.iconSize = iconSize
        self.gap = gap
        self.horizontalPadding = horizontalPadding
        self.guideWidth = guideWidth
        self.labelRole = labelRole
    }

    public static let name = "treeView"

    public static let preset = PantrixTreeViewStyle(
        shape: .small,
        rowHeight: 44,
        indent: 20,
        iconSize: .large,
        gap: 8,
        horizontalPadding: 8,
        guideWidth: 1,
        labelRole: .body
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixTreeViewStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixTreeViewStyle(
            shape: overrides.shape("treeView.shape"),
            rowHeight: overrides.dimension("treeView.rowHeight"),
            indent: overrides.dimension("treeView.indent"),
            iconSize: overrides.iconSize("treeView.iconSize"),
            gap: overrides.dimension("treeView.gap"),
            horizontalPadding: overrides.dimension("treeView.horizontalPadding"),
            guideWidth: overrides.dimension("treeView.guideWidth")
        )
    }

    public func merged(with other: PantrixTreeViewStyle?) -> PantrixTreeViewStyle {
        PantrixTreeViewStyle(
            shape: other?.shape ?? shape,
            rowHeight: other?.rowHeight ?? rowHeight,
            indent: other?.indent ?? indent,
            iconSize: other?.iconSize ?? iconSize,
            gap: other?.gap ?? gap,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            guideWidth: other?.guideWidth ?? guideWidth,
            labelRole: other?.labelRole ?? labelRole
        )
    }

    /// The row's height, the gap and the padding follow the density. The indent, the icons, the guides, the corners and
    /// the type do not.
    public func scaled(by scale: CGFloat) -> PantrixTreeViewStyle {
        var style = self
        style.rowHeight = rowHeight.scaled(by: scale)
        style.gap = gap.scaled(by: scale)
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        return style
    }
}

/// What a `PantrixTreeView` or a `PantrixLazyTreeView` is painted with, for a tree that does not take the theme's
/// colours: a colour that is set is used, and one that is left out stays the theme's.
///
/// A `container` that is one of the theme's role colours brings the colour the theme pairs with it for the rows, and a
/// `selectedContainer` its pair for the chosen row, unless those are given too.
public struct PantrixTreeViewColors: Hashable, Sendable {
    /// The fill behind the rows: none, unless given.
    public var container: Color?
    /// A row's label and its icon: the theme's `textPrimary`, or what is written on the fill the tree stands on.
    public var content: Color?
    /// The fill behind the chosen row: the primary role's `container`.
    public var selectedContainer: Color?
    /// The chosen row's label, icon and twisty: the colour that reads on `selectedContainer`.
    public var selectedContent: Color?
    /// The lines that run down from an open branch: the theme's `divider`, and on a fill a share of `content`.
    public var guide: Color?
    /// What is laid behind the letters a filter found: the theme's warning role softened, and on a fill a share of what
    /// is written there.
    public var match: Color?

    /// Colours that set what they are given of `container`, `content`, `selectedContainer`, `selectedContent`, `guide`
    /// and `match`.
    public init(
        container: Color? = nil,
        content: Color? = nil,
        selectedContainer: Color? = nil,
        selectedContent: Color? = nil,
        guide: Color? = nil,
        match: Color? = nil
    ) {
        self.container = container
        self.content = content
        self.selectedContainer = selectedContainer
        self.selectedContent = selectedContent
        self.guide = guide
        self.match = match
    }
}

/// What a tree and its rows are drawn in, each colour settled.
struct TreeViewPaint: Hashable {
    /// The fill, or nil where the tree has none of its own.
    let container: Color?
    let content: Color
    /// The twisty, and what stands at a row's end.
    let quiet: Color
    let selectedContainer: Color
    let selectedContent: Color
    /// A row that cannot be chosen or checked.
    let disabled: Color
    let guide: Color
    let match: Color
    /// The letters a filter found, or nil where they keep their own colour.
    let onMatch: Color?
    let ring: Color

    /// - Parameter around: What is written on the fill the tree stands on, or nil on the theme's own grounds.
    init(_ own: PantrixTreeViewColors?, around: Color?, in theme: PantrixColors) {
        let isOnAGround = own?.container.map(theme.isGround) ?? (around == nil)
        let content =
            own?.content
            ?? own?.container.map { theme.contentColor(on: $0, usual: theme.surface, otherwise: theme.textPrimary) }
            ?? around ?? theme.textPrimary
        let primary = theme.primary
        // The theme draws its line for its own grounds. On a fill a line is told by what is written there.
        let line = isOnAGround ? theme.divider : content.asLineOnAFill
        container = own?.container
        self.content = content
        quiet = isOnAGround && own?.content == nil ? theme.textSecondary : content
        selectedContainer = own?.selectedContainer ?? primary.container
        selectedContent =
            own?.selectedContent
            ?? theme.contentColor(on: own?.selectedContainer, usual: primary.container, otherwise: primary.onContainer)
        disabled = isOnAGround ? theme.textDisabled : content.disabledOnAFill
        guide = own?.guide ?? line
        match = own?.match ?? (isOnAGround ? theme.warning.container : line)
        // A role's fill is written in the role's own pair. What no role has is laid under letters that stay as they
        // are.
        onMatch = theme.contentColor(for: match)
        ring = isOnAGround ? theme.focusRing : content
    }

    var pairs: [PantrixContrastPair] {
        let ground = container ?? .clear
        return [
            .init("content on container", content, on: ground, need: .text),
            .init("quiet text on container", quiet, on: ground, need: .text),
            .init("selectedContent on selectedContainer", selectedContent, on: selectedContainer, need: .text),
            .init("onMatch on match", onMatch ?? content, on: match, need: .text)
        ]
    }
}
