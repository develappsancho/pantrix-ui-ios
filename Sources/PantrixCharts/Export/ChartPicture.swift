import PantrixComponents
import PantrixFoundation
import SwiftUI
import UIKit

/// A chart as it is taken out of the app: what its plot draws as it was last laid out on the screen, with the series as
/// they are and none on its way, no place pointed at, and what stands under it.
struct ChartPicture {
    /// The plot, drawn in a box as large as its own on the screen.
    let plot: Sheet
    /// What stands under it: its legend, or the scale its colours are read by, drawn as wide as the plot.
    var under: Sheet?

    /// The file of a kind. The same drawing makes each, so that a PNG, an SVG and a PDF of a chart are one picture.
    func file(_ format: PantrixChartExportFormat, _ export: PantrixChartExport, ground: Tint) -> PantrixChartExportFile
    {
        let sheet = whole(padding: export.padding, ground: ground)
        let data: Data =
            switch format {
            case .png: sheet.png(scale: export.scale)
            case .svg: Data(sheet.svg().utf8)
            case .pdf: sheet.pdf()
            }
        return PantrixChartExportFile(
            name: "\(export.fileName).\(format.rawValue)",
            mimeType: format.mimeType,
            format: format,
            data: data
        )
    }

    private func whole(padding: CGFloat, ground: Tint) -> Sheet {
        let sheet = Sheet(
            size: CGSize(
                width: plot.size.width + 2 * padding,
                height: plot.size.height + (under?.size.height ?? 0) + 2 * padding
            )
        )
        sheet.fill(sheet.bounds, ground)
        sheet.lay(plot, at: CGPoint(x: padding, y: padding))
        if let under { sheet.lay(under, at: CGPoint(x: padding, y: padding + plot.size.height)) }
        return sheet
    }
}

extension Sheet {
    func png(scale: CGFloat) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format).pngData { draw(in: $0.cgContext) }
    }

    func pdf() -> Data {
        UIGraphicsPDFRenderer(bounds: bounds).pdfData { context in
            context.beginPage()
            draw(in: context.cgContext)
        }
    }

    /// A legend as a picture has it: the entries in rows, each row in the middle of the picture's width, each entry the
    /// sample of its series and its name. Nil for no entries.
    static func legend(
        _ entries: [LegendEntry],
        width: CGFloat,
        _ look: ChartLook,
        _ writing: Writing,
        isRightToLeft: Bool
    ) -> Sheet? {
        guard !entries.isEmpty else { return nil }
        let sample = CGSize(width: look.style.swatchSize ?? 0, height: Swatch.height)
        let after = sample.width + (look.style.swatchGap ?? 0)
        let gap = look.style.legendItemGap ?? 0
        let widths = entries.map { after + writing.size($0.name).width }
        var rows: [[Int]] = []
        var taken: CGFloat = 0
        for (index, own) in widths.enumerated() {
            if rows.isEmpty || taken + gap + own > width {
                rows.append([index])
                taken = own
            } else {
                rows[rows.count - 1].append(index)
                taken += gap + own
            }
        }
        let tall = max(sample.height, entries.map { writing.size($0.name).height }.max() ?? 0)
        let between: CGFloat = 4
        let above = look.style.legendGap ?? 0
        let sheet = Sheet(size: CGSize(width: width, height: above + CGFloat(rows.count) * (tall + between) - between))
        for (line, row) in rows.enumerated() {
            let across = row.map { widths[$0] }.reduce(gap * CGFloat(row.count - 1), +)
            var x = max((width - across) / 2, 0)
            let y = above + CGFloat(line) * (tall + between)
            for index in isRightToLeft ? row.reversed() : row {
                let entry = entries[index]
                let (swatch, color) = entry.sample(look.paint)
                let box = CGRect(
                    origin: CGPoint(
                        x: isRightToLeft ? x + widths[index] - sample.width : x,
                        y: y + (tall - sample.height) / 2
                    ),
                    size: sample
                )
                sheet.swatch(
                    swatch,
                    look.tint(color),
                    in: box,
                    look,
                    ground: look.tint(look.paint.ground),
                    isRightToLeft: isRightToLeft
                )
                let name = writing.words(entry.name)
                sheet.write(
                    name,
                    at: CGPoint(x: (isRightToLeft ? x : x + after).rounded(), y: y + (tall - name.size.height) / 2),
                    look.tint(entry.isShown ? look.paint.label : look.paint.disabled)
                )
                x += widths[index] + gap
            }
        }
        return sheet
    }
}

/// A small chart with the button that takes it out of the app in a row over it, at the side lines end at, where it has
/// one. The chart keeps its size, and the row is added to it.
struct Exported<Content: View>: View {
    let site: ChartSite
    let picture: () -> ChartPicture?
    @ViewBuilder let content: Content

    var body: some View {
        if let export = site.given.export {
            VStack(alignment: .trailing, spacing: site.look.style.labelGap) {
                ExportButton(export: export, look: site.look, report: site.report, picture: picture)
                content
            }
            .accessibilityElement(children: .contain)
        } else {
            content
        }
    }
}

/// The button that takes a chart out of the app as a file. Where the reader has kinds of file to choose from it opens a
/// menu of them, each named as its ending is written; with one kind alone, a press makes that file. The file is made as
/// the press comes, of the chart as it is then.
struct ExportButton: View {
    let export: PantrixChartExport
    let look: ChartLook
    let report: ChartReport
    /// Whether it stands beside the buttons that look closer.
    var isInARow = false
    /// Makes the picture, or nil for a chart that has not been laid out yet.
    let picture: () -> ChartPicture?
    @State private var chooses = false
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        if let only = export.formats.first, export.formats.count == 1 {
            button { make(only) }
        } else {
            PantrixMenu(visible: $chooses, alignment: .end) {
                button { chooses = true }
            } content: {
                ForEach(export.formats, id: \.self) { format in
                    PantrixMenuItem(format.rawValue.uppercased()) { make(format) }
                        .pantrixTestTag(look.tag.map { "\($0).Export_\(format.rawValue)" })
                }
            }
        }
    }

    private func button(_ action: @escaping () -> Void) -> some View {
        ToolButton(
            icon: .download,
            name: theme.strings.exportChart,
            look: look,
            tag: look.tag.map { "\($0).Export" },
            isInARow: isInARow,
            action: action
        )
    }

    private func make(_ format: PantrixChartExportFormat) {
        guard let picture = picture() else { return }
        export.onExport(picture.file(format, export, ground: look.tint(export.background ?? theme.colors.background)))
        report.exported(format.rawValue)
    }
}
