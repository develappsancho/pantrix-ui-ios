import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// The web of a series as it is drawn at a moment.
private struct Web {
    let run: SeriesRun
    let look: LineLook
    let tint: Tint
    let opacity: Double
    /// Each place the series has a value at, with where that value is drawn.
    let corners: [(index: Int, point: CGPoint)]
    /// The line through them, closed where they make a shape: with two it is a line.
    let outline: CGPath

    init?(_ run: SeriesRun, _ drawn: RadialDrawn, opacity: Double) {
        guard case .line(let look) = run.drawing else { return nil }
        let geometry = drawn.geometry
        let corners = run.values.enumerated().compactMap { index, value in
            value.map { (index: index, point: geometry.center.out(drawn.far($0), at: geometry.turn(index))) }
        }
        guard !corners.isEmpty else { return nil }
        let outline = CGMutablePath()
        outline.addLines(between: corners.map(\.point))
        if corners.count > 2 { outline.closeSubpath() }
        self.run = run
        self.look = look
        tint = drawn.color(run)
        self.opacity = opacity
        self.corners = corners
        self.outline = outline
    }
}

extension Sheet {
    /// The series of a radar chart: for each a web through its values on the spokes, filled with a share of its colour
    /// and hatched with its texture where the series is filled, with a mark on each value. Every fill lies under every
    /// outline, so that a web which lies over another dulls nothing of the other's line and marks. Over them the spoke
    /// of the place that is pointed at, and on each value that is pointed at there a larger mark with a soft ring about
    /// it. The marks grow with the webs as the chart comes in.
    func webs(_ drawn: RadialDrawn, _ opacities: [Double]) {
        let look = drawn.look
        let webs = drawn.stand.levels.compactMap { Web($0.run, drawn, opacity: opacities[$0.run.place]) }
        for web in webs where web.look.fill != .none {
            fill(web.outline, web.tint.opacity(web.opacity))
            pattern(look.pattern(of: web.run), over: web.outline, in: web.tint.opacity(0.5))
        }
        for web in webs {
            stroke(
                web.outline,
                web.tint,
                width: look.lineWidth,
                dash: look.dash(of: web.run).lengths(for: look.lineWidth)
            )
            // A value that stands alone is always marked: a web through one corner has nothing to show.
            let marker = look.marker(of: web.run)
            guard marker != .none || web.corners.count == 1 else { continue }
            for corner in web.corners {
                fill(marker.path(about: corner.point, size: look.markerSize * drawn.shown), web.tint)
            }
        }
        guard let pointed = drawn.pointed else { return }
        let geometry = drawn.geometry
        if pointed.hasCrosshair, look.gridWidth > 0 {
            let turn = geometry.turn(pointed.index)
            line(
                from: geometry.center.out(geometry.inner, at: turn),
                to: geometry.center.out(geometry.outer, at: turn),
                look.tint(look.paint.crosshair),
                width: look.gridWidth
            )
        }
        let mark = look.selectedMarkerSize * drawn.shown
        for web in webs where pointed.series == nil || web.run.series.key == pointed.series {
            guard let corner = web.corners.first(where: { $0.index == pointed.index }) else { continue }
            fill(.disc(corner.point, radius: mark), web.tint.opacity(0.24))
            fill(web.look.marker.path(about: corner.point, size: mark), web.tint)
        }
    }
}
