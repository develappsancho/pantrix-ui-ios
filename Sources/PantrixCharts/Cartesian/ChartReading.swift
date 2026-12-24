import Foundation
import PantrixComponents
import PantrixFoundation

/// How a chart writes what it shows: its places, as its axis of places says or as they write themselves, and its
/// values, as its tooltip or the axis they are read by says or in the theme's language.
struct ChartReading {
    let strings: PantrixStrings
    /// Each place as the tooltip's heading and a screen reader say it.
    let places: [String]
    /// Each place as it is written along the axis, where the places are names.
    let placeNames: PlaceNames
    /// The places as the values they stand by along the axis, and what marks a stretch of the axis. Nil for a chart
    /// whose places are names.
    let along: PlacesAlong?
    private let model: CartesianModel
    private let axes: ChartAxes
    private let tooltip: ((Double) -> String)?
    /// The axes that read stacks standing as their shares.
    private let shares: Set<PantrixChartYAxis>
    private let moments: TimeWords?
    /// The finest unit the chart's places are told apart by, for a chart whose places are moments.
    private let unit: PantrixChartTimeUnit

    init(
        _ model: CartesianModel,
        _ axes: ChartAxes,
        tooltip: ((Double) -> String)?,
        _ strings: PantrixStrings,
        isPercent: Bool,
        clock: PantrixClock
    ) {
        self.model = model
        self.axes = axes
        self.tooltip = tooltip
        self.strings = strings
        shares = isPercent ? Set(model.runs.compactMap { $0.pile?.axis }) : []
        let axis = axes.places
        let moments = model.times.map { _ in
            TimeWords(
                clock: ChartClock(offset: axis?.time?.offset ?? clock.utcOffset),
                strings: strings,
                format: axis?.time?.format
            )
        }
        let unit = moments?.unit(of: model.times ?? []) ?? .day
        self.moments = moments
        self.unit = unit
        let labels = axis?.placeLabel.map { model.places.map($0) }
        let places = model.places.enumerated().map { index, place -> String in
            if let label = labels?[index] {
                return [label.text, label.secondLine].compactMap(\.self).joined(separator: strings.listSeparator)
            }
            if let label = axis?.label { return label(place) }
            if let moments, let times = model.times { return moments.place(times[index], unit) }
            if let numbers = model.numbers, let format = axis?.format { return format(numbers[index]) }
            return Self.written(place, strings)
        }
        self.places = places
        placeNames = PlaceNames(labels?.map { PlaceName($0) } ?? places.map { PlaceName($0) })
        if let moments, let times = model.times {
            along = PlacesAlong(
                at: times,
                marks: { moments.marks(from: $0, to: $1, places: unit, fits: $2) },
                read: { ($0.base as? Date)?.timeIntervalSince1970 },
                isGapless: axis?.time?.gapless == true
            )
        } else if let numbers = model.numbers {
            along = PlacesAlong(
                at: numbers,
                marks: { from, to, fits in
                    if let given = axis?.values {
                        return given.filter { (from...max(from, to)).contains($0) }
                            .map { AxisMark(at: $0, text: axis?.format?($0) ?? Self.written($0, strings)) }
                    }
                    return AxisMark.numbers(
                        from: from,
                        to: to,
                        write: { axis?.format?($1) ?? $0.written($1, strings) },
                        fits: fits
                    )
                },
                read: number(in:)
            )
        } else {
            along = nil
        }
    }

    /// What the chart says while it has no value to draw.
    var noData: String { strings.noData }

    private func format(of axis: PantrixChartYAxis) -> ((Double) -> String)? {
        axis == .first ? axes.values?.format : axes.second?.format
    }

    /// A value as it is written in the tooltip and to a screen reader.
    func value(_ value: Double, _ axis: PantrixChartYAxis = .first) -> String {
        tooltip?(value) ?? format(of: axis)?(value) ?? strings.decimal(value)
    }

    /// A value as it is written beside its axis: short where the axis is of large numbers, and a share of a hundred
    /// where it reads shares.
    func mark(_ scale: ValueScale, _ value: Double, _ axis: PantrixChartYAxis = .first) -> String {
        if let format = format(of: axis) { return format(value) }
        return shares.contains(axis) ? strings.signedShare(value, digits: scale.digits) : scale.written(value, strings)
    }

    /// A value of a series as it is written at its mark. A share is written as a share of a hundred.
    func label(_ value: Double, _ axis: PantrixChartYAxis, own: ((Double) -> String)?, isShare: Bool = false) -> String
    {
        if let format = own ?? format(of: axis) { return format(value) }
        return isShare ? strings.share(value) : strings.plain(value)
    }

    /// The value a series has at a place as it is written in the tooltip and to a screen reader: a range as its two
    /// values with a dash between them, a step of a waterfall with its sign, a candle as its four values, each called
    /// by what it is.
    func text(of run: SeriesRun, at index: Int, _ value: Double) -> String {
        let axis = run.series.axis
        guard let from = run.bases?[index] else {
            let text = self.value(value, axis)
            return run.tallies?[index] == .step ? signed(text, value) : text
        }
        guard let high = run.highs?[index], let low = run.lows?[index] else {
            return strings.valueRange(self.value(from, axis), self.value(value, axis))
        }
        return four(from, high, low, value).map { "\($0) \(self.value($1, axis))" }.joined(
            separator: strings.listSeparator
        )
    }

    private func four(_ open: Double, _ high: Double, _ low: Double, _ close: Double) -> [(String, Double)] {
        [
            (strings.openingValue, open), (strings.highestValue, high), (strings.lowestValue, low),
            (strings.closingValue, close)
        ]
    }

    /// The rows a value has in a tooltip: itself, and for a candle a row for each of its four values.
    func rows(of point: PantrixChartPoint) -> [PantrixChartPoint] {
        guard let from = point.from, let high = point.high, let low = point.low else { return [point] }
        let axis = model.runs.first { $0.series.key == point.series }?.series.axis ?? .first
        return four(from, high, low, point.value).map { name, amount in
            var row = point
            (row.name, row.value, row.text) = (name, amount, value(amount, axis))
            return row
        }
    }

    /// What a mark is to a screen reader: its label, and the value or the place it stands at, or the two it goes
    /// between. Nil for a mark with no label.
    func said(_ mark: any PantrixChartMark) -> String? {
        mark.label.map { label in
            strings.said(ofMark: label, at: mark.levels.map { value($0, mark.axis) } + mark.places.compactMap(placed))
        }
    }

    /// A place a mark stands at, as it is written: a place of the chart as the chart writes it, and a moment or a
    /// number that is none of its places as a place of its own would be.
    private func placed(_ place: AnyHashable) -> String? {
        if let index = model.index(of: place) { return places[index] }
        if let moments, let moment = place.base as? Date { return moments.place(moment.timeIntervalSince1970, unit) }
        return model.numbers != nil && number(in: place) != nil ? Self.written(place, strings) : nil
    }

    /// A place that no axis says how to write: a whole number in the theme's digits, any other number in the theme's
    /// way with a fraction, anything else as itself.
    static func written(_ place: AnyHashable, _ strings: PantrixStrings) -> String {
        guard let number = number(in: place) else { return "\(place.base)" }
        return Int(exactly: number).map(strings.number) ?? strings.decimal(number)
    }
}

/// A chart's axes, as its caller gave them: nil for one that is not drawn; and which way they go.
struct ChartAxes {
    let places: PantrixChartAxis?
    let values: PantrixChartAxis?
    var second: PantrixChartAxis?
    var orientation: PantrixChartOrientation = .vertical

    /// Whether the places go down the chart's side: the plot is turned onto the screen.
    var isTurned: Bool { orientation == .horizontal }
}

/// Which of a plot's lines are drawn.
struct PlotLines {
    var valueGrid = false
    var placeGrid = false
    var placeLine = false
    var valueLine = false
    var secondLine = false
    var secondGrid = false

    init(_ axes: ChartAxes, hasSecond: Bool) {
        let other = hasSecond ? axes.second : nil
        // One grid serves both axes of values. The first has it unless it says otherwise, and the second, at its own
        // marks, where it asks for it while the first has none, or where it is the only one of the two that is drawn.
        valueGrid = axes.values.map { $0.grid ?? true } ?? false
        secondGrid = !valueGrid && (other.map { $0.grid ?? (axes.values == nil) } ?? false)
        placeGrid = axes.places?.grid ?? false
        placeLine = axes.places.map { $0.line ?? true } ?? false
        valueLine = axes.values?.line ?? false
        secondLine = other?.line ?? false
    }
}

/// What a chart is drawn from, once its series are set out and its words are known.
final class ChartParts {
    let model: CartesianModel
    /// The series that are drawn: all but those the legend has taken out.
    let shown: [SeriesRun]
    let reading: ChartReading
    let axes: ChartAxes
    let look: ChartLook
    let marks: [any PantrixChartMark]
    /// Whether the series of a stack stand as their shares of it.
    let isPercent: Bool
    /// The series that are drawn, as they stand in the plot with the values they have.
    let stand: Stand

    init(
        _ model: CartesianModel,
        hidden: Set<String>,
        _ reading: ChartReading,
        _ axes: ChartAxes,
        _ look: ChartLook,
        marks: [any PantrixChartMark],
        isPercent: Bool
    ) {
        self.model = model
        shown = model.shown(without: hidden)
        self.reading = reading
        self.axes = axes
        self.look = look
        self.marks = marks
        self.isPercent = isPercent
        stand = Stand(shown, isPercent: isPercent)
    }

    /// Whether the chart has no value to draw.
    private(set) lazy var isEmpty = !model.runs.contains { $0.values.contains { $0 != nil } }

    /// Whether the chart has a second axis of values: where a series is read by it, whether or not the legend has taken
    /// that series out, or a mark stands at a value of it.
    var hasSecond: Bool {
        model.runs.contains { $0.series.axis == .second } || marks.contains { $0.axis == .second && !$0.levels.isEmpty }
    }

    /// Whether a series of the chart writes its values at its marks, whether or not the legend has taken it out: the
    /// room their labels have over the plot stays while it is out of sight.
    var isLabelled: Bool { model.runs.contains { $0.series.labels != nil } }

    /// Whether each place has a band of the plot's width: in a chart that has bars, whether or not the legend has taken
    /// them out, so that its lines stay where they are.
    var isBanded: Bool { model.runs.contains(where: \.hasBars) }

    var lines: PlotLines { PlotLines(axes, hasSecond: hasSecond) }

    /// How the values of the chart's series are written at their marks, and the totals of its stacks.
    var labelWords: LabelWords {
        LabelWords(
            value: { [reading] series, index, value in
                let share = self.share(of: series.key, at: index)
                return reading.label(share ?? value, series.axis, own: series.labels?.format, isShare: share != nil)
            },
            total: { [reading, isPercent] series, sum in
                isPercent ? reading.strings.plain(sum) : reading.label(sum, series.axis, own: series.labels?.format)
            }
        )
    }

    /// The share a series has of its stack at a place, in a chart whose stacks stand as their shares. Nil for a series
    /// in no stack, a place it has no value at, and any other chart.
    func share(of series: String, at index: Int) -> Double? {
        guard isPercent, let levels = stand.levels(of: series), levels.run.pile != nil else { return nil }
        return levels.to[index].map { $0 - levels.from[index] }
    }

    // MARK: What is said of a place

    /// The values at a place, as they are handed to a tooltip and to a press: of every series that is drawn and has one
    /// there, or of one of them.
    func points(at index: Int, series: String? = nil) -> [PantrixChartPoint] {
        guard model.places.indices.contains(index) else { return [] }
        return stand.levels.compactMap { levels in
            let run = levels.run
            guard let value = run.values[index], series == nil || run.series.key == series else { return nil }
            let text = reading.text(of: run, at: index, value)
            let isStep = run.tallies?[index] == .step
            return PantrixChartPoint(
                series: run.series.key,
                name: run.series.name,
                x: model.places[index],
                label: reading.places[index],
                value: value,
                // A value of a stack that stands as shares is told with its share, the height of its mark.
                text: share(of: run.series.key, at: index).map { "\(text) (\(reading.strings.share($0)))" } ?? text,
                color: look.paint.color(of: levels, at: index),
                from: run.bases?[index] ?? (isStep ? levels.from[index] : nil),
                high: run.highs?[index],
                low: run.lows?[index]
            )
        }
    }

    /// The rows of the tooltip of a place, and what a screen reader is told of it: a stack's from the top down as it is
    /// seen, and after a stack of more than one value there what it comes to; and for a candle a row for each of its
    /// four values.
    func rows(at index: Int, series: String? = nil) -> [PantrixChartPoint] {
        let points = stand.inStackOrder(points(at: index, series: series), at: index)
        let piles = points.map { stand.levels(of: $0.series)?.run.pile }
        var rows: [PantrixChartPoint] = []
        for (place, point) in points.enumerated() {
            rows += reading.rows(of: point)
            guard let pile = piles[place], place + 1 == points.count || piles[place + 1] != pile else { continue }
            let together = zip(points, piles).filter { $0.1 == pile }.map(\.0)
            guard together.count > 1 else { continue }
            let sum = together.reduce(0) { $0 + $1.value }
            rows.append(
                PantrixChartPoint(
                    series: "",
                    name: reading.strings.total,
                    x: point.x,
                    label: point.label,
                    value: sum,
                    text: reading.value(sum, pile.axis),
                    color: nil
                )
            )
        }
        return rows
    }

    /// The sample of a value's series in the tooltip. A stack's total is of no series, and has none; a step that takes
    /// away and a candle that falls have the texture of the way down.
    func swatch(of point: PantrixChartPoint, at index: Int) -> Swatch {
        guard let levels = stand.levels(of: point.series) else { return .none }
        var swatch = Swatch(levels.run, look)
        if levels.falls(index) { swatch.pattern = look.fallingPattern }
        return swatch
    }

    /// What a place is to a screen reader: its name, and each value there with the name of its series.
    func said(at index: Int) -> String { reading.strings.said(reading.places[index], rows(at: index)) }

    /// What the place that is pointed at is said as when the keys go to it: with the one series that is pointed at, by
    /// name, where the series are told apart.
    func said(_ selection: PantrixChartSelection, isShared: Bool) -> String? {
        guard let index = model.index(of: selection.x) else { return nil }
        let rows = rows(at: index, series: isShared ? nil : selection.series)
        guard !isShared, selection.series != nil, rows.count == 1 else {
            return reading.strings.said(reading.places[index], rows)
        }
        return reading.strings.named(reading.places[index], "\(rows[0].name) \(rows[0].text)")
    }

    /// What a screen reader is told the chart is: its description, that it has no data where it has none, and after it
    /// each mark that has a label.
    func told(_ description: String?, saysNoData: Bool) -> String {
        let first = [
            description ?? reading.strings.saidOfChart(model.runs.map(\.series.name)),
            isEmpty && saysNoData ? reading.noData : nil
        ]
        return (first.compactMap(\.self) + marks.compactMap(reading.said)).joined(
            separator: reading.strings.sentenceSeparator
        )
    }

    /// The places a plot has in view, from the first of them to the last as they are said. Nil for a chart that shows
    /// all of them.
    func seen(in geometry: PlotGeometry) -> String? {
        let seen = geometry.seen
        guard geometry.isWindowed, !seen.isEmpty else { return nil }
        return reading.strings.range(reading.places[seen.lowerBound], reading.places[seen.upperBound - 1])
    }

    /// The levels each of the values at a place goes between: a bar, a range, a step or a candle from where it starts
    /// to where it ends, and a point of a line at its value alone. A tooltip keeps clear of them.
    func spans(at index: Int, _ geometry: PlotGeometry, series: String? = nil, whole: Bool = true) -> [ClosedRange<
        CGFloat
    >] {
        stand.levels.compactMap { levels in
            guard let to = levels.to[index], series == nil || levels.run.series.key == series else { return nil }
            var ends = [to] + [levels.run.highs?[index], levels.run.lows?[index]].compactMap(\.self)
            if levels.floats || whole && levels.run.hasBars { ends.append(levels.from[index]) }
            let heights = ends.map(geometry.read(by: levels.run.series.axis).y)
            return (heights.min() ?? 0)...(heights.max() ?? 0)
        }
    }

    // MARK: Where it is laid out

    /// Lays the plot out in a box.
    ///
    /// - Parameters:
    ///   - size: The box.
    ///   - window: The part of the places that is in view.
    ///   - fitsValues: Whether the axes of values are made for the places in view.
    ///   - scale: How many pixels a point is.
    ///   - isRightToLeft: Whether the chart is read from the right.
    ///   - writing: What is written around the plot.
    func geometry(
        in size: CGSize,
        window: ClosedRange<Double>,
        fitsValues: Bool,
        scale: CGFloat,
        isRightToLeft: Bool,
        _ writing: Writing
    ) -> PlotGeometry {
        let layout = PlotLayout(
            size: size,
            metrics: PlotMetrics(look.style, scale: scale),
            isRightToLeft: isRightToLeft,
            measure: writing.size
        )
        let words = words(window: window)
        func laid(_ within: Range<Int>?, _ overall: PlotGeometry?) -> PlotGeometry {
            var scales = within == nil ? wholeScales : scales(within)
            scales.overall = overall.map { ($0.scale, $0.second) }
            return axes.isTurned ? layout.turnedGeometry(words, scales) : layout.geometry(words, scales)
        }
        let geometry = laid(nil, nil)
        // Axes made for the places in view are made once the plot says which those are.
        guard fitsValues, geometry.isWindowed, !geometry.inPlot.isEmpty else { return geometry }
        return laid(geometry.inPlot, geometry)
    }

    /// The axes for all the places, which are the same whatever part of them is in view.
    private lazy var wholeScales = scales(nil)

    private func words(window: ClosedRange<Double>) -> PlotWords {
        var words = PlotWords(places: reading.placeNames)
        words.writesPlaces = axes.places?.labels ?? false
        words.writesValues = axes.values?.labels ?? false
        words.placeTitle = axes.places?.title
        words.valueTitle = axes.values?.title
        words.marks = axes.values?.ticks ?? 0
        words.isBanded = isBanded
        words.writesSecond = hasSecond && axes.second?.labels ?? false
        words.secondTitle = hasSecond ? axes.second?.title : nil
        words.hasHeadroom = isLabelled
        words.past = axes.isTurned && isLabelled ? stand.pastWords(labelWords) : []
        words.window = window
        if var along = reading.along {
            along.also = marks.flatMap { $0.places.compactMap(along.read) }
            words.along = along
        }
        return words
    }

    /// The axes of values for the series that are drawn, for their values at some of the places or at all of them.
    ///
    /// An axis takes nought in where it says so, and where it says nothing, for a series that stands on nought. It goes
    /// as far as the marks that stand at its values. Where the legend has taken all of an axis' series out, it is made
    /// for all that are read by it, so that it keeps its scale while nothing is drawn by it.
    private func scales(_ within: Range<Int>?) -> PlotScales {
        func made(for axis: PantrixChartYAxis, _ own: PantrixChartAxis?) -> (extent: Extent?, fromNought: Bool) {
            var runs = shown.filter { $0.series.axis == axis }
            if runs.isEmpty { runs = model.runs.filter { $0.series.axis == axis } }
            let levels = marks.filter { $0.axis == axis }.flatMap(\.levels)
            return (
                Extent(runs, and: levels, isPercent: isPercent, within: within),
                own?.startFromZero ?? runs.contains(where: \.standsOnNought)
            )
        }
        let (first, fromNought) = made(for: .first, axes.values)
        var scales = PlotScales(
            first: { [axes] in ValueScale.fitted(to: first, axes.values, steps: $0, fromNought: fromNought) },
            write: { [reading] in reading.mark($0, $1) }
        )
        if hasSecond {
            let (second, fromNought) = made(for: .second, axes.second)
            scales.second = { [axes] in $0.beside(second, axes.second, fromNought: fromNought) }
            scales.writeSecond = { [reading] in reading.mark($0, $1, .second) }
        }
        return scales
    }
}

extension PantrixStrings {
    /// What a place is to a screen reader: its name, and each value there with the name of its series.
    func said(_ label: String, _ points: [PantrixChartPoint]) -> String {
        switch points.count {
        case 0: label
        case 1: named(label, points[0].text)
        default: named(label, points.map { "\($0.name) \($0.text)" }.joined(separator: self.listSeparator))
        }
    }
}
