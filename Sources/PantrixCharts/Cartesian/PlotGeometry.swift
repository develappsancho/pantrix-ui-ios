import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// The measures a plot is laid out by.
struct PlotMetrics {
    /// Between the plot and what is written beside it and under it.
    var labelGap: CGFloat
    /// The least room between two marked values.
    var tickSpacing: CGFloat
    /// How far what is drawn on a point reaches past it: the room kept at an edge that has nothing written at it, so
    /// that a mark on the first point or the last is drawn whole.
    var reach: CGFloat
    /// Between two bars that stand side by side at a place, the widest a bar is, how round its corners are, and how
    /// much of a place's band its bars take.
    var barGap: CGFloat = 0
    var barMaxWidth: CGFloat = .infinity
    var barRadius: CGFloat = 0
    var barBandShare: CGFloat = 0.7
    /// Between two parts of a stack of bars.
    var stackGap: CGFloat = 0
    /// How many pixels a point is: bars and lines are laid on whole pixels.
    var scale: CGFloat = 1

    init(labelGap: CGFloat, tickSpacing: CGFloat, reach: CGFloat) {
        self.labelGap = labelGap
        self.tickSpacing = tickSpacing
        self.reach = reach
    }

    init(_ style: PantrixChartStyle, scale: CGFloat) {
        labelGap = style.labelGap ?? 0
        tickSpacing = style.tickSpacing ?? 0
        reach = style.selectedMarkerSize ?? 0
        barGap = style.barGap ?? 0
        barMaxWidth = style.barMaxWidth ?? .infinity
        barRadius = style.barRadius ?? 0
        barBandShare = style.barBandShare ?? 0.7
        stackGap = style.stackGap ?? 0
        self.scale = scale
    }

    /// The whole pixel nearest a place, and the one before it.
    func whole(_ value: CGFloat) -> CGFloat { (value * scale).rounded() / scale }
    func wholeBefore(_ value: CGFloat) -> CGFloat { (value * scale).rounded(.down) / scale }
    var pixel: CGFloat { 1 / scale }

    /// Where a line of a width is drawn so that it covers whole pixels: on a pixel's middle where it is an odd number
    /// of them wide, and between two where it is an even number. A hairline drawn across two pixels is a grey smear
    /// twice as wide.
    func crisp(_ place: CGFloat, width: CGFloat) -> CGFloat {
        Int((width * scale).rounded()).isMultiple(of: 2) ? whole(place) : wholeBefore(place) + pixel / 2
    }
}

/// What is written around a plot.
struct PlotWords {
    /// The places as they are written, in their order.
    var places: PlaceNames
    /// Whether they are written under the plot, and the marked values beside it.
    var writesPlaces = true
    var writesValues = true
    var placeTitle: String?
    var valueTitle: String?
    /// About how many values are marked, or nought for as many as have room.
    var marks = 0
    /// Whether each place has a band of the plot's width, as a chart with bars gives it, and stands in the middle of
    /// its band. Otherwise the places are points, from the plot's start to its end.
    var isBanded = false
    /// Whether the marked values of a second axis are written at the plot's far side, and the title along it.
    var writesSecond = false
    var secondTitle: String?
    /// Whether a line of writing has room over the plot: for the label of a value at its very top.
    var hasHeadroom = false
    /// What may be written past the end of a mark, for a plot turned on its side: the far side keeps room for the
    /// widest of it past the longest bar.
    var past: [String] = []
    /// The places as values, for a chart whose places are moments or numbers on a numeric axis.
    var along: PlacesAlong?
    /// The part of the places that is in view.
    var window: ClosedRange<Double> = .whole
}

/// The axes of values of a plot: how each is made for about so many marks, and how a mark is written.
struct PlotScales {
    var first: (_ steps: Int) -> ValueScale
    var write: (ValueScale, Double) -> String
    /// The second axis, made beside the first, whose lines it shares, where the chart has one.
    var second: ((_ first: ValueScale) -> ValueScale)?
    var writeSecond: (ValueScale, Double) -> String = { _, _ in "" }
    /// The axes as all the places have them, where those the plot is laid out by are made for the part of them in view.
    var overall: (first: ValueScale, second: ValueScale?)?
}

/// Where everything of a chart is, in the box it has under or beside its legend.
struct PlotGeometry {
    /// The rectangle the series are drawn in: its foot is the axis of the places, its side the axis of the values.
    let plot: CGRect
    /// Where each place stands along the plot. In a language read from the right the first is at the right.
    let xs: PlacesOnTheWay
    /// The axis of values.
    var scale: ValueScale
    /// The marked values and the places as they are written, and the titles.
    let valueLabels: [PlacedWords]
    let placeLabels: [PlacedWords]
    /// The title under the places: in a turned plot, the title of the values, which are under it.
    let placeTitle: PlacedWords?
    /// The title along the side of the values: the corner of the box it has once it is turned.
    let valueTitle: PlacedWords?
    let isRightToLeft: Bool
    let metrics: PlotMetrics
    let isBanded: Bool
    /// The second axis of values, where the chart has one, its marked values and its title at the plot's far side.
    let second: ValueScale?
    let secondLabels: [PlacedWords]
    let secondTitle: PlacedWords?
    /// The stretch the plot covers, for a chart whose places stand by their values.
    let along: PlotAlong?
    /// The plot as wide as all its places need: the plot itself, unless a part of the places is in view.
    let whole: CGRect
    /// The axes of values as all the places have them. What shows all the places, the navigator, stands by them.
    let overall: ValueScale
    let overallSecond: ValueScale?
    /// How the plot is turned onto the screen, for a chart whose places go down its side. Turned, the plot and
    /// everything that is drawn in it are of the plot's own frame, and what is written around it is where it stands on
    /// the screen.
    var turn: PlotTurn?

    /// This plot as what is read by an axis stands in it: where a level is, and where a bar ends, goes by the axis the
    /// values are of.
    func read(by axis: PantrixChartYAxis) -> PlotGeometry {
        guard axis == .second, let second else { return self }
        var own = self
        own.scale = second
        return own
    }

    private var stride: CGFloat { xs.count > 1 ? xs[1] - xs[0] : 0 }

    /// How much of the plot's width a place has to itself: as far as to the next place, or all of it. Places that stand
    /// by their values have as much as the nearest two of them are apart.
    var band: CGFloat { along?.band ?? (xs.count > 1 ? abs(stride) : plot.width) }

    /// Whether a part of the places is in view, and not all of them: what is drawn is cut at the plot's sides then.
    var isWindowed: Bool { whole != plot }

    /// Where a line up the plot stands for each mark of the axis of places that is in view.
    var placeMarks: [CGFloat] { along?.marks.filter(isInView) ?? seen.map { xs[$0] } }

    /// How far along a place stands, the way the places go on.
    private func way(_ index: Int) -> CGFloat { isRightToLeft ? -xs[index] : xs[index] }
    private var start: CGFloat { isRightToLeft ? -plot.maxX : plot.minX }
    private var end: CGFloat { isRightToLeft ? -plot.minX : plot.maxX }

    /// The places that are in view.
    var seen: Range<Int> {
        let first = xs.indices.lowest { way($0) >= start - 0.5 }
        return first..<max(first, xs.indices.lowest { way($0) > end + 0.5 })
    }

    /// The places that are in the plot, if only in part: those in view, and where the places have bands, those whose
    /// band reaches past the plot's side.
    var inPlot: Range<Int> {
        let reach = isBanded ? band / 2 : 0.5
        let first = xs.indices.lowest { way($0) + reach > start }
        return first..<max(first, xs.indices.lowest { way($0) - reach >= end })
    }

    /// The places that are drawn: those in view and two more at each side of them, so that a line that goes on past the
    /// plot's side, and bends there as its next points bid it, is the line it would be with all its points.
    var inSight: Range<Int> {
        let seen = seen
        let first = max(seen.lowerBound - 2, 0)
        return first..<max(first, min(seen.upperBound + 2, xs.count))
    }

    /// Whether what stands at a place along the plot is in view.
    func isInView(_ x: CGFloat) -> Bool { x >= plot.minX - 0.5 && x <= plot.maxX + 0.5 }

    /// How far along all the places what stands at a point is: nought at the first of them, one at the last.
    func share(at x: CGFloat) -> Double {
        whole.width <= 0 ? 0 : (isRightToLeft ? whole.maxX - x : x - whole.minX) / whole.width
    }

    /// Where a value stands along the plot, for a chart whose places stand by their values: nil for any other chart,
    /// and for a value before the plot's start or after its end.
    func x(of value: Double) -> CGFloat? {
        along?.share(of: value).map { isRightToLeft ? whole.maxX - $0 * whole.width : whole.minX + $0 * whole.width }
    }

    /// Where a value stands up the plot.
    func y(_ value: Double) -> CGFloat { plot.maxY - scale.share(value) * plot.height }

    /// Where a level is drawn as what a filled line, a bar or a band stands on: no further than the axis goes.
    func yWithin(_ value: Double) -> CGFloat {
        y(min(max(value, scale.least - scale.room), scale.most + scale.room))
    }

    /// The level the room under a line is filled down to: nought, or the end of the axis nearest it.
    var base: CGFloat { yWithin(0) }

    /// The place nearest a point, counted from nought, or nil for a chart with no places.
    func nearest(to x: CGFloat) -> Int? {
        guard !xs.isEmpty else { return nil }
        if along != nil {
            // The first at or past the point, or the one before it, whichever is nearer, and of two as near the
            // earlier.
            let after = xs.indices.lowest { isRightToLeft ? xs[$0] <= x : xs[$0] >= x }
            let (before, at) = (max(after - 1, 0), min(after, xs.count - 1))
            return abs(xs[before] - x) <= abs(xs[at] - x) ? before : at
        }
        guard stride != 0 else { return 0 }
        return Int(((x - xs[0]) / stride).rounded()).clamped(to: 0...(xs.count - 1))
    }

    /// The strip of the plot that belongs to a place: halfway to its neighbours, and the plot's height.
    func strip(_ index: Int) -> CGRect {
        let half = band / 2
        // Places at even steps are a band apart; places that stand by their values are as far apart as those are.
        let before = along != nil && index > 0 ? abs(xs[index] - xs[index - 1]) / 2 : half
        let after = along != nil && index + 1 < xs.count ? abs(xs[index + 1] - xs[index]) / 2 : half
        return cut(
            left: xs[index] - (isRightToLeft ? after : before),
            right: xs[index] + (isRightToLeft ? before : after)
        )
    }

    /// The band of a place: half a band to each side of it, and the plot's height.
    func bandBox(_ index: Int) -> CGRect { cut(left: xs[index] - band / 2, right: xs[index] + band / 2) }

    private func cut(left: CGFloat, right: CGFloat) -> CGRect {
        let left = max(left, plot.minX)
        return CGRect(left: left, top: plot.minY, right: max(left, min(right, plot.maxX)), bottom: plot.maxY)
    }

    /// Where the value of a place is drawn, or nil where there is none.
    func point(_ index: Int, _ value: Double?) -> CGPoint? { value.map { CGPoint(x: xs[index], y: y($0)) } }
}

extension Range<Int> {
    /// The first of a range of things of which something is true, where it is false of every one before the first it is
    /// true of and true of every one after: the range's end where it is true of none. Found by halving.
    func lowest(where holds: (Int) -> Bool) -> Int {
        var (low, high) = (lowerBound, upperBound)
        while low < high {
            let middle = (low + high) / 2
            if holds(middle) { high = middle } else { low = middle + 1 }
        }
        return low
    }
}

/// Where places stand along a plot, each worked out when it is asked for: a chart of a hundred thousand places keeps no
/// list of where they stand, of which it draws the few that are in sight.
struct PlacesOnTheWay {
    let count: Int
    private let place: (Int) -> CGFloat

    init(count: Int, place: @escaping (Int) -> CGFloat) {
        self.count = count
        self.place = place
    }

    var isEmpty: Bool { count == 0 }
    var indices: Range<Int> { 0..<count }

    subscript(index: Int) -> CGFloat { place(index) }

    /// Places at even steps: from a plot's start to its end, and a single one in its middle; or, banded, each in the
    /// middle of an equal share of it.
    static func even(_ plot: CGRect, count: Int, isRightToLeft: Bool, isBanded: Bool) -> PlacesOnTheWay {
        PlacesOnTheWay(count: count) { index in
            let share =
                isBanded
                ? (CGFloat(index) + 0.5) / CGFloat(count)
                : count == 1 ? 0.5 : CGFloat(index) / CGFloat(count - 1)
            return isRightToLeft ? plot.maxX - share * plot.width : plot.minX + share * plot.width
        }
    }
}

/// Lays a plot out.
///
/// The room is given from the outside in. Under the plot go the places and their title; above it half a line of
/// writing, for the topmost value's. What is left of the height decides how many values are marked, and the widest of
/// them as they are written decides the room beside the plot. What is left of the width is the plot's.
struct PlotLayout {
    let size: CGSize
    let metrics: PlotMetrics
    let isRightToLeft: Bool
    let measure: (PlaceName) -> CGSize
    /// How tall a line of the axes' writing is.
    let line: CGFloat

    init(size: CGSize, metrics: PlotMetrics, isRightToLeft: Bool, measure: @escaping (PlaceName) -> CGSize) {
        self.size = size
        self.metrics = metrics
        self.isRightToLeft = isRightToLeft
        self.measure = measure
        line = measure("0").height
    }

    func width(_ name: PlaceName) -> CGFloat { measure(name).width }
    func width(_ text: String) -> CGFloat { measure(PlaceName(text)).width }

    /// Keeps the left of a piece of writing where it ends inside the box.
    func inside(_ x: CGFloat, width: CGFloat) -> CGFloat { min(max(x, 0), max(size.width - width, 0)) }

    func geometry(_ words: PlotWords, _ scales: PlotScales) -> PlotGeometry {
        let over = max(
            metrics.reach,
            words.writesValues || words.writesSecond ? line / 2 : 0,
            words.hasHeadroom ? line + metrics.labelGap : 0
        )
        // Names that have no room side by side are turned, and take the room they reach down to under the plot.
        let widest = widestPlace(words)
        let turns = turnsPlaces(words, widest)
        let title = words.placeTitle == nil ? 0 : metrics.labelGap + line
        let under =
            (words.writesPlaces ? metrics.labelGap + placesHeight(words, widest, turned: turns) : metrics.reach) + title
        let height = max(size.height - over - under, 0)
        let steps = words.marks > 0 ? words.marks : ValueScale.steps(along: height, apart: metrics.tickSpacing)
        let values = scales.first(steps)
        let marked = words.writesValues ? values.marks.map { scales.write(values, $0) } : []
        let second = scales.second?(values)
        let markedSecond =
            words.writesSecond ? second.map { axis in axis.marks.map { scales.writeSecond(axis, $0) } } ?? [] : []
        let near = beside(words.writesValues, words.valueTitle, marked)
        // With no second axis the far side keeps what a mark on the last point reaches, and no more.
        let far = second == nil ? metrics.reach : beside(words.writesSecond, words.secondTitle, markedSecond)
        let left = isRightToLeft ? far : near
        let right = max(size.width - (isRightToLeft ? near : far), left)
        let plot = CGRect(left: left, top: over, right: right, bottom: over + height)
        let whole = plot.stretched(for: words.window, isRightToLeft: isRightToLeft)
        let places = places(words, plot, whole, turned: turns)

        func labels(_ axis: ValueScale, _ marked: [String], isFar: Bool) -> [PlacedWords] {
            zip(axis.marks, marked).map { mark, text in
                valueLabel(text, plot, level: plot.maxY - axis.share(mark) * plot.height, isFar: isFar)
            }
        }
        return PlotGeometry(
            plot: plot,
            xs: places.xs,
            scale: values,
            valueLabels: labels(values, marked, isFar: false),
            placeLabels: places.labels,
            placeTitle: words.placeTitle.map { placeTitle($0, plot) },
            valueTitle: words.valueTitle.map { sideTitle($0, plot, isFar: false) },
            isRightToLeft: isRightToLeft,
            metrics: metrics,
            isBanded: words.isBanded,
            second: second,
            secondLabels: second.map { labels($0, markedSecond, isFar: true) } ?? [],
            secondTitle: second == nil ? nil : words.secondTitle.map { sideTitle($0, plot, isFar: true) },
            along: places.along,
            whole: whole,
            overall: scales.overall?.first ?? values,
            overallSecond: scales.overall?.second ?? second
        )
    }

    /// The room beside the plot for an axis of values: the widest of its marked values as they are written, and its
    /// title.
    func beside(_ writes: Bool, _ title: String?, _ marked: [String]) -> CGFloat {
        let widest = marked.map(width).max() ?? 0
        return (writes ? widest + metrics.labelGap : metrics.reach) + (title == nil ? 0 : line + metrics.labelGap)
    }

    /// A marked value beside the plot, its middle at a level, moved in where it would stand out of the box.
    func valueLabel(_ text: String, _ plot: CGRect, level: CGFloat, isFar: Bool) -> PlacedWords {
        PlacedWords(
            PlaceName(text),
            x: isRightToLeft != isFar ? plot.maxX + metrics.labelGap : plot.minX - metrics.labelGap - width(text),
            y: min(max(level - line / 2, 0), max(size.height - line, 0))
        )
    }

    /// The title under the places: in the middle of the plot, at the foot of the box.
    func placeTitle(_ title: String, _ plot: CGRect) -> PlacedWords {
        let width = width(title)
        return PlacedWords(PlaceName(title), x: inside(plot.midX - width / 2, width: width), y: size.height - line)
    }

    /// The title along the side of the values, or for a second axis along the far side. Turned to read along the side,
    /// its box is as wide as a line is tall, and as tall as the title is long.
    func sideTitle(_ title: String, _ plot: CGRect, isFar: Bool) -> PlacedWords {
        PlacedWords(
            PlaceName(title),
            x: isRightToLeft != isFar ? size.width - line : 0,
            y: max(plot.midY - width(title) / 2, 0)
        )
    }
}

extension CGRect {
    /// This plot as wide as all the places need for a part of them to fill it: sides past its own, at which the first
    /// place and the last would stand.
    func stretched(for window: ClosedRange<Double>, isRightToLeft: Bool) -> CGRect {
        guard window != .whole, window.share > 0 else { return self }
        let wide = width / window.share
        let start = window.lowerBound * wide
        return CGRect(x: isRightToLeft ? maxX + start - wide : minX - start, y: minY, width: wide, height: height)
    }
}

/// How a plot that is laid out as one whose places go along and whose values go up stands on the screen turned, its
/// places going down and its values along: a chart of horizontal bars.
///
/// Turned, a plot is laid out and drawn in a frame of its own: as long as the plot on the screen is tall, and as tall
/// as it is wide. The frame's left is the screen's top, and its foot, where the values start, the screen's left, or its
/// right in a language read from the right.
struct PlotTurn: Equatable {
    /// The plot where it stands on the screen.
    let screen: CGRect
    /// Whether the values go from the right.
    let isRightToLeft: Bool

    /// The plot in its own frame.
    var plot: CGRect { CGRect(x: 0, y: 0, width: screen.height, height: screen.width) }

    /// What the frame is turned onto the screen by.
    var transform: CGAffineTransform {
        CGAffineTransform(
            a: 0,
            b: 1,
            c: isRightToLeft ? 1 : -1,
            d: 0,
            tx: isRightToLeft ? screen.minX : screen.maxX,
            ty: screen.minY
        )
    }
}

extension PlotGeometry {
    var transform: CGAffineTransform { turn?.transform ?? .identity }

    /// The plot where it stands on the screen.
    var onScreen: CGRect { turn?.screen ?? plot }

    /// Where a point, and a box, of the screen stand in this plot's frame.
    func fromScreen(_ point: CGPoint) -> CGPoint { point.applying(transform.inverted()) }
    func fromScreen(_ box: CGRect) -> CGRect { box.applying(transform.inverted()) }
    func toScreen(_ point: CGPoint) -> CGPoint { point.applying(transform) }
    func toScreen(_ box: CGRect) -> CGRect { box.applying(transform) }

    /// How much room writing that takes a size on the screen takes in this plot's frame.
    func across(_ size: CGSize) -> CGSize { turn == nil ? size : CGSize(width: size.height, height: size.width) }
}

extension Sheet {
    /// Draws in a plot's frame: turned onto the screen, where the plot is turned.
    func inFrame(of geometry: PlotGeometry, _ draw: () -> Void) { framed(geometry.transform, draw) }

    /// Writes at a box of a plot's frame, upright: at the top left of where the box stands on the screen.
    func upright(_ geometry: PlotGeometry, _ box: CGRect, _ write: (CGPoint) -> Void) {
        framed(geometry.transform.inverted()) { write(geometry.toScreen(box).origin) }
    }
}
