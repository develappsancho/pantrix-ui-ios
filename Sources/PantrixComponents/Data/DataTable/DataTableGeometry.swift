import CoreGraphics

/// What a table needs to know of a column to give it a width.
struct ColumnAsk: Equatable {
    let key: String
    /// The width of a column that has one, or nil for one that shares what is left.
    let fixed: CGFloat?
    let min: CGFloat
    let weight: CGFloat
    let pin: PantrixDataTablePin
}

/// A column where the table lays it out.
struct PlacedColumn: Equatable {
    /// Which part of a row it is in: at the start, where it stays; between, where the columns scroll; or at the end.
    enum Zone { case start, middle, end }

    let index: Int
    let zone: Zone
    /// Where it starts in its zone, from the zone's start.
    let x: CGFloat
    var width: CGFloat
}

/// Where every column of a table is, for one width of the table. A row has three parts side by side: what stays at its
/// start, the boxes first; the columns that scroll, shown in a window; and what stays at its end.
struct TableGeometry: Equatable {
    /// Every column in the order it is drawn.
    let columns: [PlacedColumn]
    /// How wide the boxes before the first column are, and the one after the last.
    let controls: CGFloat
    let endControls: CGFloat
    let startWidth: CGFloat
    let middleWidth: CGFloat
    let endWidth: CGFloat
    let viewport: CGFloat
    /// The room at each of the table's sides.
    let edge: CGFloat

    /// How much of the columns that scroll is in view at a time.
    var middleViewport: CGFloat { max(0, viewport - startWidth - endWidth) }
    /// How far they scroll sideways: nothing where they fit.
    var scrollRange: CGFloat { max(0, middleWidth - middleViewport) }

    func columns(in zone: PlacedColumn.Zone) -> [PlacedColumn] { columns.filter { $0.zone == zone } }

    /// Gives every column its width and its place.
    ///
    /// A column with a width has it. The others share what is left by their weights, and none is narrower than its
    /// least. Where even the least widths do not fit, every column has its least and the table scrolls. A table that
    /// scrolls and would keep more than three fifths of itself in place lets its pinned columns scroll with the others.
    init(_ asks: [ColumnAsk], viewport: CGFloat, controls: CGFloat, endControls: CGFloat = 0, edge: CGFloat = 0) {
        let boxes = controls + endControls + edge * 2
        let least = asks.reduce(0) { $0 + ($1.fixed ?? $1.min) }
        let room = max(0, viewport - boxes)
        let fits = least <= room
        let widths = fits ? Self.shared(asks, room) : asks.map { $0.fixed ?? $0.min }
        let pinned = zip(asks, widths).reduce(0) { $0 + ($1.0.pin == .none ? 0 : $1.1) }
        let keepsPins = fits || boxes + pinned <= viewport * 0.6
        var filled: [PlacedColumn.Zone: CGFloat] = [.start: edge + controls, .middle: 0, .end: 0]
        var placed: [PlacedColumn] = []
        for pin in [PantrixDataTablePin.start, .none, .end] {
            for index in asks.indices where asks[index].pin == pin {
                let zone: PlacedColumn.Zone = !keepsPins || pin == .none ? .middle : pin == .start ? .start : .end
                let x = filled[zone] ?? 0
                placed.append(PlacedColumn(index: index, zone: zone, x: x, width: widths[index]))
                filled[zone] = x + widths[index]
            }
        }
        columns = placed
        self.controls = controls
        self.endControls = endControls
        startWidth = filled[.start] ?? 0
        middleWidth = filled[.middle] ?? 0
        endWidth = (filled[.end] ?? 0) + endControls + edge
        self.viewport = viewport
        self.edge = edge
    }

    /// The widths of columns that fit a room. One whose share by weight would be under its least takes the least, and
    /// the others share again what is left. Shares are whole points, and the ones left over go to the first columns.
    private static func shared(_ asks: [ColumnAsk], _ room: CGFloat) -> [CGFloat] {
        var widths = asks.map { $0.fixed ?? 0 }
        var left = room - widths.reduce(0, +)
        var open = asks.indices.filter { asks[$0].fixed == nil }
        while !open.isEmpty {
            let weight = open.reduce(0) { $0 + asks[$1].weight }
            let short = open.filter { left * asks[$0].weight / weight < asks[$0].min }
            guard short.isEmpty else {
                for index in short {
                    widths[index] = asks[index].min
                    left -= asks[index].min
                }
                open.removeAll(where: short.contains)
                continue
            }
            var over = left - open.reduce(0) { $0 + (left * asks[$1].weight / weight).rounded(.down) }
            for index in open {
                let more = min(1, max(0, over))
                widths[index] = (left * asks[index].weight / weight).rounded(.down) + more
                over -= more
            }
            break
        }
        return widths
    }

    /// Where the lines down a row stand outside the columns that scroll, from the row's start.
    ///
    /// A grid has a line after the boxes at the start, between every two columns that stay, and before the box at the
    /// end. A table without one has a line at the edge of what stays in place, only while something has passed under
    /// it.
    func linesDown(isGrid: Bool, gone: CGFloat) -> [CGFloat] {
        guard isGrid else {
            return [
                startWidth > 0 && gone > 0 ? startWidth : nil,
                endWidth > 0 && gone < scrollRange ? viewport - endWidth : nil
            ]
            .compactMap(\.self)
        }
        let before = [edge + controls] + columns(in: .start).map { $0.x + $0.width }
        let after = columns(in: .end).map { viewport - endWidth + $0.x } + [viewport - endControls - edge]
        return Set(before + after).filter { $0 > 0 && $0 < viewport }.sorted()
    }
}

extension [PlacedColumn] {
    /// The columns of one part of a row, each that spans others as wide as the ones it covers, and those left out.
    func spanned(_ spans: [Int: Int]) -> [PlacedColumn] {
        guard !spans.isEmpty else { return self }
        var (placed, at) = ([PlacedColumn](), 0)
        while at < count {
            var column = self[at]
            let across = Swift.min(Swift.max(1, spans[column.index] ?? 1), count - at)
            let last = self[at + across - 1]
            column.width = last.x + last.width - column.x
            placed.append(column)
            at += across
        }
        return placed
    }
}
