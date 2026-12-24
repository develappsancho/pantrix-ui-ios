import Foundation
import PantrixComponents
import PantrixFoundation

/// An axis of values: where it starts, where it ends, and the round values that are marked along it.
struct ValueScale: Equatable {
    /// The value at the foot of the axis.
    var least: Double
    /// The value at its top.
    var most: Double
    /// How far one mark is from the next: one, two or five of a power of ten, or 25 of one.
    var step: Double
    /// The values that are marked, from the lowest up.
    var marks: [Double]
    /// How much is kept free past each of its two ends, counted in its values: the axis is drawn that much longer, so
    /// that what is large and stands at an end is drawn whole.
    var room = 0.0

    /// What a quotient may miss a whole number by and still be that number: far under a step.
    fileprivate static let slack = 1e-9

    /// Where a value stands along the axis as it is drawn: nought at the end of the room under its least, one at the
    /// end of the room over its most.
    func share(_ value: Double) -> Double { (value - least + room) / (most - least + room * 2) }

    /// Whether the marks stand a step apart, as the lines that a second axis shares must.
    var isEven: Bool { zip(marks, marks.dropFirst()).allSatisfy { abs($1 - $0 - step) <= step * 1e-6 } }

    /// How many digits after the mark tell one marked value from the next: none for a step of one or more, as many as
    /// bring a smaller step to one, and up to two more where the step is written with them, as a quarter is. A step
    /// that is no such number, a third, has no more: what it would need never ends.
    var digits: Int {
        func isWhole(_ value: Double) -> Bool { abs(value - value.rounded()) <= Self.slack * max(1, abs(value)) }
        var (least, scaled) = (0, step)
        while scaled < 1 - Self.slack, least < 12 {
            scaled *= 10
            least += 1
        }
        var count = least
        while !isWhole(scaled), count < least + 2 {
            scaled *= 10
            count += 1
        }
        return isWhole(scaled) ? count : least
    }

    /// The axis for some values, with room for about so many steps from mark to mark.
    ///
    /// The marks stand at round numbers, and the axis starts and ends at one of them, a step past the values where they
    /// do not end on one: a line that touched the very top of its chart would look cut. An end the axis names is that
    /// end as it is named. A chart with no values has an axis from nought to one, and a chart of one value an axis
    /// around it.
    ///
    /// - Parameters:
    ///   - extent: The least and the most of the values, or nil for none.
    ///   - axis: What the caller says of the axis.
    ///   - steps: About how many steps it has.
    ///   - fromNought: Whether it takes nought in.
    static func fitted(to extent: Extent?, _ axis: PantrixChartAxis?, steps: Int, fromNought: Bool) -> ValueScale {
        let (least, most) = ends(extent, axis, fromNought: fromNought)
        if let values = axis?.values { return marked(at: values, least, most, axis) }
        let step = roundStep((most - least) / Double(max(steps, 1)))
        // Nought is added so that an end at nought is nought, and not the nought under it that a rounding leaves.
        let foot = axis?.min != nil ? least : (least / step + slack).rounded(.down) * step + 0
        let top = axis?.max != nil ? most : (most / step - slack).rounded(.up) * step + 0
        return ValueScale(least: foot, most: top, step: step, marks: multiples(of: step, from: foot, to: top))
    }

    fileprivate static func multiples(of step: Double, from foot: Double, to top: Double) -> [Double] {
        let first = Int((foot / step - slack).rounded(.up))
        let last = Int((top / step + slack).rounded(.down))
        return first > last ? [] : (first...last).map { Double($0) * step + 0 }
    }

    /// A part of this axis, from a share of the way along it as it is drawn to another: its two ends where the part's
    /// are, and marks at round values between them.
    func windowed(_ part: ClosedRange<Double>, steps: Int) -> ValueScale {
        guard part.lowerBound > 0 || part.upperBound < 1 else { return self }
        let low = least - room
        let across = most + room - low
        let (from, to) = (low + across * part.lowerBound, low + across * part.upperBound)
        let step = Self.roundStep((to - from) / Double(max(steps, 1)))
        return ValueScale(least: from, most: to, step: step, marks: Self.multiples(of: step, from: from, to: to))
    }

    /// The axis for a second run of values beside this one, whose lines it shares: its marks stand where this one's do,
    /// as many of them, so that one grid serves both. Where the values of both take nought in and this one has a line
    /// at nought, the second's nought is at that line.
    ///
    /// An axis that names an end, or is given its values, is made by itself, and so is one beside an axis whose marks
    /// do not stand a step apart, or that has fewer than two: there are no even lines to share.
    func beside(_ extent: Extent?, _ axis: PantrixChartAxis?, fromNought: Bool) -> ValueScale {
        let steps = marks.count - 1
        let isOwn = axis?.min != nil || axis?.max != nil || axis?.values != nil
        if steps < 1 || isOwn || !isEven {
            let about = axis.map(\.ticks).flatMap { $0 > 0 ? $0 : nil } ?? max(steps, 1)
            return Self.fitted(to: extent, axis, steps: about, fromNought: fromNought)
        }
        let (least, most) = Self.ends(extent, axis, fromNought: fromNought)
        let lines = SharedLines(
            start: (marks[0] - self.least) / (self.most - self.least),
            apart: step / (self.most - self.least),
            steps: steps
        )
        if let scale = lines.sharingNought(with: self, least, most) ?? lines.round(about: least, most) { return scale }
        let own = Self.fitted(to: extent, axis, steps: steps, fromNought: fromNought)
        return lines.between(own.least, own.most)
    }

    /// The axis marked at the values its caller gives, in the place of round steps: those of them that lie between its
    /// ends. An end that is not named goes as far as the farthest of the values it shows and of the marks.
    private static func marked(
        at values: [Double],
        _ least: Double,
        _ most: Double,
        _ axis: PantrixChartAxis?
    ) -> ValueScale {
        let sorted = Set(values).sorted()
        let foot = axis?.min ?? min(least, sorted[0])
        let top = axis?.max ?? max(most, sorted[sorted.count - 1])
        let marks = sorted.filter { $0 >= foot && $0 <= top }
        let step = zip(marks, marks.dropFirst()).map { $1 - $0 }.min() ?? (top - foot)
        return ValueScale(least: foot, most: top, step: step, marks: marks)
    }

    /// The least and the most an axis has to show, before they go out to round values.
    private static func ends(_ extent: Extent?, _ axis: PantrixChartAxis?, fromNought: Bool) -> (Double, Double) {
        var (least, most) = (extent?.least ?? 0, extent?.most ?? 1)
        if fromNought { (least, most) = (min(least, 0), max(most, 0)) }
        (least, most) = (axis?.min ?? least, axis?.max ?? most)
        guard least >= most else { return (least, most) }
        // One value, or an end that was named on the far side of every value: room is made around what there is.
        let room = max(abs(least) * 0.1, least == 0 ? 1 : 0)
        switch (axis?.min, axis?.max) {
        case (nil, nil):
            most = least + room
            if least != 0 { least -= room }
        case (_, nil): most = least + room
        case (nil, _): least = most - room
        default: break
        }
        return (least, most)
    }

    /// The smallest round number that is no less than another: one, two or five of a power of ten, or two and a half of
    /// one where that is a whole number (25, 250, and on), so that an axis goes to 750 and not to 1000 for 505 in three
    /// steps. Never 2.5 or 0.25: those would write halves on an axis of whole values.
    fileprivate static func roundStep(_ raw: Double) -> Double {
        let power = pow(10, log10(raw).rounded(.down))
        let over = raw / power
        if over <= 1 + slack { return power }
        if over <= 2 + slack { return power * 2 }
        if over <= 2.5 + slack, power >= 10 - slack { return power * 2.5 }
        return power * (over <= 5 + slack ? 5 : 10)
    }

    /// A marked value as it is written beside the axis where the axis has no format of its own: short from ten thousand
    /// on, where every digit would take the chart's room, and in full under it, with the digits that tell it from the
    /// next mark and no more. An axis of large values whose marks stand so near each other that the short form could
    /// not tell them apart is written in full as well.
    func written(_ value: Double, _ strings: PantrixStrings) -> String {
        let largest = max(abs(least), abs(most))
        var unit = 1.0
        while largest / unit >= 1000, unit < 1e12 { unit *= 1000 }
        var short = self
        short.step = step / unit
        return largest < 10_000 || short.digits > 3
            ? strings.decimal(value, fractionDigits: digits) : strings.compact(value, fractionDigits: short.digits)
    }

    /// About how many steps an axis so long is marked in where it does not say: as many as stand so far apart, and no
    /// more than eight. Three at the least where three fit two thirds as far apart: two steps leave a short axis going
    /// on far over its values. Two at the least.
    static func steps(along length: CGFloat, apart: CGFloat) -> Int {
        let fewest = length >= apart * 2 / 3 * 3 ? 3 : 2
        return min(max(Int(length / apart), fewest), 8)
    }
}

/// The lines of an axis that a second axis shares: where the lowest stands along the axis, nought at its foot and one
/// at its top, how far each is from the next, and how many steps there are from the lowest to the highest.
private struct SharedLines {
    let start: Double
    let apart: Double
    let steps: Int

    /// The axis between two values, marked with the values that stand at the lines.
    func between(_ least: Double, _ most: Double) -> ValueScale {
        let across = most - least
        return ValueScale(
            least: least,
            most: most,
            step: across * apart,
            marks: (0...steps).map { least + (start + Double($0) * apart) * across }
        )
    }

    /// The axis that holds two values with its nought at the line where the first axis has its own, a round step from
    /// line to line. Nil where the first has no line at nought, where the values do not take nought in, where they lie
    /// on a side of nought the first has no line on, or where there is nothing but nought.
    func sharingNought(with first: ValueScale, _ least: Double, _ most: Double) -> ValueScale? {
        guard let at = first.marks.firstIndex(where: { abs($0) <= first.step * ValueScale.slack }), least <= 0,
            most >= 0
        else { return nil }
        let over = steps - at
        guard least == 0 || at > 0, most == 0 || over > 0 else { return nil }
        let wanted = max(at > 0 ? -least / Double(at) : 0, over > 0 ? most / Double(over) : 0)
        guard wanted > 0 else { return nil }
        let step = ValueScale.roundStep(wanted)
        let foot = -(Double(at) + start / apart) * step + 0
        return ValueScale(
            least: foot,
            most: foot + step / apart,
            step: step,
            marks: (0...steps).map { Double($0 - at) * step + 0 }
        )
    }

    /// The shortest axis that holds two values and has round values at the lines, a round step apart. Nil where none is
    /// found: an axis of one step cannot have nought between its two marks and both of them round.
    func round(about least: Double, _ most: Double) -> ValueScale? {
        var step = ValueScale.roundStep((most - least) * apart)
        for _ in 0..<12 {
            // The lowest line has the highest round value that leaves the least of the values over the axis' foot.
            let lowest = (least / step + start / apart + ValueScale.slack).rounded(.down)
            let foot = (lowest - start / apart) * step + 0
            let top = foot + step / apart
            if top >= most - step * ValueScale.slack {
                return ValueScale(
                    least: foot,
                    most: top,
                    step: step,
                    marks: (0...steps).map { (lowest + Double($0)) * step }
                )
            }
            step = ValueScale.roundStep(step * 1.5)
        }
        return nil
    }
}

/// A mark of an axis whose places stand by their values along it.
struct AxisMark: Equatable {
    /// Where it stands along the axis: a moment, in seconds from the start of 1970, or a number.
    var at: Double
    /// What is written at it.
    var text: String

    /// The marks of a numeric axis of places, at the multiples of the finest round step whose marks fit. A stretch of
    /// no length has one mark, at its one number.
    ///
    /// - Parameters:
    ///   - from: Where the stretch starts.
    ///   - to: Where it ends.
    ///   - write: Writes a mark, given the marks' scale.
    ///   - fits: Whether marks have room.
    static func numbers(
        from: Double,
        to: Double,
        write: (ValueScale, Double) -> String,
        fits: ([AxisMark]) -> Bool
    ) -> [AxisMark] {
        guard to > from else {
            return [AxisMark(at: from, text: write(ValueScale(least: from, most: from, step: 1, marks: [from]), from))]
        }
        let most = 200.0
        var power = pow(10, log10((to - from) / most).rounded(.down))
        while power <= (to - from) * 10 {
            for step in [power, power * 2, power * 5] {
                let values = (to - from) / step > most ? [] : ValueScale.multiples(of: step, from: from, to: to)
                guard !values.isEmpty, values.count <= Int(most) else { continue }
                let scale = ValueScale(least: from, most: to, step: step, marks: values)
                let marks = values.map { AxisMark(at: $0, text: write(scale, $0)) }
                if fits(marks) { return marks }
            }
            power *= 10
        }
        return []
    }
}

extension PantrixStrings {
    /// A value at its mark, written in the theme's language: short from ten thousand on.
    func plain(_ value: Double) -> String { abs(value) >= 10_000 ? compact(value) : decimal(value) }

    /// A share of a stack as a share of a hundred: whole, and without its sign, for it is a part of what the stack
    /// comes to.
    func share(_ share: Double) -> String { percent(abs(share)) }

    /// A share as a share of a hundred beside an axis whose marks are written with so many digits after the mark: with
    /// as many after it as they have past the first two, and with its sign.
    func signedShare(_ share: Double, digits: Int) -> String { percent(share, fractionDigits: max(digits - 2, 0)) }

    /// What a mark is to a screen reader: its label, and what it stands at or the two it goes between.
    func said(ofMark label: String, at places: [String]) -> String {
        guard let first = places.first, let last = places.last else { return label }
        return named(label, places.count == 1 ? first : valueRange(first, last))
    }

    /// What a screen reader is told a chart is, where its caller says nothing: "Chart" and the names of what it shows.
    func saidOfChart(_ names: [String]) -> String {
        names.isEmpty ? self.chart : named(self.chart, names.joined(separator: self.listSeparator))
    }
}
