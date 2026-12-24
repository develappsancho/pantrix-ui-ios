import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Where everything of a scatter chart is, in the box it has under or beside its legend.
struct ScatterGeometry {
    /// The plot with the axis of the values up it, and what is written about it: the places it marks along its foot are
    /// the values marked along the chart.
    let frame: PlotGeometry
    /// The axis of the values along the chart.
    let across: ValueScale

    var plot: CGRect { frame.plot }

    /// Where a value along the chart stands.
    func x(_ value: Double) -> CGFloat {
        let along = across.share(value) * plot.width
        return frame.isRightToLeft ? plot.maxX - along : plot.minX + along
    }

    func place(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: self.x(x), y: frame.y(y)) }

    /// Where a mark lies in this plot, or nil where it has no place in it. A mark at a place lies here at that value of
    /// the axis along the chart: a line at it, a band between two, or from the one it names to the end of the axis.
    func lay(_ mark: any PantrixChartMark, _ model: CartesianModel) -> LaidMark? {
        guard mark.levels.isEmpty else { return frame.lay(mark, model) }
        let (start, end) = (across.least - across.room, across.most + across.room)
        func up(_ left: CGFloat, _ right: CGFloat) -> LaidMark {
            let room = CGRect(left: min(left, right), top: plot.minY, right: max(left, right), bottom: plot.maxY)
            return LaidMark(mark: mark, room: room, isAcross: false)
        }
        if let line = mark as? PantrixChartReferenceLine {
            guard let value = line.x.flatMap(number), value >= start, value <= end else { return nil }
            return up(x(value), x(value))
        }
        guard let band = mark as? PantrixChartReferenceBand else { return nil }
        guard let from = band.x1.map(number) ?? start, let to = band.x2.map(number) ?? end else { return nil }
        return up(
            frame.metrics.whole(x(from.clamped(to: start...end))),
            frame.metrics.whole(x(to.clamped(to: start...end)))
        )
    }
}

extension PlotLayout {
    /// Lays a scatter plot out, as a chart with places is laid out: the room is given from the outside in, under the
    /// plot for the values marked along it and their title, beside it for the values marked up it. What is left of the
    /// height decides how many values are marked up the plot, the widest of them the room beside it, and what is left
    /// of the width how many are marked along it, which stand further apart than those up it since a number is wider
    /// than it is tall.
    ///
    /// The two axes have room at their ends for what the largest of the points reaches past what the plot keeps free
    /// about itself. Of a chart looked at closer, they are made for the parts in view.
    func geometry(_ parts: ScatterParts, across: ClosedRange<Double>, up: ClosedRange<Double>) -> ScatterGeometry {
        let (xAxis, yAxis) = (parts.xAxis, parts.yAxis)
        let dots = parts.shown.flatMap(\.series.dots)
        let reach = parts.shown.flatMap { run in run.series.dots.map { parts.across(run.place, $0.size) / 2 } }.max()
        let inset = max((reach ?? 0) - metrics.labelGap, 0)
        func scale(
            _ extent: Extent?,
            _ axis: PantrixChartAxis?,
            _ part: ClosedRange<Double>,
            _ length: CGFloat,
            apart: CGFloat
        ) -> ValueScale {
            let steps = axis.map(\.ticks).flatMap { $0 > 0 ? $0 : nil } ?? ValueScale.steps(along: length, apart: apart)
            var scale = ValueScale.fitted(to: extent, axis, steps: steps, fromNought: axis?.startFromZero ?? false)
            let inside = length - inset * 2
            if inset > 0, inside > 0 { scale.room = (scale.most - scale.least) * inset / inside }
            return scale.windowed(part, steps: steps)
        }
        let (writesX, writesY) = (xAxis?.labels ?? false, yAxis?.labels ?? false)
        let over = max(metrics.reach, writesY ? line / 2 : 0)
        let under =
            (writesX ? metrics.labelGap + line : metrics.reach) + (xAxis?.title == nil ? 0 : metrics.labelGap + line)
        let height = max(size.height - over - under, 0)
        let ys = Extent(dots.map(\.y) + parts.marks.flatMap(\.levels))
        let values = scale(ys, yAxis, up, height, apart: metrics.tickSpacing)
        let marked = writesY ? values.marks.map { parts.mark(yAxis, values, $0) } : []
        let near = beside(writesY, yAxis?.title, marked)
        let left = isRightToLeft ? metrics.reach : near
        let right = max(size.width - (isRightToLeft ? near : metrics.reach), left)
        let plot = CGRect(left: left, top: over, right: right, bottom: over + height)
        let named = parts.marks.filter(\.levels.isEmpty).flatMap(\.places).compactMap(number)
        let along = scale(Extent(dots.map(\.x) + named), xAxis, across, plot.width, apart: metrics.tickSpacing * 2)
        let isRightToLeft = isRightToLeft
        let xs = PlacesOnTheWay(count: along.marks.count) { index in
            let way = along.share(along.marks[index]) * plot.width
            return isRightToLeft ? plot.maxX - way : plot.minX + way
        }
        let names = along.marks.map { PlaceName(parts.mark(xAxis, along, $0)) }
        let frame = PlotGeometry(
            plot: plot,
            xs: xs,
            scale: values,
            valueLabels: zip(values.marks, marked).map { mark, text in
                valueLabel(text, plot, level: plot.maxY - values.share(mark) * plot.height, isFar: false)
            },
            placeLabels: writesX && !names.isEmpty ? placeLabels(PlaceNames(names), xs, plot, turned: false) : [],
            placeTitle: xAxis?.title.map { placeTitle($0, plot) },
            valueTitle: yAxis?.title.map { sideTitle($0, plot, isFar: false) },
            isRightToLeft: isRightToLeft,
            metrics: metrics,
            isBanded: false,
            second: nil,
            secondLabels: [],
            secondTitle: nil,
            along: nil,
            whole: plot,
            overall: values,
            overallSecond: nil
        )
        return ScatterGeometry(frame: frame, across: along)
    }
}

/// A scatter chart as it lies in its box.
struct ScatterMarks: Marks {
    let parts: ScatterParts
    let geometry: ScatterGeometry
    let size: CGSize
    let writing: Writing
    let hasCrosshair: Bool
    let viewport: Viewport?
    /// Whether a part of the chart's values is in view: what lies past the plot's edges is out of sight then.
    let isCut: Bool
    /// The points that are drawn, the largest first: a small bubble lies on a large one and not under it.
    private let dots: [ScatterParts.Drawn]

    @MainActor
    init(_ parts: ScatterParts, in size: CGSize, _ site: ChartSite) {
        self.parts = parts
        self.size = size
        writing = site.writing
        hasCrosshair = site.given.tooltip?.crosshair ?? true
        let state = site.state
        let geometry = PlotLayout(
            size: size,
            metrics: PlotMetrics(parts.look.style, scale: site.environment.displayScale),
            isRightToLeft: site.isRightToLeft,
            measure: site.writing.size
        ).geometry(parts, across: state.window, up: state.valueWindow)
        self.geometry = geometry
        isCut = state.isZoomed
        dots = Self.placed(parts, geometry, MarksMoment())
        let strings = parts.strings
        func seen(_ axis: PantrixChartAxis?, _ letter: String, _ scale: ValueScale) -> String {
            let ends = [scale.least, scale.most].map { parts.mark(axis, scale, $0) }
            return "\(axis?.title ?? letter) \(strings.range(ends[0], ends[1]))"
        }
        let parts = [
            state.window == .whole ? nil : seen(parts.xAxis, "x", geometry.across),
            state.valueWindow == .whole ? nil : seen(parts.yAxis, "y", geometry.frame.scale)
        ].compactMap(\.self)
        viewport = Viewport(
            box: geometry.plot,
            isRightToLeft: site.isRightToLeft,
            goesUpToo: true,
            said: parts.isEmpty ? nil : parts.joined(separator: strings.listSeparator)
        )
    }

    /// The points as they stand at a moment: with the values that are on their way where they are changing, and as much
    /// of their size as the chart has come in.
    private static func placed(
        _ parts: ScatterParts,
        _ geometry: ScatterGeometry,
        _ moment: MarksMoment
    ) -> [ScatterParts.Drawn] {
        let placed = parts.shown.flatMap { run -> [ScatterParts.Drawn] in
            let (key, dots) = (run.series.key, run.series.dots)
            let xs = moment.values("\(key)/x", dots.map(\.x))
            let ys = moment.values("\(key)/y", dots.map(\.y))
            let sizes = moment.values("\(key)/size", dots.map(\.size))
            return dots.indices.map { index in
                ScatterParts.Drawn(
                    at: ScatterParts.At(place: run.place, dot: dots[index]),
                    center: geometry.place(xs[index] ?? dots[index].x, ys[index] ?? dots[index].y),
                    radius: parts.across(run.place, sizes[index]) * moment.shown / 2
                )
            }
        }
        return placed.enumerated().sorted {
            $0.element.radius == $1.element.radius ? $0.offset < $1.offset : $0.element.radius > $1.element.radius
        }.map(\.element)
    }

    var look: ChartLook { parts.look }
    var isEmpty: Bool { parts.isEmpty }
    var hasKeys: Bool { parts.shown.contains { !$0.series.dots.isEmpty } }
    var center: CGPoint { geometry.plot.center }

    private func isInView(_ dot: ScatterParts.Drawn) -> Bool {
        let plot = geometry.plot
        return !isCut
            || (dot.center.x >= plot.minX && dot.center.x <= plot.maxX && dot.center.y >= plot.minY
                && dot.center.y <= plot.maxY)
    }

    private func drawn(_ at: ScatterParts.At) -> ScatterParts.Drawn {
        ScatterParts.Drawn(
            at: at,
            center: geometry.place(at.dot.x, at.dot.y),
            radius: parts.across(at.place, at.dot.size) / 2
        )
    }

    /// A series' points in the order the arrow keys go through them: along the chart, and of two at one place up it.
    private func along(_ place: Int) -> [ScatterParts.At] {
        parts.series[place].dots.sorted { ($0.x, $0.y, $0.index) < ($1.x, $1.y, $1.index) }
            .map { ScatterParts.At(place: place, dot: $0) }
    }

    var stops: [MarkStop] {
        guard dots.count <= mostStops else { return [] }
        return parts.shown.flatMap { along($0.place) }.map(drawn).filter(isInView).map { dot in
            // No smaller than a finger that feels for the point can find.
            let side = max(dot.radius * 2, 24)
            return MarkStop(
                id: "Point_\(parts.series[dot.at.place].key)_\(dot.at.dot.index + 1)",
                box: CGRect(about: dot.center, size: CGSize(width: side, height: side)),
                said: parts.said(dot.at),
                selection: parts.selection(dot.at)
            )
        }
    }

    /// The point nearest a pointer or a finger, by how far it is from the point's edge, of those near enough. Of
    /// several it is on, as on a small bubble that lies on a large one, it is the smallest, which is drawn on top.
    func mark(at place: CGPoint, isPointer: Bool) -> PantrixChartSelection? {
        // A pointer is aimed, and a finger covers what it aims at.
        let slack: CGFloat = isPointer ? 8 : 20
        var nearest: (at: ScatterParts.At, way: (CGFloat, CGFloat, CGFloat))?
        for dot in dots where isInView(dot) {
            let far = hypot(dot.center.x - place.x, dot.center.y - place.y)
            let way = (max(far - dot.radius, 0), dot.radius, far)
            guard far - dot.radius <= slack, nearest.map({ way < $0.way }) ?? true else { continue }
            nearest = (dot.at, way)
        }
        return nearest.map { parts.selection($0.at) }
    }

    /// The arrows along the chart go to the next point of the series and to the one before, as its points stand along
    /// the chart and the way the arrow points; the arrows up and down go to the series before and after, to its point
    /// nearest the one they come from; Home and End go to the series' first point and its last.
    func next(from selection: PantrixChartSelection?, _ key: KeyEquivalent) -> PantrixChartSelection? {
        let from = parts.find(selection)
        let series = parts.shown.filter { !$0.series.dots.isEmpty }.map(\.place)
        guard let place = from?.place ?? series.first else { return nil }
        let line = along(place)
        func beside(_ step: Int) -> ScatterParts.At? {
            guard let from, let at = line.firstIndex(of: from) else { return step > 0 ? line.first : line.last }
            return line[(at + step).clamped(to: 0...(line.count - 1))]
        }
        func other(_ step: Int) -> ScatterParts.At? {
            guard let from, let at = series.firstIndex(of: from.place) else { return beside(step) }
            guard series.indices.contains(at + step) else { return from }
            let here = drawn(from).center
            func way(_ one: ScatterParts.At) -> CGFloat {
                let there = drawn(one).center
                return hypot(there.x - here.x, there.y - here.y)
            }
            return along(series[at + step]).min { way($0) < way($1) }
        }
        let onwards = geometry.frame.isRightToLeft ? -1 : 1
        let next: ScatterParts.At? =
            switch key {
            case .rightArrow: beside(onwards)
            case .leftArrow: beside(-onwards)
            case .downArrow: other(1)
            case .upArrow: other(-1)
            case .home: line.first
            case .end: line.last
            default: nil
            }
        return next.map(parts.selection)
    }

    func point(of selection: PantrixChartSelection, near place: CGPoint?) -> PantrixChartPoint? {
        parts.find(selection).map(parts.point)
    }

    func said(_ selection: PantrixChartSelection) -> String? { parts.find(selection).map(parts.said) }

    /// The point's values under what it is called: the first row has the sample of its series, and the others keep in
    /// step with it.
    func card(of selection: PantrixChartSelection) -> MarkCard? {
        guard let at = parts.find(selection), isInView(drawn(at)) else { return nil }
        let rows = parts.rows(at)
        return MarkCard(
            heading: parts.heading(at),
            points: rows,
            swatches: [parts.swatch(at.place)] + rows.dropFirst().map { _ in .none }
        )
    }

    func box(of selection: PantrixChartSelection) -> CGRect? {
        parts.find(selection).map { CGRect(origin: drawn($0).center, size: .zero) }
    }

    /// Beside the point, a gap past its edge, on the side lines go on to where the card has room there and on the other
    /// where it has not. Where it has room on neither side it stands over the point, or under it; and where it has room
    /// about the point nowhere, in the corner of the box furthest from the point, which covers it the least.
    func corner(of card: CGSize, by selection: PantrixChartSelection) -> CGPoint {
        guard let dot = parts.find(selection).map(drawn) else { return .zero }
        let reach = dot.radius + (look.style.tooltipGap ?? 0)
        let (furthest, lowest) = (size.width - card.width, max(size.height - card.height, 0))
        let sides = [dot.center.x + reach, dot.center.x - reach - card.width].map { $0.rounded() }
        let beside = (geometry.frame.isRightToLeft ? sides.reversed() : sides).first { $0 >= 0 && $0 <= furthest }
        let (above, under) = (dot.center.y - reach - card.height, dot.center.y + reach)
        let corner: CGPoint
        if let beside {
            corner = CGPoint(x: beside, y: dot.center.y - card.height / 2)
        } else if above >= 0 || under <= lowest {
            corner = CGPoint(x: dot.center.x - card.width / 2, y: above >= 0 ? above : under)
        } else {
            corner = CGPoint(
                x: dot.center.x > size.width / 2 ? 0 : furthest,
                y: dot.center.y > size.height / 2 ? 0 : lowest
            )
        }
        return CGRect(origin: .zero, size: size).holding(corner, of: card)
    }

    func draw(on sheet: Sheet, _ moment: MarksMoment, pointed: PantrixChartSelection?) {
        let (frame, plot, width) = (geometry.frame, geometry.plot, look.gridWidth)
        var lines = PlotLines(ChartAxes(places: parts.xAxis, values: parts.yAxis), hasSecond: false)
        lines.placeGrid = parts.xAxis.map { $0.grid ?? true } ?? false
        sheet.frameLines(frame, lines, look)
        sheet.frameWords(frame, look, writing)
        func line(_ from: CGPoint, _ to: CGPoint, _ color: Color) {
            if width > 0 { sheet.line(from: from, to: to, look.tint(color), width: width) }
        }
        if geometry.across.least < 0, geometry.across.most > 0 {
            let x = frame.metrics.crisp(geometry.x(0), width: width)
            line(CGPoint(x: x, y: plot.minY), CGPoint(x: x, y: plot.maxY), look.paint.axis)
        }
        let none = CartesianModel([], isNumeric: false)
        let marks = parts.marks.compactMap { geometry.lay($0, none) }
        let at = parts.find(pointed)
        func inside() {
            sheet.marks(marks, inFront: false, frame, look)
            if let at, hasCrosshair {
                let middle = drawn(at).center
                let x = frame.metrics.crisp(middle.x, width: width)
                let y = frame.metrics.crisp(middle.y, width: width)
                line(CGPoint(x: x, y: plot.minY), CGPoint(x: x, y: plot.maxY), look.paint.crosshair)
                line(CGPoint(x: plot.minX, y: y), CGPoint(x: plot.maxX, y: y), look.paint.crosshair)
            }
            let now = Self.placed(parts, geometry, moment)
            for dot in now where dot.at != at { draw(dot, on: sheet, isPointed: false) }
            for dot in now where dot.at == at {
                let ring = look.selectedMarkerSize / 2
                sheet.fill(
                    .disc(dot.center, radius: dot.radius + ring),
                    look.tint(parts.color(dot.at.place)).opacity(0.24)
                )
                draw(dot, on: sheet, isPointed: true)
            }
            sheet.marks(marks, inFront: true, frame, look)
        }
        if isCut { sheet.clipped(to: plot, inside) } else { inside() }
        sheet.words(of: marks, frame, look, writing)
    }

    /// One point: a bubble as a disc in a share of its series' colour, so that one under another shows through, with
    /// its edge in the whole colour; or its series' mark. The one that is pointed at is larger where it is a mark, and
    /// filled whole where it is a bubble.
    private func draw(_ dot: ScatterParts.Drawn, on sheet: Sheet, isPointed: Bool) {
        let place = dot.at.place
        let tint = look.tint(parts.color(place))
        guard parts.series[place].isSized else {
            let grown = isPointed ? look.selectedMarkerSize - look.markerSize : 0
            return sheet.fill(parts.marker(place).path(about: dot.center, size: dot.radius * 2 + grown), tint)
        }
        let disc = CGPath.disc(dot.center, radius: dot.radius)
        sheet.fill(disc, isPointed ? tint : tint.opacity(0.5))
        sheet.pattern(parts.pattern(place), over: disc, in: look.tint(look.paint.ground))
        // Inside the bubble's rim, so that the bubble is as large as its size says.
        let edge = max(look.lineWidth / 2, 1)
        sheet.stroke(.disc(dot.center, radius: max(dot.radius - edge / 2, 0)), tint, width: edge)
    }
}
