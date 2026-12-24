import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A gauge: one reading on a scale, as how far round an arc it reaches. A speed, a load, a share of a quota: a value
/// that is read against the least and the most it can be.
///
/// The scale runs clockwise round three quarters of a turn, from `min` at the lower left to `max` at the lower right,
/// with both written under its ends. The `value` fills the arc from where the scale begins up to itself, and is written
/// in the middle of the gauge; a value past an end of the scale stands at that end, and is written as it is.
///
/// ```swift
/// PantrixGauge(
///     value: 72,
///     segments: [
///         PantrixGaugeSegment(upTo: 60, name: "Normal"), PantrixGaugeSegment(upTo: 85, name: "High"),
///         PantrixGaugeSegment(upTo: 100, name: "Critical")
///     ],
///     format: { "\(Int($0))%" },
///     accessibilityLabel: "Processor load",
///     tagKey: "load"
/// )
/// .frame(height: 180)
/// ```
///
/// `segments` give stretches of the scale a colour and a name. The arc is then drawn in the colour of the segment the
/// value has reached, over the segments themselves in a faint shade of their own colours. With `needle` a hand points
/// at the value from the middle of the gauge, as on a dial, and the value is written under it, between the arc's two
/// ends. A gauge with a needle and segments shows the segments in their full colours and no filled arc: the hand is
/// read against them.
///
/// To a screen reader the gauge is one thing: its `accessibilityLabel`, then the value as it is written, and the name
/// of the segment it is in where the segment has one.
///
/// The gauge fills the room it is given, and in a page that scrolls is as tall as the chart's style says; the arc is
/// the largest that has room in that, in the middle of it. A change of the value moves the arc and the hand to it,
/// unless the system asks for less motion. The scale runs the same way in a language read from the right: a dial is no
/// line of text.
public struct PantrixGauge: View {
    private let value: Double?
    private let min: Double
    private let max: Double
    private let segments: [PantrixGaugeSegment]
    private let needle: Bool
    private let format: ((Double) -> String)?
    private let given: ChartGiven
    private let center: (() -> AnyView)?

    /// - Parameters:
    ///   - value: The reading. Nil, and what is no number, is no reading: the gauge shows its scale and nothing on it.
    ///   - min: Where the scale begins.
    ///   - max: Where the scale ends: more than `min`.
    ///   - segments: The stretches of the scale that have a colour and a name, in the order they lie along it. None,
    ///     and the arc is drawn in the first of the chart's colours.
    ///   - needle: Whether a hand points at the value.
    ///   - format: How a value is written: the reading, and the two ends of the scale. Left out, they are written as
    ///     numbers in the theme's language.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button. What stands
    ///     in the `center` is not in the file; the reading the gauge writes there of itself is.
    ///   - accessibilityLabel: What the gauge measures, in a few words, for a screen reader.
    ///   - style: This gauge's own changes to the theme's `PantrixChartStyle`.
    ///   - colors: This gauge's own colours, in place of the theme's.
    ///   - tagKey: The gauge's automation key: the gauge is `Gauge_<tagKey>`.
    ///   - center: What stands in the gauge in place of the reading as it is written: the reading with a unit under it,
    ///     an icon. It has the room the arc leaves in its middle, or the room between the arc's two ends where the
    ///     gauge has a needle.
    public init<Center: View>(
        value: Double?,
        min: Double = 0,
        max: Double = 100,
        segments: [PantrixGaugeSegment] = [],
        needle: Bool = false,
        format: ((Double) -> String)? = nil,
        export: PantrixChartExport? = nil,
        accessibilityLabel: String? = nil,
        style: PantrixChartStyle? = nil,
        colors: PantrixChartColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder center: @escaping () -> Center = { EmptyView() }
    ) {
        self.value = value
        self.min = min
        self.max = max
        self.segments = segments
        self.needle = needle
        self.format = format
        given = ChartGiven(
            component: "Gauge",
            part: "segment",
            export: export,
            label: accessibilityLabel,
            style: style,
            colors: colors,
            tagKey: tagKey
        )
        self.center = slot(center)
    }

    public var body: some View {
        ChartHost(given) { site in
            GaugeView(
                reading: GaugeReading(value, from: min, to: max, segments) { value in
                    format?(value) ?? site.strings.decimal(value)
                },
                hasNeedle: needle,
                site: site,
                center: center
            )
        }
    }
}

private struct GaugeView: View {
    let reading: GaugeReading
    let hasNeedle: Bool
    let site: ChartSite
    let center: (() -> AnyView)?
    @State private var holder = PlotHolder()
    @State private var shown = 0.0

    var body: some View {
        let (look, motion) = (site.look, site.theme.motion)
        ChartFrame(style: look.style, legend: nil) {
            if let export = site.given.export {
                ExportButton(export: export, look: look, report: site.report, picture: picture).chartSlot(.tools)
            }
            GeometryReader { proxy in
                let geometry = geometry(proxy.size)
                let _ = holder.size = proxy.size
                Arc(shown: motion.reduceMotion ? reading.share : shown) { shown in
                    let sheet = Sheet(size: proxy.size)
                    sheet.gauge(reading, geometry, shown: shown, hasNeedle: hasNeedle, look, site.writing)
                    return SheetView(sheet: sheet)
                }
                middle(geometry)
            }
            .chartSlot(.plot)
        }
        .onAppear { withAnimation(motion.animation(motion.slow, motion.emphasizedEasing)) { shown = reading.share } }
        .onChange(of: reading.share) {
            withAnimation(motion.animation(motion.slow, motion.emphasizedEasing)) { shown = reading.share }
        }
        .accessibilityElement(children: site.given.export == nil ? .ignore : .contain)
        .accessibilityLabel(reading.said(site.given.label, site.strings))
        .accessibilityAddTraits(.isImage)
        .checkContrast("Gauge") { look.pairs }
        .pantrixTestTag(look.tag)
    }

    /// How much is kept free under the arc's ends: a line of the chart's writing and half a gap over it.
    private var under: CGFloat {
        site.writing.size(reading.ends.first).height + (site.look.style.labelGap ?? 0) / 2
    }

    private func geometry(_ size: CGSize) -> GaugeGeometry {
        GaugeGeometry(size: size, width: site.look.style.gaugeWidth ?? 0, under: under)
    }

    /// What stands in the arc's middle, in the largest square its inner circle holds; or under a needle, about the
    /// level of the arc's two ends and between them, where the hand comes nowhere near.
    @ViewBuilder
    private func middle(_ geometry: GaugeGeometry) -> some View {
        let square = geometry.inner * 2.0.squareRoot()
        Group {
            if let center {
                center()
            } else if let text = reading.text {
                PantrixText(text, style: site.theme.typography.title, maxLines: 1)
            }
        }
        .frame(maxWidth: hasNeedle ? geometry.inner * 1.2 : square, maxHeight: hasNeedle ? under * 2 : square)
        .position(x: geometry.center.x, y: hasNeedle ? geometry.foot : geometry.center.y)
        // What the gauge says of itself says the reading: these words are for the eye.
        .accessibilityHidden(center == nil)
    }

    /// The gauge as its file has it: its reading where it has arrived, and written in its middle where the gauge writes
    /// it.
    private func picture() -> ChartPicture? {
        let sheet = Sheet(size: holder.size)
        let geometry = geometry(sheet.size)
        sheet.gauge(reading, geometry, shown: reading.share, hasNeedle: hasNeedle, site.look, site.writing)
        if center == nil, let text = reading.text {
            let title = site.theme.typography.title
            let words = Writing(
                title,
                site.environment.dynamicTypeSize,
                isRightToLeft: site.isRightToLeft
            ).words(text)
            let level = hasNeedle ? geometry.foot : geometry.center.y
            sheet.write(
                words,
                at: CGPoint(
                    x: (geometry.center.x - words.size.width / 2).rounded(),
                    y: (level - words.size.height / 2).rounded()
                ),
                site.look.tint(
                    title.color ?? site.environment.pantrixContentColor ?? site.theme.colors.textPrimary
                )
            )
        }
        return ChartPicture(plot: sheet)
    }
}

/// Draws a gauge as its reading goes to where it is.
private struct Arc<Content: View>: View, Animatable {
    var shown: Double
    let content: (Double) -> Content

    nonisolated var animatableData: Double {
        get { shown }
        set { shown = newValue }
    }

    var body: some View { content(shown) }
}
