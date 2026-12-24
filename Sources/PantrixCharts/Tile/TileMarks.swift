import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A chart of rectangles as its parts are asked for: what lays its rectangles out, and what each value is to a tooltip,
/// a press, a selection and a screen reader.
protocol TileParts {
    var look: ChartLook { get }
    /// What a rectangle is called in the chart's tags: a `Cell`, a `Tile`.
    var part: String { get }
    /// The values that have a rectangle, as the chart counts them, in the order a screen reader goes through them.
    var indexes: [Int] { get }

    func lay(in room: TileRoom) -> TileGeometry
    /// The value as it is handed to a tooltip and to a press. Nil where it has no rectangle.
    func point(_ index: Int) -> PantrixChartPoint?
    func pattern(of index: Int) -> PantrixChartPattern
    /// The rows of the tooltip of a value: the value itself, and after it what else the chart has to say of it, as a
    /// sankey says where a node's flows come from and go to.
    func rows(of index: Int) -> [PantrixChartPoint]
    func swatch(of row: PantrixChartPoint, at place: Int) -> Swatch
    func heading(of index: Int) -> String?
    func said(_ index: Int) -> String?
    /// What a press on a value is reported by: a key or a number, and nothing of the value.
    func reported(_ index: Int) -> String
    func selection(_ index: Int) -> PantrixChartSelection
    func index(of selection: PantrixChartSelection) -> Int?
}

extension TileParts {
    func pattern(of index: Int) -> PantrixChartPattern { .none }
    func rows(of index: Int) -> [PantrixChartPoint] { [point(index)].compactMap(\.self) }
    /// The texture of the rectangle of what the row is of, by its `series`.
    func swatch(of row: PantrixChartPoint, at place: Int) -> Swatch {
        .patch(index(of: PantrixChartSelection(x: row.series)).map(pattern) ?? .none)
    }
    func heading(of index: Int) -> String? { nil }
}

/// A chart of rectangles, as it lies in its box.
struct TileMarks: Marks {
    let parts: any TileParts
    let geometry: TileGeometry
    let room: TileRoom

    init(_ parts: any TileParts, _ room: TileRoom) {
        self.parts = parts
        self.room = room
        geometry = parts.lay(in: room)
    }

    @MainActor
    init(_ parts: any TileParts, in size: CGSize, _ site: ChartSite) {
        let style = parts.look.style
        self.init(
            parts,
            TileRoom(
                size: size,
                writing: site.writing,
                gap: style.sliceGap ?? 0,
                labelGap: style.labelGap ?? 0,
                isRightToLeft: site.isRightToLeft,
                scale: site.environment.displayScale
            )
        )
    }

    var look: ChartLook { parts.look }
    var isEmpty: Bool { parts.indexes.isEmpty }
    var center: CGPoint { CGPoint(x: room.size.width / 2, y: room.size.height / 2) }
    var viewport: Viewport? { geometry.window }

    var stops: [MarkStop] {
        guard parts.indexes.count <= mostStops else { return [] }
        return parts.indexes.enumerated().compactMap { place, index in
            guard let tile = geometry.tile(of: index), geometry.shows(tile) else { return nil }
            return MarkStop(
                id: "\(parts.part)_\(place + 1)",
                box: CGRect(
                    x: tile.rect.minX,
                    y: tile.rect.minY,
                    width: max(tile.rect.width, 1),
                    height: max(tile.rect.height, 1)
                ),
                said: parts.said(index) ?? "",
                selection: parts.selection(index)
            )
        }
    }

    func mark(at place: CGPoint, isPointer: Bool) -> PantrixChartSelection? {
        if geometry.isCut, let window = geometry.window, place.x < window.box.minX || place.x > window.box.maxX {
            return nil
        }
        return geometry.value(at: place).map(parts.selection)
    }

    /// An arrow goes to the nearest rectangle the way it points, Home and End to the first and the last.
    func next(from selection: PantrixChartSelection?, _ key: KeyEquivalent) -> PantrixChartSelection? {
        let at = selection.flatMap(parts.index)
        let next: Int? =
            switch key {
            case .rightArrow: geometry.next(from: at, across: 1, down: 0)
            case .leftArrow: geometry.next(from: at, across: -1, down: 0)
            case .downArrow: geometry.next(from: at, across: 0, down: 1)
            case .upArrow: geometry.next(from: at, across: 0, down: -1)
            case .home: geometry.tiles.first?.index
            case .end: geometry.tiles.last?.index
            default: nil
            }
        return next.map(parts.selection)
    }

    func point(of selection: PantrixChartSelection, near place: CGPoint?) -> PantrixChartPoint? {
        parts.index(of: selection).flatMap(parts.point)
    }

    func reported(_ point: PantrixChartPoint, _ selection: PantrixChartSelection) -> String {
        parts.index(of: selection).map(parts.reported) ?? point.series
    }

    func said(_ selection: PantrixChartSelection) -> String? { parts.index(of: selection).flatMap(parts.said) }

    func card(of selection: PantrixChartSelection) -> MarkCard? {
        guard let index = parts.index(of: selection) else { return nil }
        // What is out of view has no tooltip: there is nothing for it to stand by.
        if let tile = geometry.tile(of: index), !geometry.shows(tile) { return nil }
        let rows = parts.rows(of: index)
        guard !rows.isEmpty else { return nil }
        return MarkCard(
            heading: parts.heading(of: index),
            points: rows,
            swatches: rows.enumerated().map { parts.swatch(of: $1, at: $0) }
        )
    }

    func corner(of card: CGSize, by selection: PantrixChartSelection) -> CGPoint {
        parts.index(of: selection).flatMap(geometry.anchor)?.corner(
            of: card,
            gap: look.style.tooltipGap ?? 0,
            in: room.size,
            isRightToLeft: room.isRightToLeft
        ) ?? .zero
    }

    func box(of selection: PantrixChartSelection) -> CGRect? {
        geometry.tile(of: parts.index(of: selection))?.drawn
    }

    func draw(on sheet: Sheet, _ moment: MarksMoment, pointed: PantrixChartSelection?) {
        sheet.draw(self, pointed: pointed.flatMap(parts.index), shown: moment.shown)
    }
}
