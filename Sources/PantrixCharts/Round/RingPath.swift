import CoreGraphics
import Foundation
import PantrixComponents
import PantrixFoundation

/// A place about a middle, as a round chart counts it.
struct Polar {
    /// How far from the middle.
    let far: CGFloat
    /// At how many degrees clockwise from twelve o'clock, nought to three hundred and sixty.
    let turn: CGFloat
}

/// A whole turn, in degrees.
let wholeTurn: CGFloat = 360

extension CGFloat {
    var radians: CGFloat { self * .pi / 180 }
    fileprivate var degrees: CGFloat { self * 180 / .pi }

    /// This turn, counted from nought to a whole one.
    var turned: CGFloat {
        let rest = truncatingRemainder(dividingBy: wholeTurn)
        return rest < 0 ? rest + wholeTurn : rest
    }
}

extension CGPoint {
    /// The point so far from this one at so many degrees clockwise from twelve o'clock.
    func out(_ far: CGFloat, at turn: CGFloat) -> CGPoint {
        let angle = (turn - 90).radians
        return CGPoint(x: x + far * cos(angle), y: y + far * sin(angle))
    }

    /// Where another point is about this one.
    func polar(of point: CGPoint) -> Polar {
        let (across, down) = (point.x - x, point.y - y)
        return Polar(far: hypot(across, down), turn: (atan2(down, across).degrees + 90).turned)
    }
}

/// How many degrees a side that is so far off a ray from the middle is turned from the ray at a distance: what keeps a
/// gap between two slices as wide at the rim as near the middle. A quarter turn where the side is further off than the
/// distance.
func turnOff(_ side: CGFloat, at far: CGFloat) -> CGFloat { far <= side ? 90 : asin(side / far).degrees }

extension CGMutablePath {
    /// An arc from one turn to another, which goes clockwise where the second is larger.
    fileprivate func arc(_ center: CGPoint, _ radius: CGFloat, from start: CGFloat, to end: CGFloat) {
        addArc(
            center: center,
            radius: radius,
            startAngle: (start - 90).radians,
            endAngle: (end - 90).radians,
            // Counted with up as up: on a screen, whose places go down, it is the other way about.
            clockwise: end < start
        )
    }
}

extension CGPath {
    /// The outline of a slice of a ring. A ring with no hole is a disc, and its slice a wedge.
    ///
    /// Half of the gap is kept free along each of the slice's two sides, as wide at the rim as near the middle, so that
    /// two slices that lie side by side are a gap apart; a slice too thin for it keeps half of its own width at the
    /// rim. A slice that goes all the way round has no sides, and no gap. Where the sides would meet before the hole
    /// does, the slice ends in a point there.
    ///
    /// - Parameters:
    ///   - center: The ring's middle.
    ///   - inner: The radius of its hole.
    ///   - outer: Its radius.
    ///   - start: Where the slice begins, in degrees clockwise from twelve o'clock.
    ///   - sweep: How many degrees it goes on.
    ///   - gap: How far apart two slices lie.
    static func ring(
        _ center: CGPoint,
        inner: CGFloat,
        outer: CGFloat,
        from start: CGFloat,
        sweep: CGFloat,
        gap: CGFloat
    ) -> CGPath {
        let path = CGMutablePath()
        guard outer > 0, sweep > 0 else { return path }
        if sweep >= wholeTurn - 0.01 {
            path.arc(center, outer, from: 0, to: wholeTurn)
            path.closeSubpath()
            if inner > 0 {
                // The other way round, so that it is a hole however the path is filled.
                path.move(to: center.out(inner, at: wholeTurn))
                path.arc(center, inner, from: wholeTurn, to: 0)
                path.closeSubpath()
            }
            return path
        }
        let half = sweep / 2
        let side = min(gap / 2, outer * sin(min(half, 90).radians) / 2)
        let atRim = turnOff(side, at: outer)
        path.arc(center, outer, from: start + atRim, to: start + sweep - atRim)
        // How far from the middle the two sides meet.
        let tip = side / sin(half.radians)
        if tip >= inner {
            path.addLine(to: center.out(tip, at: start + half))
        } else {
            let atHole = turnOff(side, at: inner)
            path.arc(center, inner, from: start + sweep - atHole, to: start + atHole)
        }
        path.closeSubpath()
        return path
    }

    /// The outline of a slice of a ring whose rings are straight from one side of a sector to the next.
    ///
    /// Its two ends are straight, on the rings, which meet the sector's sides at the ends' distances from the middle: a
    /// bar of a polar chart whose rings are a web ends on the web's line, and is read against it.
    static func flatRing(
        _ center: CGPoint,
        inner: CGFloat,
        outer: CGFloat,
        from start: CGFloat,
        sweep: CGFloat,
        gap: CGFloat,
        in sector: ClosedRange<CGFloat>
    ) -> CGPath {
        let path = CGMutablePath()
        guard outer > 0, sweep > 0 else { return path }
        let half = sweep / 2
        let side = min(gap / 2, outer * sin(min(half, 90).radians) / 2)
        let middle = (sector.lowerBound + sector.upperBound) / 2
        let apothem = cos(((sector.upperBound - sector.lowerBound) / 2).radians)
        // Where a straight ring is crossed by a side of the slice, a half gap in from the ray there.
        func onRing(_ far: CGFloat, _ turn: CGFloat, inward: CGFloat) -> CGPoint {
            let turned = turn + inward * turnOff(side, at: far * apothem / cos((turn - middle).radians))
            return center.out(far * apothem / cos((turned - middle).radians), at: turned)
        }
        path.move(to: onRing(outer, start, inward: 1))
        path.addLine(to: onRing(outer, start + sweep, inward: -1))
        let tip = side / sin(half.radians)
        if tip >= inner {
            path.addLine(to: center.out(tip, at: start + half))
        } else {
            path.addLine(to: onRing(inner, start + sweep, inward: -1))
            path.addLine(to: onRing(inner, start, inward: 1))
        }
        path.closeSubpath()
        return path
    }

    static func disc(_ center: CGPoint, radius: CGFloat) -> CGPath {
        CGPath(ellipseIn: CGRect(about: center, size: CGSize(width: radius * 2, height: radius * 2)), transform: nil)
    }
}

/// Where the tooltip of a round chart stands, for a card that is about a place that reaches from the chart's middle out
/// to its rim: a spoke, a sector or a slice.
///
/// Where the box has room for it beside the chart, it stands there, on the side the place is on and at its heart's
/// height: it covers nothing of the chart. A chart as wide as its box has no such room, and a card is far wider than it
/// is tall: there the card stands across the chart's middle from the place, a gap past the hole. What is drawn for the
/// place lies on its own side of the middle, and the card covers none of it; nor what a ring holds in its hole. Either
/// way it stays inside the box.
struct RoundTooltip {
    /// The heart of the place, and the chart's middle.
    let by: CGPoint
    let center: CGPoint
    /// How far from the middle the card stands beside the chart: past its rim and a gap.
    let past: CGFloat
    let gap: CGFloat
    var hole: CGFloat = 0
    let size: CGSize

    /// How far to a side of the middle a point is at the least before it counts as on that side: less is what the
    /// arithmetic of a turn leaves.
    private static let level: CGFloat = 0.5

    func corner(of card: CGSize) -> CGPoint {
        let beside = by.x >= center.x - Self.level ? center.x + past : center.x - past - card.width
        let corner =
            beside >= 0 && beside <= size.width - card.width
            ? CGPoint(x: beside, y: by.y - card.height / 2)
            : CGPoint(
                x: by.x - card.width / 2,
                y: by.y > center.y + Self.level ? center.y - hole - gap - card.height : center.y + hole + gap
            )
        return CGRect(origin: .zero, size: size).holding(corner, of: card)
    }
}

/// The place the arrows go to round a chart: after the last comes the first, and before the first the last. From no
/// place they go to the first, or to the last where they go backwards. Nil in a chart with none.
func placeRound(_ at: Int?, by step: Int, of count: Int) -> Int? {
    guard count > 0 else { return nil }
    guard let at else { return step > 0 ? 0 : count - 1 }
    return ((at + step) % count + count) % count
}
