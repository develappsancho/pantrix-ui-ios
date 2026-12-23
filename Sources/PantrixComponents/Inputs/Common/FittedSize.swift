import PantrixFoundation
import SwiftUI
import UIKit

/// The type a field sets a text in that is made smaller to fit, from its largest size down to its least.
struct TextFit {
    /// The largest type.
    let style: PantrixTextStyle
    /// The least size, for the usual type size of a reader.
    let least: CGFloat
    /// How the text is broken into lines.
    var breaks: NSParagraphStyle.LineBreakStrategy = []

    /// The largest size a text of one line fits a width in, for the usual type size of a reader.
    ///
    /// - Parameters:
    ///   - width: The room, or nil before it is known.
    ///   - typeSize: The type size the reader has chosen.
    func size(of text: String, in width: CGFloat?, _ typeSize: DynamicTypeSize) -> CGFloat {
        let largest = style.size ?? 17
        guard let width, width > 0, !text.isEmpty else { return largest }
        return largestSize(from: largest) {
            measured(text, in: style(at: $0), width: .infinity, typeSize).width <= width
        }
    }

    /// The largest size a text of several lines fits a width and a height in.
    ///
    /// - Parameters:
    ///   - room: The room, or nil before it is known.
    ///   - typeSize: The type size the reader has chosen.
    func size(of text: String, in room: CGSize?, _ typeSize: DynamicTypeSize) -> CGFloat {
        let largest = style.size ?? 17
        guard let room, room.width > 0, room.height < .infinity, !text.isEmpty else { return largest }
        return largestSize(from: largest) {
            measured(text, in: style(at: $0), width: room.width, typeSize, breaks: breaks).height.rounded(.up)
                <= room.height
        }
    }

    /// The type at a size, its lines as far from each other as its size asks for.
    func style(at size: CGFloat) -> PantrixTextStyle {
        guard let largest = style.size, largest > 0 else { return style }
        var smaller = style
        smaller.size = size
        smaller.lineHeight = style.lineHeight.map { $0 * size / largest }
        return smaller
    }

    private func largestSize(from largest: CGFloat, fits: (CGFloat) -> Bool) -> CGFloat {
        let least = min(least, largest)
        if fits(largest) { return largest }
        // A quarter of a point is not told from the next.
        var (small, large) = (0, Int((largest - least) * 4))
        while small < large {
            let middle = (small + large + 1) / 2
            if fits(least + CGFloat(middle) / 4) { small = middle } else { large = middle - 1 }
        }
        return least + CGFloat(small) / 4
    }
}

/// How large a text is as UIKit's own fields draw it.
///
/// - Parameters:
///   - style: The type it is set in.
///   - width: The width its lines break at.
///   - typeSize: The type size the reader has chosen.
///   - breaks: How it is broken into lines: as a field of UIKit's breaks what is typed unless given.
func measured(
    _ text: String,
    in style: PantrixTextStyle,
    width: CGFloat,
    _ typeSize: DynamicTypeSize,
    breaks: NSParagraphStyle.LineBreakStrategy = []
) -> CGSize {
    let resolved = style.resolved(for: typeSize)
    let paragraph = NSMutableParagraphStyle()
    paragraph.lineSpacing = max(0, resolved.lineSpacing)
    paragraph.lineBreakStrategy = breaks
    // A line that has just begun has its height before a letter stands in it.
    let whole = text.isEmpty || text.last?.isNewline == true ? text + " " : text
    return (whole as NSString).boundingRect(
        with: CGSize(width: width, height: .greatestFiniteMagnitude),
        options: [.usesLineFragmentOrigin, .usesFontLeading],
        attributes: [.font: style.uiFont(for: typeSize), .kern: resolved.letterSpacing, .paragraphStyle: paragraph],
        context: nil
    ).size
}

extension ResolvedTextStyle {
    /// How tall a number of lines is: the first as tall as its font has it, and each other as far under the one before
    /// as the style says.
    func height(ofLines lines: Int) -> CGFloat {
        naturalLineHeight + CGFloat(max(0, lines - 1)) * max(naturalLineHeight, lineHeight)
    }
}
