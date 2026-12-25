import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A funnel: the stages of something that fewer and fewer get through, one under another, each as wide as the number
/// that reached it. It shows where the others were lost: the visitors who signed up, the sign-ups who tried, the trials
/// who paid.
///
/// The chart is given its `stages`, in the order they follow one another. The largest is as wide as the chart, and each
/// narrows down to the width of the one after it, so that the stages make one funnel; the last keeps its width. A stage
/// that is larger than the one before it widens instead: the funnel draws what it is given. Drawn as `bars`, each stage
/// is a bar as wide as it counts for, and drawn as `steps` each bar stands on the chart's edge. A funnel whose
/// `orientation` is horizontal lays its stages side by side from where lines start, each as tall as it counts for.
/// Drawn as bars, a funnel given a `loss` shows what each stage lost against the one before it.
///
/// ```swift
/// PantrixFunnelChart(
///     stages: [
///         PantrixFunnelStage("visits", "Visits", 3000), PantrixFunnelStage("signups", "Sign-ups", 1240),
///         PantrixFunnelStage("paid", "Paid", 310)
///     ],
///     accessibilityLabel: "From a visit to a payment",
///     tagKey: "sales"
/// )
/// .frame(height: 220)
/// ```
///
/// `stageHead` and `stageFoot` put what the caller has of a stage at its two ends, outside the chart's plot: over and
/// under its column where the stages stand side by side, as a step's reach over it and its number and name under it,
/// and before and after its row where they go down. The plot gives them the room they ask for. They are not in the
/// chart's file, and a screen reader reads them where they stand, before and after the stages.
///
/// A stage has its name and its value written in it, the value with its shares after it as `rate` says, in the one of
/// black and white that reads better on its colour. A stage too small for them has them beside it, or under it in a
/// horizontal funnel; where they have room in none of these places its name is written by itself, and a stage with no
/// room for that has nothing. The `tooltip` and a screen reader always have both.
///
/// A pointer over a stage's row points at it; a finger does by a tap, and a tap on the stage it points at lets go of
/// it. With the keyboard the chart is one stop: the arrows go from stage to stage, up and down, or right and left in a
/// horizontal funnel; Home and End go to the first and the last, and Escape lets go. The stage is ringed. A press,
/// Return or the space bar on it calls `onSelect`.
///
/// To a screen reader the chart is its `accessibilityLabel`, then each stage with its name, its value and its shares,
/// in their order. The chart fills the room it is given, and in a page that scrolls is as tall as the chart's style
/// says.
public struct PantrixFunnelChart: View {
    private let stages: [PantrixFunnelStage]
    private let shape: PantrixFunnelShape
    private let orientation: Axis
    private let rate: PantrixFunnelRate
    private let loss: PantrixFunnelLoss?
    private let labels: PantrixChartDataLabels?
    private let given: ChartGiven
    private let stageHead: ((PantrixFunnelStage) -> AnyView)?
    private let stageFoot: ((PantrixFunnelStage) -> AnyView)?

    /// - Parameters:
    ///   - stages: The stages, in the order they follow one another. Their keys tell them apart.
    ///   - shape: How the stages are drawn: as one funnel, or as bars.
    ///   - orientation: Which way the stages follow one another: down the chart, one under another, or across it, side
    ///     by side from where lines start.
    ///   - rate: Which shares a stage's value is written with: of the first stage, of the stage before it, or both. At
    ///     a stage they stand in brackets after the value; to a tooltip and a screen reader one of the stage before it,
    ///     and each of two, says which it is.
    ///   - loss: How a funnel drawn as bars shows what each stage lost against the one before it, or nil for nothing.
    ///   - labels: What is written at the stages: each stage's name and its value, written as `format` says or in the
    ///     theme's language where it says nothing, with its shares. Nil writes nothing at them.
    ///   - tooltip: What is shown for the stage that is pointed at: its name and its value with its shares. With both
    ///     shares each has a row of its own under the stage's, which a tooltip of the caller's own is handed as a point
    ///     of the stage named by the share, with the share as its value and no text. `shared` and `crosshair` are not
    ///     read. Nil shows none.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button.
    ///   - state: What the reader points at: the chart's own where none is given. A stage is pointed at by a selection
    ///     whose `x` is its key.
    ///   - accessibilityLabel: What the chart shows, in a few words, for a screen reader. Left out, the chart is
    ///     announced by the names of its stages.
    ///   - style: This chart's own changes to the theme's `PantrixChartStyle`. Two stages are a `sliceGap` apart.
    ///   - colors: This chart's own colours, in place of the theme's.
    ///   - tagKey: The chart's automation key: the chart is `Funnel_<tagKey>`, and inside it are its stages together
    ///     `Plot`, a stage `Stage_<number>`, counted from one, and the tooltip `Tooltip`.
    ///   - onSelect: Called with the stage that is pressed: its key is its `series` and its `x`, its name its `name`
    ///     and its `label`, and its `text` its value with its shares after it.
    ///   - stageHead: What stands at a stage's start, outside the plot: over its column where the stages stand side by
    ///     side, and before its row, in its middle, where they go down.
    ///   - stageFoot: What stands at a stage's end, outside the plot: under its column, or after its row.
    ///   - empty: What the chart shows while it has no value to draw, in the place of the theme's words for it.
    public init<Head: View, Foot: View, Empty: View>(
        stages: [PantrixFunnelStage],
        shape: PantrixFunnelShape = .funnel,
        orientation: Axis = .vertical,
        rate: PantrixFunnelRate = .first,
        loss: PantrixFunnelLoss? = nil,
        labels: PantrixChartDataLabels? = PantrixChartDataLabels(),
        tooltip: PantrixChartTooltip? = PantrixChartTooltip(),
        export: PantrixChartExport? = nil,
        state: PantrixChartState? = nil,
        accessibilityLabel: String? = nil,
        style: PantrixChartStyle? = nil,
        colors: PantrixChartColors? = nil,
        tagKey: String? = nil,
        onSelect: ((PantrixChartPoint) -> Void)? = nil,
        @ViewBuilder stageHead: @escaping (_ stage: PantrixFunnelStage) -> Head = emptySlot,
        @ViewBuilder stageFoot: @escaping (_ stage: PantrixFunnelStage) -> Foot = emptySlot,
        @ViewBuilder empty: @escaping () -> Empty = { EmptyView() }
    ) {
        self.stages = stages
        self.shape = shape
        self.orientation = orientation
        self.rate = rate
        self.loss = loss
        self.labels = labels
        given = ChartGiven(
            component: "Funnel",
            part: "stage",
            tooltip: tooltip,
            export: export,
            state: state,
            label: accessibilityLabel,
            style: style,
            colors: colors,
            tagKey: tagKey,
            onSelect: onSelect,
            empty: slot(empty)
        )
        self.stageHead = Head.self == EmptyView.self ? nil : { AnyView(stageHead($0)) }
        self.stageFoot = Foot.self == EmptyView.self ? nil : { AnyView(stageFoot($0)) }
    }

    public var body: some View {
        ChartHost(given) { site in
            let parts = FunnelParts(
                stages,
                site.look,
                site.strings,
                format: given.tooltip?.format,
                labels: labels,
                rate: rate,
                shape: shape,
                isTurned: orientation == .horizontal,
                loss: loss,
                danger: site.theme.colors.danger
            )
            site.tiles(parts, label: site.strings.saidOfChart(stages.map(\.name)), frame: frame(site))
        }
    }

    private func frame(_ site: ChartSite) -> MarksFrame {
        var frame = MarksFrame(export: given.export, empty: given.empty)
        guard stageHead != nil || stageFoot != nil else { return frame }
        frame.around = { plot in
            AnyView(
                StageEnds(
                    stages: stages,
                    isTurned: orientation == .horizontal,
                    gap: site.look.style.sliceGap ?? 0,
                    labelGap: site.look.style.labelGap ?? 0,
                    head: stageHead,
                    foot: stageFoot,
                    ink: site.look.paint.label,
                    plot: plot
                )
            )
        }
        return frame
    }
}
