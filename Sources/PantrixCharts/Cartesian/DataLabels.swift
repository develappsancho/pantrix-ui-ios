import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// How the values of a chart's series are written at their marks: a value of a series at a place, and what a stack of a
/// series comes to.
struct LabelWords {
    let value: (any PantrixChartSeries, Int, Double) -> String
    let total: (any PantrixChartSeries, Double) -> String
}

/// A label that is to be written.
private struct Label {
    let text: String
    /// The number it writes.
    let amount: Double
    /// The series whose value it is, as it stands in the plot, and the place the value is at.
    let levels: RunLevels
    let index: Int
    /// Whether it is written at the end its mark starts from, as the lower value of a range is, and not at the end the
    /// mark reaches.
    var isStart = false

    /// The labels of the value a series has at a place: one, and for a range two, the value it reaches and the value it
    /// starts from. A step of a waterfall has its sign.
    ///
    /// What is written is the value itself, also while the series is on its way to it.
    static func all(_ levels: RunLevels, at index: Int, of own: SeriesRun, _ write: LabelWords) -> [Label] {
        guard let value = own.values[index] else { return [] }
        let text = write.value(own.series, index, value)
        if let start = own.bases?[index] {
            return [
                Label(text: text, amount: value, levels: levels, index: index),
                Label(
                    text: write.value(own.series, index, start),
                    amount: start,
                    levels: levels,
                    index: index,
                    isStart: true
                )
            ]
        }
        let isStep = own.tallies?[index] == .step
        return [Label(text: isStep ? signed(text, value) : text, amount: value, levels: levels, index: index)]
    }
}

/// What a step of a waterfall is written as: with a plus before it where it adds.
func signed(_ text: String, _ value: Double) -> String { value > 0 ? "+\(text)" : text }

/// Where a label is written, in what colour, and on what: what a plate under it is of, where it has one; and, where it
/// is inside a bar that is cut with a texture, that bar, which the patch of the bar's colour under it reaches no
/// further than.
private struct LabelSpot {
    let room: CGRect
    let ink: Tint
    let ground: Tint
    var patch: CGRect?
}

/// What the labels of a chart's values keep off: what is written in the chart already, and the lines drawn through the
/// plot to read the values by. A label is written on such a line all the same, on a plate of what it stands on, which
/// covers most of the line there.
struct LabelsKeepOff {
    var written: [CGRect]
    var lines: [CGRect]

    init(_ geometry: PlotGeometry, _ marks: [LaidMark], _ look: ChartLook, _ writing: Writing) {
        let around = geometry.placeLabels + geometry.valueLabels + geometry.secondLabels
        // What is written beside the axes stands where it is on the screen: in a turned plot's frame, turned with it.
        written =
            around.map { geometry.fromScreen($0.box(of: writing.size($0.name))) }
            + geometry.words(of: marks) { geometry.across(writing.size($0)) }.map(\.room)
        let half = (look.style.markLineWidth ?? 0) / 2
        lines =
            half <= 0
            ? []
            : marks.filter(\.isLine).map { laid in
                laid.isAcross ? laid.room.insetBy(dx: 0, dy: -half) : laid.room.insetBy(dx: -half, dy: -half)
            }
    }
}

/// The most places a chart can have and still give a screen reader a stop for each, and write each value.
let mostStops = 200

/// Writes the values of a chart's series, each at the first of its places that has room: inside the chart's box, and on
/// no label written before it, nor on what the labels keep off. A label with no such place is left out.
struct LabelPen {
    let sheet: Sheet
    let geometry: PlotGeometry
    let look: ChartLook
    let writing: Writing
    let keepOff: LabelsKeepOff
    /// The chart's box, in the plot's frame.
    private let box: CGRect
    /// Between a label and the bar it is written at, and between it and the point of a line: clear of the point's mark.
    private let pad: CGFloat
    private let lift: CGFloat
    private var taken: [CGRect]

    init(_ sheet: Sheet, _ geometry: PlotGeometry, _ look: ChartLook, _ writing: Writing, _ keepOff: LabelsKeepOff) {
        self.sheet = sheet
        self.geometry = geometry
        self.look = look
        self.writing = writing
        self.keepOff = keepOff
        box = geometry.fromScreen(sheet.bounds)
        pad = geometry.metrics.labelGap / 2
        lift = look.markerSize / 2 + pad
        taken = keepOff.written
    }

    /// Over a point of a line, at a bar where its labels' position says; the two values of a range at its two ends. And
    /// past the end of a stack whose series ask for it, what the stack comes to, before the values of its parts.
    ///
    /// - Parameters:
    ///   - stand: The series as they stand at this moment.
    ///   - runs: The series with the values they have, which are written while they are on their way.
    ///   - words: Writes them.
    mutating func write(_ stand: Stand, of runs: [SeriesRun], _ words: LabelWords) {
        // Of more places than a chart has stops for, no value is written: looked at closer, of those in sight.
        guard geometry.inSight.count <= mostStops else { return }
        for (levels, asking) in stand.totals {
            let own = geometry.read(by: asking.axis)
            for index in own.inSight {
                let there = levels.filter { $0.to[index] != nil }
                guard !there.isEmpty else { continue }
                let sum = there.reduce(0) { sum, one in
                    sum + (runs.first { $0.place == one.run.place }?.values[index] ?? 0)
                }
                let laid = writing.words(words.total(asking, sum))
                write(laid, totalSpots(there, index, sum, stand.slots, geometry.across(laid.size), own))
            }
        }
        var asked: [(label: Label, own: PlotGeometry)] = []
        for (levels, run) in zip(stand.levels, runs) where run.series.labels != nil {
            let own = geometry.read(by: run.series.axis)
            for index in own.inSight { asked += Label.all(levels, at: index, of: run, words).map { ($0, own) } }
        }
        // How far along its axis a number goes, from nought: in a stack that stands as shares the number is a share.
        func reach(_ one: (label: Label, own: PlotGeometry)) -> Double {
            let (levels, index) = (one.label.levels, one.label.index)
            let share = levels.run.pile == nil ? nil : levels.to[index].map { $0 - levels.from[index] }
            let axis = max(abs(one.own.scale.least), abs(one.own.scale.most))
            return axis > 0 ? abs(share ?? one.label.amount) / axis : 0
        }
        func sorted(_ priority: PantrixChartDataLabelPriority) -> [(label: Label, own: PlotGeometry)] {
            asked.filter { $0.label.levels.run.series.labels?.priority == priority }
        }
        let inTurn =
            sorted(.largest).stably { reach($0) > reach($1) }
            + sorted(.latest).stably { $0.label.index > $1.label.index } + sorted(.inOrder)
        for (label, own) in inTurn {
            let laid = writing.words(label.text)
            write(laid, spots(label, stand.slots, geometry.across(laid.size), own))
        }
    }

    /// Writes words at the first of their spots that has room: on a patch inside a bar that is cut with a texture, and
    /// on a plate where a line crosses them there.
    private mutating func write(_ laid: Words, _ spots: [LabelSpot]) {
        let free = spots.first { spot in spot.room.isWithin(box) && !taken.contains { $0.overlaps(spot.room) } }
        guard let spot = free else { return }
        taken.append(spot.room)
        let isPlated = keepOff.lines.contains { $0.overlaps(spot.room) }
        let radius = look.style.barRadius ?? 0
        sheet.upright(geometry, spot.room) { corner in
            if let patch = spot.patch {
                // Upright, the words are written on the screen as it is: the bar is turned to it too.
                let shape = CGPath.rounded(geometry.toScreen(patch), radius: radius)
                sheet.write(laid, onPatch: spot.ground, of: shape, at: corner, spot.ink)
            } else if isPlated {
                sheet.write(laid, onPlate: spot.ground, at: corner, spot.ink)
            } else {
                sheet.write(laid, at: corner, spot.ink)
            }
        }
    }

    /// The places a label may be written at, the one it is written at first where it has room. Of the two labels of a
    /// range, the one at its upper end is written over that end and the one at its lower end under it.
    private func spots(_ label: Label, _ slots: BarSlots, _ words: CGSize, _ own: PlotGeometry) -> [LabelSpot] {
        let (levels, index) = (label.levels, label.index)
        guard let to = levels.to[index] else { return [] }
        let (from, series) = (levels.from[index], levels.run.series)
        // Whether the label is at the upper end of its mark.
        let isUpper = (to >= from) != label.isStart
        guard let slot = slots[series.key] else {
            let spots = about(CGPoint(x: own.xs[index], y: own.y(label.isStart ? from : to)), words)
            if levels.run.bases != nil { return [isUpper ? spots[0] : spots[1]] }
            return own.offTheLine(levels, index, spots.map(\.room)).map { spots[$0] }
        }
        let bar = own.bar(index, slot, of: slots.count, from: from, to: to)
        let fill = look.tint(look.paint.color(of: levels, at: index))
        let isCut = look.pattern(of: levels, at: index) != .none
        let isStacked = series.stack != nil
        let isWide = bar.width >= words.width
        let holds = isWide && bar.height >= words.height + pad * 2
        func inside(_ y: CGFloat) -> LabelSpot {
            LabelSpot(
                room: boxed(bar.midX, y, words, within: bar),
                ink: fill.ink,
                ground: fill,
                patch: isCut ? bar : nil
            )
        }
        let (top, foot) = (bar.minY + pad, bar.maxY - pad - words.height)
        let atEnd = holds ? inside(isUpper ? top : foot) : nil
        let atStart = holds ? inside(isUpper ? foot : top) : nil
        let middle = isWide && bar.height >= words.height ? inside(bar.midY - words.height / 2) : nil
        let past = isStacked ? nil : outside(bar, isUp: isUpper, words)
        let chosen: [LabelSpot?] =
            switch series.labels?.position ?? .auto {
            case .auto: isStacked ? [middle] : [past, atEnd]
            case .outside: [past ?? atEnd]
            case .insideEnd: [atEnd]
            case .center: [middle]
            case .insideStart: [atStart]
            }
        return chosen.compactMap(\.self)
    }

    /// Where what a stack comes to may be written: past the end of the stack on the side of nought the sum is on. A
    /// stack of lines has it over its outermost point on that side, or under it where it has no room there.
    private func totalSpots(
        _ levels: [RunLevels],
        _ index: Int,
        _ sum: Double,
        _ slots: BarSlots,
        _ words: CGSize,
        _ own: PlotGeometry
    ) -> [LabelSpot] {
        let isUp = sum >= 0
        let reached = levels.compactMap { $0.to[index] }
        let end = (isUp ? reached.max() : reached.min()) ?? 0
        guard let slot = levels.compactMap({ slots[$0.run.series.key] }).first else {
            let spots = about(CGPoint(x: own.xs[index], y: own.y(end)), words)
            return isUp ? spots : spots.reversed()
        }
        return [outside(own.bar(index, slot, of: slots.count, from: end, to: end), isUp: isUp, words)]
    }

    /// Over a point, clear of its mark, and under it.
    private func about(_ point: CGPoint, _ words: CGSize) -> [LabelSpot] {
        [point.y - lift - words.height, point.y + lift].map { onTheGround(boxed(point.x, $0, words, within: box)) }
    }

    /// Past the end of a bar, over one that goes up and under one that goes down.
    private func outside(_ bar: CGRect, isUp: Bool, _ words: CGSize) -> LabelSpot {
        onTheGround(boxed(bar.midX, isUp ? bar.minY - pad - words.height : bar.maxY + pad, words, within: box))
    }

    private func onTheGround(_ room: CGRect) -> LabelSpot {
        LabelSpot(room: room, ink: look.tint(look.paint.label), ground: look.tint(look.paint.tooltipContainer))
    }

    /// A box of words about a middle, on whole pixels, moved along where it would reach out of another at a side.
    private func boxed(_ middle: CGFloat, _ top: CGFloat, _ words: CGSize, within: CGRect) -> CGRect {
        let left = min(max(middle - words.width / 2, within.minX), max(within.maxX - words.width, within.minX))
        return CGRect(
            origin: CGPoint(x: geometry.metrics.whole(left), y: geometry.metrics.whole(top)),
            size: words
        )
    }
}

extension Array {
    /// Sorted, with two that are alike in the order they have.
    fileprivate func stably(_ comes: (Element, Element) -> Bool) -> [Element] {
        enumerated().sorted { comes($0.1, $1.1) || (!comes($1.1, $0.1) && $0.0 < $1.0) }.map(\.element)
    }
}

extension Stand {
    /// The stacks whose totals are written: each as the levels of its series, with the first series of it that asks for
    /// its total.
    fileprivate var totals: [(levels: [RunLevels], asking: any PantrixChartSeries)] {
        var piles: [Pile] = []
        for levels in levels { if let pile = levels.run.pile, !piles.contains(pile) { piles.append(pile) } }
        return piles.compactMap { pile in
            let own = levels.filter { $0.run.pile == pile }
            return own.first { $0.run.series.labels?.total == true }.map { (own, $0.run.series) }
        }
    }

    /// What a chart may write past the end of a mark: what each stack whose series asks for it comes to, and the values
    /// of each series that writes them over its points, or past its bars where they are not in a stack. A chart turned
    /// on its side keeps room past its longest bar for the widest of them.
    func pastWords(_ words: LabelWords) -> [String] {
        let totals = totals.flatMap { levels, asking in
            levels[0].to.indices.compactMap { index -> String? in
                let there = levels.filter { $0.to[index] != nil }
                return there.isEmpty ? nil : words.total(asking, there.reduce(0) { $0 + ($1.run.values[index] ?? 0) })
            }
        }
        let past = levels.filter { levels in
            switch levels.run.series.labels?.position {
            case nil: false
            case .outside?: true
            case .auto?: !levels.run.hasBars || levels.run.series.stack == nil
            default: !levels.run.hasBars
            }
        }
        return totals
            + past.flatMap { levels in
                levels.to.indices.flatMap { Label.all(levels, at: $0, of: levels.run, words).map(\.text) }
            }
    }
}

extension PlotGeometry {
    /// Which of the places a label of a point of a line may be written at the line leaves it: those the line does not
    /// run through, over the top of a peak and under the bottom of a dip.
    ///
    /// Where the line runs through all of them, as it does on a steep way up, there is the first alone: a label is read
    /// across a line. But where the places are so crowded that the label would lie on its neighbours' points as well,
    /// there is none.
    func offTheLine(_ levels: RunLevels, _ index: Int, _ rooms: [CGRect]) -> [Int] {
        let clear = rooms.indices.filter { !runsThrough(levels, index, rooms[$0]) }
        if !clear.isEmpty { return clear }
        guard let first = rooms.first else { return [] }
        let isCrowded = [index - 1, index + 1].filter(xs.indices.contains).contains {
            (first.minX...first.maxX).contains(xs[$0])
        }
        return isCrowded ? [] : [0]
    }

    /// Whether the line of a series runs through a box that stands over or under one of its points: on from the point,
    /// from place to place, as far as the box is wide.
    private func runsThrough(_ levels: RunLevels, _ index: Int, _ box: CGRect) -> Bool {
        for step in [-1, 1] {
            var at = index
            while xs.indices.contains(at), (box.minX...box.maxX).contains(xs[at]) {
                if xs.indices.contains(at + step), let from = point(at, levels.to[at]),
                    let to = point(at + step, levels.to[at + step]),
                    box.isCrossed(from, to)
                {
                    return true
                }
                at += step
            }
        }
        return false
    }
}

extension CGRect {
    /// Whether the straight line between two points has a part in this box.
    fileprivate func isCrossed(_ from: CGPoint, _ to: CGPoint) -> Bool {
        let (start, end) = (max(min(from.x, to.x), minX), min(max(from.x, to.x), maxX))
        guard start < end else { return false }
        let slope = (to.y - from.y) / (to.x - from.x)
        let heights = [start, end].map { from.y + ($0 - from.x) * slope }
        return max(heights[0], heights[1]) > minY && min(heights[0], heights[1]) < maxY
    }
}
