import PantrixComponents
import PantrixFoundation
import SwiftUI

/// How a chart turns a value into a shade: the two ends of its scale, how many shades it has, and its colours. A
/// `PantrixHeatmap` shades its cells by one, and a `PantrixTreemap` given one its tiles.
///
/// ```swift
/// PantrixChartColorScale(min: 0, max: 100, steps: 5)
/// PantrixChartColorScale(color: .red, low: .yellow)
/// ```
///
/// A cell is drawn in `color`, the more of it the further its value is along the scale: a little of it for the least,
/// and all of it for the most. The colour lies on what the chart stands on, so that a scale reads in a light theme and
/// in a dark one. Given a `low` colour, the scale goes from it to `color` instead: the two are mixed in Oklab, where
/// each step along looks as large as the next, and the least is drawn in `low` itself. A value under `min` is drawn as
/// the least, and one over `max` as the most.
public struct PantrixChartColorScale: Hashable, Sendable {
    /// The value the lightest shade stands for. Left out, it is the least of the chart's values.
    public let min: Double?
    /// The value the full colour stands for. Left out, it is the largest of the chart's values.
    public let max: Double?
    /// How many shades the scale has: with five, the scale is cut into five even ranges and every value of a range has
    /// that range's shade. Nought, every value has a shade of its own.
    public let steps: Int
    /// The colour of the most. Left out, it is the first of the theme's chart colours.
    public let color: Color?
    /// The colour of the least. Left out, the least is a little of `color` on what the chart stands on.
    public let low: Color?
    /// Ranges of a colour and a name each, in place of the shades: on target, watch, breach. A value has the colour of
    /// the last band whose `from` it reaches, and of the first where it reaches none, and the legend writes each band's
    /// name by its colour. Given bands, the scale's other five values say nothing.
    public let bands: [PantrixChartColorBand]

    /// - Parameters:
    ///   - min: The value the lightest shade stands for, or nil for the least of the chart's values.
    ///   - max: The value the full colour stands for, or nil for the largest of the chart's values.
    ///   - steps: How many shades the scale has, or nought for a shade of its own for every value.
    ///   - color: The colour of the most, or nil for the theme's first.
    ///   - low: The colour of the least, or nil for a little of `color`.
    ///   - bands: Ranges of a colour and a name each, in place of the shades.
    public init(
        min: Double? = nil,
        max: Double? = nil,
        steps: Int = 0,
        color: Color? = nil,
        low: Color? = nil,
        bands: [PantrixChartColorBand] = []
    ) {
        precondition(steps >= 0, "A scale has no fewer shades than none: \(steps)")
        precondition([min, max].allSatisfy { $0?.isFinite ?? true }, "A scale ends at a number")
        if let min, let max { precondition(min < max, "A scale goes from its least up to its most: \(min) to \(max)") }
        precondition(
            zip(bands, bands.dropFirst()).allSatisfy { $0.from < $1.from },
            "A scale's bands go up from one to the next: \(bands.map(\.from))"
        )
        self.min = min
        self.max = max
        self.steps = steps
        self.color = color
        self.low = low
        self.bands = bands
    }
}

/// A range of a `PantrixChartColorScale` cut into bands: the values from `from` up to the next band's, in one colour,
/// called by one name in the legend. A band's colour is the caller's to choose for the light theme and the dark one, as
/// a project's state is drawn: on target in the success role, watch in the warning role, breach in the danger role.
///
/// ```swift
/// PantrixChartColorScale(bands: [
///     PantrixChartColorBand(from: 0, color: colors.success.container, name: "On target"),
///     PantrixChartColorBand(from: 0.95, color: colors.warning.container, name: "Watch")
/// ])
/// ```
public struct PantrixChartColorBand: Hashable, Sendable {
    /// The least value of the band.
    public let from: Double
    /// What a cell of the band is filled with.
    public let color: Color
    /// What the legend calls the band.
    public let name: String

    /// - Parameters:
    ///   - from: The least value of the band.
    ///   - color: What a cell of the band is filled with.
    ///   - name: What the legend calls the band.
    public init(from: Double, color: Color, name: String) {
        precondition(from.isFinite, "A band starts at a number: \(from)")
        self.from = from
        self.color = color
        self.name = name
    }
}
