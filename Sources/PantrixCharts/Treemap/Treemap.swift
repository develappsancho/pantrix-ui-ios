import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A treemap: a box cut into tiles, each as large as its value is of the whole. It suits a whole of many parts, where a
/// pie would have too many slices to read: the folders of a disk, a budget by its lines, a market by its companies.
/// What is large is seen at once, and the small parts still have their place.
///
/// The chart is given its `items`. Each of them is a tile, or a group whose own items are its tiles: a group's tiles
/// lie together in a block, in the group's colour, with the group's name over them where the block has room for it. The
/// blocks are set out the largest first from where lines start, and in each block its tiles the largest first, every
/// tile as near a square as the cutting lets it be. An item that counts for nothing has no tile.
///
/// ```swift
/// PantrixTreemap(
///     items: [PantrixTreemapItem("photos", "Photos", 48), PantrixTreemapItem("video", "Video", 31)],
///     accessibilityLabel: "What fills the disk",
///     tagKey: "disk"
/// )
/// .frame(height: 240)
/// ```
///
/// A tile has its name and its value written in it where it has room for them, in the one of black and white that reads
/// better on its colour; a tile too small for its name has neither, and the `tooltip` and a screen reader still have
/// both.
///
/// Given a `scale`, every tile is drawn in the shade of its value along it, as a heatmap's cells are, whatever colour
/// its item or its group names. The blocks still lie together under their groups' names, a tile keeps its group's
/// texture, and the `legend` shows the scale with its least and its most.
///
/// A pointer over a tile points at it; a finger does by a tap, and a tap on the tile it points at lets go of it. With
/// the keyboard the chart is one stop: an arrow goes to the nearest tile the way it points, Home and End to the largest
/// tile and the last, and Escape lets go. The tile is ringed. A press, Return or the space bar on it calls `onSelect`.
///
/// To a screen reader the chart is its `accessibilityLabel`, then each tile with its group, its name, its value and its
/// share of the whole, the largest block first. A chart of more than two hundred tiles is told by its label alone.
///
/// The chart fills the room it is given, and in a page that scrolls is as tall as the chart's style says. In a language
/// read from the right the largest tile lies at the right.
public struct PantrixTreemap: View {
    private let items: [PantrixTreemapItem]
    private let scale: PantrixChartColorScale?
    private let labels: PantrixChartDataLabels?
    private let given: ChartGiven

    /// - Parameters:
    ///   - items: The tiles and the groups of tiles. Their keys tell the tiles apart.
    ///   - scale: What shades the tiles by their values, as a heatmap's scale does its cells: where it names no ends,
    ///     they are the least and the most of the tiles' values. Nil, each tile has its own colour or its group's.
    ///   - labels: What is written in the tiles: each tile's name, and under it its value, written as `format` says or
    ///     short where it says nothing. Nil writes nothing in them.
    ///   - legend: Where the scale of shades stands, where the treemap has a `scale`: without one there is nothing for
    ///     it to show. Nil shows none.
    ///   - tooltip: What is shown for the tile that is pointed at: its group as the heading, where it lies in one, and
    ///     under it its name and its value with its share of the whole. A tile has no place to share and no line
    ///     through it: `shared` and `crosshair` are not read. Nil shows none.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button. The scale
    ///     of shades stands under the tiles in the file.
    ///   - state: What the reader points at: the chart's own where none is given. A tile is pointed at by a selection
    ///     whose `x` is its item's key.
    ///   - accessibilityLabel: What the chart shows, in a few words, for a screen reader. Left out, the chart is
    ///     announced by the names of the items it was given.
    ///   - style: This chart's own changes to the theme's `PantrixChartStyle`. Two tiles are a `sliceGap` apart, and
    ///     their corners as round as `barRadius` says.
    ///   - colors: This chart's own colours, in place of the theme's.
    ///   - tagKey: The chart's automation key: the chart is `Treemap_<tagKey>`, and inside it are its tiles together
    ///     `Plot`, a tile `Tile_<number>`, counted from one as the tiles are laid out, the scale `Legend` and the
    ///     tooltip `Tooltip`.
    ///   - onSelect: Called with the tile that is pressed: its key is its `series` and its `x`, its name its `name` and
    ///     its `label`, and its `text` its value with its share of the whole after it.
    ///   - empty: What the chart shows while it has no value to draw, in the place of the theme's words for it.
    public init<Empty: View>(
        items: [PantrixTreemapItem],
        scale: PantrixChartColorScale? = nil,
        labels: PantrixChartDataLabels? = PantrixChartDataLabels(),
        legend: PantrixChartLegend? = PantrixChartLegend(),
        tooltip: PantrixChartTooltip? = PantrixChartTooltip(),
        export: PantrixChartExport? = nil,
        state: PantrixChartState? = nil,
        accessibilityLabel: String? = nil,
        style: PantrixChartStyle? = nil,
        colors: PantrixChartColors? = nil,
        tagKey: String? = nil,
        onSelect: ((PantrixChartPoint) -> Void)? = nil,
        @ViewBuilder empty: @escaping () -> Empty = { EmptyView() }
    ) {
        self.items = items
        self.scale = scale
        self.labels = labels
        given = ChartGiven(
            component: "Treemap",
            part: "tile",
            legend: legend,
            tooltip: tooltip,
            export: export,
            state: state,
            label: accessibilityLabel,
            style: style,
            colors: colors,
            tagKey: tagKey,
            onSelect: onSelect,
            empty: slot(empty)
        )
    }

    public var body: some View {
        ChartHost(given) { site in
            let parts = TreemapParts(
                TreemapModel(items),
                site.look,
                site.strings,
                format: given.tooltip?.format,
                labels: labels,
                scale: scale
            )
            site.tiles(
                parts,
                label: site.strings.saidOfChart(items.map(\.name)),
                frame: site.frame(parts.indexes.isEmpty ? nil : parts.shades, written: parts.written)
            )
        }
    }
}
