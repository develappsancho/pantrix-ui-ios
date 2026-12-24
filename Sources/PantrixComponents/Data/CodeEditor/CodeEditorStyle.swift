import PantrixFoundation
import SwiftUI

/// `PantrixCodeEditor`'s geometry: the room around its lines, the room before the code where the lines are numbered,
/// and the edge.
public struct PantrixCodeEditorStyle: PantrixStyleKey {
    /// The corners of the editor.
    public var shape: PantrixShapeSpec?
    /// The room between the editor's sides and what it holds: the line numbers at the start, the end of the longest
    /// line at the end.
    public var horizontalPadding: CGFloat?
    /// The room over the first line and under the last.
    public var verticalPadding: CGFloat?
    /// The room over and under the words of each line.
    public var linePadding: CGFloat?
    /// The room between the line numbers and the code.
    public var gutterGap: CGFloat?
    /// How wide the edge around the editor is. Zero draws none.
    public var borderWidth: CGFloat?
    /// How wide the edge is while the editor has the focus: the edge is what shows it.
    public var focusedBorderWidth: CGFloat?
    /// How wide the bar down the left edge of a marked line is. Zero draws none.
    public var barWidth: CGFloat?
    /// How large the icon before a mark's message is.
    public var iconSize: PantrixIconSizeSpec?

    /// A style that sets what it is given of `shape`, `horizontalPadding`, `verticalPadding`, `linePadding`,
    /// `gutterGap`, `borderWidth`, `focusedBorderWidth`, `barWidth` and `iconSize`.
    public init(
        shape: PantrixShapeSpec? = nil,
        horizontalPadding: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        linePadding: CGFloat? = nil,
        gutterGap: CGFloat? = nil,
        borderWidth: CGFloat? = nil,
        focusedBorderWidth: CGFloat? = nil,
        barWidth: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil
    ) {
        self.shape = shape
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.linePadding = linePadding
        self.gutterGap = gutterGap
        self.borderWidth = borderWidth
        self.focusedBorderWidth = focusedBorderWidth
        self.barWidth = barWidth
        self.iconSize = iconSize
    }

    public static let name = "codeEditor"

    public static let preset = PantrixCodeEditorStyle(
        shape: .large,
        horizontalPadding: 12,
        verticalPadding: 8,
        linePadding: 1,
        gutterGap: 12,
        borderWidth: 1,
        focusedBorderWidth: 2,
        barWidth: 3,
        iconSize: .medium
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixCodeEditorStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixCodeEditorStyle(
            shape: overrides.shape("codeEditor.shape"),
            horizontalPadding: overrides.dimension("codeEditor.horizontalPadding"),
            verticalPadding: overrides.dimension("codeEditor.verticalPadding"),
            linePadding: overrides.dimension("codeEditor.linePadding"),
            gutterGap: overrides.dimension("codeEditor.gutterGap"),
            borderWidth: overrides.dimension("codeEditor.borderWidth"),
            focusedBorderWidth: overrides.dimension("codeEditor.focusedBorderWidth"),
            barWidth: overrides.dimension("codeEditor.barWidth"),
            iconSize: overrides.iconSize("codeEditor.iconSize")
        )
    }

    public func merged(with other: PantrixCodeEditorStyle?) -> PantrixCodeEditorStyle {
        PantrixCodeEditorStyle(
            shape: other?.shape ?? shape,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            linePadding: other?.linePadding ?? linePadding,
            gutterGap: other?.gutterGap ?? gutterGap,
            borderWidth: other?.borderWidth ?? borderWidth,
            focusedBorderWidth: other?.focusedBorderWidth ?? focusedBorderWidth,
            barWidth: other?.barWidth ?? barWidth,
            iconSize: other?.iconSize ?? iconSize
        )
    }

    /// The rooms follow the density. The widths of the edge and of a mark's bar, the icon and the corners do not.
    public func scaled(by scale: CGFloat) -> PantrixCodeEditorStyle {
        var style = self
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.verticalPadding = verticalPadding.scaled(by: scale)
        style.linePadding = linePadding.scaled(by: scale)
        style.gutterGap = gutterGap.scaled(by: scale)
        return style
    }
}

/// What a `PantrixCodeEditor` is painted with, for an editor that does not take the theme's colours: a colour that is
/// set is used, and one that is left out stays the theme's. The code is coloured as a `PantrixCodeBlockColors` colours
/// it, and by the same rules.
public struct PantrixCodeEditorColors: Hashable, Sendable {
    /// The fill behind the lines: the theme's `surface`.
    public var container: Color?
    /// What no token colours: the theme's `textPrimary`.
    public var text: Color?
    /// A comment, which is slanted too: the theme's `textSecondary`.
    public var comment: Color?
    /// A word of the language: the theme's primary role.
    public var keyword: Color?
    /// The name of a type: the theme's info role.
    public var type: Color?
    /// A string: the theme's success role.
    public var string: Color?
    /// A number: the theme's warning role.
    public var number: Color?
    /// Brackets, commas and semicolons: the theme's `textSecondary`.
    public var punctuation: Color?
    /// A name that says something about what follows it: the theme's `textSecondary`.
    public var annotation: Color?
    /// The name of a member or a setting: the colour of a `type` unless set.
    public var property: Color?
    /// The name of an element of a markup: the colour of a `keyword` unless set.
    public var tag: Color?
    /// The line numbers: the theme's `textSecondary`.
    public var lineNumber: Color?
    /// The edge around the editor: the theme's `border`, as a field's, and on a fill a share of what is written there.
    public var border: Color?
    /// The edge while the editor has the focus: the theme's primary role.
    public var focusedBorder: Color?
    /// The band behind the line the caret is on, while the editor has the focus: a share of the text's colour.
    public var currentLine: Color?
    /// The caret, with the handles and the fill of a selection, which iOS draws in one colour: the theme's primary
    /// role.
    public var cursor: Color?
    /// The fill behind what is selected while the find bar has the focus: the caret's colour, thinned.
    public var selection: Color?
    /// The edge round the bracket by the caret and round the one it pairs with: a share of the text's colour.
    public var matchingBracket: Color?
    /// The fill behind each match of the find bar's search, and at its full strength its tick at the side: a share of
    /// the theme's warning role.
    public var match: Color?

    /// Colours that set what they are given of `container`, `text`, `comment`, `keyword`, `type`, `string`, `number`,
    /// `punctuation`, `annotation`, `property`, `tag`, `lineNumber`, `border`, `focusedBorder`, `currentLine`,
    /// `cursor`, `selection`, `matchingBracket` and `match`.
    public init(
        container: Color? = nil,
        text: Color? = nil,
        comment: Color? = nil,
        keyword: Color? = nil,
        type: Color? = nil,
        string: Color? = nil,
        number: Color? = nil,
        punctuation: Color? = nil,
        annotation: Color? = nil,
        property: Color? = nil,
        tag: Color? = nil,
        lineNumber: Color? = nil,
        border: Color? = nil,
        focusedBorder: Color? = nil,
        currentLine: Color? = nil,
        cursor: Color? = nil,
        selection: Color? = nil,
        matchingBracket: Color? = nil,
        match: Color? = nil
    ) {
        self.container = container
        self.text = text
        self.comment = comment
        self.keyword = keyword
        self.type = type
        self.string = string
        self.number = number
        self.punctuation = punctuation
        self.annotation = annotation
        self.property = property
        self.tag = tag
        self.lineNumber = lineNumber
        self.border = border
        self.focusedBorder = focusedBorder
        self.currentLine = currentLine
        self.cursor = cursor
        self.selection = selection
        self.matchingBracket = matchingBracket
        self.match = match
    }
}

/// What a code editor is drawn in, each colour settled.
struct CodeEditorPaint: Hashable {
    /// The colours of the code, the fill and the numbers, as a code block has them.
    let code: CodeBlockPaint
    let border: Color
    let focusedBorder: Color
    let currentLine: Color
    let cursor: Color
    let selection: Color
    let matchingBracket: Color
    let match: Color
    /// The fill behind the message of a mark is its role's: only what the editor stands on is asked here.
    let isOnTheThemes: Bool

    /// - Parameter around: What is written on the fill the editor stands on, or nil on the theme's own grounds.
    init(_ own: PantrixCodeEditorColors?, isEnabled: Bool, around: Color?, in theme: PantrixColors) {
        let ground = DocumentGround(own?.container, around: around, in: theme)
        var code = CodeBlockPaint(
            PantrixCodeBlockColors(
                container: own?.container,
                text: own?.text,
                comment: own?.comment,
                keyword: own?.keyword,
                type: own?.type,
                string: own?.string,
                number: own?.number,
                punctuation: own?.punctuation,
                annotation: own?.annotation,
                lineNumber: own?.lineNumber,
                property: own?.property,
                tag: own?.tag
            ),
            around: around,
            in: theme
        )
        if !isEnabled { code = code.written(in: ground.isTheThemes ? theme.textDisabled : code.text.disabledOnAFill) }
        self.code = code
        isOnTheThemes = ground.isTheThemes
        border = own?.border ?? (ground.isTheThemes ? theme.border : ground.written.asLineOnAFill)
        focusedBorder = own?.focusedBorder ?? ground.themed(theme.primary.color)
        currentLine = own?.currentLine ?? code.text.opacity(0.06)
        cursor = own?.cursor ?? ground.themed(theme.primary.color)
        selection = own?.selection ?? cursor.opacity(0.4)
        matchingBracket = own?.matchingBracket ?? code.text.opacity(0.5)
        match = own?.match ?? theme.warning.color.opacity(0.3)
    }
}
