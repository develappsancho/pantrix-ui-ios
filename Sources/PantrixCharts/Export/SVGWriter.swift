import CoreGraphics
import Foundation
import PantrixComponents
import PantrixFoundation
import UIKit

extension Sheet {
    /// This picture as an SVG file: its lines and shapes as paths, its words as text.
    ///
    /// Words are written as text, in a sans-serif typeface of whatever opens the file, which is not the typeface they
    /// were measured in: each line stands in the middle of the room it had there, as wide as that typeface makes it.
    func svg() -> String {
        var writer = SVGWriter()
        writer.write(steps)
        let (width, height) = (number(size.width), number(size.height))
        let defined = writer.defined.isEmpty ? "" : "<defs>\n\(writer.defined.joined(separator: "\n"))\n</defs>\n"
        return """
            <svg xmlns="http://www.w3.org/2000/svg" width="\(width)" height="\(height)" \
            viewBox="0 0 \(width) \(height)">
            \(defined)\(writer.body)</svg>

            """
    }
}

/// The lines of an SVG file, and what they refer to by a name: kept apart, and written before them.
private struct SVGWriter {
    private(set) var body = ""
    private(set) var defined: [String] = []

    private mutating func line(_ text: String) { body += text + "\n" }

    private mutating func define(_ make: (String) -> String) -> String {
        let name = "p\(defined.count + 1)"
        defined.append(make(name))
        return name
    }

    mutating func write(_ steps: [Sheet.Step]) {
        for step in steps {
            switch step {
            case .fill(let path, .tint(let tint)): line("<path d=\"\(data(path))\" \(paint("fill", tint))/>")
            case .fill(let path, .gradient(let start, let end, let stops)):
                let written = stops.map { "<stop offset=\"\(number($0.at))\" \(paint("stop", $0.tint))/>" }.joined()
                let id = define { name in
                    """
                    <linearGradient id="\(name)" gradientUnits="userSpaceOnUse" x1="\(number(start.x))" \
                    y1="\(number(start.y))" x2="\(number(end.x))" y2="\(number(end.y))">\(written)</linearGradient>
                    """
                }
                line("<path d=\"\(data(path))\" fill=\"url(#\(id))\"/>")
            case .stroke(let path, let stroke):
                let cap = stroke.cap == .round ? " stroke-linecap=\"round\"" : ""
                let join = stroke.join == .round ? " stroke-linejoin=\"round\"" : ""
                let dash =
                    stroke.dash.isEmpty
                    ? "" : " stroke-dasharray=\"\(stroke.dash.map { number($0) }.joined(separator: " "))\""
                line(
                    """
                    <path d="\(data(path))" fill="none" \(paint("stroke", stroke.tint)) \
                    stroke-width="\(number(stroke.width))"\(cap)\(join)\(dash)/>
                    """
                )
            case .words(let words, let corner, let tint):
                let traits = words.font.fontDescriptor.object(forKey: .traits) as? [UIFontDescriptor.TraitKey: Any]
                let isHeavy = traits?[.weight] as? CGFloat ?? 0 >= UIFont.Weight.semibold.rawValue
                line(
                    """
                    <text x="\(number(corner.x + words.size.width / 2))" y="\(number(corner.y + words.baseline))" \
                    font-family="Helvetica, Arial, sans-serif" font-size="\(number(words.font.pointSize))"\
                    \(isHeavy ? " font-weight=\"600\"" : "")\(words.isRightToLeft ? " direction=\"rtl\"" : "") \
                    text-anchor="middle" \(paint("fill", tint))>\
                    \(escaped(words.text))</text>
                    """
                )
            case .clip(let path, let inner):
                let outline = data(path)
                let id = define { "<clipPath id=\"\($0)\"><path d=\"\(outline)\"/></clipPath>" }
                line("<g clip-path=\"url(#\(id))\">")
                write(inner)
                line("</g>")
            case .frame(let transform, let inner):
                let values = [transform.a, transform.b, transform.c, transform.d, transform.tx, transform.ty]
                line("<g transform=\"matrix(\(values.map { number($0, places: 5) }.joined(separator: " ")))\">")
                write(inner)
                line("</g>")
            }
        }
    }

    /// A path as SVG writes one: a letter for each step, and the points it goes by.
    private func data(_ path: CGPath) -> String {
        var written: [String] = []
        path.applyWithBlock { element in
            let points = element.pointee.points
            func point(_ index: Int) -> String { "\(number(points[index].x)) \(number(points[index].y))" }
            switch element.pointee.type {
            case .moveToPoint: written.append("M\(point(0))")
            case .addLineToPoint: written.append("L\(point(0))")
            case .addQuadCurveToPoint: written.append("Q\(point(0)) \(point(1))")
            case .addCurveToPoint: written.append("C\(point(0)) \(point(1)) \(point(2))")
            case .closeSubpath: written.append("Z")
            @unknown default: break
            }
        }
        return written.joined(separator: " ")
    }

    private func paint(_ what: String, _ tint: Tint) -> String {
        let hex = [tint.red, tint.green, tint.blue].map { part in
            let digits = String(Int((part * 255).rounded()).clamped(to: 0...255), radix: 16)
            return digits.count == 1 ? "0\(digits)" : digits
        }
        let faint = tint.alpha < 1 ? " \(what)-opacity=\"\(number(tint.alpha, places: 5))\"" : ""
        return "\(what == "stop" ? "stop-color" : what)=\"#\(hex.joined())\"\(faint)"
    }

    private func escaped(_ text: String) -> String {
        [("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"), ("\"", "&quot;"), ("'", "&apos;")]
            .reduce(text) { $0.replacingOccurrences(of: $1.0, with: $1.1) }
    }
}

/// A number as a file writes it: with so many digits after the point at the most, no noughts at its end, no point with
/// nothing after it, and never as a power of ten.
private func number(_ value: CGFloat, places: Int = 2) -> String {
    guard value.isFinite else { return "0" }
    var unit = 1
    for _ in 0..<places { unit *= 10 }
    let whole = Int((abs(value) * CGFloat(unit)).rounded())
    var after = String(whole % unit)
    after = String(repeating: "0", count: places - after.count) + after
    while after.last == "0" { after.removeLast() }
    let sign = value < 0 && whole != 0 ? "-" : ""
    return after.isEmpty ? "\(sign)\(whole / unit)" : "\(sign)\(whole / unit).\(after)"
}
