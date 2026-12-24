import SwiftUI

/// The ground's dots and the links, under the cards.
struct GraphBackdrop: View {
    let state: PantrixGraphState
    let style: PantrixGraphStyle
    let paint: GraphPaint
    let ground: PantrixGraphGround
    let direction: PantrixGraphDirection

    var body: some View {
        let motion = state.motion
        if let pan = state.pan, let plan = motion.plan {
            let zoom = state.zoom
            let links = plan.links(in: state.shownGround).compactMap { link in
                motion.way(link).map { (way: $0.points, opacity: $0.opacity, isBack: plan.shape.isBack[link]) }
            }
            Canvas { canvas, size in
                if ground == .dots { drawDots(canvas, size, pan, zoom) }
                for link in links {
                    let points = link.way.map { CGPoint(x: $0.x * zoom + pan.x, y: $0.y * zoom + pan.y) }
                    var canvas = canvas
                    canvas.opacity = link.opacity
                    draw(canvas, points, zoom, isBack: link.isBack)
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    /// The dots, moved and grown with the graph: twice as far apart, and twice again, where they would stand closer
    /// than half of it on the screen.
    private func drawDots(_ canvas: GraphicsContext, _ size: CGSize, _ pan: CGPoint, _ zoom: CGFloat) {
        guard let spacing = style.dotSpacing, let dot = style.dotSize, spacing > 0, dot > 0 else { return }
        var apart = spacing * zoom
        while apart < spacing / 2 { apart *= 2 }
        var dots = Path()
        let firstX = pan.x + (-pan.x / apart).rounded(.up) * apart
        let firstY = pan.y + (-pan.y / apart).rounded(.up) * apart
        for y in stride(from: firstY, through: size.height, by: apart) {
            for x in stride(from: firstX, through: size.width, by: apart) {
                dots.addEllipse(in: CGRect(x: x - dot / 2, y: y - dot / 2, width: dot, height: dot))
            }
        }
        canvas.fill(dots, with: .color(paint.dots))
    }

    private func draw(_ canvas: GraphicsContext, _ points: [CGPoint], _ zoom: CGFloat, isBack: Bool) {
        guard points.count > 1 else { return }
        var path = Path()
        path.move(to: points[0])
        for (from, to) in zip(points, points.dropFirst()) { segment(&path, from, to, corner: 8 * zoom) }
        let width = max(1, (style.linkWidth ?? 0) * zoom)
        let dashes = isBack ? [width * 3, width * 3] : []
        canvas.stroke(
            path,
            with: .color(paint.link),
            style: StrokeStyle(lineWidth: width, lineCap: .round, dash: dashes)
        )
        if let arrow = style.arrowSize, arrow > 0 { drawHead(canvas, points, arrow * zoom) }
    }

    /// Goes on from one point to the next as the style draws a link. Two points as far across as each other are joined
    /// straight, as a link goes through a layer it passes.
    private func segment(_ path: inout Path, _ from: CGPoint, _ to: CGPoint, corner: CGFloat) {
        let isAcross = direction == .startToEnd
        let shape = style.linkShape ?? .curve
        let along = isAcross ? to.x - from.x : to.y - from.y
        let aside = isAcross ? to.y - from.y : to.x - from.x
        guard shape != .straight, abs(aside) >= 0.5 else { return path.addLine(to: to) }
        /// A point so far along the way the graph goes and so far across it, from where the link starts.
        func at(_ way: CGFloat, _ side: CGFloat) -> CGPoint {
            isAcross ? CGPoint(x: from.x + way, y: from.y + side) : CGPoint(x: from.x + side, y: from.y + way)
        }
        let half = along / 2
        guard shape == .elbow else {
            return path.addCurve(to: to, control1: at(half, 0), control2: at(along - half, aside))
        }
        // Along to the middle of the way, across, and along again, each turn rounded.
        let round = min(corner, abs(aside) / 2, abs(along) / 2)
        let (way, side) = (round * (along < 0 ? -1 : 1), round * (aside < 0 ? -1 : 1))
        path.addLine(to: at(half - way, 0))
        path.addQuadCurve(to: at(half, side), control: at(half, 0))
        path.addLine(to: at(half, aside - side))
        path.addQuadCurve(to: at(half + way, aside), control: at(half, aside))
        path.addLine(to: to)
    }

    /// The head at the end of a link, pointing the way the link comes to the card it goes to.
    private func drawHead(_ canvas: GraphicsContext, _ points: [CGPoint], _ length: CGFloat) {
        guard let end = points.last else { return }
        let before = points[points.count - 2]
        var towards = CGVector(dx: end.x - before.x, dy: end.y - before.y)
        if style.linkShape != .straight {
            towards =
                direction == .startToEnd
                ? CGVector(dx: towards.dx < 0 ? -1 : 1, dy: 0) : CGVector(dx: 0, dy: towards.dy < 0 ? -1 : 1)
        }
        let far = hypot(towards.dx, towards.dy)
        guard far >= 0.5 else { return }
        let (x, y) = (towards.dx / far, towards.dy / far)
        let base = CGPoint(x: end.x - x * length, y: end.y - y * length)
        let side = length * 0.4
        let head = Path { path in
            path.move(to: end)
            path.addLine(to: CGPoint(x: base.x - y * side, y: base.y + x * side))
            path.addLine(to: CGPoint(x: base.x + y * side, y: base.y - x * side))
            path.closeSubpath()
        }
        canvas.fill(head, with: .color(paint.link))
    }
}
