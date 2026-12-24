import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One item of a treemap: a tile with a value, or a group of tiles.
///
/// ```swift
/// PantrixTreemapItem("docs", "Documents", 12)
/// PantrixTreemapItem("design", "Design", children: [
///     PantrixTreemapItem("ui", "Interface", 42), PantrixTreemapItem("brand", "Brand", 18)
/// ])
/// ```
///
/// An item with no `children` is a tile, as large as its `value` is of all the values. An item with children is a
/// group: its tiles are its children, they lie together under its name, and what it counts for is what they count for
/// together; a value given to a group is not read. A child that has children of its own is one tile, which counts for
/// all of them.
public struct PantrixTreemapItem: Hashable, Sendable {
    /// What tells the item from the others, and stays the same while its value changes: what a selection names and what
    /// an event reports. Written as a test tag's key is, in small letters and digits.
    public var key: String
    /// What it is called: in its tile, over its group, in the tooltip and to a screen reader.
    public var name: String
    /// How much it counts for. An item whose value is no number, or is not over nought, has no tile.
    public var value: Double?
    /// The colour it is drawn in. Left out, a tile has its group's colour, and an item the treemap was given the
    /// theme's chart colour for its place among them.
    public var color: Color?
    /// The tiles of a group.
    public var children: [PantrixTreemapItem]
    /// The texture it is drawn with besides its colour. Left out, a tile has its group's, and an item the treemap was
    /// given none, or where the chart's patterns are on (`PantrixChartStyle.patterns`), its turn by its place.
    public var pattern: PantrixChartPattern?

    /// - Parameters:
    ///   - key: What tells the item from the others.
    ///   - name: What it is called.
    ///   - value: How much it counts for, or nil for a group.
    ///   - color: The colour it is drawn in, or nil for its group's or the theme's.
    ///   - children: The tiles of a group.
    ///   - pattern: The texture it is drawn with besides its colour, or nil for its group's or the chart's way.
    public init(
        _ key: String,
        _ name: String,
        _ value: Double? = nil,
        color: Color? = nil,
        children: [PantrixTreemapItem] = [],
        pattern: PantrixChartPattern? = nil
    ) {
        self.key = key
        self.name = name
        self.value = value
        self.color = color
        self.children = children
        self.pattern = pattern
    }

    /// How much it counts for: its own value where it has no items of its own, and otherwise what they count for
    /// together.
    var amount: Double {
        children.isEmpty
            ? value.flatMap { $0.isFinite && $0 > 0 ? $0 : nil } ?? 0 : children.map(\.amount).reduce(0, +)
    }
}

/// The items a treemap is given, counted once: its blocks, the largest first, and in each its tiles, the largest first.
struct TreemapModel {
    /// A tile: an item that has a value of its own.
    struct Leaf {
        let item: PantrixTreemapItem
        let value: Double
        /// Which of the blocks it lies in.
        let group: Int
    }

    /// A block: one of the items the treemap was given, with the tiles that lie in it.
    struct Group {
        let item: PantrixTreemapItem
        /// Its place among the items it was given: what its colour goes by.
        let place: Int
        /// Its tiles, as they are counted among the treemap's.
        let leaves: Range<Int>

        /// Whether it is a group, with its name over its tiles, and not one tile by itself.
        var isHeaded: Bool { !item.children.isEmpty }
    }

    let groups: [Group]
    let leaves: [Leaf]
    let total: Double
    private let indexes: [String: Int]

    init(_ items: [PantrixTreemapItem]) {
        var (groups, leaves): ([Group], [Leaf]) = ([], [])
        for (place, item) in Self.largestFirst(items) {
            let from = leaves.count
            for (_, own) in Self.largestFirst(item.children.isEmpty ? [item] : item.children) {
                leaves.append(Leaf(item: own, value: own.amount, group: groups.count))
            }
            groups.append(Group(item: item, place: place, leaves: from..<leaves.count))
        }
        self.groups = groups
        self.leaves = leaves
        total = leaves.map(\.value).reduce(0, +)
        indexes = Dictionary(leaves.enumerated().map { ($1.item.key, $0) }) { first, _ in
            preconditionFailure("Each tile of a treemap has a key of its own, and two have \(leaves[first].item.key)")
        }
    }

    /// Those of some items that count for anything, with their places, and of two as large the one given first.
    private static func largestFirst(_ items: [PantrixTreemapItem]) -> [(Int, PantrixTreemapItem)] {
        let amounts = items.map(\.amount)
        let places = items.indices.filter { amounts[$0] > 0 }
        return places.sorted { amounts[$0] == amounts[$1] ? $0 < $1 : amounts[$0] > amounts[$1] }.map {
            ($0, items[$0])
        }
    }

    func index(of key: AnyHashable) -> Int? { (key.base as? String).flatMap { indexes[$0] } }
}

extension CGRect {
    /// Cuts this box into a rectangle for each of some values, each as much of the box's area as its value is of them
    /// all, and as near a square as the cutting lets it be. The values are to be given the largest first: a strip is
    /// cut along the box's shorter side and filled with values for as long as the one more makes its rectangles
    /// squarer, and then the next strip is cut from what is left.
    ///
    /// A box of no size, and values that count for nothing, give rectangles of no size at the box's corner.
    func squarified(_ values: [Double]) -> [CGRect] {
        let total = values.reduce(0, +)
        guard total > 0 else { return values.map { _ in CGRect(origin: origin, size: .zero) } }
        let areas = values.map { $0 / total * width * height }
        var (left, cut): (CGRect, [CGRect]) = (self, [])
        var strip: Range<Int> = 0..<0

        /// How far from a square the least square rectangle of a strip is, cut along a side.
        func worst(_ strip: Range<Int>) -> Double {
            let side = Double(min(left.width, left.height))
            let sum = areas[strip].reduce(0, +)
            guard side > 0, let most = areas[strip].first, let least = areas[strip].last else { return .infinity }
            return max(side * side * most / (sum * sum), sum * sum / (side * side * least))
        }
        while strip.upperBound < areas.count {
            let more = strip.lowerBound..<strip.upperBound + 1
            if strip.isEmpty || worst(more) <= worst(strip) {
                strip = more
            } else {
                cut += left.cut(for: areas[strip])
                strip = strip.upperBound..<strip.upperBound
            }
        }
        return cut + left.cut(for: areas[strip])
    }

    /// Cuts a strip for some areas off this box, along its shorter side.
    private mutating func cut(for areas: ArraySlice<Double>) -> [CGRect] {
        // What rounding has left no room for has rectangles of no size where the room ran out.
        guard width > 0, height > 0 else { return areas.map { _ in CGRect(origin: origin, size: .zero) } }
        let sum = areas.reduce(0, +)
        var corner = origin
        if width >= height {
            let wide = sum / height
            defer { self = CGRect(x: minX + wide, y: minY, width: max(width - wide, 0), height: height) }
            return areas.map { area in
                defer { corner.y += area / wide }
                return CGRect(origin: corner, size: CGSize(width: wide, height: area / wide))
            }
        }
        let tall = sum / width
        defer { self = CGRect(x: minX, y: minY + tall, width: width, height: max(height - tall, 0)) }
        return areas.map { area in
            defer { corner.x += area / tall }
            return CGRect(origin: corner, size: CGSize(width: area / tall, height: tall))
        }
    }
}

/// What a treemap is drawn from, once its items are counted and its words are known.
struct TreemapParts: TileParts {
    let model: TreemapModel
    let look: ChartLook
    let strings: PantrixStrings
    /// How a value is written in the tooltip and to a screen reader, where the tooltip says.
    let format: ((Double) -> String)?
    let labels: PantrixChartDataLabels?
    /// How a tile's value becomes its shade, where the treemap has a scale.
    let shades: Shades?

    var part: String { "Tile" }
    var indexes: [Int] { Array(model.leaves.indices) }

    init(
        _ model: TreemapModel,
        _ look: ChartLook,
        _ strings: PantrixStrings,
        format: ((Double) -> String)?,
        labels: PantrixChartDataLabels?,
        scale: PantrixChartColorScale?
    ) {
        self.model = model
        self.look = look
        self.strings = strings
        self.format = format
        self.labels = labels
        shades = scale.map { Shades($0, Extent(model.leaves.map(\.value)), look) }
    }

    /// A value as the tooltip, a screen reader and the scale have it.
    func written(_ value: Double) -> String { format?(value) ?? strings.decimal(value) }

    /// The shade of a tile's value, where the treemap has a scale; or else its own colour, or its block's, which is the
    /// block's own or the chart colour of the block's place among the items it was given.
    private func tint(_ index: Int) -> Tint {
        let leaf = model.leaves[index]
        let group = model.groups[leaf.group]
        return shades?.shade(of: leaf.value)
            ?? look.tint(leaf.item.color ?? look.paint.color(group.place, own: group.item.color))
    }

    func pattern(of index: Int) -> PantrixChartPattern {
        let leaf = model.leaves[index]
        let group = model.groups[leaf.group]
        return .at(group.place, own: leaf.item.pattern ?? group.item.pattern, isOn: look.hasPatterns)
    }

    func point(_ index: Int) -> PantrixChartPoint? {
        guard model.leaves.indices.contains(index) else { return nil }
        let leaf = model.leaves[index]
        let share = strings.percent(leaf.value / model.total, fractionDigits: 1)
        return PantrixChartPoint(
            series: leaf.item.key,
            name: leaf.item.name,
            x: leaf.item.key,
            label: leaf.item.name,
            value: leaf.value,
            text: "\(written(leaf.value)) (\(share))",
            color: tint(index).color
        )
    }

    /// The name of the group a tile lies in, where it lies in one.
    func heading(of index: Int) -> String? {
        let group = model.groups[model.leaves[index].group]
        return group.isHeaded ? group.item.name : nil
    }

    func said(_ index: Int) -> String? {
        point(index).map { point in
            strings.named(
                [heading(of: index), point.name].compactMap(\.self).joined(separator: strings.listSeparator),
                point.text
            )
        }
    }

    func reported(_ index: Int) -> String { model.leaves[index].item.key }
    func selection(_ index: Int) -> PantrixChartSelection { PantrixChartSelection(x: model.leaves[index].item.key) }
    func index(of selection: PantrixChartSelection) -> Int? { model.index(of: selection.x) }

    /// A block for each item the treemap was given, the largest first, and in each group's block its name over its
    /// tiles where the block is tall enough for it. With lines that start at the right, the largest lies at the right.
    func lay(in room: TileRoom) -> TileGeometry {
        var geometry = TileGeometry(isCentred: false)
        let blocks = CGRect(origin: .zero, size: room.size).squarified(
            model.groups.map { model.leaves[$0.leaves].map(\.value).reduce(0, +) }
        )
        let line = room.line
        for (group, block) in zip(model.groups, blocks) {
            var inside = block
            if group.isHeaded, block.height >= line * 3,
                let name = room.shortened(group.item.name, to: block.width - room.gap)
            {
                let head = block.flipped(in: room.size.width, room.isRightToLeft)
                let x = room.isRightToLeft ? head.maxX - room.gap / 2 - room.wide(name) : head.minX + room.gap / 2
                geometry.words.append(PlacedWords(PlaceName(name), x: x, y: block.minY))
                inside = CGRect(
                    left: block.minX,
                    top: block.minY + line + room.gap,
                    right: block.maxX,
                    bottom: block.maxY
                )
            }
            for (leaf, box) in zip(group.leaves, inside.squarified(model.leaves[group.leaves].map(\.value))) {
                geometry.tiles.append(tile(leaf, box.flipped(in: room.size.width, room.isRightToLeft), line, room))
            }
        }
        return geometry
    }

    /// A tile, half a gap in from each of its sides, with its name written in it where it has a line of room, cut short
    /// to its width, and its value under the name where that has room too. A value with no name over it says nothing:
    /// where the name has no room, neither is written.
    private func tile(_ index: Int, _ box: CGRect, _ line: CGFloat, _ room: TileRoom) -> Tile {
        let half = room.gap / 2
        let inset = CGRect(
            left: room.whole(box.minX + half),
            top: room.whole(box.minY + half),
            right: max(room.whole(box.maxX - half), room.whole(box.minX + half)),
            bottom: max(room.whole(box.maxY - half), room.whole(box.minY + half))
        )
        var tile = Tile(index: index, rect: inset, tint: tint(index))
        let (across, down) = (inset.width - TileRoom.pad * 2, inset.height - TileRoom.pad * 2)
        let leaf = model.leaves[index]
        guard let labels, line <= down, let name = room.shortened(leaf.item.name, to: across) else { return tile }
        let value = labels.format?(leaf.value) ?? strings.compact(leaf.value)
        tile.lines = [name] + (room.wide(value) <= across && line * 2 <= down ? [value] : [])
        return tile
    }
}
