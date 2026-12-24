import PantrixComponents
import PantrixFoundation
import SwiftUI

extension PantrixProgressCircle {
    /// Lets the reader take the circle out of the app as a PNG, an SVG or a PDF: a button over it, at the side lines
    /// end at, makes the file of it as it is and hands it over. The circle keeps its size, and the row of the button is
    /// added to it. What stands in the middle is not in the file.
    ///
    /// ```swift
    /// PantrixProgressCircle(value: 62, accessibilityLabel: "Storage")
    ///     .exporting(PantrixChartExport(fileName: "storage") { shared = $0 })
    /// ```
    ///
    /// - Parameter export: What the file is and who is handed it, or nil for no such button.
    public func exporting(_ export: PantrixChartExport?) -> some View {
        ChartHost(ChartGiven(component: "ProgressCircle", part: "value", export: export, tagKey: tagKey)) { site in
            Exported(site: site, picture: { ChartPicture(plot: ring(site)) }) { self }
        }
    }

    /// The ring as a file has it: what is left of it in a share of its colour, and over that what there is, from twelve
    /// o'clock on.
    private func ring(_ site: ChartSite) -> Sheet {
        let resolved = site.theme.style(PantrixProgressCircleStyle.self, override: style)
        let side = resolved.size ?? 0
        let sheet = Sheet(size: CGSize(width: side, height: side))
        let tint = site.look.tint(color ?? site.environment.pantrixContentColor ?? site.theme.colors.primary.color)
        // A ring as thick as it is wide would have no hole in it.
        let thick = min(resolved.strokeWidth ?? 0, side / 4)
        let radius = (side - thick) / 2
        let center = sheet.bounds.center
        sheet.stroke(
            .disc(center, radius: radius),
            trackColor.map(site.look.tint) ?? tint.opacity(Self.track),
            width: thick
        )
        if share > 0 {
            let arc = CGMutablePath()
            arc.addArc(
                center: center,
                radius: radius,
                startAngle: -.pi / 2,
                endAngle: -.pi / 2 + 2 * .pi * min(share, 0.9999),
                clockwise: false
            )
            sheet.stroke(arc, tint, width: thick)
        }
        return sheet
    }
}
