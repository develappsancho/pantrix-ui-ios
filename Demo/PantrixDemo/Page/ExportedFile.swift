import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A file a chart made: its name, its kind and its size, a button that keeps it, and the picture itself of a PNG.
struct ExportedFile: View {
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
