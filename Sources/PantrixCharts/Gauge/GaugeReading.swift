import CoreGraphics
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A stretch of a gauge's scale that has a colour and a name of its own: the range in which a reading is fine, the one
/// in which it is high.
///
/// ```swift
/// PantrixGaugeSegment(upTo: 60, name: "Normal")
/// ```
///
/// The segments of a gauge are given in the order they lie along its scale: the first begins where the scale does, and
/// each of the others where the one before it ends.
public struct PantrixGaugeSegment: Hashable, Sendable {
    /// Where the segment ends: a reading up to this value, the value itself with it, is the segment's.
    public var upTo: Double
    /// The colour the segment is drawn in. Left out, it is the theme's chart colour for its place among the segments.
    public var color: Color?
    /// What a reading in the segment is called, which a screen reader says after the reading: "Normal", "High". Left
    /// out, the reading is said by itself.
    public var name: String?
    /// The texture the segment is drawn with besides its colour, and the filled arc while it reaches into the segment.
    /// Left out, none, and where the gauge's patterns are on (`PantrixChartStyle.patterns`), its turn by its place
    /// among the segments: none for the first.
    public var pattern: PantrixChartPattern?

    /// - Parameters:
    ///   - upTo: Where the segment ends.
    ///   - color: The colour the segment is drawn in, or nil for the theme's chart colour of its place.
    ///   - name: What a reading in the segment is called, or nil for nothing.
    ///   - pattern: The texture the segment is drawn with besides its colour, or nil for the gauge's way.
    public init(upTo: Double, color: Color? = nil, name: String? = nil, pattern: PantrixChartPattern? = nil) {
        self.upTo = upTo
        self.color = color
        self.name = name
        self.pattern = pattern
    }
}

/// What a gauge reads, on the scale it is read on, and how it is written.
struct GaugeReading {
    /// A segment as it lies along the scale, by shares of it.
    struct Band {
        let index: Int
        let from: Double
        let to: Double
    }

    /// The reading, or nil where there is none.
    let value: Double?
    let segments: [PantrixGaugeSegment]
    /// The segments that have a part of the scale: one that ends where it begins, or before, has none, and what is past
    /// the scale's end is cut off there.
    let bands: [Band]
    /// How far along the scale the reading is: a value past an end stands at that end.
    let share: Double
    /// The reading as it is written, and the two ends of the scale.
    let text: String?
    let ends: (first: String, last: String)

    init(
        _ value: Double?,
        from min: Double,
        to max: Double,
        _ segments: [PantrixGaugeSegment],
        write: (Double) -> String
    ) {
        precondition(
            min.isFinite && max.isFinite && max > min,
            "A gauge's scale ends past where it begins: \(min) to \(max)"
        )
        precondition(
            zip(segments, segments.dropFirst()).allSatisfy { $0.upTo < $1.upTo },
            "Each segment of a gauge ends past where the one before it does: \(segments.map(\.upTo))"
        )
        func share(_ value: Double) -> Double { ((value - min) / (max - min)).clamped(to: 0...1) }
        self.value = value.flatMap { $0.isFinite ? $0 : nil }
        self.segments = segments
        var reached = 0.0
        bands = segments.enumerated().compactMap { index, segment in
            let band = Band(index: index, from: reached, to: share(segment.upTo))
            reached = Swift.max(reached, band.to)
            return band.to > band.from ? band : nil
        }
        self.share = self.value.map(share) ?? 0
        text = self.value.map(write)
        ends = (write(min), write(max))
    }

    /// The band a value so far along the scale is in: the first that reaches it, so that a value at the very end of a
    /// segment is that segment's. Nil where the value is past them all.
    func band(at share: Double) -> Band? { bands.first { share <= $0.to } }

    /// What a screen reader is told: what the gauge measures, then the reading with the name of its segment.
    func said(_ label: String?, _ strings: PantrixStrings) -> String {
        let name = value == nil ? nil : band(at: share).flatMap { segments[$0.index].name }
        let read = text.map { [$0, name].compactMap(\.self).joined(separator: strings.listSeparator) }
        if let label, let read { return strings.named(label, read) }
        return label ?? read ?? strings.chart
    }
}

/// Where a gauge is in its box: an arc of three quarters of a turn about a middle, open at the bottom, along which the
/// scale runs clockwise from the lower left to the lower right.
struct GaugeGeometry {
    let center: CGPoint
    let outer: CGFloat
    let inner: CGFloat

    /// How far under the middle the arc's ends are, as a share of the radius: the cosine of an eighth of a turn.
    private static let low = 0.5.squareRoot()

    /// The largest gauge a box holds with some of it kept free under its two ends, for what is written there: its arc
    /// no thicker than half its radius.
    init(size: CGSize, width: CGFloat, under: CGFloat) {
        // The arc is two radii wide, and a radius and what its ends hang under its middle tall.
        outer = max(min(size.width / 2, (size.height - under) / (1 + Self.low)), 0)
        inner = max(outer - width, outer / 2)
        center = CGPoint(
            x: size.width / 2,
            y: (size.height - outer * (1 + Self.low) - under) / 2 + outer
        )
    }

    /// The turn at which a value so far along the scale is.
    func turn(_ share: Double) -> CGFloat { 225 + 270 * share }

    /// The middle of the arc's width at the end where the scale begins, or where it ends.
    func end(isLast: Bool) -> CGPoint { center.out((inner + outer) / 2, at: turn(isLast ? 1 : 0)) }

    /// How far down the arc's two ends reach.
    var foot: CGFloat { center.y + outer * Self.low }

    func path(from start: Double, to end: Double, gap: CGFloat = 0) -> CGPath {
        .ring(center, inner: inner, outer: outer, from: turn(start), sweep: 270 * (end - start), gap: gap)
    }
}

extension Sheet {
    /// A gauge with its reading so far along its scale: the scale's arc, the segments along it, the arc filled up to
    /// the reading, the hand, and the scale's two ends written under the arc's.
    ///
    /// A gauge with segments draws its filled arc in the colour of the segment the reading has reached, over the
    /// segments in a faint shade of theirs; with a needle too it draws the segments in full and no filled arc, for the
    /// hand to be read against.
    func gauge(
        _ reading: GaugeReading,
        _ geometry: GaugeGeometry,
        shown: Double,
        hasNeedle: Bool,
        _ look: ChartLook,
        _ writing: Writing
    ) {
        let paint = look.paint
        let ground = look.tint(paint.ground)
        func tint(_ index: Int) -> Tint { look.tint(paint.color(index, own: reading.segments[index].color)) }
        func texture(_ index: Int) -> PantrixChartPattern {
            .at(index, own: reading.segments[index].pattern, isOn: look.hasPatterns)
        }
        let isHandAlone = hasNeedle && !reading.bands.isEmpty
        // What no segment covers is the plain scale.
        fill(geometry.path(from: reading.bands.last?.to ?? 0, to: 1), look.tint(paint.grid))
        for band in reading.bands {
            let full = tint(band.index)
            let arc = geometry.path(from: band.from, to: band.to, gap: look.style.sliceGap ?? 0)
            fill(arc, isHandAlone ? full : full.opacity(0.25))
            // A faint segment is hatched in its colour: grooves of what the gauge stands on would not show on it.
            pattern(texture(band.index), over: arc, in: isHandAlone ? ground : full.opacity(0.5))
        }
        if reading.value != nil {
            if !isHandAlone {
                let reached = reading.band(at: shown)?.index
                let arc = geometry.path(from: 0, to: shown)
                fill(arc, reached.map(tint) ?? look.tint(paint.color(0, own: nil)))
                if let reached { pattern(texture(reached), over: arc, in: ground) }
            }
            if hasNeedle { needle(geometry, shown, look.tint(paint.label)) }
        }
        let ink = look.tint(paint.label)
        for (text, isLast) in [(reading.ends.first, false), (reading.ends.last, true)] {
            let words = writing.words(text)
            let x = geometry.end(isLast: isLast).x - words.size.width / 2
            write(
                words,
                at: CGPoint(
                    x: x.clamped(to: 0...max(size.width - words.size.width, 0)).rounded(),
                    y: (geometry.foot + (look.style.labelGap ?? 0) / 2).rounded()
                ),
                ink
            )
        }
    }

    /// A hand from the middle the arc turns about to just short of the arc, on a hub.
    private func needle(_ geometry: GaugeGeometry, _ share: Double, _ tint: Tint) {
        let width = geometry.outer - geometry.inner
        let turn = geometry.turn(share)
        fill(
            .closed([
                geometry.center.out(max(geometry.inner - width / 4, 0), at: turn),
                geometry.center.out(width / 5, at: turn - 90), geometry.center.out(width / 5, at: turn + 90)
            ]),
            tint
        )
        fill(.disc(geometry.center, radius: width * 0.4), tint)
    }
}
