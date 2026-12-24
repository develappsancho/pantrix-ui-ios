import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Bars whose months are pressed, pointed at and gone through by the keys.
struct ChartScene: View {
    private let months = ["Jan", "Feb", "Mar", "Apr"]
    @State private var state = PantrixChartState()
    @State private var pressed: [String] = []

    private var pointed: String { state.selection.map { "\($0.x)" } ?? "nothing" }

    var body: some View {
        SceneFrame("at \(pointed), pressed \(pressed.joined(separator: " "))") {
            PantrixBarChart(
                data: Array(months.enumerated()),
                x: { $0.element },
                values: [PantrixChartValue("visits", "Visits") { Double($0.offset + 1) }],
                state: state,
                tagKey: "months",
                onSelect: { pressed.append($0.label) }
            )
            .frame(height: 320)
        }
    }
}

/// A line that is looked at closer: with two fingers, a wheel, the keys, a drag and the navigator under it.
struct CloserScene: View {
    @State private var state = PantrixChartState()

    var body: some View {
        let window = state.window
        SceneFrame("\(Int((window.lowerBound * 100).rounded()))-\(Int((window.upperBound * 100).rounded()))") {
            PantrixLineChart(
                data: Array(0..<200),
                x: { $0 },
                values: [PantrixChartValue("load", "Load") { Double($0 % 17) }],
                zoom: PantrixChartZoom(navigator: true),
                state: state,
                tagKey: "load"
            )
            .frame(height: 360)
            PantrixButton("The middle", tagKey: "middle") { state.zoom(to: 0.4...0.6) }
        }
    }
}
