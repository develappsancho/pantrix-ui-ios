import PantrixFoundation
import SwiftUI

/// `PantrixDiffView`'s geometry: the room around its rows and in them, the edge, and the bar of the change shown.
public struct PantrixDiffViewStyle: PantrixStyleKey {
    /// The corners of the view.
    public var shape: PantrixShapeSpec?
    /// The room between a column's sides and what it holds. The fills of the changes are drawn across it, to the sides.
    public var horizontalPadding: CGFloat?
    /// The room over the first row and under the last, and over and under the titles.
    public var verticalPadding: CGFloat?
    /// The room over and under the words of each line.
    public var linePadding: CGFloat?
    /// The room between a line's number, its sign and its words.
    public var gutterGap: CGFloat?
    /// How wide the edge around the view is, the line between its two columns and the one under its titles. Zero draws
    /// none.
    public var borderWidth: CGFloat?
    /// How wide the bar down the start of the change shown is. Zero draws none.
    public var barWidth: CGFloat?
    /// How large the icon of a row of folded lines is.
    public var iconSize: PantrixIconSizeSpec?

    /// A style that sets what it is given of `shape`, `horizontalPadding`, `verticalPadding`, `linePadding`,
    /// `gutterGap`, `borderWidth`, `barWidth` and `iconSize`.
    public init(
        shape: PantrixShapeSpec? = nil,
        horizontalPadding: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        linePadding: CGFloat? = nil,
        gutterGap: CGFloat? = nil,
        borderWidth: CGFloat? = nil,
        barWidth: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil
    ) {
        self.shape = shape
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.linePadding = linePadding
        self.gutterGap = gutterGap
        self.borderWidth = borderWidth
        self.barWidth = barWidth
        self.iconSize = iconSize
    }

    public static let name = "diffView"

    public static let preset = PantrixDiffViewStyle(
        shape: .large,
        horizontalPadding: 12,
        verticalPadding: 8,
        linePadding: 1,
        gutterGap: 8,
        borderWidth: 1,
        barWidth: 3,
        iconSize: .medium
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixDiffViewStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixDiffViewStyle(
            shape: overrides.shape("diffView.shape"),
            horizontalPadding: overrides.dimension("diffView.horizontalPadding"),
            verticalPadding: overrides.dimension("diffView.verticalPadding"),
            linePadding: overrides.dimension("diffView.linePadding"),
            gutterGap: overrides.dimension("diffView.gutterGap"),
            borderWidth: overrides.dimension("diffView.borderWidth"),
            barWidth: overrides.dimension("diffView.barWidth"),
            iconSize: overrides.iconSize("diffView.iconSize")
        )
    }

    public func merged(with other: PantrixDiffViewStyle?) -> PantrixDiffViewStyle {
        PantrixDiffViewStyle(
            shape: other?.shape ?? shape,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            linePadding: other?.linePadding ?? linePadding,
            gutterGap: other?.gutterGap ?? gutterGap,
            borderWidth: other?.borderWidth ?? borderWidth,
            barWidth: other?.barWidth ?? barWidth,
            iconSize: other?.iconSize ?? iconSize
        )
    }

    /// The rooms follow the density. The icon, the widths of the edge and of the bar, and the corners do not.
    public func scaled(by scale: CGFloat) -> PantrixDiffViewStyle {
        var style = self
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.verticalPadding = verticalPadding.scaled(by: scale)
        style.linePadding = linePadding.scaled(by: scale)
        style.gutterGap = gutterGap.scaled(by: scale)
        return style
    }
}

/// What a `PantrixDiffView` is painted with, for a view that does not take the theme's colours: a colour that is set is
/// used, and one that is left out stays the theme's.
///
/// The unchanged lines are drawn as a code block draws its lines. A line that is taken out or put in is drawn on the
/// soft fill of its role, and all of it written in the one colour that reads there. A `removed` or an `added` that is
/// one of the theme's role colours brings what the theme writes on it.
public struct PantrixDiffViewColors: Hashable, Sendable {
    /// The fill behind the rows: the theme's `surface`.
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
    /// The line numbers and the signs of the unchanged lines, and the titles' summary: the theme's `textSecondary`.
    public var lineNumber: Color?
    /// The edge around the view, the line between its two columns and the one under its titles: the theme's `divider`.
    public var border: Color?
    /// The fill of a line the text after took out: the danger role's `container`.
    public var removed: Color?
    /// What is written on `removed`: the danger role's `onContainer`.
    public var removedContent: Color?
    /// What is laid behind the words a changed line took out: a stronger share of the danger role, or on a `removed` of
    /// the caller's own a share of what is written there.
    public var removedWord: Color?
    /// The fill of a line the text after put in: the success role's `container`.
    public var added: Color?
    /// What is written on `added`: the success role's `onContainer`.
    public var addedContent: Color?
    /// What is laid behind the words a changed line put in: a stronger share of the success role, or on an `added` of
    /// the caller's own a share of what is written there.
    public var addedWord: Color?
    /// The lines across the side of a row that one text alone has a line on: the theme's `divider`.
    public var gap: Color?
    /// The fill of a row of folded lines: the theme's `background`.
    public var fold: Color?
    /// What a row of folded lines says, and its icon: the theme's `textSecondary`.
    public var foldContent: Color?
    /// The bar down the start of the change shown: the primary role's colour.
    public var shown: Color?

    /// Colours that set what they are given of `container`, `text`, `comment`, `keyword`, `type`, `string`, `number`,
    /// `punctuation`, `annotation`, `property`, `tag`, `lineNumber`, `border`, `removed`, `removedContent`,
    /// `removedWord`, `added`, `addedContent`, `addedWord`, `gap`, `fold`, `foldContent` and `shown`.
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
        removed: Color? = nil,
        removedContent: Color? = nil,
        removedWord: Color? = nil,
        added: Color? = nil,
        addedContent: Color? = nil,
        addedWord: Color? = nil,
        gap: Color? = nil,
        fold: Color? = nil,
        foldContent: Color? = nil,
        shown: Color? = nil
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
        self.removed = removed
        self.removedContent = removedContent
        self.removedWord = removedWord
        self.added = added
        self.addedContent = addedContent
        self.addedWord = addedWord
        self.gap = gap
        self.fold = fold
        self.foldContent = foldContent
        self.shown = shown
    }
}

/// A side of a change as it is drawn.
struct DiffSidePaint: Hashable {
    let fill: Color
    let content: Color
    /// What is laid behind the changed words, over the fill.
    let word: Color

    /// A side in a role's colours where none is given.
    init(_ role: PantrixColor, _ fill: Color?, _ content: Color?, _ word: Color?, in theme: PantrixColors) {
        let written = content ?? theme.contentColor(on: fill, usual: role.container, otherwise: role.onContainer)
        self.fill = fill ?? role.container
        self.content = written
        // On the role's own fill a stronger share of the role; on a fill of the caller's, of what is written on it.
        let isOwn = fill != nil && fill != role.container
        self.word = word ?? (isOwn ? written.opacity(0.18) : role.color.opacity(0.3))
    }
}

/// What a comparison view is drawn in, each colour settled.
struct DiffViewPaint: Hashable {
    /// The colours of the unchanged lines, the fill, the edge and the numbers, as a code block has them.
    let code: CodeBlockPaint
    let removed: DiffSidePaint
    let added: DiffSidePaint
    let gap: Color
    let fold: Color
    let foldContent: Color
    let shown: Color

    /// - Parameter around: What is written on the fill the view stands on, or nil on the theme's own grounds.
    init(_ own: PantrixDiffViewColors?, around: Color?, in theme: PantrixColors) {
        code = CodeBlockPaint(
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
                border: own?.border,
                property: own?.property,
                tag: own?.tag
            ),
            around: around,
            in: theme
        )
        removed = DiffSidePaint(theme.danger, own?.removed, own?.removedContent, own?.removedWord, in: theme)
        added = DiffSidePaint(theme.success, own?.added, own?.addedContent, own?.addedWord, in: theme)
        gap = own?.gap ?? code.border
        fold = own?.fold ?? theme.background
        foldContent = own?.foldContent ?? theme.textSecondary
        shown = own?.shown ?? theme.primary.color
    }

    var pairs: [PantrixContrastPair] {
        code.pairs + [
            .init("removedContent on removed", removed.content, on: removed.fill, need: .text),
            .init("addedContent on added", added.content, on: added.fill, need: .text),
            .init("foldContent on fold", foldContent, on: fold, need: .text)
        ]
    }
}
