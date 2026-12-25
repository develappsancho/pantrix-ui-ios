import PantrixFoundation
import SwiftUI

/// Code set out to be read: in the theme's code type, a line to a line, each run of it in the colour of what it is, and
/// ready to be copied.
///
///     PantrixCodeBlock(snippet, language: "Swift", tagKey: "usage")
///
/// The block does not know the language it shows. What colours the code are the tokens its caller gives, as whatever
/// read the code found them. A header stands over the code while there is something to say in it, and the button that
/// copies at its end: it copies all of the code, whatever part of it is on the screen.
///
/// A line too long for the block is not broken: the code scrolls sideways, under line numbers that stay where they are.
/// With `softWrap` a line goes on under itself. The block is as tall as its lines, and scrolls in the height it is
/// given under a header that stays. Code of more than three hundred lines is no taller than the window in a page that
/// scrolls, and builds the lines on the screen alone. With a keyboard's focus on the lines the arrows, Page Up, Page
/// Down, Home and End scroll them.
///
/// Code is written from left to right in every language, and so are its lines here. A screen reader reads it a line at
/// a time and passes the numbers.
public struct PantrixCodeBlock<Leading: View, Trailing: View>: View {
    private var around = Surroundings()
    private let lines: [PantrixCodeLine]
    private let header: CodeHeaderWords
    private let lineNumbers: Bool
    private let firstLineNumber: Int
    private let softWrap: Bool
    private let selectable: Bool
    private let copyable: Bool
    private let textStyle: PantrixTextStyle?
    private let style: PantrixCodeBlockStyle?
    private let colors: PantrixCodeBlockColors?
    private let tagKey: String?
    private let onCopy: ((Bool) -> Void)?
    private let leading: Leading
    private let trailing: Trailing
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Shows a text of code.
    ///
    /// - Parameters:
    ///   - code: The code. Its lines end at a line feed, at a carriage return, or at the two together, and the break
    ///     that ends the text starts no line.
    ///   - tokens: The runs of the code that have a colour, placed by the letters of the whole text.
    ///   - title: What the header says first: a file's name, or what the code is. One too long for the header is cut.
    ///   - language: The language's name, written after the title, as it is to be read: `Swift`, `TS`.
    ///   - icon: An icon before the title.
    ///   - lineNumbers: Whether each line carries its number before the code.
    ///   - firstLineNumber: The number of the first line. A part of a file starts where it started there.
    ///   - softWrap: Whether a line too long for the block goes on under itself.
    ///   - selectable: Whether a finger held on a line copies it, by the system's own menu. iOS selects a text whole.
    ///     The button copies all of the code.
    ///   - copyable: Whether the block has the button that copies the code.
    ///   - style: This block's own changes to the theme's `PantrixCodeBlockStyle`.
    ///   - colors: The block's own colours, in place of the theme's.
    ///   - textStyle: What the code is set in: the theme's `code` unless given.
    ///   - tagKey: The block's automation key: it is `CodeBlock_<tagKey>`, a line of it
    ///     `CodeBlock_<tagKey>.Line_<number>`, the message under a line `CodeBlock_<tagKey>.Note_<number>`, and the
    ///     button `CodeBlock_<tagKey>.Button_copy`. Nothing of the code is reported.
    ///   - onCopy: Runs after the button was pressed, with whether the code got to the clipboard.
    ///   - leading: What stands at the header's start, before the icon and the title: the tabs of a file in two forms.
    ///   - trailing: What stands at the header's end, before the button that copies: a count, a button.
    public init(
        _ code: String,
        tokens: [PantrixCodeToken] = [],
        title: String? = nil,
        language: String? = nil,
        icon: PantrixVector? = nil,
        lineNumbers: Bool = false,
        firstLineNumber: Int = 1,
        softWrap: Bool = false,
        selectable: Bool = true,
        copyable: Bool = true,
        style: PantrixCodeBlockStyle? = nil,
        colors: PantrixCodeBlockColors? = nil,
        textStyle: PantrixTextStyle? = nil,
        tagKey: String? = nil,
        onCopy: ((_ copied: Bool) -> Void)? = nil,
        @ViewBuilder leading: () -> Leading = { EmptyView() },
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self.init(
            lines: PantrixCodeLine.lines(of: code, tokens: tokens),
            title: title,
            language: language,
            icon: icon,
            lineNumbers: lineNumbers,
            firstLineNumber: firstLineNumber,
            softWrap: softWrap,
            selectable: selectable,
            copyable: copyable,
            style: style,
            colors: colors,
            textStyle: textStyle,
            tagKey: tagKey,
            onCopy: onCopy,
            leading: leading,
            trailing: trailing
        )
    }

    /// Shows lines given one by one, each with what is said about it: a band behind a line that is to be looked at, the
    /// lines that were added and taken out, a finding with its message under the line it is about.
    ///
    ///     var lines = PantrixCodeLine.lines(of: source)
    ///     lines[finding.line].mark = PantrixCodeMark(.danger, message: finding.message)
    ///
    /// - Parameters:
    ///   - lines: The lines, in their order. The button copies their texts.
    ///   - title: What the header says first: a file's name, or what the code is.
    ///   - language: The language's name, written after the title, as it is to be read.
    ///   - icon: An icon before the title.
    ///   - lineNumbers: Whether each line carries its number before the code.
    ///   - firstLineNumber: The number of the first line.
    ///   - softWrap: Whether a line too long for the block goes on under itself.
    ///   - selectable: Whether a finger held on a line copies it, by the system's own menu.
    ///   - copyable: Whether the block has the button that copies the code.
    ///   - style: This block's own changes to the theme's `PantrixCodeBlockStyle`.
    ///   - colors: The block's own colours, in place of the theme's.
    ///   - textStyle: What the code is set in: the theme's `code` unless given.
    ///   - tagKey: The block's automation key, as the other initializer has it.
    ///   - onCopy: Runs after the button was pressed, with whether the code got to the clipboard.
    ///   - leading: What stands at the header's start, before the icon and the title.
    ///   - trailing: What stands at the header's end, before the button that copies.
    public init(
        lines: [PantrixCodeLine],
        title: String? = nil,
        language: String? = nil,
        icon: PantrixVector? = nil,
        lineNumbers: Bool = false,
        firstLineNumber: Int = 1,
        softWrap: Bool = false,
        selectable: Bool = true,
        copyable: Bool = true,
        style: PantrixCodeBlockStyle? = nil,
        colors: PantrixCodeBlockColors? = nil,
        textStyle: PantrixTextStyle? = nil,
        tagKey: String? = nil,
        onCopy: ((_ copied: Bool) -> Void)? = nil,
        @ViewBuilder leading: () -> Leading = { EmptyView() },
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self.lines = lines
        header = CodeHeaderWords(title: title, language: language, icon: icon)
        self.lineNumbers = lineNumbers
        self.firstLineNumber = firstLineNumber
        self.softWrap = softWrap
        self.selectable = selectable
        self.copyable = copyable
        self.style = style
        self.colors = colors
        self.textStyle = textStyle
        self.tagKey = tagKey
        self.onCopy = onCopy
        self.leading = leading()
        self.trailing = trailing()
    }

    public var body: some View {
        let theme = around.theme
        let style = theme.style(PantrixCodeBlockStyle.self, override: style)
        let paint = CodeBlockPaint(colors, around: around.written, in: theme.colors)
        let tag = around.tag("CodeBlock", tagKey)
        let shape = theme.shape(style.shape ?? .large)
        let edge = style.borderWidth ?? 0
        let hasSlots = Leading.self != EmptyView.self || Trailing.self != EmptyView.self
        let isTitled = !header.isEmpty || hasSlots
        VStack(alignment: .leading, spacing: 0) {
            if isTitled || copyable { headerRow(style, paint, tag, isTitled: isTitled) }
            if isTitled { Rectangle().fill(paint.border).frame(height: style.headerLineWidth ?? edge) }
            CodeLines(
                lines: lines,
                look: CodeLook(
                    lines,
                    numberedFrom: lineNumbers ? firstLineNumber : nil,
                    first: firstLineNumber,
                    style: style,
                    paint: paint,
                    type: CodeType(textStyle ?? theme.typography.code, for: typeSize),
                    iconSize: theme.iconSize(style.iconSize ?? .medium),
                    tag: tag
                ),
                isSelectable: selectable,
                softWrap: softWrap,
                // The strip of a button that stands alone is the room over the first line.
                over: copyable && !isTitled ? 0 : style.verticalPadding ?? 0
            )
        }
        .padding(edge)
        .background(paint.container ?? .clear)
        .clipShape(shape)
        .edge(paint.border, width: edge, in: shape)
        .accessibilityElement(children: .contain)
        .checkContrast("CodeBlock") { paint.pairs }
        .pantrixTestTag(tag)
    }

    /// What stands at the header's start, what the screen put at its end, and the button that copies. A block with
    /// nothing to say there has no header: its button stands alone in a strip no taller than it is.
    private func headerRow(_ style: PantrixCodeBlockStyle, _ paint: CodeBlockPaint, _ tag: String?, isTitled: Bool)
        -> some View
    {
        let type = around.theme.typography
        let side = style.headerHorizontalPadding ?? style.horizontalPadding ?? 0
        let iconSize = around.theme.iconSize(style.iconSize ?? .medium)
        return HStack(spacing: headerGap) {
            HStack(spacing: headerGap) {
                leading
                if let icon = header.icon { PantrixIcon(icon, size: iconSize, tint: paint.lineNumber) }
                if let title = header.title {
                    PantrixText(title, style: type.label, color: paint.text, maxLines: 1)
                }
                if let language = header.language {
                    PantrixText(language, style: type.caption, color: paint.lineNumber, maxLines: 1).layoutPriority(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing
            if copyable {
                CopyButton(
                    "CodeBlock",
                    tag: tag,
                    inks: CopyInks(
                        container: paint.container,
                        ink: paint.text,
                        mark: paint.lineNumber,
                        ring: paint.ring
                    ),
                    iconSize: iconSize,
                    onCopy: onCopy
                ) { [lines] in lines.map(\.text).joined(separator: "\n") }
            }
        }
        .environment(\.pantrixContentColor, paint.text)
        .padding(.leading, side)
        .padding(.top, isTitled ? 0 : CopyButton.inset)
        .padding(.trailing, copyable ? CopyButton.inset : side)
        .frame(minHeight: isTitled ? style.headerHeight : CopyButton.room)
    }
}

/// The room between the things in a header.
private let headerGap: CGFloat = 8

/// What a block's header says.
private struct CodeHeaderWords {
    let title: String?
    let language: String?
    let icon: PantrixVector?

    var isEmpty: Bool { title == nil && language == nil && icon == nil }
}
