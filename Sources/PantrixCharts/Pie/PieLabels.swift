import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// How large the words a pie writes about its slices are, as it would write them on each slice and outside it.
struct PieLabelSizes {
    let position: PantrixChartDataLabelPosition
    /// By a slice's place among the pie's.
    let inside: [CGSize]
    let outside: [CGSize]

    /// How long each of the two legs of the line from a slice to its words outside the pie is.
    static let lead: CGFloat = 8

    /// Whether the words of a slice are written outside the pie: all of them where the labels are, and placed by
    /// themselves where the slice has no room for them.
    func isOutside(_ geometry: PieGeometry, _ arc: PieArc) -> Bool {
        switch position {
        case .outside: true
        case .auto: !geometry.holds(arc, geometry.box(inside[arc.index], on: arc))
        default: false
        }
    }

    /// The room a pie keeps at each of its sides, and above and under it, for what is written outside it: a lead out of
    /// the rim and across to the words, and the widest of them; half the tallest and the lead.
    var room: CGSize {
        CGSize(
            width: Self.lead * 2 + (outside.map(\.width).max() ?? 0),
            height: Self.lead + (outside.map(\.height).max() ?? 0) / 2
        )
    }
}

/// The words of a slice written outside its pie.
struct OutsideLabel {
    let index: Int
    let box: CGRect
    /// Where the line from the slice bends, and where it ends at the words.
    let bend: CGPoint
    let end: CGPoint
}

extension PieGeometry {
    /// A box with its middle on a slice's, on whole points: where the words on the slice stand.
    func box(_ size: CGSize, on arc: PieArc) -> CGRect {
        let middle = middle(of: arc)
        return CGRect(
            origin: CGPoint(
                x: (middle.x - size.width / 2).rounded(),
                y: (middle.y - size.height / 2).rounded()
            ),
            size: size
        )
    }

    /// The words of slices written outside the pie: in a column at the side of the pie their slice's middle is on, as
    /// high as a lead out of the rim reaches and pushed down past the one above it, and up again where the last would
    /// reach out of the box. Where a column is taller than the box, the words of its smallest slices are left out, as
    /// many as it takes: the tooltip and a screen reader still tell them.
    func outsideLabels(_ arcs: [PieArc], _ sizes: [CGSize], in size: CGSize) -> [OutsideLabel] {
        func isRight(_ arc: PieArc) -> Bool { CGPoint.zero.out(1, at: arc.middle).x >= 0 }
        return column(arcs.filter(isRight), sizes, size, atRight: true)
            + column(arcs.filter { !isRight($0) }, sizes, size, atRight: false)
    }

    private func column(
        _ arcs: [PieArc],
        _ sizes: [CGSize],
        _ size: CGSize,
        atRight: Bool
    ) -> [OutsideLabel] {
        let lead = PieLabelSizes.lead
        // The largest slices first, and each smaller one that still has room.
        var left = size.height
        var kept: Set<Int> = []
        for arc in arcs.sorted(by: { $0.sweep > $1.sweep }) where sizes[arc.index].height <= left {
            left -= sizes[arc.index].height
            kept.insert(arc.index)
        }
        let down =
            arcs.filter { kept.contains($0.index) }.map { (arc: $0, bend: center.out(outer + lead, at: $0.middle)) }
            .sorted { $0.bend.y < $1.bend.y }
        var tops: [CGFloat] = []
        var below: CGFloat = 0
        for (arc, bend) in down {
            let tall = sizes[arc.index].height
            tops.append(max(bend.y - tall / 2, below))
            below = tops[tops.count - 1] + tall
        }
        // Pushed down past the box, they go up again from its foot, each no lower than the one under it lets it be.
        var above = size.height
        for place in down.indices.reversed() {
            tops[place] = max(min(tops[place], above - sizes[down[place].arc.index].height), 0)
            above = tops[place]
        }
        let edge = atRight ? center.x + outer + lead * 2 : center.x - outer - lead * 2
        return down.indices.map { place in
            let (arc, bend) = down[place]
            let own = sizes[arc.index]
            let corner = CGPoint(x: (atRight ? edge : edge - own.width).rounded(), y: tops[place].rounded())
            let box = CGRect(origin: corner, size: own)
            return OutsideLabel(index: arc.index, box: box, bend: bend, end: CGPoint(x: edge, y: box.midY))
        }
    }

    /// The line from a slice to its words while they start at a place on their way: out of the slice's rim, where it
    /// stands out of the pie if it is pulled, a lead long, and on to halfway up the words, at their side that faces the
    /// pie. That is their other side while they are still across the pie from where they will stand.
    func lead(to label: OutsideLabel, at place: CGPoint, _ arc: PieArc, isPulled: Bool) -> [CGPoint] {
        // No further than the line's first leg reaches: a slice that stands out past it covers the whole of that leg.
        let rim = outer + (isPulled ? min(reach, PieLabelSizes.lead) : 0)
        let wide = label.box.width
        let isAcross = (place.x + wide / 2 >= center.x) != (label.box.midX >= center.x)
        let side = label.end.x - label.box.minX
        return [
            center.out(rim, at: arc.middle), center.out(outer + PieLabelSizes.lead, at: arc.middle),
            CGPoint(x: place.x + (isAcross ? wide - side : side), y: place.y + label.end.y - label.box.minY)
        ]
    }
}

extension Sheet {
    /// What is written about the slices of a pie: on each slice that has room for its words, about its middle, in black
    /// or white, whichever reads on the slice's colour, on a patch of that colour where the slice is cut with a
    /// texture; and outside the pie, where the pie kept room for it, each slice's name and its words, with a line in
    /// the slice's colour leading to them. While the pie's values change, the words outside it go with the slices.
    func labels(of pie: PieMarks, _ arcs: [PieArc], _ moment: MarksMoment, pulled: Int?) {
        guard let sizes = pie.sizes else { return }
        let (geometry, look) = (pie.geometry, pie.look)
        // Outside or on its slice by the slice as it will be: words on their way do not hop over the rim.
        let out = pie.arcs.filter { geometry.room != .zero && sizes.isOutside(geometry, $0) }
        let outside = Set(out.map(\.index))
        for arc in arcs where !outside.contains(arc.index) {
            guard let text = pie.parts.label(of: arc.index) else { continue }
            let words = pie.writing.words(text)
            let box = geometry.box(words.size, on: arc)
            guard geometry.holds(arc, box) else { continue }
            let fill = look.tint(pie.parts.color(of: arc.index))
            if pie.parts.pattern(of: arc.index) == .none {
                write(words, at: box.origin, fill.ink)
            } else {
                write(words, onPatch: fill, of: geometry.path(of: arc), at: box.origin, fill.ink)
            }
        }
        let labels = geometry.outsideLabels(out, sizes.outside, in: size)
        let ends = Dictionary(uniqueKeysWithValues: labels.map { ($0.index, $0.box.origin) })
        let places = moment.motion.map { $0.words.places(ends, at: $0.share) } ?? ends
        for label in labels {
            guard let text = pie.parts.label(of: label.index, isOutside: true), let place = places[label.index],
                let arc = arcs.first(where: { $0.index == label.index })
                    ?? out.first(where: { $0.index == label.index })
            else { continue }
            let line = CGMutablePath()
            line.addLines(between: geometry.lead(to: label, at: place, arc, isPulled: label.index == pulled))
            stroke(
                line,
                look.tint(pie.parts.color(of: label.index)),
                width: max(look.gridWidth, 1),
                cap: .butt,
                join: .miter
            )
            write(pie.writing.words(text), at: place, look.tint(look.paint.label))
        }
    }
}
