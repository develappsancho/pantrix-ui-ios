import Foundation
import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI
import UIKit

/// A ring that fills as a piece of work goes on: how much of an upload has gone, how many steps of a set-up are behind,
/// how much of a quota is used. It shows a share of a whole whose end is known; for work whose end is not known there
/// is the spinner.
///
/// - **Value.** The ring starts at twelve o'clock and fills clockwise by `value` over `max`; a faint ring shows the
///   whole. A value under nought is nought, and one past `max` is the whole.
/// - **Middle.** `content` stands in the middle of the ring: the share as a number, an icon.
/// - **Colour.** The ring is drawn in `color`, or else in the content colour of where it stands (as on a filled card),
///   or else in the primary colour; its track is a faint share of the same colour (unless `trackColor` says otherwise).
/// - **Sizes.** `PantrixProgressCircleStyle` gives the ring's size and thickness, 56 and 6 points unless given. The
///   size is the style's alone: a `.frame` around the ring only leaves room.
/// - **Motion.** When the value changes the ring goes to the new value; where the system asks for reduced motion it
///   does not go, it is there.
/// - **Screen reader.** VoiceOver reads the ring as one: its name is `accessibilityLabel`, its value the share it has
///   reached. What stands in its middle is not read.
/// - **Direction.** The ring fills clockwise in a language read from right to left too.
/// - **Export.** `exporting(_:)`, of `PantrixCharts`, puts a button over the ring: the ring is made into a PNG, an SVG
///   or a PDF file and handed to the app.
/// - **Automation.** `ProgressCircle_<tagKey>`.
enum ProgressCircleSamples: DemoSamples {
    static let api = ["PantrixProgressCircle", "PantrixProgressCircleStyle", "PantrixProgressCircle.exporting"]

    static let examples = [
        DemoExample("A share of a whole") { ProgressCirclePlainSample() },
        DemoExample("With its share in the middle") { ProgressCircleWithShareSample() },
        DemoExample("Sizes") { ProgressCircleSizesSample() },
        DemoExample("Colours") { ProgressCircleColorsSample() },
        DemoExample("Export") { ProgressCircleExportedSample() }
    ]
}

/// At its plainest: a piece of work seventy-two per cent done. `max` is a hundred where it is not given.
private struct ProgressCirclePlainSample: View {
    var body: some View {
        PantrixProgressCircle(value: 72, accessibilityLabel: String(localized: "Uploaded"), tagKey: "plain")
    }
}

/// The share is written in the middle of the ring and changes with the buttons: the ring goes to the new value. The
/// writing in the middle needs no hiding from VoiceOver: the ring itself says the share, and what stands in it is not
/// read.
private struct ProgressCircleWithShareSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var done = 3

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            PantrixProgressCircle(
                value: Double(done),
                max: 8,
                accessibilityLabel: String(localized: "Set-up"),
                style: PantrixProgressCircleStyle(size: 72, strokeWidth: 8),
                tagKey: "share"
            ) {
                PantrixText("\(done)/8")
            }
            PantrixButton(String(localized: "Back"), variant: .outline, tagKey: "progress_back") {
                done = max(done - 1, 0)
            }
            PantrixButton(String(localized: "Next"), tagKey: "progress_next") { done = min(done + 1, 8) }
        }
    }
}

/// Three sizes, with `PantrixProgressCircleStyle`: small in a row, medium on a card, large at the head of a summary.
/// The ring's thickness is given with its size.
private struct ProgressCircleSizesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.lg) {
            PantrixProgressCircle(
                value: 40,
                accessibilityLabel: String(localized: "Small"),
                style: PantrixProgressCircleStyle(size: 32, strokeWidth: 4),
                tagKey: "small"
            )
            PantrixProgressCircle(value: 40, accessibilityLabel: String(localized: "Medium"), tagKey: "medium")
            PantrixProgressCircle(
                value: 40,
                accessibilityLabel: String(localized: "Large"),
                style: PantrixProgressCircleStyle(size: 96, strokeWidth: 10),
                tagKey: "large"
            )
        }
    }
}

/// The ring's colour can say what it shows: a quota that is running low in the warning colour, one that is full in the
/// danger colour. On a filled surface a ring that is given no colour is drawn in the surface's content colour.
private struct ProgressCircleColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let colors = theme.colors
        let quota = String(localized: "Quota")
        HStack(spacing: theme.spacing.lg) {
            PantrixProgressCircle(value: 35, color: colors.success.color, accessibilityLabel: quota, tagKey: "ok")
            PantrixProgressCircle(value: 80, color: colors.warning.color, accessibilityLabel: quota, tagKey: "warn")
            PantrixProgressCircle(value: 97, color: colors.danger.color, accessibilityLabel: quota, tagKey: "full")
            PantrixSurface(color: colors.primary.color) {
                PantrixProgressCircle(value: 60, accessibilityLabel: String(localized: "Uploaded"), tagKey: "on_fill")
                    .padding(theme.spacing.md)
            }
        }
    }
}

/// `.exporting(PantrixChartExport(…))` puts an export button over the ring: press it and choose the kind (PNG, SVG or
/// PDF). The ring makes the file and hands it to `onExport`; below, its name and size show, and a PNG's picture, and
/// "Save the file" hands it over in the system's own window.
///
/// The file draws the ring as far as it is filled; what stands in it by `content` is not in the file. `exporting(_:)`
/// is in `PantrixCharts`, the product the charts are in: a ring that is not exported needs `PantrixComponents` alone.
private struct ProgressCircleExportedSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var file: PantrixChartExportFile?

    var body: some View {
        PantrixProgressCircle(value: 72, accessibilityLabel: String(localized: "Uploaded"), tagKey: "exported") {
            PantrixText(theme.strings.percent(0.72), style: theme.typography.caption)
        }
        .exporting(PantrixChartExport(fileName: String(localized: "uploaded")) { file = $0 })
        ExportedFile(file: file, tagKey: "exported")
    }
}

/// A file a chart made: its name, its kind and its size, a button that keeps it, and the picture itself of a PNG.
private struct ExportedFile: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixFileSaver) private var saver
    @Environment(\.displayScale) private var displayScale
    let file: PantrixChartExportFile?
    let tagKey: String

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            PantrixText(
                file.map { "\($0.name) · \($0.mimeType) · \(theme.strings.fileSize($0.data.count))" }
                    ?? String(localized: "No file made yet"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary
            )
            if let file {
                PantrixButton(
                    String(localized: "Save the file"),
                    variant: .outline,
                    size: .small,
                    tagKey: "\(tagKey)_save"
                ) {
                    Task { await saver?.save(PantrixFile(name: file.name, data: file.data, mimeType: file.mimeType)) }
                }
                // No larger than its own pixels: a small chart's picture is not blown up to the card's width.
                if file.format == .png, let picture = UIImage(data: file.data, scale: displayScale) {
                    PantrixImage(Image(uiImage: picture), accessibilityLabel: String(localized: "The picture made"))
                        .frame(maxWidth: picture.size.width)
                }
            }
        }
    }
}
