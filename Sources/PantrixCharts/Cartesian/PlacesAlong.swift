import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// Places that stand along the plot where their values put them: moments, in seconds from the start of 1970, or
/// numbers.
struct PlacesAlong {
    /// Where each place stands along the axis, in the order of the places, which is that of their values.
    let at: [Double]
    /// The marks of a stretch of the axis: of the finest step whose marks fit, each with what is written at it.
    let marks: (_ from: Double, _ to: Double, _ fits: ([AxisMark]) -> Bool) -> [AxisMark]
    /// Where something a mark of the chart is given as its place stands along the axis, or nil for what is not of the
    /// axis' kind.
    let read: (AnyHashable) -> Double?
    /// What else the axis goes as far as: where the marks of the chart stand.
    var also: [Double] = []
    /// Whether the places stand at even steps, as names do, and not as far apart as their values: a mark of the axis
    /// stands at the first place at it or after it.
    var isGapless = false
}

/// A plot whose places stand by their values, as it is laid out.
struct PlotAlong {
    /// The values at the plot's start and at its end.
    let from: Double
    let to: Double
    /// How much of the plot's width a place has to itself: what the nearest two places are apart by, or all of it where
    /// there are not two.
    let band: CGFloat
    /// Where the marks of the axis stand along the plot.
    let marks: [CGFloat]
    let read: (AnyHashable) -> Double?
    /// The places' values, where they stand at even steps; nil where they stand as far apart as their values.
    fileprivate let steps: [Double]?
    fileprivate let isBanded: Bool

    /// How far along all the places a value stands: nought at the start of the way they are laid along, one at its end.
    /// Nil for a value before the plot's start or after its end. A value between two places at even steps stands
    /// between them as far as it is from each.
    func share(of value: Double) -> Double? {
        guard value >= from, value <= to else { return nil }
        guard let steps else { return to == from ? 0.5 : (value - from) / (to - from) }
        let after = steps.indices.lowest { steps[$0] >= value }
        let before = max(after - 1, 0)
        let part = steps[after] == steps[before] ? 0 : (value - steps[before]) / (steps[after] - steps[before])
        return stepShare(before) + (stepShare(after) - stepShare(before)) * part
    }

    private func stepShare(_ index: Int) -> Double {
        let count = steps?.count ?? 0
        if isBanded { return (Double(index) + 0.5) / Double(count) }
        return count <= 1 ? 0.5 : Double(index) / Double(count - 1)
    }

    /// The value at a share of the way along all the places.
    fileprivate func value(at share: Double) -> Double {
        guard let steps else { return from + (to - from) * share.clamped(to: .whole) }
        let last = steps.count - 1
        let index = (isBanded ? share * Double(steps.count) - 0.5 : share * Double(max(last, 0)))
            .clamped(to: 0...Double(max(last, 0)))
        let before = Int(index)
        return steps[before] + (steps[min(before + 1, last)] - steps[before]) * (index - Double(before))
    }
}

/// The places of a plot as they are laid out.
struct LaidPlaces {
    /// Where each place stands along the plot.
    var xs: PlacesOnTheWay
    /// What is written under the plot: the places, or the marks of the values they stand by.
    var labels: [PlacedWords]
    /// The stretch the plot covers, where the places stand by their values.
    var along: PlotAlong?
}

extension PlotLayout {
    /// Where the places stand along all of their way, and what is written under those of them that are in view.
    func places(_ words: PlotWords, _ plot: CGRect, _ whole: CGRect, turned: Bool) -> LaidPlaces {
        var laid: LaidPlaces
        if let along = words.along, !along.at.isEmpty {
            laid = self.along(along, whole, plot, isBanded: words.isBanded)
        } else {
            let xs = PlacesOnTheWay.even(
                whole,
                count: words.places.all.count,
                isRightToLeft: isRightToLeft,
                isBanded: words.isBanded
            )
            laid = LaidPlaces(xs: xs, labels: placeLabels(words.places, xs, plot, turned: turned))
        }
        if !words.writesPlaces { laid.labels = [] }
        return laid
    }

    /// Lays places out by the values they stand at: where their values are, or at even steps where they are gapless;
    /// and, for the stretch that is in view, the marks of the finest step that have room, each with its middle under
    /// where it stands.
    ///
    /// Marks have room where the widest of them, and a gap, is no wider than the way between the nearest two. A mark of
    /// gapless places stands at the first place at it or after it, and of two at one place the later is written there.
    /// Banded places have half a band past each end.
    func along(_ places: PlacesAlong, _ whole: CGRect, _ plot: CGRect, isBanded: Bool) -> LaidPlaces {
        let at = places.at
        let gap = zip(at, at.dropFirst()).map { $1 - $0 }.filter { $0 > 0 }.min() ?? 0
        let steps = places.isGapless ? at : nil
        let pad = isBanded && steps == nil ? gap / 2 : 0
        let also = places.isGapless ? [] : places.also
        let from = min(at[0] - pad, also.min() ?? .infinity)
        let to = max(at[at.count - 1] + pad, also.max() ?? -.infinity)
        func along(band: CGFloat, marks: [CGFloat]) -> PlotAlong {
            PlotAlong(from: from, to: to, band: band, marks: marks, read: places.read, steps: steps, isBanded: isBanded)
        }
        let shares = along(band: 0, marks: [])
        func x(_ share: Double) -> CGFloat {
            isRightToLeft ? whole.maxX - share * whole.width : whole.minX + share * whole.width
        }
        func value(_ x: CGFloat) -> Double {
            shares.value(at: whole.width <= 0 ? 0 : (isRightToLeft ? whole.maxX - x : x - whole.minX) / whole.width)
        }
        func placed(_ marks: [AxisMark]) -> [(x: CGFloat, text: String)] {
            guard let steps else { return marks.map { (x(shares.share(of: $0.at) ?? 0), $0.text) } }
            var atPlace: [Int: String] = [:]
            for mark in marks {
                let index = steps.indices.lowest { steps[$0] >= mark.at }
                if index < steps.count { atPlace[index] = mark.text }
            }
            return atPlace.sorted { $0.key < $1.key }.map { (x(shares.share(of: steps[$0.key]) ?? 0), $0.value) }
        }
        let sides = [value(plot.minX), value(plot.maxX)]
        let marks = placed(
            places.marks(sides.min() ?? from, sides.max() ?? to) { tried in
                let at = placed(tried)
                guard let widest = at.map({ width($0.text) }).max() else { return false }
                let nearest = zip(at, at.dropFirst()).map { abs($1.x - $0.x) }.min() ?? plot.width
                return widest + metrics.labelGap <= nearest
            }
        )
        let count = at.count
        let band: CGFloat =
            if steps != nil, isBanded { whole.width / CGFloat(count) } else if steps != nil, count > 1 {
                whole.width / CGFloat(count - 1)
            } else if steps == nil, gap > 0, to > from { whole.width * gap / (to - from) } else { whole.width }
        let xs =
            steps == nil
            ? PlacesOnTheWay(count: count) { x(shares.share(of: at[$0]) ?? 0) }
            : .even(whole, count: count, isRightToLeft: isRightToLeft, isBanded: isBanded)
        return LaidPlaces(xs: xs, labels: markLabels(marks, plot), along: along(band: band, marks: marks.map(\.x)))
    }

    /// The marks of an axis of moments or numbers as they are written under the plot: each with its middle under where
    /// it stands, moved in where it would stand out of the box, and left out where it would then stand on the one
    /// before it.
    private func markLabels(_ marks: [(x: CGFloat, text: String)], _ plot: CGRect) -> [PlacedWords] {
        var (written, free) = ([PlacedWords](), -CGFloat.infinity)
        for (at, text) in marks.sorted(by: { $0.x < $1.x }) {
            let width = width(text)
            let x = inside(at - width / 2, width: width)
            guard x >= free else { continue }
            written.append(PlacedWords(PlaceName(text), x: x, y: plot.maxY + metrics.labelGap))
            free = x + width + metrics.labelGap
        }
        return written
    }
}
