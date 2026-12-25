import PantrixComponents
import PantrixFoundation
import SwiftUI

/// How a sparkline draws its values.
public enum PantrixSparklineKind: Hashable, Sendable, CaseIterable {
    /// A line through the values.
    case line
    /// A line through the values, with what is under it filled in a faint share of its colour.
    case area
    /// A bar for each value, up from nought or down from it.
    case bar
}

/// A sparkline: the run of a number in the room of a word, beside the number it belongs to. It has no axes, no legend
/// and nothing to point at: it shows which way the number has gone, and a chart shows the rest.
///
/// The `values` are set out at even steps from where lines start to where they end. Its height goes from `min` up to
/// `max`; where they are not given, a line and an area go from the least of the values to the most, so that the run
/// fills the height it has, and bars from nought, or from the least of them where it is under nought. A `reference`
/// line is taken in too. A value past an end that is given is cut off at the box's edge. A value that is nil, or no
/// number, is a gap in a line and a place with no bar.
///
/// ```swift
/// PantrixSparkline(values: visits, accessibilityLabel: "Visits, last thirty days")
/// PantrixSparkline(values: temperatures, curve: .smooth, reference: 20, markLast: true)
/// PantrixSparkline(values: visits, kind: .area, size: nil).frame(height: 48)
/// ```
///
/// It is 96 points wide and 32 tall unless its `size` says otherwise, and is drawn in `color` or in the first of the
/// theme's chart colours, as thick as the style's `lineWidth`. In a language read from the right its first value stands
/// at the right.
///
/// To a screen reader it is a picture with `accessibilityLabel` for its name; with none it is not there at all, which
/// suits a sparkline beside a number that says the same.
public struct PantrixSparkline: View {
    private let values: [Double?]
    private let kind: PantrixSparklineKind
    private let curve: PantrixChartCurve
    private let ends: ClosedRange<Double>?
    private let isCut: Bool
    private let reference: Double?
    private let markLast: Bool
    private let color: Color?
    private let size: CGSize?
    private let given: ChartGiven

    /// - Parameters:
    ///   - values: The values, in the order they are read.
    ///   - kind: Whether the values are a line, an area or bars.
    ///   - curve: How a line or an area goes from one value to the next. Bars have none.
    ///   - min: The value at the sparkline's foot, or nil for the least of its values: less than `max`.
    ///   - max: The value at its top, or nil for the largest of its values.
    ///   - reference: A value a dashed line is drawn across the sparkline at, behind its values, in the colour charts
    ///     write in: a target, or where the run began. Nil draws none.
    ///   - markLast: Whether the last value is marked: a dot on a line or an area, as large as the style's
    ///     `markerSize`, and on bars the last one in `color` and the rest in a quieter share of it. The last value is
    ///     the last that is a number.
    ///   - color: The colour it is drawn in, or nil for the first of the theme's chart colours.
    ///   - size: How large it is, or nil for as large as the room it is given.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button.
    ///   - accessibilityLabel: What the run is of, in a few words, for a screen reader. Nil leaves it out of what a
    ///     screen reader reads.
    ///   - style: The sizes it is drawn in over the theme's: the line's width (`lineWidth`), the gap between two bars
    ///     (`barGap`), the mark of the last value (`markerSize`) and the reference line's width (`markLineWidth`).
    ///   - tagKey: The sparkline's automation key: the sparkline is `Sparkline_<tagKey>`.
    public init(
        values: [Double?],
        kind: PantrixSparklineKind = .line,
        curve: PantrixChartCurve = .linear,
        min: Double? = nil,
        max: Double? = nil,
        reference: Double? = nil,
        markLast: Bool = false,
        color: Color? = nil,
        size: CGSize? = CGSize(width: 96, height: 32),
        export: PantrixChartExport? = nil,
        accessibilityLabel: String? = nil,
        style: PantrixChartStyle? = nil,
        tagKey: String? = nil
    ) {
        let known = values.map { value in value.flatMap { $0.isFinite ? $0 : nil } }
        self.values = known
        self.kind = kind
        self.curve = curve
        ends = Spark.ends(known, min, max, reference, fromNought: kind == .bar)
        isCut = min != nil || max != nil
        self.reference = reference
        self.markLast = markLast
        self.color = color
        self.size = size
        given = ChartGiven(
            component: "Sparkline",
            part: "value",
            export: export,
            label: accessibilityLabel,
            style: style,
            tagKey: tagKey
        )
    }

    public var body: some View {
        ChartHost(given) { site in
            SparklineView(
                spark: Spark(
                    values: values,
                    kind: kind,
                    curve: curve,
                    ends: ends,
                    isCut: isCut,
                    reference: reference,
                    marksLast: markLast,
                    tint: site.look.tint(site.look.paint.color(0, own: color)),
                    look: site.look,
                    isRightToLeft: site.isRightToLeft
                ),
                size: size,
                site: site
            )
        }
    }
}

private struct SparklineView: View {
    let spark: Spark
    let size: CGSize?
    let site: ChartSite
    /// How large it is where nothing says.
    private static let size = CGSize(width: 96, height: 32)
    @State private var holder = PlotHolder()

    var body: some View {
        let label = site.given.label
        Exported(site: site, picture: { ChartPicture(plot: spark.sheet(holder.size)) }) {
            GeometryReader { proxy in
                let _ = holder.size = proxy.size
                SheetView(sheet: spark.sheet(proxy.size))
            }
            .frame(idealWidth: Self.size.width, idealHeight: Self.size.height)
            .frame(width: size?.width, height: size?.height)
            .accessibilityElement()
            .accessibilityLabel(label ?? "")
            .accessibilityAddTraits(.isImage)
            .accessibilityHidden(label == nil)
        }
        .checkName("Sparkline", name: label)
        .pantrixTestTag(site.look.tag)
    }
}

/// What a sparkline draws.
struct Spark {
    let values: [Double?]
    let kind: PantrixSparklineKind
    let curve: PantrixChartCurve
    /// The values its height goes from and to, or nil where none of the values is known: it draws nothing then.
    let ends: ClosedRange<Double>?
    /// Whether an end of the box is given: what lies past it is cut off at the box's edge.
    let isCut: Bool
    let reference: Double?
    let marksLast: Bool
    let tint: Tint
    let look: ChartLook
    let isRightToLeft: Bool

    /// The values a sparkline's height goes from and to: those that are given, and else the least and the most of the
    /// values and of the reference line, with nought among them for bars, which stand from it.
    static func ends(
        _ values: [Double?],
        _ min: Double?,
        _ max: Double?,
        _ reference: Double?,
        fromNought: Bool
    ) -> ClosedRange<Double>? {
        precondition(
            [min, max, reference].allSatisfy { $0?.isFinite ?? true },
            "A sparkline's ends and its reference line are numbers"
        )
        if let min, let max {
            precondition(min < max, "A sparkline goes from its least up to its most: \(min) to \(max)")
        }
        let known = values.compactMap(\.self)
        guard !known.isEmpty else { return nil }
        let all = known + [reference, fromNought ? 0 : nil].compactMap(\.self)
        let (low, high) = (min ?? all.min() ?? 0, max ?? all.max() ?? 0)
        if low <= high, low < high || (min == nil && max == nil) { return low...high }
        // One end given, and every value at it or past it: the other end is anywhere past the one given.
        return max == nil ? low...(low + 1) : (high - 1)...high
    }

    func sheet(_ size: CGSize) -> Sheet {
        let sheet = Sheet(size: size)
        guard let ends, size.width > 0, size.height > 0 else { return sheet }
        if isCut { sheet.clipped(to: sheet.bounds) { draw(on: sheet, ends) } } else { draw(on: sheet, ends) }
        return sheet
    }

    /// How far down the box a value stands, so far in from its top and its foot: halfway up where the two ends are one.
    private func level(_ value: Double, _ ends: ClosedRange<Double>, _ size: CGSize, inset: CGFloat) -> CGFloat {
        let span = ends.upperBound - ends.lowerBound
        let up = span > 0 ? (value - ends.lowerBound) / span : 0.5
        return inset + max(size.height - inset * 2, 0) * (1 - up)
    }

    private func draw(on sheet: Sheet, _ ends: ClosedRange<Double>) {
        let size = sheet.size
        let (width, mark) = (look.lineWidth, look.markerSize)
        // A line keeps its width from the box's edges, and the mark of its last value half of its own.
        let inset = kind == .bar ? 0 : marksLast ? max(width, mark / 2) : width
        if let reference, let thick = look.style.markLineWidth, thick > 0 {
            let y = (level(reference, ends, size, inset: inset) - thick / 2).rounded() + thick / 2
            sheet.line(
                from: CGPoint(x: 0, y: y),
                to: CGPoint(x: size.width, y: y),
                look.tint(look.paint.label),
                width: thick,
                cap: .round,
                dash: PantrixChartDash.dashed.lengths(for: thick)
            )
        }
        guard kind != .bar else { return bars(on: sheet, ends) }
        let wide = max(size.width - inset * 2, 0)
        let points = values.enumerated().map { index, value -> CGPoint? in
            value.map { value in
                let along = values.count > 1 ? CGFloat(index) / CGFloat(values.count - 1) : 0.5
                let x = inset + wide * along
                return CGPoint(x: isRightToLeft ? size.width - x : x, y: level(value, ends, size, inset: inset))
            }
        }
        for run in stretches(of: points, connects: false) {
            // A value with none before it and none after it is a dot.
            if run.count == 1 {
                sheet.fill(.disc(run[0], radius: width), tint)
                continue
            }
            if kind == .area {
                let under = CGMutablePath()
                under.traceArea(run, curve, base: size.height)
                sheet.fill(under, tint.opacity(0.2))
            }
            let line = CGMutablePath()
            line.trace(run, curve)
            sheet.stroke(line, tint, width: width)
        }
        if marksLast, let last = points.last(where: { $0 != nil }) ?? nil {
            sheet.fill(.disc(last, radius: mark / 2), tint)
        }
    }

    /// A bar for each value in its share of the box's width: up from nought to a value over it and down from it to one
    /// under, and no bar past the box.
    private func bars(on sheet: Sheet, _ ends: ClosedRange<Double>) {
        // No values, or none but noughts: no bar has a height.
        guard ends.upperBound > ends.lowerBound else { return }
        let size = sheet.size
        func edge(_ value: Double) -> CGFloat {
            level(value, ends, size, inset: 0).clamped(to: 0...size.height)
        }
        let last = values.lastIndex { $0 != nil }
        for (index, value) in values.enumerated() {
            guard let value else { continue }
            let band = CGRect.band(index, of: values.count, in: size, gap: look.style.barGap ?? 0, isRightToLeft)
            let (nought, to) = (edge(0), edge(value))
            sheet.fill(
                CGRect(x: band.minX, y: min(nought, to), width: band.width, height: abs(nought - to)),
                marksLast && index != last ? tint.opacity(0.5) : tint
            )
        }
    }
}

extension CGRect {
    /// Where a band stands in a row, for what sets its values side by side with no axis under them: a tracker's blocks,
    /// a sparkline's bars. A band has an even share of the row's width, counted from where lines start. Half of the gap
    /// is taken in from each side of it, and the gap is no more than a quarter of that share, so that a row of very
    /// many keeps most of each.
    static func band(_ index: Int, of count: Int, in size: CGSize, gap: CGFloat, _ isRightToLeft: Bool) -> CGRect {
        let band = size.width / CGFloat(count)
        let between = min(gap, band / 4)
        let left = band * CGFloat(index) + between / 2
        let wide = band - between
        return CGRect(x: isRightToLeft ? size.width - left - wide : left, y: 0, width: wide, height: size.height)
    }
}
