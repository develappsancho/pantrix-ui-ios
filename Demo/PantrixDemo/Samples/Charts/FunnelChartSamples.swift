import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A chart that shows the stages of a way that fewer and fewer get through: the stages stand one under another, each as
/// wide as the number that reached it. It shows where the others were lost: of those who visited, those who signed up;
/// of those, the ones who tried; of those, the ones who paid.
///
/// - **Shape.** The largest stage is as wide as the chart; each stage narrows to the width of the one after it, and the
///   stages make one funnel. The last keeps its width. A stage larger than the one before it does not narrow but
///   widens: the chart draws what it is given. `shape: .bars` draws each stage as a bar as wide as its value;
///   `orientation: .horizontal` lays the stages side by side from where lines start, each as tall as its value.
///   `.steps` stands the bars on one edge of the chart: on its bottom side by side, and at the edge where lines start
///   when they go down.
/// - **Loss.** A funnel drawn as bars shows with `loss` (`PantrixFunnelLoss`) what each stage lost against the one
///   before it: a box as large as that stage behind the stage's bar, in the danger role's faint fill unless given, with
///   how many were lost in it where that fits: at the box's top over a standing bar. `format` writes the count its own
///   way, `countColor` and `countWeight` in a colour and a weight of its own. Of standing bars and the losses over them
///   only the free end is rounded, and they stand on a line in the axis' colour.
/// - **A stage's head and foot.** `stageHead` and `stageFoot` put a piece of the app's own at a stage's two ends,
///   outside the plot: over and under its column side by side, and before and after its row when the stages go down.
///   They are not in the exported file.
/// - **Words.** A stage's name and value are written in it; beside the value stands its share: of the first stage, of
///   the one before, or both (`rate`). A stage too narrow for its words has its name and value beside it, under it in a
///   horizontal funnel; where there is room for neither, only the name is left. `labels: nil` writes nothing.
/// - **The stage pointed at.** The stage that is tapped, or whose row an iPad's pointer is over, is ringed, and the
///   tooltip writes its name, its value and its share. With a keyboard attached the arrows go from stage to stage: up
///   and down, right and left in a horizontal funnel.
/// - **Colours.** Each stage takes one of the theme's chart colours, by its place; the `color` of a
///   `PantrixFunnelStage` gives a stage its own.
/// - **VoiceOver.** First the chart's `accessibilityLabel`, then each stage in its order: its name, its value and its
///   shares. A share of the first stage written alone is read bare; otherwise each share is read with what it is a
///   share of.
/// - **Export.** `export` puts a button over the chart: the chart is made, as it is on the screen and without the part
///   that is pointed at or its tooltip, into a PNG, an SVG or a PDF file and handed to the app.
/// - **Automation.** The chart is tagged `Funnel_<tagKey>`, and a stage `Funnel_<tagKey>.Stage_<number>`. A press on a
///   stage is reported as a `select` event with the stage's key.
enum FunnelChartSamples: DemoSamples {
    static let api = [
        "PantrixFunnelChart", "PantrixFunnelStage", "PantrixFunnelShape", "PantrixFunnelRate", "PantrixFunnelLoss",
        "PantrixChartDataLabels"
    ]

    static let examples = [
        DemoExample("From a visit to a payment") { FunnelChartPlainSample() },
        DemoExample("Shape and direction") { FunnelChartShapeSample() },
        DemoExample("Steps and their losses") { FunnelChartStepsSample() },
        DemoExample("Conversion rates") { FunnelChartRatesSample() },
        DemoExample("Values written short") { FunnelChartLabelsSample() },
        DemoExample("Pressing a stage") { FunnelChartPressSample() },
        DemoExample("A stage that widens") { FunnelChartWideningSample() },
        DemoExample("Your own colours") { FunnelChartOwnColorsSample() },
        DemoExample("Export") { FunnelChartExportedSample() }
    ]
}

extension PantrixFunnelStage {
    /// The four stages of a visit.
    fileprivate static var visitStages: [PantrixFunnelStage] {
        [
            PantrixFunnelStage("visits", String(localized: "Visits"), 3000),
            PantrixFunnelStage("signups", String(localized: "Sign-ups"), 1240),
            PantrixFunnelStage("trials", String(localized: "Trials"), 520),
            PantrixFunnelStage("paid", String(localized: "Paid"), 310)
        ]
    }
}

/// At its plainest: the stages, given in their order. Each stage has a key, a name and a value.
///
/// Tap a stage, or move an iPad's pointer over its row: the stage is ringed and the tooltip writes its value, with its
/// share of the first stage.
private struct FunnelChartPlainSample: View {
    var body: some View {
        PantrixFunnelChart(
            stages: PantrixFunnelStage.visitStages,
            accessibilityLabel: String(localized: "The stages a visit goes through until it comes to a payment"),
            tagKey: "plain"
        )
    }
}

/// The stages' shape and direction. "Bars" draws each stage as a bar as wide as its value (`shape: .bars`), and "Steps"
/// stands those bars on one edge of the chart (`.steps`); turn the switch: the stages stand side by side (`orientation:
/// .horizontal`), each as tall as its value. The arrow keys then go right and left.
private struct FunnelChartShapeSample: View {
    @State private var shape = PantrixFunnelShape.funnel
    @State private var isHorizontal = false

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: .funnel, label: String(localized: "Funnel"), tagKey: "funnel"),
                PantrixSegmentOption(value: .bars, label: String(localized: "Bars"), tagKey: "bars"),
                PantrixSegmentOption(value: .steps, label: String(localized: "Steps"), tagKey: "steps")
            ],
            selected: $shape,
            fullWidth: false,
            tagKey: "funnel_shape"
        )
        PantrixSwitchButton(checked: $isHorizontal, label: String(localized: "Horizontal"), tagKey: "funnel_horizontal")
        PantrixFunnelChart(
            stages: PantrixFunnelStage.visitStages,
            shape: shape,
            orientation: isHorizontal ? .horizontal : .vertical,
            accessibilityLabel: String(localized: "The stages a visit goes through until it comes to a payment"),
            tagKey: "shape"
        )
    }
}

/// A product's funnel is read so: the steps side by side, bars standing on the chart's bottom (`.steps`), each as tall
/// as the share of those who entered that reached it. `loss` puts what each step lost against the one before it over
/// its bar, as a faint box with a dashed edge, and writes how many dropped at the box's top where it fits: here short
/// and signed (`format`), in the danger's colour (`countColor`) and bold (`countWeight`). Only the top end of each
/// column is rounded, and all of them stand on a line in the axis' colour.
///
/// `stageHead` writes over each step's column how many reached it and their share, and `stageFoot` under it the step's
/// number and name: both take the chart's label colour and type, and either may choose its own colour. The chart makes
/// room for them.
private struct FunnelChartStepsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let stages = PantrixFunnelStage.visitStages
        let strings = theme.strings
        PantrixFunnelChart(
            stages: stages,
            shape: .steps,
            orientation: .horizontal,
            loss: PantrixFunnelLoss(
                dash: PantrixDividerDash(4, gap: 3),
                format: { "−\(strings.compact($0))" },
                countColor: theme.colors.danger.onContainer,
                countWeight: .bold
            ),
            labels: nil,
            accessibilityLabel: String(
                localized: "The steps a visit goes through on its way to a payment, and those who dropped at each"
            ),
            tagKey: "steps",
            stageHead: { stage in
                PantrixText(
                    "\(strings.decimal(stage.value)) · \(strings.percent(stage.value / stages[0].value))",
                    color: theme.colors.textPrimary
                )
            },
            stageFoot: { stage in
                PantrixText("\((stages.firstIndex(of: stage) ?? 0) + 1). \(stage.name)")
            }
        )
        .frame(height: 280)
    }
}

/// Conversion rates (`rate`). "Of the first" writes each stage's share of the first stage, "Of the previous" how many
/// of those who reached the stage before went on to this one, "Both" the two together. On the stage the shares stand
/// bare, two of them apart by a dot; the tooltip and VoiceOver say what each share is of.
private struct FunnelChartRatesSample: View {
    @State private var rate = PantrixFunnelRate.previous

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: .first, label: String(localized: "Of the first"), tagKey: "first"),
                PantrixSegmentOption(value: .previous, label: String(localized: "Of the previous"), tagKey: "previous"),
                PantrixSegmentOption(value: .both, label: String(localized: "Both"), tagKey: "both")
            ],
            selected: $rate,
            fullWidth: false,
            tagKey: "funnel_rate"
        )
        PantrixFunnelChart(
            stages: PantrixFunnelStage.visitStages,
            rate: rate,
            accessibilityLabel: String(localized: "The stages of a visit up to a payment, with conversion rates"),
            tagKey: "rates"
        )
    }
}

/// Large numbers are written short (the `format` of `PantrixChartDataLabels`): they leave room in the stages. Turn the
/// switch: the words go away (`labels: nil`) and the values stay in the tooltip and for VoiceOver alone.
private struct FunnelChartLabelsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isWritten = true

    var body: some View {
        PantrixSwitchButton(checked: $isWritten, label: String(localized: "Words"), tagKey: "funnel_labels")
        PantrixFunnelChart(
            stages: PantrixFunnelStage.campaignStages,
            labels: isWritten ? PantrixChartDataLabels(format: { theme.strings.compact($0) }) : nil,
            accessibilityLabel: String(localized: "The stages of a campaign, from being shown to a sale"),
            tagKey: "labels"
        )
    }
}

extension PantrixFunnelStage {
    /// The five stages of a campaign, in large numbers.
    fileprivate static var campaignStages: [PantrixFunnelStage] {
        [
            PantrixFunnelStage("shown", String(localized: "Shown"), 1_250_000),
            PantrixFunnelStage("clicks", String(localized: "Clicks"), 410_000),
            PantrixFunnelStage("carts", String(localized: "Carts"), 96_000),
            PantrixFunnelStage("orders", String(localized: "Orders"), 38_500),
            PantrixFunnelStage("repeat", String(localized: "Bought again"), 9_200)
        ]
    }
}

/// A press is handed the stage: its key is in its `series`, its name in its `name`, its value in its `value`, and what
/// the chart writes in its `text`. Press a stage: the card's "Last event" line writes what was pressed.
private struct FunnelChartPressSample: View {
    @Environment(\.exampleLog) private var log

    var body: some View {
        PantrixFunnelChart(
            stages: PantrixFunnelStage.visitStages,
            accessibilityLabel: String(localized: "The stages a visit goes through until it comes to a payment"),
            tagKey: "press",
            onSelect: { log("\($0.name): \($0.text)") }
        )
    }
}

/// A stage can be larger than the one before it: more people called than leads that came in. The chart changes neither
/// the order nor the number; that stage widens instead of narrowing, and its share goes over a hundred per cent.
///
/// The last stage is too narrow for its words, so its name and its value stand beside it.
private struct FunnelChartWideningSample: View {
    var body: some View {
        PantrixFunnelChart(
            stages: [
                PantrixFunnelStage("leads", String(localized: "Leads"), 800),
                PantrixFunnelStage("calls", String(localized: "Calls"), 950),
                PantrixFunnelStage("offers", String(localized: "Offers"), 300),
                PantrixFunnelStage("won", String(localized: "Sales"), 40)
            ],
            accessibilityLabel: String(localized: "From a lead to a sale: more calls than leads"),
            tagKey: "widening"
        )
    }
}

/// The stages' own colours: a role of the theme, lighter from stage to stage. Each `PantrixFunnelStage` carries its own
/// colour; a stage given none takes the chart colour of its place.
private struct FunnelChartOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let tone = theme.colors.primary.color
        PantrixFunnelChart(
            stages: zip(PantrixFunnelStage.visitStages, [1, 0.8, 0.6, 0.4]).map { stage, opacity in
                PantrixFunnelStage(stage.key, stage.name, stage.value, color: tone.opacity(opacity))
            },
            accessibilityLabel: String(
                localized: "The stages a visit goes through until it comes to a payment, in one colour"
            ),
            tagKey: "own_colors"
        )
    }
}

/// `export: PantrixChartExport(…)` puts an export button over the chart: press it and choose the kind (PNG, SVG or
/// PDF). The chart makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and
/// "Save the file" hands it over in the system's own window.
///
/// The file has the stages, their values and their rates.
private struct FunnelChartExportedSample: View {
    @State private var file: PantrixChartExportFile?

    var body: some View {
        PantrixFunnelChart(
            stages: PantrixFunnelStage.visitStages,
            export: PantrixChartExport(fileName: String(localized: "visit-to-payment")) { file = $0 },
            accessibilityLabel: String(localized: "The stages a visit goes through until it comes to a payment"),
            tagKey: "exported"
        )
        ExportedFile(file: file, tagKey: "exported")
    }
}
