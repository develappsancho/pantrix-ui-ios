import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What every chart that is pointed at part by part is given, whatever it shows.
struct ChartGiven {
    /// The name the chart is tagged and reported under, and what a part of it is called in its reports.
    let component: String
    let part: String
    var legend: PantrixChartLegend?
    var tooltip: PantrixChartTooltip?
    var zoom: PantrixChartZoom?
    var export: PantrixChartExport?
    var state: PantrixChartState?
    var label: String?
    var style: PantrixChartStyle?
    var colors: PantrixChartColors?
    var tagKey: String?
    var onSelect: ((PantrixChartPoint) -> Void)?
    var empty: (() -> AnyView)?
}

/// Where a chart stands: the theme and the language around it, what it is drawn with, and what is pointed at in it.
@MainActor
struct ChartSite {
    let given: ChartGiven
    let state: PantrixChartState
    let look: ChartLook
    let writing: Writing
    let strings: PantrixStrings
    let theme: PantrixThemeValues
    let environment: EnvironmentValues
    let report: ChartReport

    var isRightToLeft: Bool { environment.layoutDirection == .rightToLeft }

    var pointing: Pointing {
        Pointing(
            state: state,
            tooltip: given.tooltip,
            zoom: given.zoom,
            report: report,
            onSelect: given.onSelect
        )
    }

    /// What stands about the chart, with the names of its parts at its side.
    ///
    /// - Parameters:
    ///   - entries: The names.
    ///   - count: How many parts the chart was given: one alone has no legend unless the legend says so.
    func frame(entries: [LegendEntry], count: Int) -> MarksFrame {
        var frame = MarksFrame(export: given.export, empty: given.empty)
        guard let legend = given.legend, legend.always || count > 1 else { return frame }
        frame.legend = legend
        frame.side = AnyView(
            LegendView(entries: entries, legend: legend, look: look) { [state, report] key in
                state.toggle(key)
                report.toggled(key, isShown: !state.hidden.contains(key))
            }
        )
        frame.under = { width in
            .legend(entries, width: width, look, writing, isRightToLeft: isRightToLeft)
        }
        return frame
    }
}

/// Stands a chart where it is: works out what it is drawn with there, and keeps its state where it is given none.
struct ChartHost<Content: View>: View {
    let given: ChartGiven
    @ViewBuilder let content: (ChartSite) -> Content
    private var around = Surroundings()
    @State private var own = PantrixChartState()
    @Environment(\.self) private var environment

    init(_ given: ChartGiven, @ViewBuilder content: @escaping (ChartSite) -> Content) {
        self.given = given
        self.content = content
    }

    var body: some View {
        let theme = around.theme
        let tag = around.tag(given.component, given.tagKey)
        content(
            ChartSite(
                given: given,
                state: given.state ?? own,
                look: ChartLook(given.style, given.colors, tag: tag, around, environment),
                writing: Writing(
                    theme.typography.caption,
                    environment.dynamicTypeSize,
                    isRightToLeft: environment.layoutDirection == .rightToLeft
                ),
                strings: theme.strings,
                theme: theme,
                environment: environment,
                report: ChartReport(around: around, component: given.component, what: given.part, tag: tag)
            )
        )
    }
}
