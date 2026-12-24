import CoreText
import PantrixComponents
import PantrixFoundation
import SwiftUI
import UIKit

/// A piece of writing on one line, laid out once: it is measured where the chart is laid out and drawn where it is
/// drawn, and is the same writing both times.
final class Words {
    let text: String
    /// How much room it takes, in whole points.
    let size: CGSize
    let font: UIFont
    /// How far under its box's top its letters stand.
    let baseline: CGFloat
    /// Whether it is read from the right: where a sign or a bracket beside a number stands goes by it.
    let isRightToLeft: Bool
    private let line: CTLine

    init(_ text: String, font: UIFont, tracking: CGFloat, height: CGFloat, isRightToLeft: Bool = false) {
        self.text = text
        self.font = font
        self.isRightToLeft = isRightToLeft
        var attributes: [NSAttributedString.Key: Any] = [
            .font: font, NSAttributedString.Key(kCTForegroundColorFromContextAttributeName as String): true
        ]
        if tracking != 0 { attributes[.kern] = tracking }
        attributes[NSAttributedString.Key(kCTParagraphStyleAttributeName as String)] = Self.reading(isRightToLeft)
        line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: attributes))
        let width = CTLineGetTypographicBounds(line, nil, nil, nil)
        // What a sum of letters is out by is no point more.
        size = CGSize(width: (width - 0.01).rounded(.up), height: height.rounded(.up))
        baseline = (size.height - font.ascender + font.descender) / 2 + font.ascender
    }

    private static func reading(_ isRightToLeft: Bool) -> CTParagraphStyle {
        withUnsafePointer(to: isRightToLeft ? CTWritingDirection.rightToLeft : .leftToRight) { direction in
            var setting = CTParagraphStyleSetting(
                spec: .baseWritingDirection,
                valueSize: MemoryLayout<CTWritingDirection>.size,
                value: direction
            )
            return CTParagraphStyleCreate(&setting, 1)
        }
    }

    func draw(at corner: CGPoint, _ tint: Tint, in context: CGContext) {
        context.saveGState()
        context.setFillColor(tint.cgColor)
        // Letters are drawn up from their line, and the sheet goes down.
        context.textMatrix = CGAffineTransform(scaleX: 1, y: -1)
        context.textPosition = CGPoint(x: corner.x, y: corner.y + baseline)
        CTLineDraw(line, context)
        context.restoreGState()
    }
}

/// What a chart writes in what it draws, laid out once and kept.
///
/// Made anew when the type or the reader's type size change.
final class Writing {
    /// What a piece of writing is laid out by.
    private struct Key: Hashable {
        let text: String
        var weight: Font.Weight?
        var isSmaller = false
    }

    private let style: PantrixTextStyle
    private let typeSize: DynamicTypeSize
    private let isRightToLeft: Bool
    private var laid = LatelyUsed<Key, Words>(most: 2048)

    init(_ style: PantrixTextStyle, _ typeSize: DynamicTypeSize, isRightToLeft: Bool = false) {
        self.style = style
        self.typeSize = typeSize
        self.isRightToLeft = isRightToLeft
    }

    /// A text on one line, in the type the chart writes in, or in a weight of its own.
    ///
    /// - Parameters:
    ///   - text: The text.
    ///   - weight: How heavy it is written, or nil for the type's own weight.
    ///   - isSmaller: Whether it is the second line of a place's name.
    func words(_ text: String, weight: Font.Weight? = nil, isSmaller: Bool = false) -> Words {
        laid.value(for: Key(text: text, weight: weight, isSmaller: isSmaller)) {
            var own = style
            if let weight { own.weight = weight }
            if isSmaller {
                own.size = own.size.map { $0 * 0.85 }
                own.lineHeight = nil
            }
            let resolved = own.resolved(for: typeSize)
            return Words(
                text,
                font: own.uiFont(for: typeSize),
                tracking: resolved.letterSpacing,
                height: isSmaller ? style.resolved(for: typeSize).lineHeight : resolved.lineHeight,
                isRightToLeft: isRightToLeft
            )
        }
    }

    /// The lines of a place's name, each as it is laid out.
    func lines(_ name: PlaceName) -> [Words] {
        name.lines.enumerated().map { words($1, weight: name.weight, isSmaller: $0 > 0) }
    }

    /// How much room a name takes: as wide as the wider of its lines and as tall as both.
    func size(_ name: PlaceName) -> CGSize {
        let sizes = lines(name).map(\.size)
        return CGSize(width: sizes.map(\.width).max() ?? 0, height: sizes.map(\.height).reduce(0, +))
    }

    func size(_ text: String) -> CGSize { words(text).size }
}

/// What was made for the last keys that were asked for, so many of them at the least and twice as many at the most: a
/// chart whose places change all the time keeps no heap of what it wrote, and what it writes now is never let go of
/// with what it wrote before.
///
/// It is kept in two halves. What is asked for goes into the newer; once that is full it becomes the older, and what
/// was in the older and has not been asked for since is gone.
struct LatelyUsed<Key: Hashable, Value> {
    private let most: Int
    private var newer: [Key: Value] = [:]
    private var older: [Key: Value] = [:]

    init(most: Int) { self.most = most }

    mutating func value(for key: Key, make: () -> Value) -> Value {
        if let value = newer[key] { return value }
        let value = older[key] ?? make()
        if newer.count >= most {
            older = newer
            newer = [:]
        }
        newer[key] = value
        return value
    }
}

/// A text as it is written across a room: itself where it fits, and otherwise as many of its first letters as fit with
/// three dots after them. Nil where not one letter fits.
///
/// - Parameters:
///   - text: The text.
///   - room: How much room it has.
///   - width: How wide a piece of writing is.
func shortened(_ text: String, to room: CGFloat, width: (String) -> CGFloat) -> String? {
    if width(text) <= room { return text }
    let letters = Array(text)
    // The more letters, the wider: the most of them that fit are found by halving.
    var (fits, tooMany) = (0, letters.count)
    func cut(_ count: Int) -> String {
        var kept = String(letters[..<count])
        while kept.last?.isWhitespace == true { kept.removeLast() }
        return kept + "…"
    }
    while tooMany - fits > 1 {
        let middle = (fits + tooMany) / 2
        if width(cut(middle)) <= room { fits = middle } else { tooMany = middle }
    }
    return fits > 0 ? cut(fits) : nil
}

extension Sheet {
    /// Words on a plate, most of it, so that they read on a mark of any colour and over a line.
    func write(_ words: Words, onPlate fill: Tint, at corner: CGPoint, _ ink: Tint) {
        self.fill(plate(words, at: corner), radius: 3, fill.opacity(0.8))
        write(words, at: corner, ink)
    }

    /// Words inside a shape whose fill is cut with a texture: on a patch of the fill's colour, no larger than the
    /// shape, so that the texture's grooves, which are often in the words' own colour, do not cross them.
    func write(_ words: Words, onPatch fill: Tint, of shape: CGPath, at corner: CGPoint, _ ink: Tint) {
        clipped(to: shape) { self.fill(plate(words, at: corner), radius: 3, fill) }
        write(words, at: corner, ink)
    }

    private func plate(_ words: Words, at corner: CGPoint) -> CGRect {
        CGRect(origin: corner, size: words.size).insetBy(dx: -3, dy: 0)
    }

    /// What a chart with no value to show writes, about a point.
    func writeNoData(_ words: Words, about middle: CGPoint, _ ink: Tint) {
        write(
            words,
            at: CGPoint(
                x: (middle.x - words.size.width / 2).rounded(),
                y: (middle.y - words.size.height / 2).rounded()
            ),
            ink
        )
    }
}
