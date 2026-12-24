import Foundation
import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One value on a scale: it is read by how much of an arc it fills. A speed, a load, the used share of a quota: a
/// measure read against its least and its most.
///
/// The scale turns clockwise along three quarters of a turn: `min` at the lower left, `max` at the lower right; both
/// are written under the ends. The value fills the arc from where the scale begins up to itself, and is written in the
/// middle of the gauge.
///
/// - **Scale.** `min` and `max` are the ends of the scale, nought and a hundred where they are not given. A value past
///   an end stands at that end and is written as it is. A gauge with no value (`nil`) shows only its scale.
/// - **Ranges.** `segments` gives parts of the scale a colour and a name: the range that is fine, the range that is too
///   much. Each `PantrixGaugeSegment` says where it ends (`upTo`); the first begins where the scale does, the others
///   where the one before ends. The arc fills in the colour of the range the value has reached; the ranges themselves
///   stay under it in their faint colours.
/// - **Needle.** With `needle` a hand reaches from the middle to the value, and the value is written under it. In a
///   gauge with both a needle and ranges the ranges are drawn in their full colours and the arc is not filled: the hand
///   is read against them.
/// - **Writing.** `format` says how the value and the two ends of the scale are written; left out, they are written as
///   numbers in the theme's language. `center` puts your own content in place of the value's writing.
/// - **Screen reader.** To VoiceOver the gauge is one thing: its `accessibilityLabel`, then the value as it is written
///   and, where it has one, the name of the range it is in.
/// - **Size and motion.** The gauge fills the room it is given, and in a page that scrolls is as tall as the chart's
///   style says; the arc is the largest that fits there. When the value changes the arc and the hand go to the new
///   value; where the system asks for reduced motion they do not go, they are there.
/// - **Direction.** The scale turns the same way in a language read from right to left too.
/// - **Export.** `export` puts a button over the gauge: the gauge is made, with the value it has reached, into a PNG,
///   an SVG or a PDF file and handed to the app.
/// - **Automation.** `Gauge_<tagKey>`.
enum GaugeSamples: DemoSamples {
    static let api = ["PantrixGauge", "PantrixGaugeSegment", "PantrixChartStyle", "PantrixChartColors"]

    static let examples = [
        DemoExample("A value on a scale") { GaugePlainSample() },
        DemoExample("Ranges") { GaugeSegmentsSample() },
        DemoExample("A needle") { GaugeNeedleSample() },
        DemoExample("A scale that does not start at nought") { GaugeBelowZeroSample() },
        DemoExample("Your own content in the middle") { GaugeOwnCenterSample() },
        DemoExample("Your own sizes") { GaugeOwnLookSample() },
        DemoExample("Export") { GaugeExportedSample() }
    ]
}

/// At its plainest: a value and the end of the scale. Thirty-two gigabytes of a storage of fifty are used; `format`
/// writes the value and the two ends of the scale with their unit.
private struct GaugePlainSample: View {
    var body: some View {
        PantrixGauge(
            value: 32,
            max: 50,
            format: { "\(Int($0)) GB" },
            accessibilityLabel: String(localized: "Storage used"),
            tagKey: "plain"
        )
    }
}

/// The scale has three ranges: normal up to sixty, high up to eighty-five, critical after that. The arc fills in the
/// colour of the range the value has reached; the ranges show under it in their faint colours.
///
/// Choose a value: the arc goes there and its colour changes with the range it has reached. VoiceOver says the range's
/// name after the value too: "72%, High". `format` writes the value in the theme's language (`theme.strings.percent`).
///
/// The ranges name their own colours here: the theme's success, warning and danger colours. A range that is given no
/// colour takes the theme's next chart colour; those colours carry no meaning.
private struct GaugeSegmentsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var load = 72.0

    var body: some View {
        PantrixSegmentButton(
            options: .loadReadings(theme.strings),
            selected: $load,
            fullWidth: false,
            tagKey: "gauge_load"
        )
        PantrixGauge(
            value: load,
            segments: .loadRanges(theme.colors),
            format: { theme.strings.percent($0 / 100) },
            accessibilityLabel: String(localized: "Processor load"),
            tagKey: "segments"
        )
    }
}

extension [PantrixGaugeSegment] {
    /// The three ranges of a load, in the theme's success, warning and danger colours.
    fileprivate static func loadRanges(_ colors: PantrixColors) -> [PantrixGaugeSegment] {
        [
            PantrixGaugeSegment(upTo: 60, color: colors.success.color, name: String(localized: "Normal")),
            PantrixGaugeSegment(upTo: 85, color: colors.warning.color, name: String(localized: "High")),
            PantrixGaugeSegment(upTo: 100, color: colors.danger.color, name: String(localized: "Critical"))
        ]
    }
}

extension [PantrixSegmentOption<Double>] {
    /// Three loads to choose from, one in each range, written in the theme's language.
    fileprivate static func loadReadings(_ strings: PantrixStrings) -> [PantrixSegmentOption<Double>] {
        [(40.0, "low"), (72, "high"), (93, "critical")].map { load, key in
            PantrixSegmentOption(value: load, label: strings.percent(load / 100), tagKey: key)
        }
    }
}

/// A gauge with a needle: a hand reaches from the middle to the value, and the value is written under it. The ranges
/// are drawn in their full colours and the arc is not filled: the hand is read against them.
private struct GaugeNeedleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var load = 40.0

    var body: some View {
        PantrixSegmentButton(
            options: .loadReadings(theme.strings),
            selected: $load,
            fullWidth: false,
            tagKey: "gauge_needle_load"
        )
        PantrixGauge(
            value: load,
            segments: .loadRanges(theme.colors),
            needle: true,
            format: { theme.strings.percent($0 / 100) },
            accessibilityLabel: String(localized: "Processor load"),
            tagKey: "needle"
        )
    }
}

/// A gauge with a needle and no ranges: the arc fills up to the value and the hand points at it too. A scale need not
/// start at nought: this thermometer goes from twenty below to forty.
private struct GaugeBelowZeroSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixGauge(
            value: 7.5,
            min: -20,
            max: 40,
            needle: true,
            format: { "\(theme.strings.decimal($0, fractionDigits: 1))°" },
            accessibilityLabel: String(localized: "Outside temperature"),
            tagKey: "below_zero"
        )
    }
}

/// `center` puts your own content in place of the value's writing: here the unit under the value. The content has the
/// room the arc leaves in its middle.
///
/// VoiceOver hears the value from the gauge itself (`accessibilityLabel` and `format`); what is written in the middle
/// is for the eye.
private struct GaugeOwnCenterSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixGauge(
            value: 86,
            max: 120,
            format: { String(localized: "\(Int($0)) km/h") },
            accessibilityLabel: String(localized: "Speed"),
            tagKey: "own_center"
        ) {
            VStack(spacing: 0) {
                PantrixText("86", style: theme.typography.headline)
                PantrixText(String(localized: "km/h"), color: theme.colors.textSecondary)
            }
        }
    }
}

/// A gauge's own sizes: a thinner arc (`gaugeWidth`) and a lower gauge (`height`). No gap between the ranges
/// (`sliceGap`). A field that is not given stays the theme's.
private struct GaugeOwnLookSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixGauge(
            value: 54,
            segments: .loadRanges(theme.colors),
            format: { theme.strings.percent($0 / 100) },
            accessibilityLabel: String(localized: "Processor load"),
            style: PantrixChartStyle(height: 160, sliceGap: 0, gaugeWidth: 8),
            tagKey: "own_look"
        )
    }
}

/// `export: PantrixChartExport(…)` puts an export button over the gauge: press it and choose the kind (PNG, SVG or
/// PDF). The gauge makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and
/// "Save the file" hands it over in the system's own window.
///
/// The value in the middle is written in the file too; content put there by `center` is not in the file.
private struct GaugeExportedSample: View {
    @State private var file: PantrixChartExportFile?

    var body: some View {
        PantrixGauge(
            value: 32,
            max: 50,
            format: { "\(Int($0)) GB" },
            export: PantrixChartExport(fileName: String(localized: "storage")) { file = $0 },
            accessibilityLabel: String(localized: "Storage used"),
            tagKey: "exported"
        )
        ExportedFile(file: file, tagKey: "exported")
    }
}
