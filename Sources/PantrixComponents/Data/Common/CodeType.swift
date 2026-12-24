import PantrixFoundation
import SwiftUI

/// The type the lines of a document are set in, a code block's and a JSON view's, and how wide a text is in it.
struct CodeType: Hashable {
    let style: PantrixTextStyle
    /// How tall a line of it is.
    let lineHeight: CGFloat
    /// The type slanted, for a comment.
    let slanted: Font
    /// What a line has over and under what the font gives it: a text of several lines is short of it at its top and its
    /// foot.
    let lead: CGFloat
    let font: UIFont
    /// The type slanted, as UIKit has it.
    let slantedFont: UIFont
    private let tracking: CGFloat

    init(_ style: PantrixTextStyle, for typeSize: DynamicTypeSize) {
        self.style = style
        let resolved = style.resolved(for: typeSize)
        lineHeight = resolved.lineHeight
        lead = max(0, resolved.lineSpacing / 2)
        tracking = resolved.letterSpacing
        font = style.uiFont(for: typeSize)
        let italic = style.merged(with: PantrixTextStyle(isItalic: true))
        slanted = italic.resolved(for: typeSize).font
        slantedFont = italic.uiFont(for: typeSize)
    }

    /// How wide a text of one line is, up to a whole point.
    func width(of text: String) -> CGFloat {
        let attributes: [NSAttributedString.Key: Any] = [.font: font, .kern: tracking]
        return (Self.shown(text) as NSString).size(withAttributes: attributes).width.rounded(.up)
    }

    /// How far the widest of some lines reaches, each from where it starts.
    ///
    /// Measuring each would keep a long text waiting. The few with the most in them are measured: a letter of a wide
    /// script counts for two, as it is drawn in a type whose letters are all one width.
    func widest(of lines: some Sequence<(start: CGFloat, text: String)>) -> CGFloat {
        let letter = width(of: "0")
        var longest: [(reach: CGFloat, start: CGFloat, text: String)] = []
        for (start, text) in lines {
            let reach = start + CGFloat(Self.length(of: text)) * letter
            if longest.count == 8, let least = longest.last, least.reach >= reach { continue }
            let place = longest.firstIndex { $0.reach < reach } ?? longest.endIndex
            longest.insert((reach, start, text), at: place)
            if longest.count > 8 { longest.removeLast() }
        }
        return longest.map { $0.start + width(of: $0.text) }.max() ?? 0
    }

    private static func length(of line: String) -> Int {
        var count = line.utf8.count
        if count == line.utf16.count {
            // Letters of the Latin alphabet alone, among which a tab is as wide as four.
            if line.utf8.contains(9) { count += 3 * line.utf8.count { $0 == 9 } }
            return count
        }
        return line.unicodeScalars.reduce(0) { $0 + ($1 == "\t" ? 4 : $1.value >= 0x1100 ? 2 : 1) }
    }

    /// A text as it is drawn: a tab as wide as four spaces, wherever it stands. SwiftUI has no width to give a tab.
    static func shown(_ text: String) -> String {
        text.utf8.contains(9) ? text.replacingOccurrences(of: "\t", with: "    ") : text
    }
}

/// How many lines a view builds at once. One of more is no taller than the window where it is told no height, and
/// builds the lines on the screen alone.
let manyLines = 300

/// The lines of a document one under another, as tall as they are and no taller than the room they are given, in which
/// they scroll.
struct DocumentScroll<Lines: View>: View {
    /// Whether there are too many lines to build at once.
    let isLong: Bool
    @ViewBuilder let lines: Lines
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        if isLong {
            LongFrame(height: window.isSizeKnown ? window.size.height : 800) {
                ScrollView(.vertical) { LazyVStack(alignment: .leading, spacing: 0) { lines } }
            }
        } else {
            HuggingScroll { VStack(alignment: .leading, spacing: 0) { lines } }
        }
    }
}

/// A frame as large as the room it is given, and of a height of its own where it is told none.
private struct LongFrame: Layout {
    let height: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        // Asked for its largest, a list that scrolls has no more to ask for than the window.
        let tall = min(proposal.height ?? height, proposal.height == .infinity ? height : .infinity)
        let wide = proposal.width ?? subviews.first?.sizeThatFits(.init(width: nil, height: tall)).width ?? 0
        return CGSize(width: wide, height: tall)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
    }
}
