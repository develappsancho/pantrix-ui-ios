import PantrixFoundation
import SwiftUI
import UIKit

/// What the lines of an editor are drawn with.
final class EditorLook {
    let style: PantrixCodeEditorStyle
    let paint: CodeEditorPaint
    let type: CodeType
    let theme: PantrixColors
    let iconSize: CGFloat
    /// How wide the widest line number is, or nil where the lines carry none.
    let digits: CGFloat?
    /// How wide the widest sign a mark puts before a number is, or nil where no mark has one.
    let signs: CGFloat?
    /// Whether a line too long for the editor goes on under itself.
    let isWrapped: Bool
    let tag: String?

    init(
        style: PantrixCodeEditorStyle,
        paint: CodeEditorPaint,
        type: CodeType,
        theme: PantrixColors,
        iconSize: CGFloat,
        digits: CGFloat?,
        signs: CGFloat?,
        isWrapped: Bool,
        tag: String?
    ) {
        self.style = style
        self.paint = paint
        self.type = type
        self.theme = theme
        self.iconSize = iconSize
        self.digits = digits
        self.signs = signs
        self.isWrapped = isWrapped
        self.tag = tag
    }

    /// How tall a line is, or a row of one that goes on under itself: a whole number of pixels, so that a thousand of
    /// them are as tall as they are counted.
    var rowHeight: CGFloat { (type.lineHeight + (style.linePadding ?? 0) * 2).rounded() }
    var side: CGFloat { style.horizontalPadding ?? 0 }
    var over: CGFloat { style.verticalPadding ?? 0 }
    var gap: CGFloat { style.gutterGap ?? 0 }
    var barWidth: CGFloat { style.barWidth ?? 0 }
    /// Where the numbers end, past the signs.
    var numbersEnd: CGFloat { side + (signs.map { $0 + gap } ?? 0) + (digits ?? 0) }
    /// How far from the editor's left side the code starts.
    var codeStart: CGFloat { numbersEnd + (digits == nil ? 0 : gap) }

    /// What a text is set in, before anything colours it.
    var attributes: [NSAttributedString.Key: Any] {
        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = rowHeight
        paragraph.maximumLineHeight = rowHeight
        paragraph.lineBreakMode = isWrapped ? .byWordWrapping : .byClipping
        paragraph.baseWritingDirection = .leftToRight
        // lint:allow FixedSide: Code is written from left to right in every language.
        paragraph.alignment = .left
        paragraph.tabStops = []
        paragraph.defaultTabInterval = type.width(of: "    ")
        return [
            .font: type.font, .paragraphStyle: paragraph, .foregroundColor: paint.code.text.inUIKit,
            .baselineOffset: (rowHeight - type.font.lineHeight) / 2
        ]
    }

    /// Whether the lines are set in the same type, at the same width.
    func isSetAs(_ other: EditorLook) -> Bool {
        type == other.type && rowHeight == other.rowHeight && isWrapped == other.isWrapped
    }
}

/// What an editor tells the parts of it that SwiftUI draws.
@Observable
@MainActor
final class CodeEditorScreen {
    /// Whether the text has the focus.
    var isFocused = false
    /// The mark whose message is shown, and where: along the row it stands under, and that row's top.
    var note: (shown: ShownNote, at: CGPoint)?
    /// The matches of the find bar's search, while the bar is open.
    var matches: CodeMatches?
    @ObservationIgnored weak var view: CodeEditorView?
}

/// The matches of the find bar's search in a text.
struct CodeMatches: Equatable {
    /// What was looked for, and in which of the text's revisions.
    let search: PantrixCodeSearch
    let revision: Int
    /// The matches, in their order: as many as an editor keeps.
    let ranges: [Range<Int>]

    /// The most matches that are kept: past them no more are counted.
    static let most = 20_000

    /// The place among the matches, from one, of the one a selection is, or nil.
    func position(of selection: Range<Int>) -> Int? {
        let index = first(from: selection.lowerBound)
        return index < ranges.count && ranges[index] == selection ? index + 1 : nil
    }

    /// The first match that starts at a place or after it.
    func first(from place: Int) -> Int {
        var (low, high) = (0, ranges.count)
        while low < high {
            let middle = (low + high) / 2
            if ranges[middle].lowerBound < place { low = middle + 1 } else { high = middle }
        }
        return low
    }
}

/// What an editor does at a key of a keyboard's or of its own row.
enum CodeCommand: Hashable {
    case indent, outdent, undo, redo, escape
    case moveLines(down: Bool)
    case copyLines(down: Bool)
    case deleteLines, comment, goToBracket
    case find, replace, findNext, findPrevious
    /// The first action of the message shown.
    case act
    case stepBack, stepOn, up, down
    case type(String)
}

extension Color {
    /// The colour as UIKit draws it.
    var inUIKit: UIColor {
        // lint:allow ColorOutsideTokens: One of the theme's own colours, handed to UIKit.
        UIColor(self)
    }
}
