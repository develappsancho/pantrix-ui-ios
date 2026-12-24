import Foundation
import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The run of a number in the room of a word: it stands beside the number it belongs to. It has no axes, no legend and
/// nothing to point at: it shows which way the number has gone, and a chart shows the rest.
///
/// - **Values.** The values are set out at even steps from the start of the line to its end. A line and an area are
///   drawn between the least and the most of the values: the run fills the height it has. Bars are drawn from nought.
/// - **Ends.** `min` is the value at the foot of the height and `max` the one at its top: several runs read on one
///   scale. A value past the ends is cut off at the box's edge. An end not given comes from the values and the
///   reference line.
/// - **Curve.** `curve` says how a line and an area go from one value to the next (`PantrixChartCurve`): straight,
///   rounded without going past the values, or in steps. Bars have no curve.
/// - **Last value.** `markLast: true` marks the last value: a dot on a line and an area, and on bars the last bar in
///   full colour and the others fainter. The last value is the last one that is a number.
/// - **Reference line.** `reference` draws a dashed line behind the values, in the colour charts write in: a target, or
///   where the run began.
/// - **Style.** `style` goes over the theme's sizes: the line's width (`lineWidth`), the gap between bars (`barGap`),
///   the last value's dot (`markerSize`) and the reference line's width (`markLineWidth`).
/// - **Kind.** `.line` is a line, `.area` a line faintly filled under it, `.bar` a bar for each value
///   (`PantrixSparklineKind`).
/// - **A missing value.** A value that is `nil`, or no number, is a gap in a line and an empty place among bars.
/// - **Size and colour.** It is 96 points wide and 32 points tall unless `size` says otherwise, and with `size: nil` as
///   large as the room it is given; it is drawn in `color`, or else in the theme's first chart colour.
/// - **Screen reader.** With an `accessibilityLabel` it is a picture of that name to VoiceOver; with none it is not
///   read at all: that suits a run beside a number that says the same.
/// - **Direction.** In a language read from right to left the first value stands at the right.
/// - **Export.** `export` puts a button over the run: the run is made, as it is on the screen, into a PNG, an SVG or a
///   PDF file and handed to the app.
/// - **Automation.** `Sparkline_<tagKey>`.
enum SparklineSamples: DemoSamples {
    static let api = ["PantrixSparkline", "PantrixSparklineKind"]

    static let examples = [
        DemoExample("Beside a number") { SparklinePlainSample() },
        DemoExample("Line, area, bars") { SparklineKindsSample() },
        DemoExample("Missing values and under nought") { SparklineGapsAndBelowZeroSample() },
        DemoExample("Your own size and colour") { SparklineOwnLookSample() },
        DemoExample("Curve, last value and target") { SparklineCurveAndTargetSample() },
        DemoExample("A shared scale and your own style") { SparklineSharedScaleSample() },
        DemoExample("Export") { SparklineExportedSample() }
    ]
}

/// The visits of twelve weeks: a number that rises with its ups and downs.
private enum WeeklyVisits {
    static let all: [Double] = [
        8200, 8650, 8400, 9100, 9800, 9300, 10_400, 10_100, 11_200, 11_800, 11_500, 12_480
    ]
}

/// At its plainest: beside a number, the run of that number over the last twelve weeks. Since the number and its name
/// are written beside it, the run has nothing more to say to VoiceOver: it is given no `accessibilityLabel`.
private struct SparklinePlainSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.lg) {
            VStack(alignment: .leading, spacing: 0) {
                PantrixText(String(localized: "Visits"), color: theme.colors.textSecondary)
                PantrixText(theme.strings.decimal(WeeklyVisits.all.last ?? 0), style: theme.typography.title)
            }
            PantrixSparkline(values: WeeklyVisits.all, tagKey: "plain")
        }
    }
}

/// The same values in three kinds: a line, a line filled under it, and bars. Bars start at nought; a line at the least
/// value.
private struct SparklineKindsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.lg) {
            PantrixSparkline(
                values: WeeklyVisits.all,
                accessibilityLabel: String(localized: "Visits, line"),
                tagKey: "line"
            )
            PantrixSparkline(
                values: WeeklyVisits.all,
                kind: .area,
                accessibilityLabel: String(localized: "Visits, area"),
                tagKey: "area"
            )
            PantrixSparkline(
                values: WeeklyVisits.all,
                kind: .bar,
                accessibilityLabel: String(localized: "Visits, bars"),
                tagKey: "bar"
            )
        }
    }
}

/// The weeks with no measure (`nil`) are a gap in the line; a single value with none before it and none after it is a
/// dot. The bars of values under nought go down from nought.
private struct SparklineGapsAndBelowZeroSample: View {
    /// A measure with three weeks missing: a gap in the middle, and at the end a value left by itself.
    private static let measure: [Double?] = [12, 15, 14, nil, nil, 18, 21, 19, nil, 24]
    /// The profit of eight months, two of them with a loss.
    private static let balance: [Double] = [64, 31, -12, -38, 22, 47, 58, 87]

    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.lg) {
            PantrixSparkline(
                values: Self.measure,
                accessibilityLabel: String(localized: "A measure with missing weeks"),
                tagKey: "gaps"
            )
            PantrixSparkline(
                values: Self.balance,
                kind: .bar,
                accessibilityLabel: String(localized: "Monthly profit and loss"),
                tagKey: "balance"
            )
        }
    }
}

/// `size` gives the size, `color` the colour: a rising run in the success colour, a falling one in the danger colour,
/// in a wider room.
private struct SparklineOwnLookSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.lg) {
            PantrixSparkline(
                values: WeeklyVisits.all,
                kind: .area,
                color: theme.colors.success.color,
                size: CGSize(width: 160, height: 48),
                accessibilityLabel: String(localized: "Rising visits"),
                tagKey: "up"
            )
            PantrixSparkline(
                values: WeeklyVisits.all.reversed(),
                kind: .area,
                color: theme.colors.danger.color,
                size: CGSize(width: 160, height: 48),
                accessibilityLabel: String(localized: "Falling visits"),
                tagKey: "down"
            )
        }
    }
}

/// `curve` says how the line goes from one value to the next: `.smooth` rounds it without going past the values,
/// `.stepAfter` holds each value until the next. `markLast: true` marks the last value with a dot; on bars the last bar
/// is drawn in full colour and the others fainter. `reference` draws a dashed line behind: here 20 degrees for the
/// temperature, and the daily target for the orders.
private struct SparklineCurveAndTargetSample: View {
    /// The temperature of a day, every two hours: cool in the morning, over twenty degrees in the afternoon.
    private static let temperatures = [12.5, 11.8, 13.2, 16.4, 19.8, 22.6, 24.1, 23.4, 21.0, 18.2, 16.9, 15.7]
    /// The orders of each day of a week, of which forty are the target.
    private static let orders: [Double] = [32, 45, 38, 51, 29, 47, 43]

    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.lg) {
            PantrixSparkline(
                values: Self.temperatures,
                curve: .smooth,
                reference: 20,
                markLast: true,
                accessibilityLabel: String(localized: "Today's temperature"),
                tagKey: "smooth"
            )
            PantrixSparkline(
                values: Self.temperatures,
                curve: .stepAfter,
                markLast: true,
                accessibilityLabel: String(localized: "Today's temperature, in steps"),
                tagKey: "steps"
            )
            PantrixSparkline(
                values: Self.orders,
                kind: .bar,
                reference: 40,
                markLast: true,
                accessibilityLabel: String(localized: "This week's orders"),
                tagKey: "orders"
            )
        }
    }
}

/// `min` and `max` give the ends of the height: two servers' processor use on one scale, from nought to a hundred. One
/// is barely working, the other is full; with no ends given each would stand on a scale of its own, and the two could
/// not be read against each other. The dashed line in both is the warning threshold at eighty per cent (`reference`).
/// `style` makes the line thicker and the last value's dot larger.
private struct SparklineSharedScaleSample: View {
    @Environment(\.pantrixTheme) private var theme

    private var servers: [ServerLoad] {
        [
            ServerLoad(
                key: "quiet",
                name: String(localized: "Server A"),
                use: [12, 18, 15, 22, 19, 14, 25, 21, 17, 23]
            ),
            ServerLoad(
                key: "busy",
                name: String(localized: "Server B"),
                use: [71, 78, 84, 80, 92, 88, 95, 99, 90, 86]
            )
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            ForEach(servers, id: \.key) { server in
                HStack(spacing: theme.spacing.md) {
                    PantrixText(server.name).frame(width: 80, alignment: .leading)
                    PantrixSparkline(
                        values: server.use,
                        min: 0,
                        max: 100,
                        reference: 80,
                        markLast: true,
                        size: CGSize(width: 160, height: 40),
                        accessibilityLabel: String(localized: "\(server.name), processor use"),
                        style: PantrixChartStyle(lineWidth: 3, markerSize: 10),
                        tagKey: server.key
                    )
                    PantrixText(theme.strings.percent((server.use.last ?? 0) / 100))
                }
            }
        }
    }
}

/// A server and how much of its processor was in use, in hundredths.
private struct ServerLoad {
    let key: String
    let name: String
    let use: [Double]
}

/// `export: PantrixChartExport(…)` puts an export button over the run: press it and choose the kind (PNG, SVG or PDF).
/// The run makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and "Save the
/// file" hands it over in the system's own window.
///
/// A small line is exported too: the button stands over the line, and the file is the line alone.
private struct SparklineExportedSample: View {
    @State private var file: PantrixChartExportFile?

    var body: some View {
        PantrixSparkline(
            values: WeeklyVisits.all,
            export: PantrixChartExport(fileName: String(localized: "visits")) { file = $0 },
            accessibilityLabel: String(localized: "Visits of the last twelve weeks"),
            tagKey: "exported"
        )
        ExportedFile(file: file, tagKey: "exported")
    }
}
