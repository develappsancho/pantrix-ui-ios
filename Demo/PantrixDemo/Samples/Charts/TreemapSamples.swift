import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A box cut into tiles: each tile as large as its value is of the whole. It suits a whole of many parts, where a pie
/// would have too many slices to read: the folders of a disk, a budget by its lines, a market by its companies. What is
/// large is seen at once, and the small parts have their place too.
///
/// The chart is given its items. Each `PantrixTreemapItem` is a tile, or a group whose own items are its tiles
/// (`children`). A group's tiles lie together in a block, in the group's colour, with the group's name over them where
/// there is room. The blocks are set out from the largest on, and so are the tiles in each block.
///
/// - **What is written in a tile.** With `labels` each tile has its name written in it and under it its value, in the
///   one of black and white that reads better on its colour. A tile with no room for its name has neither; the tooltip
///   and VoiceOver say both.
/// - **Groups.** An item that gives `children` is a group: its value is the sum of its tiles, and a value given to it
///   is not read.
/// - **Colour.** Each item given takes the one of the theme's chart colours that falls to its place; a group's tiles
///   are in the group's colour. `color` gives an item or a tile a colour of its own.
/// - **Shaded by value.** Given a `scale`, every tile is drawn in its value's shade on the scale, as a heatmap's cells
///   are (`PantrixChartColorScale`): a large tile lies nearer the scale's end. The item's and the group's colours are
///   not read then; the blocks and the groups' names stay. The scale bar stands where `legend` says.
/// - **The tile pointed at.** The tile that is tapped, or that an iPad's pointer is over, is ringed, and the tooltip
///   writes its group, its name, its value and its share of the whole. A second tap on the tile lets go of it.
/// - **Keyboard.** With a keyboard attached the chart is one stop: an arrow goes to the nearest tile the way it points;
///   Home and End go to the largest tile and the last, Escape lets go, Return and the space bar press the tile that is
///   pointed at.
/// - **State and pressing.** The tile that is pointed at is kept in `PantrixChartState`, as a selection whose `x` is
///   the item's key. `onSelect` gives the tile that is pressed.
/// - **VoiceOver.** The chart says its `accessibilityLabel`, then each tile from the largest block on, with its group,
///   its name, its value and its share. A chart of more than two hundred tiles is told by its `accessibilityLabel`
///   alone.
/// - **Direction.** In a language read from right to left the largest tile lies at the right.
/// - **Export.** `export` puts a button over the chart: the chart is made, as it is on the screen and without the part
///   that is pointed at or its tooltip, into a PNG, an SVG or a PDF file and handed to the app.
/// - **Automation.** `Treemap_<tagKey>`; the tiles `.Plot`, a tile `.Tile_<number>`, the scale `.Legend`, the tooltip
///   `.Tooltip`.
enum TreemapSamples: DemoSamples {
    static let api = [
        "PantrixTreemap", "PantrixTreemapItem", "PantrixChartColorScale", "PantrixChartDataLabels",
        "PantrixChartLegend", "PantrixChartTooltip", "PantrixChartStyle"
    ]

    static let examples = [
        DemoExample("What fills a disk") { TreemapPlainSample() },
        DemoExample("Groups") { TreemapGroupedSample() },
        DemoExample("Shaded by value") { TreemapShadedSample() },
        DemoExample("Pressing a tile") { TreemapPressedSample() },
        DemoExample("Export") { TreemapExportedSample() }
    ]
}

extension PantrixTreemapItem {
    /// The folders of a disk, in gigabytes.
    fileprivate static var diskFolders: [PantrixTreemapItem] {
        [
            PantrixTreemapItem("photos", String(localized: "Photos"), 148),
            PantrixTreemapItem("video", String(localized: "Videos"), 96),
            PantrixTreemapItem("apps", String(localized: "Apps"), 64),
            PantrixTreemapItem("music", String(localized: "Music"), 41),
            PantrixTreemapItem("docs", String(localized: "Documents"), 27),
            PantrixTreemapItem("mail", String(localized: "Mail"), 14),
            PantrixTreemapItem("other", String(localized: "Other"), 9)
        ]
    }
}

/// What fills a disk, in gigabytes. Each folder is a tile: the largest comes first.
///
/// Tap a tile, or move an iPad's pointer over it: the tooltip writes the folder's size and its share of the disk.
private struct TreemapPlainSample: View {
    var body: some View {
        PantrixTreemap(
            items: PantrixTreemapItem.diskFolders,
            accessibilityLabel: String(localized: "The folders that fill the disk"),
            tagKey: "plain"
        )
    }
}

/// A budget, by department and by the lines of each department. Each department is a group: its lines lie in one block,
/// in the department's colour, with the department's name over them.
private struct TreemapGroupedSample: View {
    var body: some View {
        PantrixTreemap(
            items: PantrixTreemapItem.budgetByDepartment,
            accessibilityLabel: String(localized: "Budget by department"),
            tagKey: "grouped"
        )
    }
}

extension PantrixTreemapItem {
    /// A year's budget: three departments with the lines of each, in thousands of lira.
    fileprivate static var budgetByDepartment: [PantrixTreemapItem] {
        [
            PantrixTreemapItem(
                "product",
                String(localized: "Product"),
                children: [
                    PantrixTreemapItem("engineering", String(localized: "Engineering"), 420),
                    PantrixTreemapItem("design", String(localized: "Design"), 160),
                    PantrixTreemapItem("research", String(localized: "Research"), 90)
                ]
            ),
            PantrixTreemapItem(
                "growth",
                String(localized: "Growth"),
                children: [
                    PantrixTreemapItem("ads", String(localized: "Ads"), 240),
                    PantrixTreemapItem("events", String(localized: "Events"), 110),
                    PantrixTreemapItem("content", String(localized: "Content"), 70)
                ]
            ),
            PantrixTreemapItem(
                "operations",
                String(localized: "Operations"),
                children: [
                    PantrixTreemapItem("support", String(localized: "Support"), 130),
                    PantrixTreemapItem("office", String(localized: "Office"), 80),
                    PantrixTreemapItem("legal", String(localized: "Legal"), 45)
                ]
            )
        ]
    }
}

/// The same budget, its tiles shaded by their values (`scale`): the scale goes from the theme's primary container
/// colour to its primary colour, and the larger the line, the nearer its tile is to the primary colour. The scale bar
/// is under the chart; the groups' colours are not read then.
private struct TreemapShadedSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let primary = theme.colors.primary
        PantrixTreemap(
            items: PantrixTreemapItem.budgetByDepartment,
            scale: PantrixChartColorScale(color: primary.color, low: primary.container),
            accessibilityLabel: String(localized: "Budget by department"),
            tagKey: "shaded"
        )
    }
}

/// `onSelect` gives the tile that is pressed: press a tile, or go to one with the keyboard and press Return, and the
/// card's "Last event" line writes what was pressed. The values are written in a way of their own: in the tiles by
/// `PantrixChartDataLabels(format:)`, in the tooltip by `PantrixChartTooltip(format:)`.
private struct TreemapPressedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log

    var body: some View {
        PantrixTreemap(
            items: PantrixTreemapItem.diskFolders,
            labels: PantrixChartDataLabels(format: gigabytes),
            tooltip: PantrixChartTooltip(format: gigabytes),
            accessibilityLabel: String(localized: "The folders that fill the disk"),
            tagKey: "pressed",
            onSelect: { log("\($0.name): \($0.text)") }
        )
    }

    private func gigabytes(_ value: Double) -> String { String(localized: "\(theme.strings.decimal(value)) GB") }
}

/// `export: PantrixChartExport(…)` puts an export button over the chart: press it and choose the kind (PNG, SVG or
/// PDF). The chart makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and
/// "Save the file" hands it over in the system's own window.
///
/// The file has the tiles and their names; the tooltip of the tile that is pointed at is not in it.
private struct TreemapExportedSample: View {
    @State private var file: PantrixChartExportFile?

    var body: some View {
        PantrixTreemap(
            items: PantrixTreemapItem.diskFolders,
            export: PantrixChartExport(fileName: "disk") { file = $0 },
            accessibilityLabel: String(localized: "The folders that fill the disk"),
            tagKey: "exported"
        )
        ExportedFile(file: file, tagKey: "exported")
    }
}
