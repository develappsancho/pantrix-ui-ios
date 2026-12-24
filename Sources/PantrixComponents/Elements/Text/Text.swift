import PantrixFoundation
import SwiftUI

/// What a piece of text is, which decides how a screen reader treats it.
///
/// A visual style is not a substitute: a text styled like a heading but not marked as one is invisible to the way every
/// screen reader user skims a page, from heading to heading.
public enum PantrixTextRole: Hashable, Sendable {
    /// Ordinary prose.
    case paragraph
    /// A heading of a level: 1 for the page's title, 2 for its sections, and so on down.
    case heading(level: Int)
    /// A name of a control or a value.
    case label
    /// A text already announced by something else, such as the letters in an avatar whose name a screen reader says. It
    /// is not read.
    case decorative
}

/// Text in one of the theme's type roles, which a screen reader hears as prose, a heading, a label or not at all.
///
/// Its colour is the one it is given, or else its style's, or else the theme's `textPrimary` on the theme's own
/// grounds, the page, a surface and a card. On a fill it is the colour that is written there.
///
/// ```swift
/// PantrixText(String(localized: "Account"), style: theme.typography.headline, role: .heading(level: 2))
/// ```
public struct PantrixText: View {
    private enum Words {
        case plain(String)
        case attributed(AttributedString)
    }

    private var around = Surroundings()
    @Environment(\.pantrixTextStyle) private var base
    private let words: Words
    private let style: PantrixTextStyle?
    private let color: Color?
    private let textAlign: TextAlignment?
    private let maxLines: Int?
    private let minLines: Int
    private let overflow: Text.TruncationMode
    private let softWrap: Bool
    private let role: PantrixTextRole
    private let selectable: Bool
    private let tagKey: String?

    /// - Parameters:
    ///   - text: The text.
    ///   - style: The text's style: the base text unless given, which is the theme's `label` or what a part of the
    ///     screen around sets.
    ///   - color: The text's colour: the style's, the content colour of where it stands, or `textPrimary` unless given.
    ///   - textAlign: How the lines are aligned in the text's width, or nil to leave it to the view around.
    ///   - maxLines: The most lines the text takes, or nil for as many as it needs.
    ///   - minLines: The least lines the text is tall.
    ///   - overflow: Where a text that is longer than its lines is cut.
    ///   - softWrap: Whether the text wraps where its width ends.
    ///   - role: What the text is, for a screen reader.
    ///   - selectable: Whether a person can select the text and copy it.
    ///   - tagKey: The text's automation key: the text is `Text_<tagKey>`. Without one it has no tag.
    public init(
        _ text: String,
        style: PantrixTextStyle? = nil,
        color: Color? = nil,
        textAlign: TextAlignment? = nil,
        maxLines: Int? = nil,
        minLines: Int = 1,
        overflow: Text.TruncationMode = .tail,
        softWrap: Bool = true,
        role: PantrixTextRole = .paragraph,
        selectable: Bool = false,
        tagKey: String? = nil
    ) {
        words = .plain(text)
        self.style = style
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

    /// Makes a text whose parts have a look of their own, and links that open.
    ///
    /// A link is in the theme's colour for one and underlined, unless its own attributes say otherwise: told apart by
    /// its colour alone, it would be lost on whoever cannot tell the two colours apart.
    ///
    /// - Parameters:
    ///   - text: The text, with its attributes and links.
    ///   - style: The style of what has none of its own: the base text unless given.
    ///   - color: The colour of what has none of its own.
    ///   - textAlign: How the lines are aligned in the text's width, or nil to leave it to the view around.
    ///   - maxLines: The most lines the text takes, or nil for as many as it needs.
    ///   - minLines: The least lines the text is tall.
    ///   - overflow: Where a text that is longer than its lines is cut.
    ///   - softWrap: Whether the text wraps where its width ends.
    ///   - role: What the text is, for a screen reader.
    ///   - selectable: Whether a person can select the text and copy it.
    ///   - tagKey: The text's automation key: the text is `Text_<tagKey>`. Without one it has no tag.
    public init(
        _ text: AttributedString,
        style: PantrixTextStyle? = nil,
        color: Color? = nil,
        textAlign: TextAlignment? = nil,
        maxLines: Int? = nil,
        minLines: Int = 1,
        overflow: Text.TruncationMode = .tail,
        softWrap: Bool = true,
        role: PantrixTextRole = .paragraph,
        selectable: Bool = false,
        tagKey: String? = nil
    ) {
        words = .attributed(text.withLinesUnderLinks)
        self.style = style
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
        text
            .lineLimit(softWrap ? maxLines.map { max(minLines, $0) } : 1)
            .truncationMode(overflow)
            .modifier(Alignment(textAlign: textAlign))
            .modifier(Direction())
            .pantrixTextStyle(resolvedStyle)
            .modifier(LeastLines(count: minLines, style: resolvedStyle))
            .modifier(Selection(isOn: selectable))
            .modifier(Reading(role: role))
            .pantrixTestTag(around.tag("Text", tagKey))
    }

    private var text: Text {
        switch words {
        case .plain(let text): Text(verbatim: text)
        case .attributed(let text): Text(text)
        }
    }

    private var resolvedStyle: PantrixTextStyle {
        var style = base.merged(with: style)
        // On a fill the primary text colour would not read, so the content colour stands before it.
        style.color = color ?? self.style?.color ?? base.color ?? around.contentColor ?? around.colors.textPrimary
        return style
    }
}

extension AttributedString {
    /// This text with a line under each of its links that has none of its own.
    fileprivate var withLinesUnderLinks: AttributedString {
        var text = self
        for run in runs where run.link != nil && run.underlineStyle == nil { text[run.range].underlineStyle = .single }
        return text
    }
}

/// Keeps the room of a number of lines, as far from each other as the style says. SwiftUI's `lineLimit(_:)` would keep
/// that of the font's own lines, and a text of one line would stand lower than one beside it that has them all.
private struct LeastLines: ViewModifier {
    let count: Int
    let style: PantrixTextStyle
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        if count > 1 { content.frame(minHeight: height, alignment: .top) } else { content }
    }

    private var height: CGFloat {
        let style = style.resolved(for: typeSize)
        // Before iOS 26 lines do not come closer to each other than the font has them.
        let line = if #available(iOS 26, *) { style.lineHeight } else { max(style.lineHeight, style.naturalLineHeight) }
        return style.naturalLineHeight + CGFloat(count - 1) * line
    }
}

private struct Alignment: ViewModifier {
    let textAlign: TextAlignment?
    @Environment(\.multilineTextAlignment) private var around

    func body(content: Content) -> some View { content.multilineTextAlignment(textAlign ?? around) }
}

/// Writes a text the way the screen is laid out, whatever its first letter is: a name in Latin letters starts at the
/// right in an Arabic list.
private struct Direction: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26, *) { content.writingDirection(strategy: .layoutBased) } else { content }
    }
}

private struct Selection: ViewModifier {
    let isOn: Bool

    func body(content: Content) -> some View {
        if isOn { content.textSelection(.enabled) } else { content }
    }
}

private struct Reading: ViewModifier {
    let role: PantrixTextRole

    func body(content: Content) -> some View {
        switch role {
        case .paragraph, .label: content
        case .heading(let level): content.accessibilityAddTraits(.isHeader).accessibilityHeading(Self.level(level))
        case .decorative: content.accessibilityHidden(true)
        }
    }

    private static func level(_ level: Int) -> AccessibilityHeadingLevel {
        let levels: [AccessibilityHeadingLevel] = [.h1, .h2, .h3, .h4, .h5, .h6]
        return levels.indices.contains(level - 1) ? levels[level - 1] : .unspecified
    }
}
