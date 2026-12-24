import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One stage of a funnel: a step of what is followed, and how many reached it.
///
/// ```swift
/// PantrixFunnelStage("signups", "Sign-ups", 1240)
/// ```
public struct PantrixFunnelStage: Hashable, Sendable {
    /// What tells the stage from the others of its funnel, and stays the same while its value changes: what a selection
    /// names, and what an event reports. Written as a test tag's key is, in small letters and digits.
    public var key: String
    /// What the stage is called: at the stage, in the tooltip and to a screen reader.
    public var name: String
    /// How many reached the stage. One that is no number, has no end or is under nought counts for nothing.
    public var value: Double
    /// The colour the stage is drawn in. Left out, it is the theme's chart colour for its place among the stages.
    public var color: Color?
    /// The texture the stage is drawn with besides its colour. Left out, none, and where the chart's patterns are on
    /// (`PantrixChartStyle.patterns`), its turn by its place among the stages: none for the first.
    public var pattern: PantrixChartPattern?

    /// - Parameters:
    ///   - key: What tells the stage from the others of its funnel.
    ///   - name: What the stage is called.
    ///   - value: How many reached the stage.
    ///   - color: The colour the stage is drawn in, or nil for the theme's chart colour of its place.
    ///   - pattern: The texture the stage is drawn with besides its colour, or nil for the chart's way.
    public init(
        _ key: String,
        _ name: String,
        _ value: Double,
        color: Color? = nil,
        pattern: PantrixChartPattern? = nil
    ) {
        self.key = key
        self.name = name
        self.value = value
        self.color = color
        self.pattern = pattern
    }

    fileprivate var amount: Double { value.isFinite && value > 0 ? value : 0 }
}

/// How the stages of a funnel are drawn.
public enum PantrixFunnelShape: Hashable, Sendable, CaseIterable {
    /// As one funnel: each stage narrows or widens to the size of the stage after it.
    case funnel
    /// As bars, each as large as it counts for all along its row, in the middle of the chart across it.
    case bars
    /// As bars standing on one edge of the chart, each as large as it counts for: on its bottom where the stages stand
    /// side by side, and at the edge where lines start where they go down. A product's funnel is read so, each step as
    /// tall as its share of those who entered, what it lost since the step before over it (`PantrixFunnelLoss`).
    case steps
}

/// How a funnel drawn as bars shows what a stage lost against the stage before it: a box as large as that stage, behind
/// the stage's own bar, so that what the bar does not cover is those who did not go on. In a chart of `steps` it stands
/// over the bar, and in one of `bars` on both of its sides. A funnel drawn as one funnel narrows by itself and draws no
/// box. The first stage has none before it, and a stage larger than the one before it lost nothing.
///
/// ```swift
/// PantrixFunnelLoss(dash: PantrixDividerDash(4, gap: 3))
/// ```
public struct PantrixFunnelLoss {
    /// What the box is filled with, or nil for the danger role's soft fill, its container.
    public let color: Color?
    /// The colour of the box's edge, or nil for the danger role's colour. `Color.clear` draws no edge.
    public let border: Color?
    /// How the edge is broken into dashes, or nil for a solid edge.
    public let dash: PantrixDividerDash?
    /// Whether how many were lost is written in the box, where the part the bar leaves of it has room for it. The
    /// tooltip and a screen reader do not say it: it is the difference of two values they say.
    public let writesCount: Bool
    /// How the count is written, given how many were lost: short and signed, as a product's funnel writes a drop. Left
    /// out, as the stages' values are written, or in the theme's language where the stages write none.
    public let format: ((Double) -> String)?
    /// The colour the count is written in, or nil for the chart's label colour.
    public let countColor: Color?
    /// The weight the count is written in, or nil for the chart's type's own.
    public let countWeight: Font.Weight?

    /// - Parameters:
    ///   - color: What the box is filled with, or nil for the danger role's soft fill.
    ///   - border: The colour of the box's edge, or nil for the danger role's colour.
    ///   - dash: How the edge is broken into dashes, or nil for a solid edge.
    ///   - writesCount: Whether how many were lost is written in the box, where it has room.
    ///   - format: How the count is written, or nil for the stages' way.
    ///   - countColor: The colour the count is written in, or nil for the chart's label colour.
    ///   - countWeight: The weight the count is written in, or nil for the chart's type's own.
    public init(
        color: Color? = nil,
        border: Color? = nil,
        dash: PantrixDividerDash? = nil,
        writesCount: Bool = true,
        format: ((Double) -> String)? = nil,
        countColor: Color? = nil,
        countWeight: Font.Weight? = nil
    ) {
        self.color = color
        self.border = border
        self.dash = dash
        self.writesCount = writesCount
        self.format = format
        self.countColor = countColor
        self.countWeight = countWeight
    }
}

/// Which shares a stage's value is written with in a funnel.
public enum PantrixFunnelRate: Hashable, Sendable, CaseIterable {
    /// Of the first stage: how much of all that was followed reached it.
    case first
    /// Of the stage before it: how much of those that reached that one went on to it. The first stage has none.
    case previous
    /// Of the first stage and of the stage before it.
    case both
}

/// What a funnel is drawn from, once its stages are counted and its words are known.
struct FunnelParts: TileParts {
    let stages: [PantrixFunnelStage]
    let look: ChartLook
    let strings: PantrixStrings
    /// How a value is written in the tooltip and to a screen reader, where the tooltip says.
    let format: ((Double) -> String)?
    let labels: PantrixChartDataLabels?
    let rate: PantrixFunnelRate
    let shape: PantrixFunnelShape
    /// Whether the stages follow one another from where lines start, and not down.
    let isTurned: Bool
    let loss: PantrixFunnelLoss?
    let danger: PantrixColor
    /// What each stage counts for.
    let amounts: [Double]
    private let places: [String: Int]

    var part: String { "Stage" }
    var indexes: [Int] { Array(stages.indices) }

    init(
        _ stages: [PantrixFunnelStage],
        _ look: ChartLook,
        _ strings: PantrixStrings,
        format: ((Double) -> String)?,
        labels: PantrixChartDataLabels?,
        rate: PantrixFunnelRate,
        shape: PantrixFunnelShape,
        isTurned: Bool,
        loss: PantrixFunnelLoss?,
        danger: PantrixColor
    ) {
        self.stages = stages
        self.look = look
        self.strings = strings
        self.format = format
        self.labels = labels
        self.rate = rate
        self.shape = shape
        self.isTurned = isTurned
        self.loss = shape == .funnel ? nil : loss
        self.danger = danger
        amounts = stages.map(\.amount)
        places = Dictionary(stages.enumerated().map { ($1.key, $0) }) { first, _ in
            preconditionFailure("Each stage of a funnel has a key of its own, and two have \(stages[first].key)")
        }
    }

    /// How much of the first stage a stage is, or nil in a funnel whose first stage counts for nothing: there is no
    /// whole to be a share of.
    private func shareOfFirst(_ index: Int) -> Double? { amounts[0] > 0 ? amounts[index] / amounts[0] : nil }

    /// How much of the stage before it a stage is, or nil for the first and after one that counts for nothing.
    private func shareOfPrevious(_ index: Int) -> Double? {
        index > 0 && amounts[index - 1] > 0 ? amounts[index] / amounts[index - 1] : nil
    }

    private func color(_ index: Int) -> Color { look.paint.color(index, own: stages[index].color) }

    func pattern(of index: Int) -> PantrixChartPattern {
        .at(index, own: stages[index].pattern, isOn: look.hasPatterns)
    }

    /// What a stage counts for as it is written, with the shares the funnel writes after it. Said, to a tooltip and a
    /// screen reader, a share of the one before it says so, and of both each says which; at the stage the shares stand
    /// bare, the two apart by a dot.
    private func text(_ index: Int, _ write: ((Double) -> String)?, isSaid: Bool) -> String {
        let value = write?(amounts[index]) ?? strings.decimal(amounts[index])
        var shares: [String] = []
        if rate != .previous, let share = shareOfFirst(index) {
            let text = strings.percent(share, fractionDigits: 1)
            shares.append(isSaid && rate == .both ? strings.shareOfFirst(text) : text)
        }
        if rate != .first, let share = shareOfPrevious(index) {
            let text = strings.percent(share, fractionDigits: 1)
            shares.append(isSaid ? strings.shareOfPrevious(text) : text)
        }
        let between = isSaid ? strings.listSeparator : " \u{00B7} "
        return shares.isEmpty ? value : "\(value) (\(shares.joined(separator: between)))"
    }

    func point(_ index: Int) -> PantrixChartPoint? {
        guard stages.indices.contains(index) else { return nil }
        let stage = stages[index]
        return PantrixChartPoint(
            series: stage.key,
            name: stage.name,
            x: stage.key,
            label: stage.name,
            value: amounts[index],
            text: text(index, format, isSaid: true),
            color: color(index)
        )
    }

    /// The stage, with its value; and with both shares, each of them a row of its own under it: two shares said after
    /// the value would not fit a phone's card.
    func rows(of index: Int) -> [PantrixChartPoint] {
        guard var point = point(index) else { return [] }
        guard rate == .both else { return [point] }
        point.text = format?(point.value) ?? strings.decimal(point.value)
        func row(_ share: Double?, _ name: (String) -> String) -> PantrixChartPoint? {
            share.map { share in
                var row = point
                (row.name, row.value, row.text) = (name(strings.percent(share, fractionDigits: 1)), share, "")
                return row
            }
        }
        let shares = [
            row(shareOfFirst(index), strings.shareOfFirst), row(shareOfPrevious(index), strings.shareOfPrevious)
        ]
        return [point] + shares.compactMap(\.self)
    }

    func swatch(of row: PantrixChartPoint, at place: Int) -> Swatch {
        place == 0 ? .patch(index(of: PantrixChartSelection(x: row.series)).map(pattern) ?? .none) : .none
    }

    func said(_ index: Int) -> String? { point(index).map { strings.named($0.name, $0.text) } }
    func reported(_ index: Int) -> String { stages[index].key }
    func selection(_ index: Int) -> PantrixChartSelection { PantrixChartSelection(x: stages[index].key) }
    func index(of selection: PantrixChartSelection) -> Int? { (selection.x.base as? String).flatMap { places[$0] } }

    /// The stages one under another, or side by side from where lines start; each row as long as the others and a gap
    /// from the next. A stage reaches as far across its row as it counts for, the largest across the whole box.
    ///
    /// A stage's name and its value are written in it where it has room for them. Behind each bar of a funnel that
    /// shows its losses, after the first that lost any, is a box as large as the stage before it, with how many were
    /// lost written in what the bar leaves of it where that has room and the stage wrote nothing beside itself.
    func lay(in room: TileRoom) -> TileGeometry {
        var geometry = TileGeometry()
        guard !stages.isEmpty else { return geometry }
        let (along, across) =
            isTurned ? (room.size.width, room.size.height) : (room.size.height, room.size.width)
        let long = max((along - room.gap * CGFloat(stages.count - 1)) / CGFloat(stages.count), 0)
        let most = amounts.max() ?? 0
        let reach = amounts.map { most > 0 ? across * $0 / most : 0 }
        for index in stages.indices {
            // On its side, the first stage is where lines start.
            let place = isTurned && room.isRightToLeft ? stages.count - 1 - index : index
            let from = CGFloat(place) * (long + room.gap)
            let (start, end) = (room.whole(from), room.whole(from + long))
            let stage = Stage(
                row: isTurned
                    ? CGRect(left: start, top: 0, right: end, bottom: across)
                    : CGRect(left: 0, top: start, right: across, bottom: end),
                start: reach[index],
                end: shape == .funnel && index + 1 < reach.count ? reach[index + 1] : reach[index],
                isTurned: isTurned,
                isStanding: shape == .steps,
                isRightToLeft: room.isRightToLeft
            )
            let written = labels.map { stage.write(stages[index].name, text(index, $0.format, isSaid: false), room) }
            let lost = index > 0 && reach[index - 1] > stage.start ? loss : nil
            var tile = Tile(index: index, rect: stage.row, tint: look.tint(color(index)))
            tile.lines = written?.inside ?? []
            tile.outline = stage.outline
            tile.shape = stage.bar
            tile.foot = stage.foot
            // A standing bar with its loss standing on it is square: the loss is rounded at the free end instead.
            tile.isRound = lost == nil || stage.foot == nil
            geometry.tiles.append(tile)
            geometry.words += written?.beside ?? []
            if let lost {
                let before = reach[index - 1]
                geometry.marks.append(mark(lost, stage, before: before))
                if lost.writesCount, written?.beside.isEmpty ?? true {
                    geometry.words += count(lost, index, stage, before: before, room)
                }
            }
        }
        if shape == .steps {
            // Standing bars stand on a line of the axis' colour, along the edge of the box that their feet are at.
            let (width, height) = (room.size.width, room.size.height)
            let side = room.isRightToLeft ? width : 0
            let from = isTurned ? CGPoint(x: 0, y: height) : CGPoint(x: side, y: 0)
            geometry.rules.append(
                TileRule(from: from, to: CGPoint(x: isTurned ? width : side, y: height), isAxis: true)
            )
        }
        return geometry
    }

    private func mark(_ loss: PantrixFunnelLoss, _ stage: Stage, before: CGFloat) -> TileMark {
        let box = stage.box(before)
        return TileMark(
            outline: [
                box.origin, CGPoint(x: box.maxX, y: box.minY), CGPoint(x: box.maxX, y: box.maxY),
                CGPoint(x: box.minX, y: box.maxY)
            ],
            tint: look.tint(loss.color ?? danger.container),
            border: look.tint(loss.border ?? danger.color),
            dash: loss.dash.map { [$0.dash, $0.gap] } ?? [],
            foot: stage.foot
        )
    }

    /// How many a stage lost, in what its bar leaves of the box of the stage before it, where that has room.
    private func count(
        _ loss: PantrixFunnelLoss,
        _ index: Int,
        _ stage: Stage,
        before: CGFloat,
        _ room: TileRoom
    ) -> [PlacedWords] {
        let lost = amounts[index - 1] - amounts[index]
        let text = loss.format?(lost) ?? labels?.format?(lost) ?? strings.decimal(lost)
        let part = stage.uncovered(of: before)
        let isAtTop = isTurned && stage.isStanding
        let wide = room.wide(text)
        guard wide + TileRoom.pad * 2 <= part.width, room.line + (isAtTop ? TileRoom.pad : 0) <= part.height else {
            return []
        }
        var name = PlaceName(text)
        (name.color, name.weight) = (loss.countColor, loss.countWeight)
        let y = isAtTop ? part.minY + TileRoom.pad : part.midY - room.line / 2
        return [PlacedWords(name, x: part.midX - wide / 2, y: y)]
    }
}

/// A stage as it stands in the funnel. A funnel that goes down has its rows one under another, and a stage reaches
/// across from side to side; one turned on its side has them side by side, and a stage reaches up and down.
private struct Stage {
    /// Its row of the box, whatever the stage's own size.
    let row: CGRect
    /// How far across the row it reaches at the row's start, and at its end.
    let start: CGFloat
    let end: CGFloat
    let isTurned: Bool
    /// Whether it is a bar that stands on the box's edge, and not in the middle of its row.
    let isStanding: Bool
    let isRightToLeft: Bool

    /// A box so far across, standing as the stage stands.
    func box(_ reach: CGFloat) -> CGRect {
        let half = reach / 2
        if !isStanding {
            return isTurned
                ? CGRect(left: row.minX, top: row.midY - half, right: row.maxX, bottom: row.midY + half)
                : CGRect(left: row.midX - half, top: row.minY, right: row.midX + half, bottom: row.maxY)
        }
        if isTurned { return CGRect(left: row.minX, top: row.maxY - reach, right: row.maxX, bottom: row.maxY) }
        let left = isRightToLeft ? row.maxX - reach : row.minX
        return CGRect(left: left, top: row.minY, right: left + reach, bottom: row.maxY)
    }

    /// The bar a standing stage is drawn as, and nil for one drawn by its outline.
    var bar: CGRect? { isStanding ? box(start) : nil }

    /// The side a standing bar stands on.
    var foot: TileFoot? { !isStanding ? nil : isTurned ? .bottom : isRightToLeft ? .rightSide : .leftSide }

    /// The four corners of the stage, from where its row starts around to where it ends: none for a standing bar.
    var outline: [CGPoint] {
        if isStanding { return [] }
        let (near, far) = (start / 2, end / 2)
        return isTurned
            ? [
                CGPoint(x: row.minX, y: row.midY - near), CGPoint(x: row.maxX, y: row.midY - far),
                CGPoint(x: row.maxX, y: row.midY + far), CGPoint(x: row.minX, y: row.midY + near)
            ]
            : [
                CGPoint(x: row.midX - near, y: row.minY), CGPoint(x: row.midX + near, y: row.minY),
                CGPoint(x: row.midX + far, y: row.maxY), CGPoint(x: row.midX - far, y: row.maxY)
            ]
    }

    /// How far across the stage reaches over what is written in the middle of its row and is so long the way the funnel
    /// goes: where that is narrowest, and where it is widest.
    private func across(_ along: CGFloat) -> (least: CGFloat, most: CGFloat) {
        let long = isTurned ? row.width : row.height
        let half = long > 0 ? min(along / long / 2, 0.5) : 0.5
        let (near, far) = (start + (end - start) * (0.5 - half), start + (end - start) * (0.5 + half))
        return (min(near, far), max(near, far))
    }

    private func holds(_ size: CGSize) -> Bool {
        let wide = size.width + TileRoom.pad * 2
        return isTurned
            ? wide <= row.width && size.height <= across(wide).least
            : size.height <= row.height && wide <= across(size.height).least
    }

    /// A stage's name and its value where they have room, tried in turn: in the stage one over the other, in it on one
    /// line, beside it on one line, and under a stage on its side one over the other; then the name alone, in the stage
    /// or beside it; then as much of the name as the stage has room for. Nothing where none of these has room.
    func write(_ name: String, _ value: String, _ room: TileRoom) -> (inside: [String], beside: [PlacedWords]) {
        let both = "\(name)  \(value)"
        if let lines = [[name, value], [both]].first(where: { holds(size($0, room)) }) { return (lines, []) }
        if let words = outside([both], room) { return ([], words) }
        if isTurned, let words = outside([name, value], room) { return ([], words) }
        if holds(size([name], room)) { return ([name], []) }
        if let words = outside([name], room) { return ([], words) }
        let wide = (isTurned ? row.width : across(room.line).least) - TileRoom.pad * 2
        guard let short = room.shortened(name, to: wide), holds(size([short], room)) else { return ([], []) }
        return ([short], [])
    }

    private func size(_ lines: [String], _ room: TileRoom) -> CGSize {
        CGSize(width: lines.map(room.wide).max() ?? 0, height: CGFloat(lines.count) * room.line)
    }

    /// Lines outside the stage, one under another. A gap past where it reaches furthest across them, halfway along its
    /// row, at the side lines go on to, or under it on its side; past the end of a standing bar, over it where the
    /// stages stand side by side. Nil where the box has no room for them there, or the row has none.
    private func outside(_ lines: [String], _ room: TileRoom) -> [PlacedWords]? {
        let size = size(lines, room)
        if isTurned {
            let y =
                bar.map { $0.minY - room.labelGap - size.height }
                ?? row.midY + across(size.width).most / 2 + room.labelGap
            guard size.width <= row.width, y >= row.minY, y + size.height <= row.maxY else { return nil }
            return lines.enumerated().map { place, line in
                PlacedWords(
                    PlaceName(line),
                    x: row.midX - room.wide(line) / 2,
                    y: y + CGFloat(place) * room.line
                )
            }
        }
        let half = across(size.height).most / 2
        let (left, right) = bar.map { ($0.minX, $0.maxX) } ?? (row.midX - half, row.midX + half)
        let x = isRightToLeft ? left - room.labelGap - size.width : right + room.labelGap
        guard x >= row.minX, x + size.width <= row.maxX, size.height <= row.height else { return nil }
        return lines.enumerated().map { place, line in
            PlacedWords(PlaceName(line), x: x, y: row.midY - size.height / 2 + CGFloat(place) * room.line)
        }
    }

    /// The part of the box of the stage before this one that this stage's bar leaves uncovered: over a bar, past a
    /// standing bar's end down the box, and on the side before the bar where it stands in the middle of its row.
    func uncovered(of before: CGFloat) -> CGRect {
        let (box, own) = (box(before), box(start))
        if isTurned { return CGRect(left: box.minX, top: box.minY, right: box.maxX, bottom: own.minY) }
        return isStanding == isRightToLeft
            ? CGRect(left: box.minX, top: box.minY, right: own.minX, bottom: box.maxY)
            : CGRect(left: own.maxX, top: box.minY, right: box.maxX, bottom: box.maxY)
    }
}
