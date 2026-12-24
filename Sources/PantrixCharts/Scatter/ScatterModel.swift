import CoreGraphics
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One group of points in a scatter chart: the rows it is read from, where each of them stands along the chart and up
/// it, and, for bubbles, how large each is.
///
/// ```swift
/// PantrixScatterSeries(key: "europe", name: "Europe", data: countries, x: { $0.income }, y: { $0.lifeExpectancy })
/// ```
///
/// `x` and `y` are numbers, and a row stands where the two put it. A row that has no number for either, or one with no
/// end, has no point. With `size` each point is a bubble: its area is as much of the largest bubble's as its size is of
/// the largest size in the chart, so that a value twice another's is twice its area. `label` is what a point is called,
/// a country, a product: the heading of its tooltip, and what a screen reader says of it.
public struct PantrixScatterSeries {
    /// What tells the series from the others of its chart, and stays the same while its rows change: what the legend
    /// keeps a hidden series by, what a selection names, and what an event reports. Written as a test tag's key is, in
    /// small letters and digits.
    public let key: String
    /// What the series is called: in the legend, in the tooltip and to a screen reader.
    public let name: String
    /// The colour the series is drawn in, or nil for the theme's chart colour for its place.
    public let color: Color?
    /// What a point of the series is drawn as, or nil for the chart's way. A bubble is a circle whatever this says.
    public let marker: PantrixChartMarker?
    /// The texture its bubbles are drawn with besides their colour, or nil for the chart's way.
    public let pattern: PantrixChartPattern?
    /// Whether the series gives its points sizes: they are bubbles then.
    let isSized: Bool
    /// The points the rows give: each row that has a number for both of its places.
    let dots: [Dot]

    /// A point, as it is read from its row.
    struct Dot: Equatable {
        /// Which of its series' rows it is, counted from nought: what a selection names it by.
        let index: Int
        let x: Double
        let y: Double
        let size: Double?
        let label: String?
    }

    /// - Parameters:
    ///   - key: What tells the series from the others of its chart.
    ///   - name: What the series is called.
    ///   - data: The rows.
    ///   - x: Where a row stands along the chart, or nil for nowhere.
    ///   - y: Where it stands up the chart.
    ///   - size: How large a row's point is, for a chart of bubbles. Left out, the series' points are marks of one
    ///     size. A row whose size is no number, or is not over nought, is the smallest bubble.
    ///   - label: What a row's point is called. Left out, a point goes by its series' name.
    ///   - color: The colour the series is drawn in, or nil for the theme's chart colour for its place.
    ///   - marker: What a point of the series is drawn as. Shapes tell series apart where colours alone would not. A
    ///     bubble is a circle whatever this says. Nil, a circle, and where the chart's patterns are on
    ///     (`PantrixChartStyle.patterns`), a circle, a square, a diamond or a triangle by its place.
    ///   - pattern: The texture its bubbles are drawn with besides their colour. Nil, none, and where the chart's
    ///     patterns are on, its turn by its place among the chart's series. A point that is a mark has none.
    public init<Row>(
        key: String,
        name: String,
        data: [Row],
        x: (Row) -> Double?,
        y: (Row) -> Double?,
        size: ((Row) -> Double?)? = nil,
        label: ((Row) -> String?)? = nil,
        color: Color? = nil,
        marker: PantrixChartMarker? = nil,
        pattern: PantrixChartPattern? = nil
    ) {
        func drawn(_ value: Double?) -> Double? { value.flatMap { $0.isFinite ? $0 : nil } }
        self.key = key
        self.name = name
        self.color = color
        self.marker = marker == PantrixChartMarker.none ? nil : marker
        self.pattern = pattern
        isSized = size != nil
        dots = data.enumerated().compactMap { index, row in
            guard let along = drawn(x(row)), let up = drawn(y(row)) else { return nil }
            return Dot(index: index, x: along, y: up, size: size.flatMap { drawn($0(row)) }, label: label?(row))
        }
    }
}

/// What the sizes of a scatter chart's bubbles measure, a third value of each point beside the two it stands at.
///
/// ```swift
/// PantrixBubbleSizes(title: "Population", format: { theme.strings.compact($0) })
/// ```
///
/// A bubble's area goes by its value, from nought: one of twice the value is twice as large, and not twice as wide.
public struct PantrixBubbleSizes {
    /// What a size is called in the tooltip and to a screen reader. Left out, `z`.
    public let title: String?
    /// How a size is written. Left out, as a number is in the theme's language.
    public let format: ((Double) -> String)?
    /// The value the largest bubble stands for. Left out, it is the largest in the chart: two charts given one can be
    /// read against each other.
    public let max: Double?

    /// - Parameters:
    ///   - title: What a size is called, or nil for `z`.
    ///   - format: How a size is written, or nil for the theme's way.
    ///   - max: The value the largest bubble stands for, or nil for the largest in the chart.
    public init(title: String? = nil, format: ((Double) -> String)? = nil, max: Double? = nil) {
        self.title = title
        self.format = format
        self.max = max
    }
}

/// What a scatter chart is drawn from, once its series are read and its words are known.
struct ScatterParts {
    typealias Dot = PantrixScatterSeries.Dot

    /// A series with its place among its chart's, the hidden ones among them: a series keeps its colour while another
    /// is out of sight.
    struct Run {
        let series: PantrixScatterSeries
        let place: Int
    }

    /// A point with the series it is of, by the series' place among the chart's.
    struct At: Equatable {
        let place: Int
        let dot: Dot
    }

    /// A point as it is drawn: where its middle is, and how far it reaches from there.
    struct Drawn {
        let at: At
        let center: CGPoint
        let radius: CGFloat
    }

    let series: [PantrixScatterSeries]
    /// The series that are drawn: all but those the legend has taken out.
    let shown: [Run]
    let hidden: Set<String>
    let look: ChartLook
    let strings: PantrixStrings
    let xAxis: PantrixChartAxis?
    let yAxis: PantrixChartAxis?
    let sizes: PantrixBubbleSizes?
    /// How a value up the chart is written in the tooltip and to a screen reader, where the tooltip says.
    let format: ((Double) -> String)?
    let marks: [any PantrixChartMark]
    /// The size the largest bubble stands for.
    private let largest: Double

    init(
        _ series: [PantrixScatterSeries],
        hidden: Set<String>,
        _ look: ChartLook,
        _ strings: PantrixStrings,
        xAxis: PantrixChartAxis?,
        yAxis: PantrixChartAxis?,
        sizes: PantrixBubbleSizes?,
        format: ((Double) -> String)?,
        marks: [any PantrixChartMark]
    ) {
        precondition(
            Set(series.map(\.key)).count == series.count,
            "The series of a chart are told apart by their keys, and two have the same: \(series.map(\.key))"
        )
        self.series = series
        self.hidden = hidden
        shown = series.enumerated().filter { !hidden.contains($1.key) }.map { Run(series: $1, place: $0) }
        self.look = look
        self.strings = strings
        self.xAxis = xAxis
        self.yAxis = yAxis
        self.sizes = sizes
        self.format = format
        self.marks = marks
        largest = sizes?.max ?? series.flatMap(\.dots).compactMap(\.size).max() ?? 0
    }

    var isEmpty: Bool { series.allSatisfy(\.dots.isEmpty) }

    // MARK: How the points are drawn

    func color(_ place: Int) -> Color { look.paint.color(place, own: series[place].color) }

    /// The mark the points of a series are drawn as: a bubble is a circle, and so is a point that names no mark; where
    /// the chart draws patterns, a point that names none is the mark of its turn by its place.
    func marker(_ place: Int) -> PantrixChartMarker {
        let own = series[place]
        if own.isSized { return .circle }
        let inTurn = PantrixChartMarker.allCases.filter { $0 != .none }
        return own.marker ?? (look.hasPatterns ? inTurn[place % inTurn.count] : .circle)
    }

    func pattern(_ place: Int) -> PantrixChartPattern {
        series[place].isSized ? .at(place, own: series[place].pattern, isOn: look.hasPatterns) : .none
    }

    /// The sample of a series: its mark, with no line through it, and a bubble's texture.
    func swatch(_ place: Int) -> Swatch { Swatch(marker: marker(place), hasLine: false, pattern: pattern(place)) }

    /// How far across a point is drawn. A point of a series with no sizes is a mark. A bubble is as large as its size
    /// is of the largest, by its area: one of half the size has half the area, and so seven tenths of the width. One
    /// with no size, or a size of nothing, is as small as a bubble is drawn, and one past the largest as large.
    func across(_ place: Int, _ size: Double?) -> CGFloat {
        guard series[place].isSized else { return look.markerSize }
        let share = size.map { largest > 0 && $0 > 0 ? min($0 / largest, 1) : 0 } ?? 0
        return max(look.style.bubbleMinSize ?? 0, (look.style.bubbleMaxSize ?? 0) * share.squareRoot())
    }

    // MARK: What is said of a point

    /// What the values along the chart are called, those up it, and the points' sizes: their axis' title, or the letter
    /// they go by.
    private var names: (x: String, y: String, size: String) {
        (xAxis?.title ?? "x", yAxis?.title ?? "y", sizes?.title ?? "z")
    }

    private func written(x value: Double) -> String { xAxis?.format?(value) ?? strings.decimal(value) }
    private func written(y value: Double) -> String {
        format?(value) ?? yAxis?.format?(value) ?? strings.decimal(value)
    }

    /// A value as it is written beside an axis: short where the axis is of large numbers.
    func mark(_ axis: PantrixChartAxis?, _ scale: ValueScale, _ value: Double) -> String {
        axis?.format?(value) ?? scale.written(value, strings)
    }

    func selection(_ at: At) -> PantrixChartSelection {
        PantrixChartSelection(x: at.dot.index, series: series[at.place].key)
    }

    /// The point of the series that are drawn that a selection points at.
    func find(_ selection: PantrixChartSelection?) -> At? {
        guard let selection, let run = shown.first(where: { $0.series.key == selection.series }),
            let index = selection.x.base as? Int, let dot = run.series.dots.first(where: { $0.index == index })
        else { return nil }
        return At(place: run.place, dot: dot)
    }

    private func row(_ at: At, _ name: String, _ value: Double, _ text: String) -> PantrixChartPoint {
        let own = series[at.place]
        return PantrixChartPoint(
            series: own.key,
            name: name,
            x: at.dot.index,
            label: at.dot.label ?? own.name,
            value: value,
            text: text,
            color: color(at.place)
        )
    }

    /// The point as it is handed to a press.
    func point(_ at: At) -> PantrixChartPoint { row(at, series[at.place].name, at.dot.y, written(y: at.dot.y)) }

    /// The rows of the tooltip of a point: its value along the chart, its value up it, and its size where it has one,
    /// each under what it is called.
    func rows(_ at: At) -> [PantrixChartPoint] {
        [
            row(at, names.x, at.dot.x, written(x: at.dot.x)), row(at, names.y, at.dot.y, written(y: at.dot.y)),
            at.dot.size.map { row(at, names.size, $0, sizes?.format?($0) ?? strings.decimal($0)) }
        ].compactMap(\.self)
    }

    /// What the point is called, with its series' name after it where the chart has more series than one, and the
    /// series' name alone for a point that is called nothing.
    func heading(_ at: At) -> String {
        let whose = series[at.place].name
        guard let own = at.dot.label else { return whose }
        return series.count > 1 ? "\(own) \u{00B7} \(whose)" : own
    }

    /// What a point is to a screen reader: its series, what it is called, and each of its values by name.
    func said(_ at: At) -> String {
        strings.named(
            [series[at.place].name, at.dot.label].compactMap(\.self).joined(separator: strings.listSeparator),
            rows(at).map { "\($0.name) \($0.text)" }.joined(separator: strings.listSeparator)
        )
    }

    /// What a screen reader is told the chart is, and after it each mark that has a label, with the value it stands at,
    /// or the two it goes between.
    func told(_ label: String) -> String {
        let marks = marks.compactMap { mark in
            mark.label.map { name in
                strings.said(
                    ofMark: name,
                    at: mark.levels.map { written(y: $0) } + mark.places.compactMap(number).map { written(x: $0) }
                )
            }
        }
        return ([label] + marks).joined(separator: strings.sentenceSeparator)
    }

    /// The legend's entries: every series with its mark in its colour, and faint where it is taken out.
    var entries: [LegendEntry] {
        series.indices.map { place in
            LegendEntry(
                key: series[place].key,
                name: series[place].name,
                color: color(place),
                swatch: swatch(place),
                isShown: !hidden.contains(series[place].key)
            )
        }
    }

    // MARK: The values on their way

    /// The values the chart shows, each series' three runs of them.
    var runsInMotion: ValuesInMotion.Runs {
        shown.reduce(into: [:]) { runs, run in
            let dots = run.series.dots
            runs["\(run.series.key)/x"] = dots.map(\.x)
            runs["\(run.series.key)/y"] = dots.map(\.y)
            runs["\(run.series.key)/size"] = dots.map(\.size)
        }
    }

    /// What the points are told apart by: a series' points go from where they were to where they are while the series
    /// has as many of them as it had.
    var places: [AnyHashable] { shown.map { "\($0.series.key)/\($0.series.dots.count)" } }
}
