import CoreGraphics
import PantrixComponents
import PantrixFoundation

extension Sheet {
    /// The series of a polar chart: for each a bar in each of its places' sectors, from the level it stands on out to
    /// the level its value reaches, cut with the series' texture. The bars of a place share its sector, each a part of
    /// its sweep, a gap from the next; the series of a stack share one bar. Behind them the sector of the place that is
    /// pointed at is shaded, or the part of it that the one series pointed at has. Where the rings are a web's, a bar's
    /// two ends are straight, on the web's lines, and so is the shade.
    func roses(_ drawn: RadialDrawn, _ opacities: [Double]) {
        let (geometry, look, slots) = (drawn.geometry, drawn.look, drawn.stand.slots)
        guard slots.count > 0 else { return }
        let part = geometry.step / CGFloat(slots.count)
        func slice(
            _ index: Int,
            _ near: CGFloat,
            _ far: CGFloat,
            from start: CGFloat,
            sweep: CGFloat,
            gap: CGFloat
        ) -> CGPath {
            guard geometry.isWeb else {
                return .ring(geometry.center, inner: near, outer: far, from: start, sweep: sweep, gap: gap)
            }
            let sector = geometry.step * CGFloat(index)...geometry.step * CGFloat(index + 1)
            return .flatRing(geometry.center, inner: near, outer: far, from: start, sweep: sweep, gap: gap, in: sector)
        }
        if let pointed = drawn.pointed, pointed.hasCrosshair {
            let own = pointed.series.flatMap(slots.place)
            let start = geometry.step * CGFloat(pointed.index) + part * CGFloat(own ?? 0)
            let sweep = own == nil ? geometry.step : part
            let shade = slice(pointed.index, geometry.inner, geometry.outer, from: start, sweep: sweep, gap: 0)
            fill(shade, look.tint(look.paint.crosshair).opacity(0.16))
        }
        let ground = look.tint(look.paint.ground)
        for levels in drawn.stand.levels {
            guard let slot = slots.place(of: levels.run.series.key) else { continue }
            let tint = drawn.color(levels.run).opacity(opacities[levels.run.place])
            let texture = look.pattern(of: levels.run)
            for (index, to) in levels.to.enumerated() {
                let start = geometry.step * CGFloat(index) + part * CGFloat(slot)
                let from = levels.from[index]
                guard let to, to != from else { continue }
                let bar = slice(
                    index,
                    drawn.far(min(from, to)),
                    drawn.far(max(from, to)),
                    from: start,
                    sweep: part,
                    gap: look.style.sliceGap ?? 0
                )
                fill(bar, tint)
                pattern(texture, over: bar, in: ground)
            }
        }
    }
}
