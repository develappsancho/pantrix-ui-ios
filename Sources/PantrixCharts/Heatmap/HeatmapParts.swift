import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The rows of data a heatmap is given, read once: its columns and its rows in the order they are first named, and for
/// each cell the datum that fills it.
///
/// A datum whose value is no number, or has no end, fills no cell. Of two that name the same cell, the later is the
/// cell's.
struct HeatmapModel {
    /// What stands where a datum is.
    private struct Cell: Hashable {
        let column: Int
        let row: Int
    }

    private(set) var columns: [AnyHashable] = []
    private(set) var rows: [AnyHashable] = []
    /// Each datum's value, or nil where it has none to fill a cell with.
    let values: [Double?]
    /// The data that fill a cell, row after row and along each row in its columns' order.
    let filled: [Int]
    private let cells: [Cell]
    private let owners: [Cell: Int]

    init<Datum>(
        _ data: [Datum],
        _ x: (Datum) -> AnyHashable,
        _ y: (Datum) -> AnyHashable,
        _ value: (Datum) -> Double?
    ) {
        var (across, down): ([AnyHashable: Int], [AnyHashable: Int]) = ([:], [:])
        var (columns, rows): ([AnyHashable], [AnyHashable]) = ([], [])
        func place(_ name: AnyHashable, _ known: inout [AnyHashable: Int], _ names: inout [AnyHashable]) -> Int {
            if let place = known[name] { return place }
            known[name] = names.count
            names.append(name)
            return names.count - 1
        }
        let cells = data.map { datum in
            Cell(column: place(x(datum), &across, &columns), row: place(y(datum), &down, &rows))
        }
        let values = data.map { datum in value(datum).flatMap { $0.isFinite ? $0 : nil } }
        var owners: [Cell: Int] = [:]
        for (index, cell) in cells.enumerated() where values[index] != nil { owners[cell] = index }
        filled = owners.sorted { ($0.key.row, $0.key.column) < ($1.key.row, $1.key.column) }.map(\.value)
        (self.columns, self.rows, self.values, self.cells, self.owners) = (columns, rows, values, cells, owners)
    }

    /// The datum that fills a cell, or nil where nothing does.
    func owner(column: Int, row: Int) -> Int? { owners[Cell(column: column, row: row)] }

    /// The column and the row of the cell a datum fills, or nil where it fills none.
    func cell(of index: Int) -> (column: Int, row: Int)? {
        guard cells.indices.contains(index), owners[cells[index]] == index else { return nil }
        return (cells[index].column, cells[index].row)
    }
}

/// What a heatmap is drawn from, once its data are read and its words are known.
struct HeatmapParts: TileParts {
    let model: HeatmapModel
    let look: ChartLook
    let strings: PantrixStrings
    let labels: PantrixChartDataLabels?
    /// How a value becomes a shade, between the scale's ends or the least and the most of the shaded values.
    let shades: Shades
    /// The columns and the rows as they are written, and whether their names are written about the cells.
    let columns: [String]
    let rows: [String]
    let namesColumns: Bool
    let namesRows: Bool
    private let format: ((Double) -> String)?
    private let plain: Set<AnyHashable>

    var part: String { "Cell" }
    var indexes: [Int] { model.filled }

    init(
        _ model: HeatmapModel,
        _ look: ChartLook,
        _ strings: PantrixStrings,
        xAxis: PantrixChartAxis?,
        yAxis: PantrixChartAxis?,
        scale: PantrixChartColorScale,
        plain: Set<AnyHashable>,
        format: ((Double) -> String)?,
        labels: PantrixChartDataLabels?
    ) {
        self.model = model
        self.look = look
        self.strings = strings
        self.labels = labels
        self.format = format
        self.plain = plain
        func written(_ name: AnyHashable, _ axis: PantrixChartAxis?) -> String { axis?.label?(name) ?? "\(name.base)" }
        columns = model.columns.map { written($0, xAxis) }
        rows = model.rows.map { written($0, yAxis) }
        namesColumns = xAxis?.labels ?? false
        namesRows = yAxis?.labels ?? false
        let shaded = model.filled.filter { index in
            model.cell(of: index).map { !plain.contains(model.columns[$0.column]) } ?? false
        }
        shades = Shades(scale, Extent(shaded.compactMap { model.values[$0] }), look)
    }

    /// A value as the tooltip, a screen reader and the scale have it.
    func written(_ value: Double) -> String { format?(value) ?? strings.decimal(value) }

    /// Whether a datum is in one of the plain columns, whose cells are not shaded.
    private func isPlain(_ index: Int) -> Bool {
        !plain.isEmpty && model.cell(of: index).map { plain.contains(model.columns[$0.column]) } ?? false
    }

    /// What the cell of a datum is filled with: its shade, or the chart's ground in a plain column.
    private func tint(_ index: Int) -> Tint {
        isPlain(index) ? look.tint(look.paint.ground) : shades.shade(of: model.values[index] ?? 0)
    }

    func point(_ index: Int) -> PantrixChartPoint? {
        guard let cell = model.cell(of: index), let value = model.values[index] else { return nil }
        return PantrixChartPoint(
            series: "",
            name: rows[cell.row],
            x: index,
            label: columns[cell.column],
            value: value,
            text: written(value),
            color: tint(index).color
        )
    }

    func swatch(of row: PantrixChartPoint, at place: Int) -> Swatch { .patch() }
    func heading(of index: Int) -> String? { model.cell(of: index).map { columns[$0.column] } }

    func said(_ index: Int) -> String? {
        point(index).map { strings.named([$0.label, $0.name].joined(separator: strings.listSeparator), $0.text) }
    }

    func reported(_ index: Int) -> String { "\(index + 1)" }
    func selection(_ index: Int) -> PantrixChartSelection { PantrixChartSelection(x: index) }

    func index(of selection: PantrixChartSelection) -> Int? {
        (selection.x.base as? Int).flatMap { model.cell(of: $0) == nil ? nil : $0 }
    }

    /// The rows' names where lines start, as wide as the widest of them, the columns' names under the cells, and the
    /// cells in what is left, every column as wide as the next and every row as tall. A name that has no room is left
    /// out by a rule, every second, every third, and a value is written in its cell where the cell has room for it.
    func lay(in room: TileRoom) -> TileGeometry {
        var geometry = TileGeometry()
        let aside = namesRows && !rows.isEmpty ? (rows.map(room.wide).max() ?? 0) + room.labelGap : 0
        let under = namesColumns && !columns.isEmpty ? room.line + room.labelGap : 0
        let cells = CGRect(
            left: room.isRightToLeft ? 0 : aside,
            top: 0,
            right: room.size.width - (room.isRightToLeft ? aside : 0),
            bottom: room.size.height - under
        )
        guard cells.width > 0, cells.height > 0, !columns.isEmpty else { return geometry }
        let across = room.bands(
            from: cells.minX,
            length: cells.width,
            count: columns.count,
            gap: room.gap,
            isReversed: room.isRightToLeft
        )
        let down = room.bands(from: cells.minY, length: cells.height, count: rows.count, gap: room.gap)
        for (row, up) in down.enumerated() {
            for (column, along) in across.enumerated() {
                let box = CGRect(left: along.start, top: up.start, right: along.end, bottom: up.end)
                if let index = model.owner(column: column, row: row) {
                    geometry.tiles.append(tile(index, box, room))
                } else {
                    geometry.blanks.append(box)
                }
            }
        }
        if namesColumns {
            let widest = (columns.map(room.wide).max() ?? 0) + room.labelGap
            let every = max(Int((widest / (cells.width / CGFloat(columns.count))).rounded(.up)), 1)
            for index in stride(from: 0, to: columns.count, by: every) {
                let x = (across[index].start + across[index].end - room.wide(columns[index])) / 2
                geometry.words.append(PlacedWords(PlaceName(columns[index]), x: x, y: cells.maxY + room.labelGap))
            }
        }
        if namesRows {
            let every = max(Int((room.line / (cells.height / CGFloat(rows.count))).rounded(.up)), 1)
            for index in stride(from: 0, to: rows.count, by: every) {
                let x =
                    room.isRightToLeft
                    ? cells.maxX + room.labelGap : cells.minX - room.labelGap - room.wide(rows[index])
                let y = (down[index].start + down[index].end - room.line) / 2
                geometry.words.append(PlacedWords(PlaceName(rows[index]), x: x, y: y))
            }
        }
        return geometry
    }

    private func tile(_ index: Int, _ box: CGRect, _ room: TileRoom) -> Tile {
        var tile = Tile(index: index, rect: box, tint: tint(index))
        let value = model.values[index] ?? 0
        // A plain column's figure is written whether the cells write their values or not: it has no shade to say it.
        let text =
            labels.map { $0.format?(value) ?? strings.compact(value) }
            ?? (isPlain(index) ? strings.compact(value) : nil)
        if let text, room.wide(text) + room.gap * 2 <= box.width, room.line <= box.height { tile.lines = [text] }
        return tile
    }
}
