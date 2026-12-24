import Foundation
import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A run of steps as a row of blocks: each block in the colour of what was the case at that step. The days a service
/// was up, the builds that passed: where the bad ones are is seen at a glance, and which they are is read by pointing
/// at them.
///
/// Each `PantrixStatusBlock` is a name and a colour. The blocks are set side by side from the start of the line, each
/// with an even share of the width. A block that is given no colour is drawn in the colour of the chart's grid: a step
/// of which nothing is known.
///
/// - **The block pointed at.** The name of the block that is tapped, or of the one under the pointer, is written under
///   the row beside its colour; the others are drawn faint. With a finger, another tap on the block that is pointed at
///   lets go of it.
/// - **The line under the row.** With `caption: false` the name is not written. The line's room is kept whether a block
///   is pointed at or not: the row does not move.
/// - **Keyboard.** To an attached keyboard the row is one stop: the arrows go from block to block and stop at the ends,
///   Home and End go to the first and the last block, Escape lets go, Return and the space bar press the block that is
///   pointed at.
/// - **Pressing.** `onSelect` gives the place of the block that is pressed, counted from nought.
/// - **State.** The block that is pointed at is kept in `PantrixChartState`, as a selection whose `x` is the block's
///   place.
/// - **Screen reader.** VoiceOver hears the row's `accessibilityLabel`, then each block by its name. A row of more than
///   two hundred blocks is told by its label alone.
/// - **Direction.** In a language read from right to left the first block stands at the right, and the arrows go the
///   way they point.
/// - **Export.** `export` puts a button over the row: the row is made, as it is on the screen and without the block
///   that is pointed at, into a PNG, an SVG or a PDF file and handed to the app.
/// - **Automation.** `StatusTracker_<tagKey>`; the row `.Blocks`, the blocks `.Block_<number>`, the line under the row
///   `.Caption`.
enum StatusTrackerSamples: DemoSamples {
    static let api = ["PantrixStatusTracker", "PantrixStatusBlock", "PantrixChartState"]

    static let examples = [
        DemoExample("The days of a service") { StatusTrackerPlainSample() },
        DemoExample("Pressing a block") { StatusTrackerPressedSample() },
        DemoExample("Your own sizes") { StatusTrackerOwnLookSample() },
        DemoExample("Export") { StatusTrackerExportedSample() }
    ]
}

/// The last thirty days of a service: up on the green days, slow on the yellow ones, down on the red one; the grey day
/// has no record.
///
/// Tap a block, or move the pointer over it: the day's name is written under the row and the other days fade. On a
/// keyboard the arrows go from day to day.
private struct StatusTrackerPlainSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixStatusTracker(
            blocks: .uptimeDays(theme.colors),
            accessibilityLabel: String(localized: "Status of the last thirty days"),
            tagKey: "plain"
        )
    }
}

extension [PantrixStatusBlock] {
    /// Thirty days: most without a problem, two slow, one with an outage and one with no record. The colours are the
    /// theme's success, warning and danger colours; the day with no record names none.
    fileprivate static func uptimeDays(_ colors: PantrixColors) -> [PantrixStatusBlock] {
        (1...30).map { number in
            let day = String(localized: "Day \(number)")
            return switch number {
            case 8, 22: PantrixStatusBlock(String(localized: "\(day): Slow"), color: colors.warning.color)
            case 14: PantrixStatusBlock(String(localized: "\(day): Outage"), color: colors.danger.color)
            case 27: PantrixStatusBlock(String(localized: "\(day): No record"))
            default: PantrixStatusBlock(String(localized: "\(day): No problems"), color: colors.success.color)
            }
        }
    }
}

/// `onSelect` gives the place of the block that is pressed: press a day, or go to one with the keyboard and press
/// Return, and the line under the example writes what was pressed. The line of the name under the row is off here
/// (`caption: false`).
private struct StatusTrackerPressedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log

    var body: some View {
        let days: [PantrixStatusBlock] = .uptimeDays(theme.colors)
        PantrixStatusTracker(
            blocks: days,
            caption: false,
            accessibilityLabel: String(localized: "Status of the last thirty days"),
            tagKey: "pressed",
            onSelect: { log(days[$0].name) }
        )
    }
}

/// A row's own sizes: taller blocks (`trackerHeight`), wider gaps between them (`barGap`) and sharp corners
/// (`barRadius`). A field that is not given stays the theme's.
private struct StatusTrackerOwnLookSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let days: [PantrixStatusBlock] = .uptimeDays(theme.colors)
        PantrixStatusTracker(
            blocks: Array(days.prefix(14)),
            accessibilityLabel: String(localized: "Status of the last two weeks"),
            style: PantrixChartStyle(barGap: 6, barRadius: 0, trackerHeight: 48),
            tagKey: "own_look"
        )
    }
}

/// `export: PantrixChartExport(…)` puts an export button over the row: press it and choose the kind (PNG, SVG or PDF).
/// The row makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and "Save the
/// file" hands it over in the system's own window.
///
/// The file has the row of blocks; the line under it, which names the block that is pointed at, is not in it.
private struct StatusTrackerExportedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var file: PantrixChartExportFile?

    var body: some View {
        PantrixStatusTracker(
            blocks: .uptimeDays(theme.colors),
            export: PantrixChartExport(fileName: String(localized: "last-thirty-days")) { file = $0 },
            accessibilityLabel: String(localized: "Status of the last thirty days"),
            tagKey: "exported"
        )
        ExportedFile(file: file, tagKey: "exported")
    }
}
