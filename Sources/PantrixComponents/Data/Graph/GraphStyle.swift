import PantrixFoundation
import SwiftUI

/// `PantrixGraph`'s geometry: its cards' frames, the room between its layers and its cards, its links and its ground.
public struct PantrixGraphStyle: PantrixStyleKey {
    /// A card's shape.
    public var shape: PantrixShapeSpec?
    /// How high a card stands off the ground, by its shadow. Zero has none.
    public var elevation: CGFloat?
    /// How wide the edge around a card is.
    public var borderWidth: CGFloat?
    /// How wide the edge around the chosen card is.
    public var selectedBorderWidth: CGFloat?
    /// The room between two layers, which the links cross and their labels are written in.
    public var layerGap: CGFloat?
    /// The room between two cards of one layer, and between two subtrees.
    public var siblingGap: CGFloat?
    /// The room around the cards, between them and the ground's edge.
    public var contentPadding: CGFloat?
    /// How wide a link is drawn.
    public var linkWidth: CGFloat?
    /// How a link is drawn.
    public var linkShape: PantrixGraphLinkShape?
    /// How long the head at the end of a link is, which points at the node it goes to. Zero has none.
    public var arrowSize: CGFloat?
    /// How far apart the dots of the ground stand, at the graph's own size.
    public var dotSpacing: CGFloat?
    /// How wide a dot of the ground is.
    public var dotSize: CGFloat?
    /// How far the graph's own zoom buttons stand from the corner of its view.
    public var zoomPadding: CGFloat?
    /// The type a link's label is written in.
    public var labelRole: PantrixTypeRole?

    /// A style that sets what it is given of `shape`, `elevation`, `borderWidth`, `selectedBorderWidth`, `layerGap`,
    /// `siblingGap`, `contentPadding`, `linkWidth`, `linkShape`, `arrowSize`, `dotSpacing`, `dotSize`, `zoomPadding`
    /// and `labelRole`.
    public init(
        shape: PantrixShapeSpec? = nil,
        elevation: CGFloat? = nil,
        borderWidth: CGFloat? = nil,
        selectedBorderWidth: CGFloat? = nil,
        layerGap: CGFloat? = nil,
        siblingGap: CGFloat? = nil,
        contentPadding: CGFloat? = nil,
        linkWidth: CGFloat? = nil,
        linkShape: PantrixGraphLinkShape? = nil,
        arrowSize: CGFloat? = nil,
        dotSpacing: CGFloat? = nil,
        dotSize: CGFloat? = nil,
        zoomPadding: CGFloat? = nil,
        labelRole: PantrixTypeRole? = nil
    ) {
        self.shape = shape
        self.elevation = elevation
        self.borderWidth = borderWidth
        self.selectedBorderWidth = selectedBorderWidth
        self.layerGap = layerGap
        self.siblingGap = siblingGap
        self.contentPadding = contentPadding
        self.linkWidth = linkWidth
        self.linkShape = linkShape
        self.arrowSize = arrowSize
        self.dotSpacing = dotSpacing
        self.dotSize = dotSize
        self.zoomPadding = zoomPadding
        self.labelRole = labelRole
    }

    public static let name = "graph"

    public static let preset = PantrixGraphStyle(
        shape: .medium,
        elevation: 0,
        borderWidth: 1,
        selectedBorderWidth: 2,
        layerGap: 64,
        siblingGap: 16,
        contentPadding: 16,
        linkWidth: 1.5,
        linkShape: .curve,
        arrowSize: 0,
        dotSpacing: 16,
        dotSize: 2,
        zoomPadding: 12,
        labelRole: .caption
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixGraphStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixGraphStyle(
            shape: overrides.shape("graph.shape"),
            elevation: overrides.dimension("graph.elevation"),
            borderWidth: overrides.dimension("graph.borderWidth"),
            selectedBorderWidth: overrides.dimension("graph.selectedBorderWidth"),
            layerGap: overrides.dimension("graph.layerGap"),
            siblingGap: overrides.dimension("graph.siblingGap"),
            contentPadding: overrides.dimension("graph.contentPadding"),
            linkWidth: overrides.dimension("graph.linkWidth"),
            arrowSize: overrides.dimension("graph.arrowSize"),
            dotSpacing: overrides.dimension("graph.dotSpacing"),
            dotSize: overrides.dimension("graph.dotSize"),
            zoomPadding: overrides.dimension("graph.zoomPadding")
        )
    }

    public func merged(with other: PantrixGraphStyle?) -> PantrixGraphStyle {
        PantrixGraphStyle(
            shape: other?.shape ?? shape,
            elevation: other?.elevation ?? elevation,
            borderWidth: other?.borderWidth ?? borderWidth,
            selectedBorderWidth: other?.selectedBorderWidth ?? selectedBorderWidth,
            layerGap: other?.layerGap ?? layerGap,
            siblingGap: other?.siblingGap ?? siblingGap,
            contentPadding: other?.contentPadding ?? contentPadding,
            linkWidth: other?.linkWidth ?? linkWidth,
            linkShape: other?.linkShape ?? linkShape,
            arrowSize: other?.arrowSize ?? arrowSize,
            dotSpacing: other?.dotSpacing ?? dotSpacing,
            dotSize: other?.dotSize ?? dotSize,
            zoomPadding: other?.zoomPadding ?? zoomPadding,
            labelRole: other?.labelRole ?? labelRole
        )
    }

    /// The rooms follow the density. The edges, the links, the dots and the corners do not.
    public func scaled(by scale: CGFloat) -> PantrixGraphStyle {
        var style = self
        style.layerGap = layerGap.scaled(by: scale)
        style.siblingGap = siblingGap.scaled(by: scale)
        style.contentPadding = contentPadding.scaled(by: scale)
        style.zoomPadding = zoomPadding.scaled(by: scale)
        return style
    }
}

/// What a `PantrixGraph` is painted with, where it does not take the theme's colours: a colour that is set is used, and
/// one that is left out stays the theme's.
public struct PantrixGraphColors: Hashable, Sendable {
    /// The fill behind the cards: the theme's `background`.
    public var ground: Color?
    /// The dots of the ground: the theme's `divider`.
    public var dots: Color?
    /// A card's fill: the theme's `surface`.
    public var node: Color?
    /// What a card's content is written in where it sets no colour of its own: what reads on `node`.
    public var content: Color?
    /// The edge around a card: the theme's `border`.
    public var border: Color?
    /// The edge around the chosen card: the primary role's colour.
    public var selectedBorder: Color?
    /// A link: the theme's `textDisabled`, quieter than the cards it joins.
    public var link: Color?
    /// A link's label, written on a patch of `ground` over the link: the theme's `textSecondary`.
    public var linkLabel: Color?
    /// The ring around the card the keys are on: the theme's `focusRing`.
    public var focusRing: Color?

    /// Colours that set what they are given of `ground`, `dots`, `node`, `content`, `border`, `selectedBorder`, `link`,
    /// `linkLabel` and `focusRing`.
    public init(
        ground: Color? = nil,
        dots: Color? = nil,
        node: Color? = nil,
        content: Color? = nil,
        border: Color? = nil,
        selectedBorder: Color? = nil,
        link: Color? = nil,
        linkLabel: Color? = nil,
        focusRing: Color? = nil
    ) {
        self.ground = ground
        self.dots = dots
        self.node = node
        self.content = content
        self.border = border
        self.selectedBorder = selectedBorder
        self.link = link
        self.linkLabel = linkLabel
        self.focusRing = focusRing
    }
}

/// What a graph is drawn in, each colour settled.
struct GraphPaint: Hashable {
    let ground: Color
    let dots: Color
    let node: Color
    let content: Color
    let border: Color
    let selectedBorder: Color
    let link: Color
    let linkLabel: Color
    let focusRing: Color

    init(_ own: PantrixGraphColors?, in theme: PantrixColors) {
        ground = own?.ground ?? theme.background
        dots = own?.dots ?? theme.divider
        node = own?.node ?? theme.surface
        content = own?.content ?? theme.contentColor(on: own?.node, usual: theme.surface, otherwise: theme.textPrimary)
        border = own?.border ?? theme.border
        selectedBorder = own?.selectedBorder ?? theme.primary.color
        link = own?.link ?? theme.textDisabled
        linkLabel = own?.linkLabel ?? theme.textSecondary
        focusRing = own?.focusRing ?? theme.focusRing
    }

    var pairs: [PantrixContrastPair] {
        [
            .init("content on node", content, on: node, need: .text),
            .init("linkLabel on ground", linkLabel, on: ground, need: .text),
            .init("selectedBorder on ground", selectedBorder, on: ground, need: .mark)
        ]
    }
}
