import CoreGraphics
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A slice of a pie chart: one of the parts of the whole the pie shows.
///
/// ```swift
/// PantrixPieSlice("search", "Search", 310)
/// ```
public struct PantrixPieSlice: Hashable, Sendable {
    /// What tells the slice from the others of its pie, and stays the same while its value changes: what the legend
    /// keeps a hidden slice by, what a selection names, and what an event reports. Written as a test tag's key is, in
    /// small letters and digits.
    public var key: String
    /// What the slice is called: in the legend, in the tooltip and to a screen reader.
    public var name: String
    /// How much the slice is of the whole. A slice whose value is no number, or is not over nought, has no part of the
    /// pie: a share of a whole is no less than nothing.
    public var value: Double?
    /// The colour the slice is drawn in. Left out, it is the theme's chart colour for its place among the slices.
    public var color: Color?
    /// The texture the slice is drawn with besides its colour. Left out, none, and where the chart's patterns are on
    /// (`PantrixChartStyle.patterns`), its turn by its place among the slices: none for the first.
    public var pattern: PantrixChartPattern?

    /// - Parameters:
    ///   - key: What tells the slice from the others of its pie.
    ///   - name: What the slice is called.
    ///   - value: How much the slice is of the whole, or nil for none.
    ///   - color: The colour the slice is drawn in, or nil for the theme's chart colour of its place.
    ///   - pattern: The texture the slice is drawn with besides its colour, or nil for the chart's way.
    public init(
        _ key: String,
        _ name: String,
        _ value: Double?,
        color: Color? = nil,
        pattern: PantrixChartPattern? = nil
    ) {
        self.key = key
        self.name = name
        self.value = value
        self.color = color
        self.pattern = pattern
    }

    /// What the slice counts for: nought where its value is no number over nought.
    var amount: Double { value.flatMap { $0.isFinite && $0 > 0 ? $0 : nil } ?? 0 }
}

/// The order a pie's slices lie in, from where they begin.
public enum PantrixPieSort: Hashable, Sendable, CaseIterable {
    /// As they are given.
    case given
    /// The largest first.
    case descending
    /// The smallest first.
    case ascending
}

/// How a pie gathers its smallest slices into one, so that a crowd of slivers is read as one slice: every slice that is
/// less of the whole than `share` goes into a slice after all the others, which the tooltip and a screen reader open
/// into the slices it holds. A single slice that small keeps its own place.
///
/// ```swift
/// PantrixPieOthers(share: 0.05)
/// ```
///
/// The gathered slice's key is `others`: a pie that gathers keeps that key for it, and refuses a slice of its own that
/// has it. Its legend's entry takes the gathered slices out together.
public struct PantrixPieOthers: Hashable, Sendable {
    /// How much of the whole a slice is at the least to stand on its own, from nought, where none is gathered, to one.
    public let share: Double
    /// What the gathered slice is called, or nil for the theme's word for it.
    public let name: String?
    /// The gathered slice's colour, or nil for the theme's chart colour for its place: the last.
    public let color: Color?

    /// - Parameters:
    ///   - share: How much of the whole a slice is at the least to stand on its own, from nought to one.
    ///   - name: What the gathered slice is called, or nil for the theme's word for it.
    ///   - color: The gathered slice's colour, or nil for the theme's chart colour for its place.
    public init(share: Double = 0.03, name: String? = nil, color: Color? = nil) {
        precondition((0...1).contains(share), "A slice is a share of the whole from nought to one: \(share)")
        self.share = share
        self.name = name
        self.color = color
    }

    static let key = "others"
}

/// A pie's slices as they are told apart: by their keys, which no two of them share.
struct PieModel {
    /// The slices, in the order they lie in the pie: the one that gathers the smallest last, where there is one.
    let slices: [PantrixPieSlice]
    /// The slices the last one gathers, in the order they were given.
    let members: [PantrixPieSlice]
    private let indexes: [String: Int]

    init(_ given: [PantrixPieSlice], _ sort: PantrixPieSort, _ others: PantrixPieOthers?, othersName: String) {
        precondition(
            others == nil || !given.contains { $0.key == PantrixPieOthers.key },
            "A pie that gathers its smallest slices keeps the key \"\(PantrixPieOthers.key)\" for them"
        )
        let whole = given.map(\.amount).reduce(0, +)
        let small = others.map { others in
            // What a sum is out by does not gather a slice of just that share.
            Set(given.filter { $0.amount > 0 && $0.amount / whole < others.share - 1e-9 }.map(\.key))
        }
        let gathered = small.flatMap { $0.count > 1 ? $0 : nil } ?? []
        var slices = given.filter { !gathered.contains($0.key) }
        switch sort {
        case .given: break
        case .descending: slices = slices.enumerated().sorted { before($0, $1, >) }.map(\.element)
        case .ascending: slices = slices.enumerated().sorted { before($0, $1, <) }.map(\.element)
        }
        members = given.filter { gathered.contains($0.key) }
        if let others, !members.isEmpty {
            slices.append(
                PantrixPieSlice(
                    PantrixPieOthers.key,
                    others.name ?? othersName,
                    members.map(\.amount).reduce(0, +),
                    color: others.color
                )
            )
        }
        self.slices = slices
        indexes = Dictionary(slices.enumerated().map { ($1.key, $0) }) { first, _ in
            preconditionFailure("The slices of a pie are told apart by their keys, and two have one: \(slices[first])")
        }

        /// Of two that count for as much, the one that was given first.
        func before(
            _ one: (offset: Int, element: PantrixPieSlice),
            _ other: (offset: Int, element: PantrixPieSlice),
            _ comes: (Double, Double) -> Bool
        ) -> Bool {
            one.element.amount == other.element.amount
                ? one.offset < other.offset : comes(one.element.amount, other.element.amount)
        }
    }

    func index(of key: AnyHashable) -> Int? { (key.base as? String).flatMap { indexes[$0] } }

    /// Whether a slice is the one that gathers the smallest.
    func gathers(_ index: Int) -> Bool { !members.isEmpty && index == slices.count - 1 }
}

/// A slice as it lies in its pie.
struct PieArc {
    /// Which of the pie's slices it is, those with no part of the pie among them.
    let index: Int
    /// Where it begins, in degrees clockwise from twelve o'clock, and how many it goes on.
    let start: CGFloat
    let sweep: CGFloat

    var middle: CGFloat { start + sweep / 2 }

    /// The slices that have a part of a pie: each as much of the turn as it is of their sum, one after the other from
    /// where the turn starts. None where the amounts come to nothing.
    static func all(_ amounts: [Double], in turn: PieTurn) -> [PieArc] {
        let whole = amounts.map { max($0, 0) }.reduce(0, +)
        guard whole > 0 else { return [] }
        var before = 0.0
        return amounts.enumerated().compactMap { index, amount in
            guard amount > 0 else { return nil }
            defer { before += amount }
            return PieArc(
                index: index,
                start: turn.start + before / whole * turn.sweep,
                sweep: amount / whole * turn.sweep
            )
        }
    }
}

/// How much of a turn a pie's slices take, and where they begin.
struct PieTurn {
    var start: CGFloat = 0
    var sweep: CGFloat = wholeTurn

    /// The box the part of a circle of radius one that this turn takes lies in, about the circle's middle, with that
    /// middle in it: the ends of the turn, and each of twelve, three, six and nine o'clock it goes past.
    var box: CGRect {
        guard sweep < wholeTurn else { return CGRect(x: -1, y: -1, width: 2, height: 2) }
        let passed = [0, 90, 180, 270].filter { ($0 - start).turned <= sweep }
        let points = ([start, start + sweep] + passed).map { CGPoint.zero.out(1, at: $0) } + [.zero]
        return CGRect(
            left: points.map(\.x).min() ?? 0,
            top: points.map(\.y).min() ?? 0,
            right: points.map(\.x).max() ?? 0,
            bottom: points.map(\.y).max() ?? 0
        )
    }
}

/// Where a pie is in the box it has.
struct PieGeometry {
    /// The pie's middle, its radius, and the radius of its hole: nought for a whole pie.
    let center: CGPoint
    let outer: CGFloat
    let inner: CGFloat
    let gap: CGFloat
    /// How far the slice that is pointed at stands out past the rim: the room kept for it about the pie.
    let reach: CGFloat
    let turn: PieTurn
    /// The room kept at each of its sides, and above and under it, for what is written outside it.
    let room: CGSize

    /// The largest pie that a box holds, with room about it for what the pointed slice reaches and for what is written
    /// outside it: of the part of a turn its slices take, so that a half pie is as wide as its box lets it be.
    init(size: CGSize, hole: CGFloat, gap: CGFloat, reach: CGFloat, turn: PieTurn, room: CGSize = .zero) {
        let box = turn.box
        outer = max(
            min(
                (size.width - (reach + room.width) * 2) / box.width,
                (size.height - (reach + room.height) * 2) / box.height
            ),
            0
        )
        inner = outer * hole
        // The drawn part of the turn in the middle of the box: for a whole pie, its middle.
        center = CGPoint(x: size.width / 2 - box.midX * outer, y: size.height / 2 - box.midY * outer)
        self.gap = gap
        self.reach = reach
        self.turn = turn
        self.room = room
    }

    /// How far from the middle a slice's own middle is: halfway across a ring, and well out in a whole pie, where a
    /// wedge's two sides are far enough apart.
    private var heart: CGFloat { inner > 0 ? (inner + outer) / 2 : outer * 0.62 }

    /// The slice a point is on, or nil where it is on none: in the hole, past what the pointed slice reaches, or in the
    /// part of the turn the slices do not take.
    func arc(at place: CGPoint, _ arcs: [PieArc]) -> PieArc? {
        let place = center.polar(of: place)
        guard place.far >= inner, place.far <= outer + reach else { return nil }
        // Counted from each slice's start, so that a slice across twelve o'clock is one stretch.
        return arcs.first { (place.turn - $0.start).turned <= $0.sweep }
    }

    /// The middle of a slice: where what is written on it stands, and what its tooltip stands by.
    func middle(of arc: PieArc) -> CGPoint { center.out(heart, at: arc.middle) }

    func path(of arc: PieArc) -> CGPath {
        .ring(center, inner: inner, outer: outer, from: arc.start, sweep: arc.sweep, gap: gap)
    }

    /// Whether a slice holds a box whole: each of its corners is on the slice, clear of the gap at its sides and
    /// between the hole and the rim.
    func holds(_ arc: PieArc, _ box: CGRect) -> Bool {
        let corners = [
            box.origin, CGPoint(x: box.maxX, y: box.minY), CGPoint(x: box.minX, y: box.maxY),
            CGPoint(x: box.maxX, y: box.maxY)
        ]
        return corners.allSatisfy { corner in
            let place = center.polar(of: corner)
            let off = turnOff(gap / 2, at: place.far)
            let along = (place.turn - arc.start).turned
            return place.far >= inner && place.far <= outer && along >= off && along <= arc.sweep - off
        }
    }

    /// The largest box the pie's hole holds, as much of the hole as the slices' turn takes: what stands in the hole of
    /// a half ring stands in the half that is drawn.
    var hole: CGRect? {
        guard inner > 0 else { return nil }
        let box = turn.box
        let half = CGRect(
            x: center.x + box.minX * inner,
            y: center.y + box.minY * inner,
            width: box.width * inner,
            height: box.height * inner
        )
        let square = 2.0.squareRoot() / 2
        return CGRect(about: half.center, size: CGSize(width: half.width * square, height: half.height * square))
    }
}
