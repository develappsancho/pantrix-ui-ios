import CoreGraphics
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A colour as it is drawn, worked out where the chart stands.
typealias Tint = ColorComponents

extension ColorComponents {
    static var clear: ColorComponents { ColorComponents(red: 0, green: 0, blue: 0, alpha: 0) }

    /// So much of this colour.
    func opacity(_ share: Double) -> ColorComponents {
        ColorComponents(red: red, green: green, blue: blue, alpha: alpha * share)
    }

    // lint:allow ColorOutsideTokens: it is a colour of the theme already, as Core Graphics takes it
    var cgColor: CGColor { CGColor(srgbRed: red, green: green, blue: blue, alpha: alpha) }

    /// Black or white, whichever reads better on this fill: the one that is further from it in lightness. The fill is
    /// taken as a screen shows it, each part of it one of 256.
    var ink: ColorComponents {
        func shown(_ part: Double) -> Double { (part * 255).rounded() / 255 }
        return ColorComponents(red: shown(red), green: shown(green), blue: shown(blue)).luminance > 0.179
            ? ColorComponents(red: 0, green: 0, blue: 0) : ColorComponents(red: 1, green: 1, blue: 1)
    }
}

/// Works colours out where a chart stands: an app's own may differ in the light and in the dark.
final class Palette {
    private let environment: EnvironmentValues
    private var known: [Color: Tint] = [:]

    init(_ environment: EnvironmentValues) { self.environment = environment }

    func callAsFunction(_ color: Color) -> Tint {
        if let tint = known[color] { return tint }
        let resolved = color.resolve(in: environment)
        let tint = Tint(
            red: Double(resolved.red),
            green: Double(resolved.green),
            blue: Double(resolved.blue),
            alpha: Double(resolved.opacity)
        )
        known[color] = tint
        return tint
    }
}

/// What a shape is filled with.
enum Fill {
    case tint(Tint)
    /// From one point to another through the colours, each at a share of the way.
    case gradient(from: CGPoint, to: CGPoint, stops: [(at: CGFloat, tint: Tint)])
}

/// What a chart draws, as a list of what is drawn: a screen, a picture, a PDF and an SVG are all made of it.
final class Sheet {
    struct Line {
        let tint: Tint
        let width: CGFloat
        let cap: CGLineCap
        let join: CGLineJoin
        let dash: [CGFloat]
    }

    enum Step {
        case fill(CGPath, Fill)
        case stroke(CGPath, Line)
        /// Words with their box's top left at a point.
        case words(Words, at: CGPoint, Tint)
        /// What is drawn inside a shape alone.
        case clip(CGPath, [Step])
        /// What is drawn in a frame of its own, laid onto this one.
        case frame(CGAffineTransform, [Step])
    }

    let size: CGSize
    private(set) var steps: [Step] = []

    init(size: CGSize) { self.size = size }

    var bounds: CGRect { CGRect(origin: .zero, size: size) }

    func fill(_ path: CGPath, _ tint: Tint) { fill(path, .tint(tint)) }

    func fill(_ path: CGPath, _ fill: Fill) {
        if case .tint(let tint) = fill, tint.alpha == 0 { return }
        steps.append(.fill(path, fill))
    }

    func fill(_ rect: CGRect, _ tint: Tint) { fill(CGPath(rect: rect, transform: nil), tint) }

    /// Fills a box with round corners, no rounder than it is large.
    func fill(_ rect: CGRect, radius: CGFloat, _ tint: Tint) { fill(.rounded(rect, radius: radius), tint) }

    func stroke(
        _ path: CGPath,
        _ tint: Tint,
        width: CGFloat,
        cap: CGLineCap = .round,
        join: CGLineJoin = .round,
        dash: [CGFloat] = []
    ) {
        guard width > 0, tint.alpha > 0 else { return }
        steps.append(.stroke(path, Line(tint: tint, width: width, cap: cap, join: join, dash: dash)))
    }

    func line(
        from start: CGPoint,
        to end: CGPoint,
        _ tint: Tint,
        width: CGFloat,
        cap: CGLineCap = .butt,
        dash: [CGFloat] = []
    ) {
        let path = CGMutablePath()
        path.addLines(between: [start, end])
        stroke(path, tint, width: width, cap: cap, dash: dash)
    }

    func write(_ words: Words, at corner: CGPoint, _ tint: Tint) { steps.append(.words(words, at: corner, tint)) }

    func clipped(to path: CGPath, _ draw: () -> Void) { nest(draw) { .clip(path, $0) } }

    func clipped(to rect: CGRect, _ draw: () -> Void) { clipped(to: CGPath(rect: rect, transform: nil), draw) }

    /// Draws in a frame of its own, which a transform lays onto this one.
    func framed(_ transform: CGAffineTransform, _ draw: () -> Void) {
        if transform.isIdentity { draw() } else { nest(draw) { .frame(transform, $0) } }
    }

    /// Draws turned about a point, by degrees clockwise.
    func turned(by degrees: CGFloat, about center: CGPoint, _ draw: () -> Void) {
        let turn = CGAffineTransform(translationX: center.x, y: center.y)
            .rotated(by: degrees * .pi / 180)
            .translatedBy(x: -center.x, y: -center.y)
        framed(degrees == 0 ? .identity : turn, draw)
    }

    /// Lays what another sheet has on this one.
    func lay(_ sheet: Sheet, at corner: CGPoint) {
        if !sheet.steps.isEmpty {
            steps.append(.frame(CGAffineTransform(translationX: corner.x, y: corner.y), sheet.steps))
        }
    }

    private func nest(_ draw: () -> Void, _ wrap: ([Step]) -> Step) {
        let outer = steps
        steps = []
        draw()
        let inner = steps
        steps = outer
        if !inner.isEmpty { steps.append(wrap(inner)) }
    }
}

extension CGPath {
    static func rounded(_ rect: CGRect, radius: CGFloat) -> CGPath {
        let most = min(rect.width, rect.height) / 2
        guard radius > 0, most > 0 else { return CGPath(rect: rect, transform: nil) }
        let corner = min(radius, most)
        return CGPath(roundedRect: rect, cornerWidth: corner, cornerHeight: corner, transform: nil)
    }
}

extension Sheet {
    /// Draws the sheet where up is up and the top left is nought: on a screen, in a picture and in a PDF.
    func draw(in context: CGContext) { Self.draw(steps, in: context) }

    private static func draw(_ steps: [Step], in context: CGContext) {
        for step in steps {
            switch step {
            case .fill(let path, .tint(let tint)):
                context.setFillColor(tint.cgColor)
                context.addPath(path)
                context.fillPath()
            case .fill(let path, .gradient(let start, let end, let stops)):
                let space = CGColorSpace(name: CGColorSpace.sRGB)
                let colors = stops.map(\.tint.cgColor) as CFArray
                guard let gradient = CGGradient(colorsSpace: space, colors: colors, locations: stops.map(\.at)) else {
                    continue
                }
                context.saveGState()
                context.addPath(path)
                context.clip()
                context.drawLinearGradient(
                    gradient,
                    start: start,
                    end: end,
                    options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
                )
                context.restoreGState()
            case .stroke(let path, let line):
                context.setStrokeColor(line.tint.cgColor)
                context.setLineWidth(line.width)
                context.setLineCap(line.cap)
                context.setLineJoin(line.join)
                context.setLineDash(phase: 0, lengths: line.dash)
                context.addPath(path)
                context.strokePath()
            case .words(let words, let corner, let tint): words.draw(at: corner, tint, in: context)
            case .clip(let path, let inner):
                context.saveGState()
                context.addPath(path)
                context.clip()
                draw(inner, in: context)
                context.restoreGState()
            case .frame(let transform, let inner):
                context.saveGState()
                context.concatenate(transform)
                draw(inner, in: context)
                context.restoreGState()
            }
        }
    }
}
