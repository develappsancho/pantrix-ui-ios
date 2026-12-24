import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A chart that shows how an amount comes about, step by step: each bar starts where the one before it ended, and goes
/// up by what the row adds and down by what it takes away. It is for a period's cash flow, the items of a budget, what
/// comes into a stock and goes out of it.
///
/// It is the short way of writing a `PantrixChart` with a single `PantrixWaterfallSeries`. The axes, the tooltip, the
/// state, the keyboard and VoiceOver are as told on the "Chart" page.
///
/// - **Steps.** A row's value is the amount it adds; below zero, what it takes away. A step that adds is drawn in the
///   chart's `rising` colour and one that takes away in its `falling` colour: the theme's `success` and `danger`
///   colours, unless `colors` says otherwise.
/// - **Totals.** A row that `total` says is a total stands on zero and shows what the steps before it come to; its own
///   value is not asked for. A total with a value of its own is where the count starts again: like the opening amount
///   before the first step. Totals are drawn in the series' own colour (`color`).
/// - **Connecting lines.** A thin line goes from the end of each bar to where the next begins (`connectors`).
/// - **Zero.** The value axis takes zero in: the totals stand on it.
/// - **Tooltip and VoiceOver.** A step is written as what it adds, with its sign ("+310"); a total as what it comes to.
///   A press is handed the step as the point's `value` and the level the step starts from as its `from`.
/// - **Value labels.** `labels` writes what each bar stands for at its end: over one that goes up, under one that goes
///   down.
/// - **Horizontal.** `orientation: .horizontal` sets the items down the side of the chart; each bar starts where the
///   one above it ended, and one that adds goes right, one that takes away left (the other way about in a language read
///   from the right). The values are written under the chart.
/// - **Automation.** The chart is tagged as the `PantrixChart` it is: `Chart_<tagKey>`. Its one series has the key
///   `steps`.
enum WaterfallChartSamples: DemoSamples {
    static let api = [
        "PantrixWaterfallChart", "PantrixWaterfallSeries", "PantrixChartOrientation", "PantrixChartColors"
    ]

    static let examples = [
        DemoExample("From opening to closing") { WaterfallChartPlainSample() },
        DemoExample("Subtotals") { WaterfallChartSubtotalsSample() },
        DemoExample("The values at the ends of the bars") { WaterfallChartLabelsSample() },
        DemoExample("Horizontal") { WaterfallChartHorizontalSample() },
        DemoExample("Your own colours") { WaterfallChartOwnColorsSample() },
        DemoExample("Pressing a step") { WaterfallChartPressSample() },
        DemoExample("The long form") { WaterfallChartAsSeriesSample() }
    ]
}

/// A move of cash: its name, its amount in thousands of lira, and whether it is a total.
private struct CashMove {
    let name: String
    var amount: Double?
    var isTotal = false

    /// A quarter: the opening amount, two incomes, three expenses and the closing.
    static var quarter: [CashMove] {
        [
            CashMove(name: String(localized: "Opening"), amount: 420, isTotal: true),
            CashMove(name: String(localized: "Sales"), amount: 310),
            CashMove(name: String(localized: "Services"), amount: 120),
            CashMove(name: String(localized: "Salaries"), amount: -260),
            CashMove(name: String(localized: "Rent"), amount: -90),
            CashMove(name: String(localized: "Tax"), amount: -70),
            CashMove(name: String(localized: "Closing"), isTotal: true)
        ]
    }

    /// Half a year: each month's net change, and a subtotal at the end of each quarter.
    static var halfYear: [CashMove] {
        [
            CashMove(name: String(localized: "Jan"), amount: 180),
            CashMove(name: String(localized: "Feb"), amount: -60),
            CashMove(name: String(localized: "Mar"), amount: 140),
            CashMove(name: String(localized: "Q1"), isTotal: true),
            CashMove(name: String(localized: "Apr"), amount: -110),
            CashMove(name: String(localized: "May"), amount: 90),
            CashMove(name: String(localized: "Jun"), amount: 210),
            CashMove(name: String(localized: "Q2"), isTotal: true)
        ]
    }
}

/// A quarter's cash flow: the opening amount, income, expenses and the closing. The opening is a total with a value of
/// its own: the count starts from it. The closing has no value: it shows what the steps come to.
///
/// Move the pointer over a bar, or touch the bar: the tooltip writes the step with its sign. The thin lines between the
/// bars show that each step starts where the one before it ended.
private struct WaterfallChartPlainSample: View {
    var body: some View {
        PantrixWaterfallChart(
            data: CashMove.quarter,
            x: { $0.name },
            y: { $0.amount },
            name: String(localized: "Cash (thousand TL)"),
            total: { $0.isTotal },
            accessibilityLabel: String(localized: "A quarter's cash flow, from opening to closing"),
            tagKey: "plain"
        )
    }
}

/// Subtotals along the way: at the end of each quarter, what has been reached so far. A subtotal stands on zero, and
/// the count goes on after it from where it was.
private struct WaterfallChartSubtotalsSample: View {
    var body: some View {
        PantrixWaterfallChart(
            data: CashMove.halfYear,
            x: { $0.name },
            y: { $0.amount },
            name: String(localized: "Cash (thousand TL)"),
            total: { $0.isTotal },
            accessibilityLabel: String(
                localized: "Monthly change in cash over half a year, with a subtotal at the end of each quarter"
            ),
            tagKey: "subtotals"
        )
    }
}

/// What each bar stands for is written at its end (`labels`): over a step that adds and under a step that takes away,
/// with its sign; over a total, as it is.
///
/// A label that has no room is left out; the value stays in the tooltip and for VoiceOver.
private struct WaterfallChartLabelsSample: View {
    var body: some View {
        PantrixWaterfallChart(
            data: CashMove.quarter,
            x: { $0.name },
            y: { $0.amount },
            name: String(localized: "Cash (thousand TL)"),
            total: { $0.isTotal },
            labels: PantrixChartDataLabels(),
            accessibilityLabel: String(localized: "A quarter's cash flow, with its values"),
            tagKey: "labels"
        )
    }
}

/// The same quarter, horizontal (`orientation: .horizontal`): the items are set down the side of the chart, and each
/// bar starts where the one above it ended. Where the items have long names, or are many, a horizontal waterfall is
/// easier to read.
private struct WaterfallChartHorizontalSample: View {
    var body: some View {
        PantrixWaterfallChart(
            data: CashMove.quarter,
            x: { $0.name },
            y: { $0.amount },
            name: String(localized: "Cash (thousand TL)"),
            total: { $0.isTotal },
            orientation: .horizontal,
            labels: PantrixChartDataLabels(),
            accessibilityLabel: String(localized: "A quarter's cash flow, in horizontal bars"),
            tagKey: "horizontal_steps"
        )
    }
}

/// The two colours of the steps come from the chart's colours (`PantrixChartColors(rising:falling:)`), and the totals'
/// colour from the series itself (`color`). Turn the switch: the lines between the bars go away (`connectors`).
///
/// Colour should not carry the meaning alone: which way a step goes is also read from where its bar starts and ends,
/// and from the sign of its value.
private struct WaterfallChartOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var hasConnectors = true

    var body: some View {
        let colors = theme.colors
        PantrixSwitchButton(
            checked: $hasConnectors,
            label: String(localized: "Connecting lines"),
            tagKey: "waterfall_connectors"
        )
        PantrixWaterfallChart(
            data: CashMove.quarter,
            x: { $0.name },
            y: { $0.amount },
            name: String(localized: "Cash (thousand TL)"),
            total: { $0.isTotal },
            connectors: hasConnectors,
            color: colors.neutral.color,
            accessibilityLabel: String(localized: "A quarter's cash flow, in its own colours"),
            colors: PantrixChartColors(rising: colors.info.color, falling: colors.warning.color),
            tagKey: "own_colors"
        )
    }
}

/// A press is handed the step and the level it starts from: the point's `value` is what the step adds and its `from`
/// the level the step starts from; the two together are what is reached after the step. A total has no `from`. Press a
/// bar: the card's "Last event" line says what was pressed.
private struct WaterfallChartPressSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log

    var body: some View {
        let strings = theme.strings
        PantrixWaterfallChart(
            data: CashMove.quarter,
            x: { $0.name },
            y: { $0.amount },
            name: String(localized: "Cash (thousand TL)"),
            total: { $0.isTotal },
            accessibilityLabel: String(localized: "A quarter's cash flow"),
            tagKey: "press",
            onSelect: { point in
                if let start = point.from {
                    let reached = strings.decimal(start + point.value)
                    log(String(localized: "\(point.label): \(point.text), then \(reached)"))
                } else {
                    log(String(localized: "\(point.label): total \(point.text)"))
                }
            }
        )
    }
}

/// The chart the short form stands for: a `PantrixChart` with one `PantrixWaterfallSeries`. In the long form the series
/// carries its key and its name itself; `orientation` is the same in both. A screen that wants the waterfall together
/// with other series writes it this way. A line marks the closing target (`marks`).
private struct WaterfallChartAsSeriesSample: View {
    var body: some View {
        PantrixChart(
            series: [
                PantrixWaterfallSeries(
                    key: "cash",
                    name: String(localized: "Cash (thousand TL)"),
                    data: CashMove.quarter,
                    x: { $0.name },
                    y: { $0.amount },
                    total: { $0.isTotal }
                )
            ],
            marks: [.line(y: 500, label: String(localized: "Target"))],
            orientation: .horizontal,
            accessibilityLabel: String(
                localized: "A quarter's cash flow and the closing target, in horizontal bars"
            ),
            tagKey: "as_series"
        )
    }
}
