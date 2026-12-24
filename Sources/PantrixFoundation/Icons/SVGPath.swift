import SwiftUI

/// Reads what an SVG's `d` says into a path: every command, large for a place and small for a step, and numbers written
/// as tightly as icon sets write them, `m12 5 7 7-7 7`.
struct SVGPathReader {
    private let bytes: [UInt8]
    private var place = 0
    private var path = Path()
    private var at = CGPoint.zero
    private var start = CGPoint.zero
    /// The last curve's second handle, which a smooth one after it goes on from.
    private var handle: (command: UInt8, point: CGPoint)?

    /// The path a text says, as far as it can be read.
    static func path(_ text: String) -> Path {
        var reader = SVGPathReader(bytes: Array(text.utf8))
        reader.read()
        return reader.path
    }

    private init(bytes: [UInt8]) { self.bytes = bytes }

    private mutating func read() {
        var command: UInt8?
        while skipToNext() {
            if Self.isLetter(bytes[place]) {
                command = bytes[place]
                place += 1
            } else if command == UInt8(ascii: "M") {
                // More places after a move are lines.
                command = UInt8(ascii: "L")
            } else if command == UInt8(ascii: "m") {
                command = UInt8(ascii: "l")
            }
            guard let command, draw(command) else { return }
        }
    }

    /// Draws one command, and tells whether it had all of its numbers.
    private mutating func draw(_ command: UInt8) -> Bool {
        let isStep = command >= UInt8(ascii: "a")
        let from = isStep ? at : .zero
        let before = handle
        handle = nil
        switch command | 0x20 {
        case UInt8(ascii: "m"):
            guard let to = point(from) else { return false }
            path.move(to: to)
            (at, start) = (to, to)
        case UInt8(ascii: "l"):
            guard let to = point(from) else { return false }
            line(to: to)
        case UInt8(ascii: "h"):
            guard let x = number() else { return false }
            line(to: CGPoint(x: from.x + x, y: at.y))
        case UInt8(ascii: "v"):
            guard let y = number() else { return false }
            line(to: CGPoint(x: at.x, y: from.y + y))
        case UInt8(ascii: "c"):
            guard let first = point(from), let second = point(from), let to = point(from) else { return false }
            curve(first, second, to)
        case UInt8(ascii: "s"):
            guard let second = point(from), let to = point(from) else { return false }
            curve(goingOn(before, from: UInt8(ascii: "c")), second, to)
        case UInt8(ascii: "q"):
            guard let middle = point(from), let to = point(from) else { return false }
            bend(middle, to)
        case UInt8(ascii: "t"):
            guard let to = point(from) else { return false }
            bend(goingOn(before, from: UInt8(ascii: "q")), to)
        case UInt8(ascii: "a"):
            guard let width = number(), let height = number(), let turn = number(), let isLong = flag(),
                let isClockwise = flag(), let to = point(from)
            else { return false }
            arc(CGSize(width: abs(width), height: abs(height)), turn, isLong, isClockwise, to)
        case UInt8(ascii: "z"):
            path.closeSubpath()
            at = start
        default: return false
        }
        return true
    }

    // MARK: Drawing

    private mutating func line(to: CGPoint) {
        path.addLine(to: to)
        at = to
    }

    private mutating func curve(_ first: CGPoint, _ second: CGPoint, _ to: CGPoint) {
        path.addCurve(to: to, control1: first, control2: second)
        handle = (UInt8(ascii: "c"), second)
        at = to
    }

    private mutating func bend(_ middle: CGPoint, _ to: CGPoint) {
        path.addQuadCurve(to: to, control: middle)
        handle = (UInt8(ascii: "q"), middle)
        at = to
    }

    /// Where a smooth curve's first handle lies: across from the last one of the curve before it.
    private func goingOn(_ before: (command: UInt8, point: CGPoint)?, from command: UInt8) -> CGPoint {
        guard let before, before.command == command else { return at }
        return CGPoint(x: 2 * at.x - before.point.x, y: 2 * at.y - before.point.y)
    }

    /// An arc of an ellipse by where it ends, as SVG tells it, drawn from its middle.
    private mutating func arc(_ size: CGSize, _ turn: CGFloat, _ isLong: Bool, _ isClockwise: Bool, _ to: CGPoint) {
        guard size.width > 0, size.height > 0, to != at else { return line(to: to) }
        // The two ends on a circle of one unit: the ellipse turned back and squeezed.
        let onCircle = CGAffineTransform(scaleX: 1 / size.width, y: 1 / size.height).rotated(by: -turn * .pi / 180)
        let (first, second) = (at.applying(onCircle), to.applying(onCircle))
        let half = CGPoint(x: (second.x - first.x) / 2, y: (second.y - first.y) / 2)
        let reach = half.x * half.x + half.y * half.y
        // An ellipse too small to reach both ends is made as large as it has to be.
        let grown = max(1, reach.squareRoot())
        let rise = max(0, grown * grown / reach - 1).squareRoot() * (isLong == isClockwise ? -1 : 1)
        let middle = CGPoint(x: first.x + half.x - half.y * rise, y: first.y + half.y + half.x * rise)
        var circle = Path()
        circle.addArc(
            center: middle,
            radius: grown,
            startAngle: .radians(atan2(first.y - middle.y, first.x - middle.x)),
            endAngle: .radians(atan2(second.y - middle.y, second.x - middle.x)),
            clockwise: !isClockwise
        )
        circle.applying(onCircle.inverted()).forEach { element in
            switch element {
            case .curve(let to, let first, let second): path.addCurve(to: to, control1: first, control2: second)
            case .line(let to): path.addLine(to: to)
            default: break
            }
        }
        at = to
    }

    // MARK: Reading

    private static func isLetter(_ byte: UInt8) -> Bool {
        (UInt8(ascii: "a")...UInt8(ascii: "z")).contains(byte | 0x20)
    }

    /// Goes past blanks and commas, and tells whether anything is left.
    private mutating func skipToNext() -> Bool {
        while place < bytes.count, bytes[place] <= 0x20 || bytes[place] == UInt8(ascii: ",") { place += 1 }
        return place < bytes.count
    }

    private mutating func point(_ from: CGPoint) -> CGPoint? {
        guard let x = number(), let y = number() else { return nil }
        return CGPoint(x: from.x + x, y: from.y + y)
    }

    /// A flag of an arc, which may stand with nothing between it and what comes next: `a2 2 0 012 2`.
    private mutating func flag() -> Bool? {
        guard skipToNext(), bytes[place] == UInt8(ascii: "0") || bytes[place] == UInt8(ascii: "1") else { return nil }
        defer { place += 1 }
        return bytes[place] == UInt8(ascii: "1")
    }

    /// The next number. It ends where another begins: at a sign, or at a second point.
    private mutating func number() -> CGFloat? {
        guard skipToNext() else { return nil }
        let first = place
        var hasPoint = false
        while place < bytes.count {
            let byte = bytes[place]
            let isAfterExponent = place > first && bytes[place - 1] | 0x20 == UInt8(ascii: "e")
            switch byte {
            case UInt8(ascii: "0")...UInt8(ascii: "9"): break
            case UInt8(ascii: "+"), UInt8(ascii: "-"):
                if place > first, !isAfterExponent { return value(from: first) }
            case UInt8(ascii: "."):
                if hasPoint { return value(from: first) }
                hasPoint = true
            case UInt8(ascii: "e"), UInt8(ascii: "E"): break
            default: return value(from: first)
            }
            place += 1
        }
        return value(from: first)
    }

    private func value(from first: Int) -> CGFloat? {
        Double(String(decoding: bytes[first..<place], as: UTF8.self)).map { CGFloat($0) }
    }
}
