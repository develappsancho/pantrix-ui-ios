import PantrixFoundation
import SwiftUI

/// Text that is set smaller where its room is too narrow for it, down to a size it still reads at, and is cut only past
/// that: an amount on a card, a name in a header.
public struct PantrixAutoText: View {
    private enum Words {
        case plain(String)
        case attributed(AttributedString)
    }

    private var around = Surroundings()
    @Environment(\.pantrixTextStyle) private var base
    private let words: Words
    private let style: PantrixTextStyle?
    private let minFontSize: CGFloat?
    private let color: Color?
    private let textAlign: TextAlignment?
    private let maxLines: Int
    private let minLines: Int
    private let overflow: Text.TruncationMode
    private let softWrap: Bool
    private let role: PantrixTextRole
    private let selectable: Bool
    private let tagKey: String?

    /// - Parameters:
    ///   - text: The text.
    ///   - style: The text's style, whose size is the largest it is set in: the base text unless given.
    ///   - minFontSize: The smallest size it is set in: the theme's `footnote` unless given. It grows with a reader's
    ///     type size, as the largest does.
    ///   - color: The text's colour: the style's, the content colour of where it stands, or `textPrimary` unless given.
    ///   - textAlign: How the lines are aligned in the text's width, or nil to leave it to the view around.
    ///   - maxLines: The most lines the text takes.
    ///   - minLines: The least lines the text is tall.
    ///   - overflow: Where a text that is too long at its smallest is cut.
    ///   - softWrap: Whether the text wraps where its width ends.
    ///   - role: What the text is, for a screen reader.
    ///   - selectable: Whether a person can select the text and copy it.
    ///   - tagKey: The text's automation key: the text is `AutoText_<tagKey>`. Without one it has no tag.
    public init(
        _ text: String,
        style: PantrixTextStyle? = nil,
        minFontSize: CGFloat? = nil,
        color: Color? = nil,
        textAlign: TextAlignment? = nil,
        maxLines: Int = 1,
        minLines: Int = 1,
        overflow: Text.TruncationMode = .tail,
        softWrap: Bool = true,
        role: PantrixTextRole = .paragraph,
        selectable: Bool = false,
        tagKey: String? = nil
    ) {
        words = .plain(text)
        self.style = style
        self.minFontSize = minFontSize
        self.color = color
        self.textAlign = textAlign
        self.maxLines = maxLines
        self.minLines = minLines
        self.overflow = overflow
        self.softWrap = softWrap
        self.role = role
        self.selectable = selectable
        self.tagKey = tagKey
    }

    /// Makes such a text whose parts have a look of their own.
    ///
    /// - Parameters:
    ///   - text: The text, with its attributes.
    ///   - style: The style of what has none of its own, whose size is the largest it is set in.
    ///   - minFontSize: The smallest size it is set in: the theme's `footnote` unless given.
    ///   - color: The colour of what has none of its own.
    ///   - textAlign: How the lines are aligned in the text's width, or nil to leave it to the view around.
    ///   - maxLines: The most lines the text takes.
    ///   - minLines: The least lines the text is tall.
    ///   - overflow: Where a text that is too long at its smallest is cut.
    ///   - softWrap: Whether the text wraps where its width ends.
    ///   - role: What the text is, for a screen reader.
    ///   - selectable: Whether a person can select the text and copy it.
    ///   - tagKey: The text's automation key: the text is `AutoText_<tagKey>`. Without one it has no tag.
    public init(
        _ text: AttributedString,
        style: PantrixTextStyle? = nil,
        minFontSize: CGFloat? = nil,
        color: Color? = nil,
        textAlign: TextAlignment? = nil,
        maxLines: Int = 1,
        minLines: Int = 1,
        overflow: Text.TruncationMode = .tail,
        softWrap: Bool = true,
        role: PantrixTextRole = .paragraph,
        selectable: Bool = false,
        tagKey: String? = nil
    ) {
        words = .attributed(text)
        self.style = style
        self.minFontSize = minFontSize
        self.color = color
        self.textAlign = textAlign
        self.maxLines = maxLines
        self.minLines = minLines
        self.overflow = overflow
        self.softWrap = softWrap
        self.role = role
        self.selectable = selectable
        self.tagKey = tagKey
    }

    public var body: some View {
        text.minimumScaleFactor(smallestShare).pantrixTestTag(around.tag("AutoText", tagKey))
    }

    @ViewBuilder
    private var text: some View {
        switch words {
        case .plain(let text):
            PantrixText(
                text,
                style: largest,
                color: color,
                textAlign: textAlign,
                maxLines: maxLines,
                minLines: minLines,
                overflow: overflow,
                softWrap: softWrap,
                role: role,
                selectable: selectable
            )
        case .attributed(let text):
            PantrixText(
                text,
                style: largest,
                color: color,
                textAlign: textAlign,
                maxLines: maxLines,
                minLines: minLines,
                overflow: overflow,
                softWrap: softWrap,
                role: role,
                selectable: selectable
            )
        }
    }

    private var largest: PantrixTextStyle { base.merged(with: style) }

    private var smallestShare: CGFloat {
        let least = minFontSize ?? around.theme.typography.footnote.size ?? 0
        guard let size = largest.size, size > 0 else { return 1 }
        return min(1, max(0, least / size))
    }
}
