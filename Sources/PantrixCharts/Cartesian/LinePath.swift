import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// How a line goes through points, on and back along itself.
extension CGMutablePath {
    /// Traces the line through a stretch of points, from the first to the last.
    func trace(_ stretch: [CGPoint], _ curve: PantrixChartCurve) {
        guard let first = stretch.first else { return }
        move(to: first)
        follow(stretch, curve)
    }

    /// Traces the room between a line and a level: along the line, straight down to the level, back along it and up to
    /// where the line began.
    func traceArea(_ stretch: [CGPoint], _ curve: PantrixChartCurve, base: CGFloat) {
        guard let first = stretch.first, let last = stretch.last else { return }
        trace(stretch, curve)
        addLine(to: CGPoint(x: last.x, y: base))
        addLine(to: CGPoint(x: first.x, y: base))
        closeSubpath()
    }

    /// Traces the room between two lines, the second with a point under each point of the first, each drawn as its own
    /// series draws it.
    func trace(
        between stretch: [CGPoint],
        _ floor: [CGPoint],
        _ curve: PantrixChartCurve,
        _ floorCurve: PantrixChartCurve
    ) {
        guard let end = floor.last else { return }
        trace(stretch, curve)
        addLine(to: end)
        followBack(floor, floorCurve)
        closeSubpath()
    }

    /// Goes on from the first point, where the path stands, through the rest.
    private func follow(_ stretch: [CGPoint], _ curve: PantrixChartCurve) {
        let slopes = curve == .smooth ? slopes(of: stretch) : []
        for index in stretch.indices.dropFirst() {
            let (from, to) = (stretch[index - 1], stretch[index])
            switch curve {
            case .linear: break
            case .smooth:
                // A curve's handles stand a third of the way from each of its ends.
                let third = (to.x - from.x) / 3
                addCurve(
                    to: to,
                    control1: CGPoint(x: from.x + third, y: from.y + slopes[index - 1] * third),
                    control2: CGPoint(x: to.x - third, y: to.y - slopes[index] * third)
                )
                continue
            case .step:
                addLine(to: CGPoint(x: (from.x + to.x) / 2, y: from.y))
                addLine(to: CGPoint(x: (from.x + to.x) / 2, y: to.y))
            case .stepBefore: addLine(to: CGPoint(x: from.x, y: to.y))
            case .stepAfter: addLine(to: CGPoint(x: to.x, y: from.y))
            }
            addLine(to: to)
        }
    }

    /// Goes back from the last point, where the path stands, to the first, along the line that `follow` draws.
    private func followBack(_ stretch: [CGPoint], _ curve: PantrixChartCurve) {
        let slopes = curve == .smooth ? slopes(of: stretch) : []
        for index in stretch.indices.dropFirst().reversed() {
            let (from, to) = (stretch[index - 1], stretch[index])
            switch curve {
            case .linear: break
            case .smooth:
                let third = (to.x - from.x) / 3
                addCurve(
                    to: from,
                    control1: CGPoint(x: to.x - third, y: to.y - slopes[index] * third),
                    control2: CGPoint(x: from.x + third, y: from.y + slopes[index - 1] * third)
                )
                continue
            case .step:
                addLine(to: CGPoint(x: (from.x + to.x) / 2, y: to.y))
                addLine(to: CGPoint(x: (from.x + to.x) / 2, y: from.y))
            case .stepBefore: addLine(to: CGPoint(x: from.x, y: to.y))
            case .stepAfter: addLine(to: CGPoint(x: to.x, y: from.y))
            }
            addLine(to: from)
        }
    }
}

/// How steep a smooth line is at each of its points: steep enough to go through the points in one sweep, and never so
/// steep that it rises above the higher of two neighbours or falls below the lower. At a point that is a peak or a dip
/// the line is level. (Steffen's rule, 1990, as charts have come to use it.)
///
/// The points go one way along the chart, from the left or from the right; the rule holds for either.
func slopes(of stretch: [CGPoint]) -> [CGFloat] {
    let last = stretch.count - 1
    guard last >= 1 else { return stretch.map { _ in 0 } }
    // The slope of the straight line from each point to the next.
    let straight = zip(stretch, stretch.dropFirst()).map { $1.x == $0.x ? 0 : ($1.y - $0.y) / ($1.x - $0.x) }
    // Through two points the smoothest line is the straight one.
    guard last > 1 else { return [straight[0], straight[0]] }
    var slopes = [CGFloat](repeating: 0, count: stretch.count)
    for index in 1..<last {
        let before = stretch[index].x - stretch[index - 1].x
        let after = stretch[index + 1].x - stretch[index].x
        let through = (straight[index - 1] * after + straight[index] * before) / (before + after)
        let least = min(abs(straight[index - 1]), abs(straight[index]))
        func sign(_ slope: CGFloat) -> CGFloat { slope == 0 ? 0 : slope < 0 ? -1 : 1 }
        slopes[index] = (sign(straight[index - 1]) + sign(straight[index])) * min(least, abs(through) / 2)
    }
    // At its two ends the line leaves and arrives as a curve through the end and its neighbour does.
    slopes[0] = (3 * straight[0] - slopes[1]) / 2
    slopes[last] = (3 * straight[last - 1] - slopes[last - 1]) / 2
    return slopes
}

/// The stretches a line is drawn in: points one after another, cut wherever one is missing. Where the line is to
/// connect over what is missing, the points that are there are one stretch.
func stretches<Point>(of points: [Point?], connects: Bool) -> [[Point]] {
    if connects {
        let there = points.compactMap(\.self)
        return there.isEmpty ? [] : [there]
    }
    return points.split { $0 == nil }.map { $0.compactMap(\.self) }
}

// MARK: Lines of many points

extension PantrixChartDecimation {
    /// The most points a line may have in view on a plot so wide before it is thinned: two to a pixel unless it says.
    private func most(_ width: CGFloat) -> Int { threshold ?? Int(width * 2) }

    /// Whether a line of so many points in view is thinned on a plot so many pixels wide.
    func thins(_ count: Int, width: CGFloat) -> Bool { count > most(width) }

    /// Points, which go on along a plot, thinned where they are more than a line may have.
    func thinned<Point>(_ points: [Point], width: CGFloat, at place: (Point) -> CGPoint) -> [Point] {
        guard thins(points.count, width: width) else { return points }
        switch algorithm {
        case .minMax: return Self.byColumns(points, at: place)
        case .lttb: return Self.largestTriangles(points, keep: Int(width), at: place)
        }
    }

    /// Of those that stand in one column of pixels, the first, the highest, the lowest and the last, in the order they
    /// came in.
    static func byColumns<Point>(_ points: [Point], at place: (Point) -> CGPoint) -> [Point] {
        var (kept, from) = ([Point](), 0)
        while from < points.count {
            let column = place(points[from]).x.rounded(.down)
            var (to, high, low) = (from, from, from)
            while to + 1 < points.count, place(points[to + 1]).x.rounded(.down) == column {
                to += 1
                let y = place(points[to]).y
                if y < place(points[high]).y { high = to }
                if y > place(points[low]).y { low = to }
            }
            kept += Set([from, high, low, to]).sorted().map { points[$0] }
            from = to + 1
        }
        return kept
    }

    /// The first and the last point, and between them one of each of as many even shares of the rest, the one that
    /// makes the largest triangle with the point kept before it and the middle of the next share.
    static func largestTriangles<Point>(_ points: [Point], keep: Int, at place: (Point) -> CGPoint) -> [Point] {
        let keep = max(keep, 3)
        guard points.count > keep else { return points }
        // Whole numbers, so that the last share ends where the last point is.
        func start(_ share: Int) -> Int { share * (points.count - 2) / (keep - 2) + 1 }
        var (kept, last) = ([points[0]], 0)
        for share in 0..<(keep - 2) {
            let next = points[start(share + 1)..<min(max(start(share + 2), start(share + 1) + 1), points.count)].map(
                place
            )
            let after = CGPoint(
                x: next.map(\.x).reduce(0, +) / CGFloat(next.count),
                y: next.map(\.y).reduce(0, +) / CGFloat(next.count)
            )
            let before = place(points[last])
            var widest: CGFloat = -1
            for index in start(share)..<start(share + 1) {
                let point = place(points[index])
                let area = abs(
                    (before.x - after.x) * (point.y - before.y) - (before.x - point.x) * (after.y - before.y)
                )
                if area > widest { (widest, last) = (area, index) }
            }
            kept.append(points[last])
        }
        kept.append(points[points.count - 1])
        return kept
    }
}

/// How high and how low a line goes in each column of pixels it crosses.
struct Columns {
    /// The first of the columns.
    let left: CGFloat
    /// The highest and the lowest the line is in each.
    private(set) var tops: [CGFloat]
    private(set) var feet: [CGFloat]

    var count: Int { tops.count }

    /// The columns a line crosses, or nil where it has no length.
    init?(_ points: [CGPoint]) {
        guard points.count > 1, let first = points.first, let last = points.last else { return nil }
        left = min(first.x, last.x).rounded(.down)
        let count = Int(max(first.x, last.x).rounded(.down) - left) + 1
        tops = [CGFloat](repeating: .infinity, count: count)
        feet = [CGFloat](repeating: -.infinity, count: count)
        for (one, other) in zip(points, points.dropFirst()) {
            cross(one.x <= other.x ? one : other, one.x <= other.x ? other : one)
        }
    }

    private func column(of x: CGFloat) -> Int { Int(x.rounded(.down) - left).clamped(to: 0...(tops.count - 1)) }

    private mutating func cross(_ near: CGPoint, _ far: CGPoint) {
        let (first, last) = (column(of: near.x), column(of: far.x))
        let slope = far.x > near.x ? (far.y - near.y) / (far.x - near.x) : 0
        for column in first...max(first, last) {
            let enters = column == first ? near.y : near.y + (left + CGFloat(column) - near.x) * slope
            let leaves = column == last ? far.y : near.y + (left + CGFloat(column) + 1 - near.x) * slope
            tops[column] = min(tops[column], enters, leaves)
            feet[column] = max(feet[column], enters, leaves)
        }
    }

    /// Whether the line goes up and down in its columns by more than twice its width, on average: a stroke pays for
    /// each of those turns, and the one shape it covers is as good.
    func jumps(width: CGFloat) -> Bool {
        zip(tops, feet).reduce(0) { $0 + $1.1 - $1.0 } > CGFloat(count) * width * 2
    }

    /// The shape a stroke covers along the line: over each column of pixels, from the highest a round brush reaches
    /// there to the lowest.
    func stroked(width: CGFloat) -> CGPath {
        let half = width / 2
        let reach = Int(half.rounded(.up))
        // How much higher than its middle a round brush reaches in the columns beside it. One no wider than two columns
        // is let into them by a part of one: a peak would be drawn too thin.
        let lean: CGFloat = half <= 1 ? 0.25 : 0
        let brush = (0...reach).map { column -> CGFloat? in
            let away = max(CGFloat(column) - lean, 0)
            return away < half ? (half * half - away * away).squareRoot() : nil
        }
        var (tops, feet) = ([CGFloat?](), [CGFloat?]())
        for column in -reach...(count - 1 + reach) {
            var (top, foot) = (CGFloat.infinity, -CGFloat.infinity)
            for beside in max(column - reach, 0)...max(max(column - reach, 0), min(column + reach, count - 1)) {
                guard abs(beside - column) <= reach, let more = brush[abs(beside - column)] else { continue }
                top = min(top, self.tops[beside] - more)
                foot = max(foot, self.feet[beside] + more)
            }
            tops.append(foot >= top ? top : nil)
            feet.append(foot >= top ? foot : nil)
        }
        return Self.path(from: left - CGFloat(reach), tops, feet)
    }

    /// The room between this line and another that crosses the same columns.
    func room(to other: Columns) -> CGPath {
        Self.path(from: left, zip(tops, other.tops).map { min($0, $1) }, zip(feet, other.feet).map { max($0, $1) })
    }

    private static func path(from left: CGFloat, _ tops: [CGFloat?], _ feet: [CGFloat?]) -> CGPath {
        func points(_ heights: [CGFloat?]) -> [CGPoint] {
            heights.enumerated().compactMap { place, y in y.map { CGPoint(x: left + CGFloat(place) + 0.5, y: $0) } }
        }
        return .polygon(points(tops) + points(feet).reversed())
    }
}

/// The room between two lines of many points, by columns of pixels, or nil where both are calm: the room is then as
/// cheap to trace along the two.
func denseRoom(_ one: [CGPoint], _ other: [CGPoint], width: CGFloat) -> CGPath? {
    guard let first = Columns(one), let second = Columns(other), first.left == second.left, first.count == second.count,
        first.jumps(width: width) || second.jumps(width: width)
    else { return nil }
    return first.room(to: second)
}

extension Sheet {
    /// A line through points. A dense one, that was thinned to what a column of pixels shows, goes up and down in every
    /// column where its values jump about: it is drawn as the one shape its stroke covers.
    func trace(
        _ points: [CGPoint],
        _ curve: PantrixChartCurve,
        _ tint: Tint,
        width: CGFloat,
        dash: PantrixChartDash,
        isDense: Bool = false
    ) {
        if isDense, dash == .solid, let columns = Columns(points), columns.jumps(width: width) {
            return fill(columns.stroked(width: width), tint)
        }
        let path = CGMutablePath()
        path.trace(points, curve)
        stroke(path, tint, width: width, dash: dash.lengths(for: width))
    }
}
