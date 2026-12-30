import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A chart's geometry: how tall it is where nothing says, how thick its lines and how large its marks are, and the room
/// between its parts; and whether its fills have textures besides their colours.
///
/// The rooms between the parts follow the density, the gaps between bars and between slices among them. The height, the
/// widths of the lines, the sizes of the marks and the tooltip's corners and shadow do not: a chart's lines are as
/// thick in a dense layout as in a roomy one.
public struct PantrixChartStyle: PantrixStyleKey {
    /// How tall a chart's plot is, with its axes, where nothing tells the chart its height. A legend above or under the
    /// plot adds its own.
    public var height: CGFloat?
    /// The width of a series' line.
    public var lineWidth: CGFloat?
    /// The width and height of the mark on a point.
    public var markerSize: CGFloat?
    /// The same of the mark on the point that is pointed at.
    public var selectedMarkerSize: CGFloat?
    /// The width of the grid's lines, of the lines along the axes and of the line that marks the place pointed at. Zero
    /// draws none.
    public var gridWidth: CGFloat?
    /// Between the plot and what is written beside it and under it, and between that and an axis' title.
    public var labelGap: CGFloat?
    /// The least room between two values marked along the axis of values: what decides how many are marked where the
    /// axis does not say.
    public var tickSpacing: CGFloat?
    /// Between the legend and the chart it stands beside.
    public var legendGap: CGFloat?
    /// Between one entry of the legend and the next.
    public var legendItemGap: CGFloat?
    /// How wide the sample of a series is in the legend and in the tooltip: a short run of its line, or a patch of its
    /// fill.
    public var swatchSize: CGFloat?
    /// Between that sample and the name after it.
    public var swatchGap: CGFloat?
    /// The tooltip's corners: a step of the brand's shape scale, or a fixed shape.
    public var tooltipShape: PantrixShapeSpec?
    /// Between the tooltip's sides and what it holds.
    public var tooltipHorizontalPadding: CGFloat?
    /// Between its top and bottom and what it holds, and between its heading and rows.
    public var tooltipVerticalPadding: CGFloat?
    /// Between the place pointed at and the tooltip beside it.
    public var tooltipGap: CGFloat?
    /// The tooltip's shadow.
    public var tooltipElevation: CGFloat?
    /// Between two bars that stand side by side at a place. Bars too thin for it stand closer.
    public var barGap: CGFloat?
    /// The widest a bar is, however much room its place has: a chart of three places is not three slabs.
    public var barMaxWidth: CGFloat?
    /// How round the corners of a bar's end are, the end away from nought. A funnel's, a Sankey's, a Gantt's, a
    /// heatmap's and a treemap's tiles, a meter group's parts and a status tracker's blocks take it too.
    public var barRadius: CGFloat?
    /// Between two slices of a pie that lie side by side. It parts a polar chart's, a gauge's and a meter group's parts
    /// and the tiles of a heatmap and a treemap too.
    public var sliceGap: CGFloat?
    /// How far the slice of a pie that is pointed at stands out past the pie's rim. The pie keeps this much room about
    /// itself.
    public var selectedSliceOffset: CGFloat?
    /// How thick the arc of a gauge is. An arc is no thicker than half its radius.
    public var gaugeWidth: CGFloat?
    /// How tall the bar of a meter group is.
    public var meterHeight: CGFloat?
    /// How tall the blocks of a status tracker are.
    public var trackerHeight: CGFloat?
    /// How far across the smallest bubble of a scatter chart is: a point whose size is nothing is still a point.
    public var bubbleMinSize: CGFloat?
    /// How far across its largest bubble is: the one whose size is the most of the chart's.
    public var bubbleMaxSize: CGFloat?
    /// How tall the strip under a chart's plot is, on which the part of the chart that is in view is marked and moved:
    /// how wide, beside a plot whose places go down its side.
    public var navigatorHeight: CGFloat?
    /// How much of a place's band its bars take, more than nought and one at the most. Bars are no wider than
    /// `barMaxWidth` all the same.
    public var barBandShare: CGFloat?
    /// The width of a mark's line: a target, a limit, a day. Zero draws none, and the mark's words are written all the
    /// same.
    public var markLineWidth: CGFloat?
    /// How much of its colour a mark's band is drawn in, from nought to one.
    public var markBandOpacity: CGFloat?
    /// Whether the fills of a chart's series, slices and tiles are drawn with textures besides their colours, and its
    /// lines broken in turn: what tells them apart for a reader who cannot tell the colours apart. Left out, it is as
    /// iOS's Differentiate Without Color is set.
    public var patterns: Bool?
    /// How wide a node of a sankey is.
    public var nodeWidth: CGFloat?
    /// Between two nodes of a column of a sankey.
    public var nodeGap: CGFloat?
    /// The dash the grid's lines are drawn in, or nil for whole lines.
    public var gridDash: PantrixDividerDash?
    /// How much of a series' colour a gradient fill has at its line, from nought to one, where it is strongest. Left
    /// out, it is about a third.
    public var areaOpacity: CGFloat?
    /// Between two parts of a stack of bars, which lets the ground part two fills for a reader who cannot tell their
    /// colours apart: nought unless set, where the parts touch. It is taken from the part further from nought, a thin
    /// one gives less of itself, and the stack ends where it would.
    public var stackGap: CGFloat?

    /// A style that sets what it is given of `height`, `lineWidth`, `markerSize`, `selectedMarkerSize`, `gridWidth`,
    /// `labelGap`, `tickSpacing`, `legendGap`, `legendItemGap`, `swatchSize`, `swatchGap`, `tooltipShape`,
    /// `tooltipHorizontalPadding`, `tooltipVerticalPadding`, `tooltipGap`, `tooltipElevation`, `barGap`, `barMaxWidth`,
    /// `barRadius`, `sliceGap`, `selectedSliceOffset`, `gaugeWidth`, `meterHeight`, `trackerHeight`, `bubbleMinSize`,
    /// `bubbleMaxSize`, `navigatorHeight`, `barBandShare`, `markLineWidth`, `markBandOpacity`, `patterns`, `nodeWidth`,
    /// `nodeGap`, `gridDash`, `areaOpacity` and `stackGap`.
    public init(
        height: CGFloat? = nil,
        lineWidth: CGFloat? = nil,
        markerSize: CGFloat? = nil,
        selectedMarkerSize: CGFloat? = nil,
        gridWidth: CGFloat? = nil,
        labelGap: CGFloat? = nil,
        tickSpacing: CGFloat? = nil,
        legendGap: CGFloat? = nil,
        legendItemGap: CGFloat? = nil,
        swatchSize: CGFloat? = nil,
        swatchGap: CGFloat? = nil,
        tooltipShape: PantrixShapeSpec? = nil,
        tooltipHorizontalPadding: CGFloat? = nil,
        tooltipVerticalPadding: CGFloat? = nil,
        tooltipGap: CGFloat? = nil,
        tooltipElevation: CGFloat? = nil,
        barGap: CGFloat? = nil,
        barMaxWidth: CGFloat? = nil,
        barRadius: CGFloat? = nil,
        sliceGap: CGFloat? = nil,
        selectedSliceOffset: CGFloat? = nil,
        gaugeWidth: CGFloat? = nil,
        meterHeight: CGFloat? = nil,
        trackerHeight: CGFloat? = nil,
        bubbleMinSize: CGFloat? = nil,
        bubbleMaxSize: CGFloat? = nil,
        navigatorHeight: CGFloat? = nil,
        barBandShare: CGFloat? = nil,
        markLineWidth: CGFloat? = nil,
        markBandOpacity: CGFloat? = nil,
        patterns: Bool? = nil,
        nodeWidth: CGFloat? = nil,
        nodeGap: CGFloat? = nil,
        gridDash: PantrixDividerDash? = nil,
        areaOpacity: CGFloat? = nil,
        stackGap: CGFloat? = nil
    ) {
        precondition(barBandShare.map { $0 > 0 && $0 <= 1 } ?? true, "A place's bars take a share of its band")
        precondition(
            [markBandOpacity, areaOpacity].allSatisfy { $0.map { (0...1).contains($0) } ?? true },
            "An opacity is a share of a colour, none to all of it"
        )
        self.height = height
        self.lineWidth = lineWidth
        self.markerSize = markerSize
        self.selectedMarkerSize = selectedMarkerSize
        self.gridWidth = gridWidth
        self.labelGap = labelGap
        self.tickSpacing = tickSpacing
        self.legendGap = legendGap
        self.legendItemGap = legendItemGap
        self.swatchSize = swatchSize
        self.swatchGap = swatchGap
        self.tooltipShape = tooltipShape
        self.tooltipHorizontalPadding = tooltipHorizontalPadding
        self.tooltipVerticalPadding = tooltipVerticalPadding
        self.tooltipGap = tooltipGap
        self.tooltipElevation = tooltipElevation
        self.barGap = barGap
        self.barMaxWidth = barMaxWidth
        self.barRadius = barRadius
        self.sliceGap = sliceGap
        self.selectedSliceOffset = selectedSliceOffset
        self.gaugeWidth = gaugeWidth
        self.meterHeight = meterHeight
        self.trackerHeight = trackerHeight
        self.bubbleMinSize = bubbleMinSize
        self.bubbleMaxSize = bubbleMaxSize
        self.navigatorHeight = navigatorHeight
        self.barBandShare = barBandShare
        self.markLineWidth = markLineWidth
        self.markBandOpacity = markBandOpacity
        self.patterns = patterns
        self.nodeWidth = nodeWidth
        self.nodeGap = nodeGap
        self.gridDash = gridDash
        self.areaOpacity = areaOpacity
        self.stackGap = stackGap
    }

    public static let name = "chart"

    public static let preset = PantrixChartStyle(
        height: 220,
        lineWidth: 2,
        markerSize: 8,
        selectedMarkerSize: 10,
        gridWidth: 1,
        labelGap: 8,
        tickSpacing: 44,
        legendGap: 8,
        legendItemGap: 16,
        swatchSize: 16,
        swatchGap: 6,
        tooltipShape: .medium,
        tooltipHorizontalPadding: 12,
        tooltipVerticalPadding: 8,
        tooltipGap: 16,
        tooltipElevation: 3,
        barGap: 2,
        barMaxWidth: 40,
        barRadius: 4,
        sliceGap: 2,
        selectedSliceOffset: 4,
        gaugeWidth: 16,
        meterHeight: 8,
        trackerHeight: 32,
        bubbleMinSize: 8,
        bubbleMaxSize: 40,
        navigatorHeight: 44,
        barBandShare: 0.7,
        markLineWidth: 1,
        markBandOpacity: 0.12,
        nodeWidth: 12,
        nodeGap: 8,
        stackGap: 0
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixChartStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixChartStyle(
            height: overrides.dimension("chart.height"),
            lineWidth: overrides.dimension("chart.lineWidth"),
            markerSize: overrides.dimension("chart.markerSize"),
            selectedMarkerSize: overrides.dimension("chart.selectedMarkerSize"),
            gridWidth: overrides.dimension("chart.gridWidth"),
            labelGap: overrides.dimension("chart.labelGap"),
            tickSpacing: overrides.dimension("chart.tickSpacing"),
            legendGap: overrides.dimension("chart.legendGap"),
            legendItemGap: overrides.dimension("chart.legendItemGap"),
            swatchSize: overrides.dimension("chart.swatchSize"),
            swatchGap: overrides.dimension("chart.swatchGap"),
            tooltipShape: overrides.shape("chart.tooltipShape"),
            tooltipHorizontalPadding: overrides.dimension("chart.tooltipHorizontalPadding"),
            tooltipVerticalPadding: overrides.dimension("chart.tooltipVerticalPadding"),
            tooltipGap: overrides.dimension("chart.tooltipGap"),
            tooltipElevation: overrides.dimension("chart.tooltipElevation"),
            barGap: overrides.dimension("chart.barGap"),
            barMaxWidth: overrides.dimension("chart.barMaxWidth"),
            barRadius: overrides.dimension("chart.barRadius"),
            sliceGap: overrides.dimension("chart.sliceGap"),
            selectedSliceOffset: overrides.dimension("chart.selectedSliceOffset"),
            gaugeWidth: overrides.dimension("chart.gaugeWidth"),
            meterHeight: overrides.dimension("chart.meterHeight"),
            trackerHeight: overrides.dimension("chart.trackerHeight"),
            bubbleMinSize: overrides.dimension("chart.bubbleMinSize"),
            bubbleMaxSize: overrides.dimension("chart.bubbleMaxSize"),
            navigatorHeight: overrides.dimension("chart.navigatorHeight"),
            markLineWidth: overrides.dimension("chart.markLineWidth"),
            patterns: overrides.flag("chart.patterns"),
            nodeWidth: overrides.dimension("chart.nodeWidth"),
            nodeGap: overrides.dimension("chart.nodeGap"),
            stackGap: overrides.dimension("chart.stackGap")
        )
    }

    public func merged(with other: PantrixChartStyle?) -> PantrixChartStyle {
        PantrixChartStyle(
            height: other?.height ?? height,
            lineWidth: other?.lineWidth ?? lineWidth,
            markerSize: other?.markerSize ?? markerSize,
            selectedMarkerSize: other?.selectedMarkerSize ?? selectedMarkerSize,
            gridWidth: other?.gridWidth ?? gridWidth,
            labelGap: other?.labelGap ?? labelGap,
            tickSpacing: other?.tickSpacing ?? tickSpacing,
            legendGap: other?.legendGap ?? legendGap,
            legendItemGap: other?.legendItemGap ?? legendItemGap,
            swatchSize: other?.swatchSize ?? swatchSize,
            swatchGap: other?.swatchGap ?? swatchGap,
            tooltipShape: other?.tooltipShape ?? tooltipShape,
            tooltipHorizontalPadding: other?.tooltipHorizontalPadding ?? tooltipHorizontalPadding,
            tooltipVerticalPadding: other?.tooltipVerticalPadding ?? tooltipVerticalPadding,
            tooltipGap: other?.tooltipGap ?? tooltipGap,
            tooltipElevation: other?.tooltipElevation ?? tooltipElevation,
            barGap: other?.barGap ?? barGap,
            barMaxWidth: other?.barMaxWidth ?? barMaxWidth,
            barRadius: other?.barRadius ?? barRadius,
            sliceGap: other?.sliceGap ?? sliceGap,
            selectedSliceOffset: other?.selectedSliceOffset ?? selectedSliceOffset,
            gaugeWidth: other?.gaugeWidth ?? gaugeWidth,
            meterHeight: other?.meterHeight ?? meterHeight,
            trackerHeight: other?.trackerHeight ?? trackerHeight,
            bubbleMinSize: other?.bubbleMinSize ?? bubbleMinSize,
            bubbleMaxSize: other?.bubbleMaxSize ?? bubbleMaxSize,
            navigatorHeight: other?.navigatorHeight ?? navigatorHeight,
            barBandShare: other?.barBandShare ?? barBandShare,
            markLineWidth: other?.markLineWidth ?? markLineWidth,
            markBandOpacity: other?.markBandOpacity ?? markBandOpacity,
            patterns: other?.patterns ?? patterns,
            nodeWidth: other?.nodeWidth ?? nodeWidth,
            nodeGap: other?.nodeGap ?? nodeGap,
            gridDash: other?.gridDash ?? gridDash,
            areaOpacity: other?.areaOpacity ?? areaOpacity,
            stackGap: other?.stackGap ?? stackGap
        )
    }

    /// The rooms follow the density. The lines, the marks and the corners do not.
    public func scaled(by scale: CGFloat) -> PantrixChartStyle {
        var style = self
        style.labelGap = labelGap.scaled(by: scale)
        style.tickSpacing = tickSpacing.scaled(by: scale)
        style.legendGap = legendGap.scaled(by: scale)
        style.legendItemGap = legendItemGap.scaled(by: scale)
        style.swatchGap = swatchGap.scaled(by: scale)
        style.tooltipHorizontalPadding = tooltipHorizontalPadding.scaled(by: scale)
        style.tooltipVerticalPadding = tooltipVerticalPadding.scaled(by: scale)
        style.tooltipGap = tooltipGap.scaled(by: scale)
        style.barGap = barGap.scaled(by: scale)
        style.sliceGap = sliceGap.scaled(by: scale)
        style.nodeGap = nodeGap.scaled(by: scale)
        style.stackGap = stackGap.scaled(by: scale)
        return style
    }
}

/// What a chart is painted with, for a chart that does not take the theme's colours: a colour that is set is used, and
/// one that is left out stays the theme's.
///
/// ```swift
/// // A chart in the brand's two colours, whatever the theme's chart colours are:
/// PantrixChart(series: series, colors: PantrixChartColors(series: [brand, accent]))
/// ```
///
/// A chart has no fill of its own: it is drawn on what it stands on. On a fill, which gives what stands on it a colour,
/// the words are written in that colour and the lines drawn in a share of it. The colours of the series are drawn as
/// they are given wherever the chart stands, and on a fill it is the caller who knows which read there.
public struct PantrixChartColors: Hashable, Sendable {
    /// The colours the series are drawn in, in the order they are handed out, for the series that name none of their
    /// own. Empty, they are the theme's chart colours.
    public var series: [Color]
    /// The lines drawn across the chart at the marks of an axis: the theme's `divider`.
    public var grid: Color?
    /// The line along an axis: the theme's `border`.
    public var axis: Color?
    /// What is written beside the axes, and the names in the legend: the theme's `textSecondary`.
    public var label: Color?
    /// The line that marks the place pointed at: the theme's `borderHover`.
    public var crosshair: Color?
    /// The tooltip's fill: the theme's `surface`.
    public var tooltipContainer: Color?
    /// The tooltip's edge: the theme's `border`.
    public var tooltipBorder: Color?
    /// The tooltip's heading and its values: the theme's `textPrimary`.
    public var tooltipText: Color?
    /// The names of the series in the tooltip: the theme's `textSecondary`.
    public var tooltipLabel: Color?
    /// What a value that goes up is drawn in, a step of a waterfall that adds: the theme's `success`.
    public var rising: Color?
    /// What a value that goes down is drawn in, a step of a waterfall that takes away: the theme's `danger`.
    public var falling: Color?

    /// Colours that set what they are given of `series`, `grid`, `axis`, `label`, `crosshair`, `tooltipContainer`,
    /// `tooltipBorder`, `tooltipText`, `tooltipLabel`, `rising` and `falling`.
    public init(
        series: [Color] = [],
        grid: Color? = nil,
        axis: Color? = nil,
        label: Color? = nil,
        crosshair: Color? = nil,
        tooltipContainer: Color? = nil,
        tooltipBorder: Color? = nil,
        tooltipText: Color? = nil,
        tooltipLabel: Color? = nil,
        rising: Color? = nil,
        falling: Color? = nil
    ) {
        self.series = series
        self.grid = grid
        self.axis = axis
        self.label = label
        self.crosshair = crosshair
        self.tooltipContainer = tooltipContainer
        self.tooltipBorder = tooltipBorder
        self.tooltipText = tooltipText
        self.tooltipLabel = tooltipLabel
        self.rising = rising
        self.falling = falling
    }
}

/// What a chart is drawn in: the caller's colours, the theme's where one is not set, and what follows from them.
struct ChartPaint {
    let series: [Color]
    let grid: Color
    let axis: Color
    let label: Color
    let crosshair: Color
    let tooltipContainer: Color
    let tooltipBorder: Color
    let tooltipText: Color
    let tooltipLabel: Color
    let rising: Color
    let falling: Color
    /// What the legend's entry of a series that is out of sight is drawn in.
    let disabled: Color
    let ring: Color
    /// What a cell or a tile whose colour is not opaque is laid on before it is drawn: black or white is written on it
    /// by its colour as it lies there, so it reads on any ground.
    let ground: Color

    @MainActor
    init(_ own: PantrixChartColors?, _ around: Surroundings) {
        let theme = around.colors
        let written = around.written
        series = own?.series.isEmpty == false ? own?.series ?? [] : theme.chart
        grid = own?.grid ?? around.line
        axis = own?.axis ?? written?.asLineOnAFill ?? theme.border
        label = own?.label ?? written ?? theme.textSecondary
        crosshair = own?.crosshair ?? written ?? theme.borderHover
        tooltipContainer = own?.tooltipContainer ?? theme.surface
        tooltipBorder = own?.tooltipBorder ?? theme.border
        tooltipText = own?.tooltipText ?? theme.textPrimary
        tooltipLabel = own?.tooltipLabel ?? theme.textSecondary
        rising = own?.rising ?? theme.success.color
        falling = own?.falling ?? theme.danger.color
        disabled = written?.asLineOnAFill ?? theme.textDisabled
        ring = around.ring
        ground = theme.surface
    }

    /// The colour of the series at a place among its chart's, which names its own or none.
    func color(_ place: Int, own: Color?) -> Color { own ?? series[place % series.count] }

    /// The colour the value of a series is drawn in at a place: its series', and for a step of a waterfall and for a
    /// candle the colour of the way it goes. A candle that closes where it opened goes neither way, and one that has a
    /// colour of its own is drawn in that.
    func color(of levels: RunLevels, at index: Int) -> Color {
        let run = levels.run
        if let mine = run.colors?[index] { return mine }
        let own = color(run.place, own: run.series.color)
        guard let to = levels.to[index] else { return own }
        let from = levels.from[index]
        if run.highs != nil, to != from { return to > from ? rising : falling }
        if run.tallies?[index] == .step { return to >= from ? rising : falling }
        return own
    }
}

/// What a chart's parts are drawn with: one object that all of them point at.
final class ChartLook {
    let style: PantrixChartStyle
    let paint: ChartPaint
    let tag: String?
    /// How a line with more points than its plot has room for is thinned, where it is.
    let decimation: PantrixChartDecimation?
    /// Whether the chart's fills have textures and its lines dashes in turn.
    let hasPatterns: Bool
    private let palette: Palette

    init(
        style: PantrixChartStyle,
        paint: ChartPaint,
        tag: String?,
        decimation: PantrixChartDecimation?,
        hasPatterns: Bool,
        palette: Palette
    ) {
        self.style = style
        self.paint = paint
        self.tag = tag
        self.decimation = decimation
        self.hasPatterns = hasPatterns
        self.palette = palette
    }

    /// A colour as it is drawn where the chart stands.
    func tint(_ color: Color) -> Tint { palette(color) }

    var gridWidth: CGFloat { style.gridWidth ?? 0 }
    var lineWidth: CGFloat { style.lineWidth ?? 0 }
    var markerSize: CGFloat { style.markerSize ?? 0 }
    var selectedMarkerSize: CGFloat { style.selectedMarkerSize ?? 0 }

    /// The texture of a step of a waterfall that takes away and of a candle that closes under its opening: what goes
    /// down is told from what goes up by more than its colour.
    var fallingPattern: PantrixChartPattern { .at(1, own: nil, isOn: hasPatterns) }

    /// The texture of a series' fills.
    func pattern(of run: SeriesRun) -> PantrixChartPattern {
        let own: PantrixChartPattern? =
            switch run.drawing {
            case .line(let look): look.pattern
            case .bar(_, let pattern): pattern
            case .range(let look): look.pattern
            case .waterfall, .candles: PantrixChartPattern.none
            }
        return .at(run.place, own: own, isOn: hasPatterns)
    }

    func dash(of run: SeriesRun) -> PantrixChartDash {
        switch run.drawing {
        case .line(let look): .at(run.place, own: look.dash, isOn: hasPatterns)
        case .range(let look): .at(run.place, own: look.dash, isOn: hasPatterns)
        case .bar, .waterfall, .candles: .solid
        }
    }

    func marker(of run: SeriesRun) -> PantrixChartMarker {
        switch run.drawing {
        case .line(let look): .at(run.place, own: look.marker, isOn: hasPatterns)
        case .range(let look): .at(run.place, own: look.marker, isOn: hasPatterns)
        case .bar, .waterfall, .candles: .none
        }
    }

    /// The texture the mark of a value is cut with.
    func pattern(of levels: RunLevels, at index: Int) -> PantrixChartPattern {
        levels.falls(index) ? fallingPattern : pattern(of: levels.run)
    }
}
