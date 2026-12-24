import SwiftUI

/// An icon as lines on a grid of 24 units, drawn in one colour.
///
/// It is a `Shape` whose fill is the icon: `PantrixVector.check.fill(theme.colors.onSurface)`. The lines are two units
/// thick and round at their ends and corners, the geometry most icon sets use, so an app's own icons sit beside these
/// without looking a different weight.
public struct PantrixVector: Shape, Hashable {
    /// A part of an icon.
    enum Part: Hashable, Sendable {
        /// A line, as an SVG path writes it: `M`, `L`, `C`, `Z`, and `a` with a radius, whether it is the long way
        /// round, whether it turns clockwise, and where it ends from where it starts.
        case line(String)
        /// A circle's line, by its centre and its radius.
        case ring(CGFloat, CGFloat, CGFloat)
        /// A filled circle.
        case dot(CGFloat, CGFloat, CGFloat)
        /// A shape that is filled, with the line of the others round it, so that it is as large as its outlined icon.
        /// What a second outline inside it encloses is left open.
        case solid(String, hole: Hole? = nil)
        /// A line and a filled shape of an app's own icon, as any SVG writes them.
        case ownLine(String)
        case ownFill(String)

        /// A round hole in a shape that is filled, by its centre and its radius.
        struct Hole: Hashable, Sendable {
            let x: CGFloat
            let y: CGFloat
            let radius: CGFloat
        }
    }

    /// What the icon is, as an inspector names it: `check`.
    public let name: String
    /// Whether the icon points back or forward, and turns round in a language written from the right.
    public let isMirrored: Bool
    private let parts: [Part]
    /// A band that nothing is drawn in, which keeps the lines clear of one that crosses them.
    private let gap: String?
    private let partsOverTheGap: [Part]

    /// An icon of the app's own, in the words an SVG draws it with: what stands in the `d` of its paths, on a grid of
    /// 24 units. The icons of a set that is drawn with lines two units thick look at home beside the library's.
    ///
    ///     extension PantrixVector {
    ///         static let compass = PantrixVector(
    ///             "compass",
    ///             lines: ["M12 3.5a8.5 8.5 0 1 1 0 17 8.5 8.5 0 0 1 0-17", "m15.5 8.5-2 5-5 2 2-5z"]
    ///         )
    ///     }
    ///
    /// - Parameters:
    ///   - name: What the icon is, as an inspector names it.
    ///   - isMirrored: Whether it points back or forward, and turns round in a language written from the right.
    ///   - lines: The paths that are drawn as lines, two units thick and round at their ends.
    ///   - fills: The paths that are filled.
    public init(_ name: String, isMirrored: Bool = false, lines: [String], fills: [String] = []) {
        self.init(name, isMirrored: isMirrored, parts: lines.map { .ownLine($0) } + fills.map { .ownFill($0) })
    }

    init(_ name: String, isMirrored: Bool = false, _ parts: Part...) {
        self.init(name, isMirrored: isMirrored, parts: parts)
    }

    init(_ name: String, isMirrored: Bool = false, parts: [Part], gap: String? = nil, partsOverTheGap: [Part] = []) {
        self.name = name
        self.isMirrored = isMirrored
        self.parts = parts
        self.gap = gap
        self.partsOverTheGap = partsOverTheGap
    }

    /// Turns an icon that points back or forward round in a language written from the right, and leaves every other
    /// one.
    public var layoutDirectionBehavior: LayoutDirectionBehavior { isMirrored ? .mirrors : .fixed }

    /// The icon's outline in a square of a rectangle, in its middle.
    ///
    /// - Parameter rect: The rectangle to draw in.
    public func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        var icon = Self.outline(of: parts)
        if let gap { icon = icon.subtracting(Self.line(gap)) }
        icon.addPath(Self.outline(of: partsOverTheGap))
        return icon.applying(
            CGAffineTransform(translationX: rect.midX - side / 2, y: rect.midY - side / 2)
                .scaledBy(x: side / Self.units, y: side / Self.units)
        )
    }

    /// How many units the grid has.
    private static let units: CGFloat = 24

    private static func outline(of parts: [Part]) -> Path {
        // Not `strokedPath`, which keeps a line and its width apart: scaled, the line would stay two points thick.
        func drawn(_ line: Path) -> Path {
            Path(line.cgPath.copy(strokingWithWidth: 2, lineCap: .round, lineJoin: .round, miterLimit: 10))
        }
        var outline = Path()
        for part in parts {
            switch part {
            case .line(let text): outline.addPath(drawn(line(text)))
            case .ownLine(let text): outline.addPath(drawn(SVGPathReader.path(text)))
            case .ownFill(let text): outline.addPath(SVGPathReader.path(text))
            case .ring(let x, let y, let radius): outline.addPath(drawn(circle(x, y, radius)))
            case .dot(let x, let y, let radius): outline.addPath(circle(x, y, radius))
            case .solid(let text, let hole):
                let shape = line(text)
                var filled = shape.union(drawn(shape))
                if let hole {
                    // The line round the hole takes one unit of it.
                    filled = filled.subtracting(circle(hole.x, hole.y, hole.radius - 1))
                }
                outline.addPath(filled)
            }
        }
        return outline
    }

    private static func circle(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
    }

    private static func line(_ text: String) -> Path {
        var path = Path()
        var words = text.split(separator: " ")[...]
        func number() -> CGFloat { words.popFirst().flatMap { Double($0) }.map { CGFloat($0) } ?? 0 }
        func point() -> CGPoint { CGPoint(x: number(), y: number()) }
        while let command = words.popFirst() {
            switch command {
            case "M": path.move(to: point())
            case "L": path.addLine(to: point())
            case "C":
                let (first, second) = (point(), point())
                path.addCurve(to: point(), control1: first, control2: second)
            case "a":
                let radius = number()
                let isLong = number() == 1
                let isClockwise = number() == 1
                let start = path.currentPoint ?? .zero
                let step = point()
                path.addArc(
                    from: start,
                    to: CGPoint(x: start.x + step.x, y: start.y + step.y),
                    radius: radius,
                    isLong: isLong,
                    isClockwise: isClockwise
                )
            case "Z": path.closeSubpath()
            default: assertionFailure("An icon's line does not know \(command)")
            }
        }
        return path
    }
}

extension Path {
    /// A part of a circle between two points, as SVG says one: of the two circles and the two ways round, the one that
    /// is asked for.
    fileprivate mutating func addArc(
        from start: CGPoint,
        to end: CGPoint,
        radius: CGFloat,
        isLong: Bool,
        isClockwise: Bool
    ) {
        let half = CGPoint(x: (end.x - start.x) / 2, y: (end.y - start.y) / 2)
        let halfLength = hypot(half.x, half.y)
        guard halfLength > 0 else { return }
        let radius = max(radius, halfLength)
        let side: CGFloat = isLong == isClockwise ? 1 : -1
        let height = (radius * radius - halfLength * halfLength).squareRoot() / halfLength * side
        let centre = CGPoint(x: start.x + half.x + half.y * height, y: start.y + half.y - half.x * height)
        addArc(
            center: centre,
            radius: radius,
            startAngle: .radians(atan2(start.y - centre.y, start.x - centre.x)),
            endAngle: .radians(atan2(end.y - centre.y, end.x - centre.x)),
            // SwiftUI turns by a plane whose upright axis points up; on a screen it points down.
            clockwise: !isClockwise
        )
    }
}
