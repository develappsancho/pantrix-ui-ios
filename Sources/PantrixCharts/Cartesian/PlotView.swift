import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The plot: the grid, the axes and the series, what points at them, a strip over each place for a screen reader, and
/// the tooltip beside the place that is pointed at.
///
/// One stop for the keys, and to a screen reader the chart's description, with the places in view where a part of them
/// is: a chart that has a navigator has them said there.
struct PlotView: View {
    let chart: ChartParts
    let writing: Writing
    let pointing: Pointing
    let holder: PlotHolder
    /// What a screen reader is told the chart is.
    let label: String
    let empty: (() -> AnyView)?
    @State private var motion = ValuesInMotion()
    @State private var hand: PlotHand?
    @Environment(\.layoutDirection) private var direction
    @Environment(\.displayScale) private var scale

    var body: some View {
        let hand = hand ?? PlotHand(chart, pointing, holder)
        let _ = (hand.chart, hand.pointing) = (chart, pointing)
        let isTurned = chart.axes.isTurned
        let isFromTheRight = direction == .rightToLeft
        let strip = pointing.zoom?.navigator == true ? chart.look.style.navigatorHeight ?? 0 : 0
        let taken = strip == 0 ? 0 : strip + (chart.look.style.labelGap ?? 0)
        GeometryReader { proxy in
            let size = CGSize(
                width: max(proxy.size.width - (isTurned ? taken : 0), 0),
                height: max(proxy.size.height - (isTurned ? 0 : taken), 0)
            )
            let geometry = geometry(in: size)
            ZStack(alignment: .topLeading) {
                ZStack(alignment: .topLeading) {
                    plot(geometry, size, hand)
                    strips(geometry)
                    if let tooltip = pointing.tooltip {
                        PlotTooltip(chart: chart, geometry: geometry, size: size, pointing: pointing, tooltip: tooltip)
                    }
                }
                .frame(width: size.width, height: size.height, alignment: .topLeading)
                // Read from the right, a navigator beside the plot stands at its left, the side lines end at.
                .offset(x: isTurned && isFromTheRight ? taken : 0)
                if strip > 0 {
                    PlotNavigator(chart: chart, geometry: geometry, pointing: pointing, isRightToLeft: isFromTheRight)
                        .frame(width: isTurned ? strip : size.width, height: isTurned ? size.height : strip)
                        .offset(
                            x: isTurned && !isFromTheRight ? proxy.size.width - strip : 0,
                            y: isTurned ? 0 : proxy.size.height - strip
                        )
                }
            }
            // The plot is laid out by itself whichever way lines go, and stands on the screen as it was laid out.
            .environment(\.layoutDirection, .leftToRight)
        }
        .onAppear { if self.hand == nil { self.hand = hand } }
    }

    /// The part in view is read as the plot is laid out: looking closer lays it out again, and no more.
    private func geometry(in size: CGSize) -> PlotGeometry {
        let geometry = chart.geometry(
            in: size,
            window: pointing.state.window,
            fitsValues: pointing.zoom?.fitValues ?? false,
            scale: scale,
            isRightToLeft: direction == .rightToLeft,
            writing
        )
        (holder.geometry, holder.size) = (geometry, size)
        return geometry
    }

    private func plot(_ geometry: PlotGeometry, _ size: CGSize, _ hand: PlotHand) -> some View {
        let seen = pointing.zoom?.navigator == true ? nil : chart.seen(in: geometry)
        return InMotion(motion: motion, runs: chart.runsInMotion, places: chart.model.places) { shown in
            PlotCanvas(
                chart: chart,
                geometry: geometry,
                size: size,
                writing: writing,
                moment: Moment(shown: shown, runs: chart.runs(in: motion)),
                state: pointing.state,
                hasCrosshair: pointing.tooltip?.crosshair ?? true,
                saysNoData: empty == nil
            )
        }
        .modifier(
            ChartTouch(
                hand: hand,
                look: chart.look,
                hasKeys: !chart.model.places.isEmpty,
                label: label,
                seen: seen,
                isRightToLeft: direction == .rightToLeft
            )
        )
        .overlay {
            if chart.isEmpty, let empty {
                empty()
                    .environment(\.layoutDirection, direction)
                    .position(geometry.onScreen.center)
                    .pantrixTestTag(chart.look.tag.map { "\($0).Empty" })
            }
        }
    }

    /// The strips a screen reader finds a chart's places by: one over each place, as tall as the plot, that says the
    /// place and the values the series have there. A chart of more places than it could stop at has none.
    @ViewBuilder
    private func strips(_ geometry: PlotGeometry) -> some View {
        if chart.model.places.count <= mostStops {
            ForEach(geometry.inPlot, id: \.self) { index in
                let strip = geometry.toScreen(geometry.strip(index))
                let points = chart.points(at: index)
                Color.clear
                    .frame(width: strip.width, height: strip.height)
                    .accessibilityElement()
                    .accessibilityLabel(chart.said(at: index))
                    .modifier(Pressed(action: press(index, points.first)))
                    .accessibilityActions {
                        // A finger presses the series it is nearest to: here each of the others has its own name.
                        if pointing.onSelect != nil {
                            ForEach(points.dropFirst(), id: \.series) { point in
                                Button(point.name) { press(index, point)?() }
                            }
                        }
                    }
                    .pantrixTestTag(chart.look.tag.map { "\($0).Point_\(index + 1)" })
                    .offset(x: strip.minX, y: strip.minY)
                    .allowsHitTesting(false)
            }
        }
    }

    private func press(_ index: Int, _ point: PantrixChartPoint?) -> (() -> Void)? {
        guard let onSelect = pointing.onSelect, let point else { return nil }
        return {
            pointing.state.selection = PantrixChartSelection(
                x: chart.model.places[index],
                series: pointing.isShared ? nil : point.series
            )
            onSelect(point)
            pointing.report.selected(point.series)
        }
    }
}

/// Has a screen reader press what it is on, where there is something to do.
struct Pressed: ViewModifier {
    let action: (() -> Void)?

    func body(content: Content) -> some View {
        if let action { content.accessibilityAddTraits(.isButton).accessibilityAction { action() } } else { content }
    }
}

/// What a plot draws, at a moment. It alone reads the place that is pointed at.
private struct PlotCanvas: View {
    let chart: ChartParts
    let geometry: PlotGeometry
    let size: CGSize
    let writing: Writing
    let moment: Moment
    let state: PantrixChartState
    let hasCrosshair: Bool
    let saysNoData: Bool

    var body: some View {
        let sheet = Sheet(size: size)
        let pointed = state.selection.flatMap { selection in
            chart.model.index(of: selection.x).map {
                Pointed(index: $0, series: selection.series, hasCrosshair: hasCrosshair)
            }
        }
        sheet.draw(chart, geometry, writing, moment, pointed: pointed, saysNoData: saysNoData)
        return SheetView(sheet: sheet)
    }
}

/// The tooltip of the place that is pointed at, while one is and a series has a value there. A place that is out of
/// sight has none.
private struct PlotTooltip: View {
    let chart: ChartParts
    let geometry: PlotGeometry
    let size: CGSize
    let pointing: Pointing
    let tooltip: PantrixChartTooltip
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        if let selection = pointing.state.selection, let index = chart.model.index(of: selection.x),
            geometry.isInView(geometry.xs[index])
        {
            let series = tooltip.shared ? nil : selection.series
            let points = chart.rows(at: index, series: series)
            if !points.isEmpty {
                TooltipPlace(corner: { geometry.corner(of: $0, at: index, series: series, chart, in: size) }) {
                    TooltipCard(
                        heading: chart.reading.places[index],
                        points: points,
                        swatches: points.map { chart.swatch(of: $0, at: index) },
                        content: tooltip.content,
                        look: chart.look,
                        room: size,
                        close: pointing.state.holds(pin: tooltip.pin) ? { pointing.state.selection = nil } : nil
                    )
                    .environment(\.layoutDirection, theme.locale.layoutDirection)
                }
            }
        }
    }
}

extension PlotGeometry {
    /// Where a tooltip stands in the plot's box: beside the place that is pointed at, a gap away, on the side lines go
    /// on to where it has room there and on the other where it has not, at the plot's top or at its foot, whichever
    /// covers less of what is drawn at the places it stands over. Where it has room on neither side it stands over the
    /// place, at the end of the plot that the place's values are not at. A turned plot has it so in its own frame.
    fileprivate func corner(
        of card: CGSize,
        at index: Int,
        series: String?,
        _ chart: ChartParts,
        in size: CGSize
    ) -> CGPoint {
        let box = fromScreen(CGRect(origin: .zero, size: size))
        let own = across(card)
        let (at, gap) = (xs[index], chart.look.style.tooltipGap ?? 0)
        let (after, before) = (at + gap, at - gap - own.width)
        let furthest = box.maxX - own.width
        let beside = (isRightToLeft ? [before, after] : [after, before]).first { $0 >= box.minX && $0 <= furthest }
        let lowest = max(box.maxY - own.height, box.minY)
        let heights = [
            plot.minY.clamped(to: box.minY...lowest), (plot.maxY - own.height).clamped(to: box.minY...lowest)
        ]
        var spans: [ClosedRange<CGFloat>]
        let left: CGFloat
        if let beside {
            left = beside
            let reach = isBanded ? 0 : metrics.reach / 2
            spans = inSight.filter { index in
                let room = isBanded ? bandBox(index) : CGRect(x: xs[index] - reach, y: 0, width: reach * 2, height: 0)
                return room.minX < beside + own.width && room.maxX > beside
            }.flatMap { chart.spans(at: $0, self) }
        } else {
            left = min(max(at - own.width / 2, box.minX), max(furthest, box.minX))
            spans = chart.spans(at: index, self, series: series, whole: false).flatMap { span in
                [span.lowerBound...span.lowerBound, span.upperBound...span.upperBound]
            }
        }
        let reach = metrics.reach / 2
        func covered(_ top: CGFloat) -> Int {
            spans.count { $0.upperBound + reach > top && $0.lowerBound - reach < top + own.height }
        }
        let top = covered(heights[1]) < covered(heights[0]) ? heights[1] : heights[0]
        let placed = toScreen(CGRect(origin: CGPoint(x: left, y: top), size: own)).origin
        return CGPoint(x: metrics.whole(placed.x), y: metrics.whole(placed.y))
    }
}

// MARK: Values on their way

extension ChartParts {
    /// The values the chart shows, each run of them by a key. A range has its lower values with them, and candles their
    /// openings and the ends of their wicks: no key of a series ends as theirs do.
    var runsInMotion: ValuesInMotion.Runs {
        var runs: ValuesInMotion.Runs = [:]
        for run in shown {
            let key = run.series.key
            runs[key] = run.values
            runs["\(key)/from"] = run.bases
            runs["\(key)/high"] = run.highs
            runs["\(key)/low"] = run.lows
        }
        return runs
    }

    /// The series with the values they have at this moment, or nil where none is on its way.
    func runs(in motion: ValuesInMotion) -> [SeriesRun]? {
        guard motion.share < 1 else { return nil }
        return shown.map { run in
            let key = run.series.key
            var now = run
            now.values = motion.values(key, run.values)
            now.bases = run.bases.map { motion.values("\(key)/from", $0) }
            now.highs = run.highs.map { motion.values("\(key)/high", $0) }
            now.lows = run.lows.map { motion.values("\(key)/low", $0) }
            return now
        }
    }
}
