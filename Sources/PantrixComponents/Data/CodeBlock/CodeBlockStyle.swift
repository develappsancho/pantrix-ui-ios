import PantrixFoundation
import SwiftUI

/// `PantrixCodeBlock`'s geometry: the room around its lines, its header, the room before the code where the lines are
/// numbered, and the edge.
public struct PantrixCodeBlockStyle: PantrixStyleKey {
    /// The corners of the block.
    public var shape: PantrixShapeSpec?
    /// The room between the block's sides and what it holds: the header's words, the lines, a message under a line. A
    /// mark's band is drawn across it, to the sides.
    public var horizontalPadding: CGFloat?
    /// The room over the first line and under the last, and under a message, which has half of it over its words.
    public var verticalPadding: CGFloat?
    /// The room over and under the words of each line.
    public var linePadding: CGFloat?
    /// The least the header is tall. It grows with what stands in it.
    public var headerHeight: CGFloat?
    /// The room between the line numbers and the code.
    public var gutterGap: CGFloat?
    /// How large the header's icon is, the icon of the button that copies, and the one before a message.
    public var iconSize: PantrixIconSizeSpec?
    /// How wide the edge around the block is, and the line under its header where `headerLineWidth` is not set. Zero
    /// draws none.
    public var borderWidth: CGFloat?
    /// How wide the bar down the left edge of a line with a mark is. Zero draws none.
    public var barWidth: CGFloat?
    /// How wide the line under the header is: `borderWidth` unless set, so that a block without an edge can still have
    /// its header ruled off.
    public var headerLineWidth: CGFloat?
    /// The room between the block's sides and what its header holds: `horizontalPadding` unless set. Tabs at the
    /// header's start stand nearer the side than the lines do.
    public var headerHorizontalPadding: CGFloat?

    /// A style that sets what it is given of `shape`, `horizontalPadding`, `verticalPadding`, `linePadding`,
    /// `headerHeight`, `gutterGap`, `iconSize`, `borderWidth`, `barWidth`, `headerLineWidth` and
    /// `headerHorizontalPadding`.
    public init(
        shape: PantrixShapeSpec? = nil,
        horizontalPadding: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        linePadding: CGFloat? = nil,
        headerHeight: CGFloat? = nil,
        gutterGap: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        borderWidth: CGFloat? = nil,
        barWidth: CGFloat? = nil,
        headerLineWidth: CGFloat? = nil,
        headerHorizontalPadding: CGFloat? = nil
    ) {
        self.shape = shape
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.linePadding = linePadding
        self.headerHeight = headerHeight
        self.gutterGap = gutterGap
        self.iconSize = iconSize
        self.borderWidth = borderWidth
        self.barWidth = barWidth
        self.headerLineWidth = headerLineWidth
        self.headerHorizontalPadding = headerHorizontalPadding
    }

    public static let name = "codeBlock"

    public static let preset = PantrixCodeBlockStyle(
        shape: .large,
        horizontalPadding: 12,
        verticalPadding: 8,
        linePadding: 1,
        headerHeight: 44,
        gutterGap: 12,
        iconSize: .medium,
        borderWidth: 1,
        barWidth: 3
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixCodeBlockStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixCodeBlockStyle(
            shape: overrides.shape("codeBlock.shape"),
            horizontalPadding: overrides.dimension("codeBlock.horizontalPadding"),
            verticalPadding: overrides.dimension("codeBlock.verticalPadding"),
            linePadding: overrides.dimension("codeBlock.linePadding"),
            headerHeight: overrides.dimension("codeBlock.headerHeight"),
            gutterGap: overrides.dimension("codeBlock.gutterGap"),
            iconSize: overrides.iconSize("codeBlock.iconSize"),
            borderWidth: overrides.dimension("codeBlock.borderWidth"),
            barWidth: overrides.dimension("codeBlock.barWidth"),
            headerLineWidth: overrides.dimension("codeBlock.headerLineWidth"),
            headerHorizontalPadding: overrides.dimension("codeBlock.headerHorizontalPadding")
        )
    }

    public func merged(with other: PantrixCodeBlockStyle?) -> PantrixCodeBlockStyle {
        PantrixCodeBlockStyle(
            shape: other?.shape ?? shape,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            linePadding: other?.linePadding ?? linePadding,
            headerHeight: other?.headerHeight ?? headerHeight,
            gutterGap: other?.gutterGap ?? gutterGap,
            iconSize: other?.iconSize ?? iconSize,
            borderWidth: other?.borderWidth ?? borderWidth,
            barWidth: other?.barWidth ?? barWidth,
            headerLineWidth: other?.headerLineWidth ?? headerLineWidth,
            headerHorizontalPadding: other?.headerHorizontalPadding ?? headerHorizontalPadding
        )
    }

    /// The rooms and the header's height follow the density. The icons, the widths of the edge and of a mark's bar, and
    /// the corners do not.
    public func scaled(by scale: CGFloat) -> PantrixCodeBlockStyle {
        var style = self
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.verticalPadding = verticalPadding.scaled(by: scale)
        style.linePadding = linePadding.scaled(by: scale)
        style.headerHeight = headerHeight.scaled(by: scale)
        style.gutterGap = gutterGap.scaled(by: scale)
        style.headerHorizontalPadding = headerHorizontalPadding.scaled(by: scale)
        return style
    }
}

/// What a `PantrixCodeBlock` is painted with, for a block that does not take the theme's colours: a colour that is set
/// is used, and one that is left out stays the theme's.
///
/// On the theme's own grounds each kind of token has a colour of its own, from the theme's roles. On another fill those
/// colours are not known to read: the code is written in the one colour that does. A line with a mark is drawn on the
/// soft fill of its tone's role, and written in the colour the theme pairs with that.
public struct PantrixCodeBlockColors: Hashable, Sendable {
    /// The fill behind the header and the lines: the theme's `surface`. `.clear` leaves what is behind the block to
    /// show.
    public var container: Color?
    /// What no token colours, and the header's title: the theme's `textPrimary`.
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
    /// A name that says something about what follows it: the theme's `textSecondary`, upright where a comment is
    /// slanted.
    public var annotation: Color?
    /// The line numbers, the header's language and its icon, and the icon of the button that copies: the theme's
    /// `textSecondary`.
    public var lineNumber: Color?
    /// The edge around the block and the line under its header: the theme's `divider`, and on a fill a share of what is
    /// written there.
    public var border: Color?
    /// The name of a member or a setting: the colour of a `type` unless set.
    public var property: Color?
    /// The name of an element of a markup: the colour of a `keyword` unless set.
    public var tag: Color?

    /// Colours that set what they are given of `container`, `text`, `comment`, `keyword`, `type`, `string`, `number`,
    /// `punctuation`, `annotation`, `lineNumber`, `border`, `property` and `tag`.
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
        lineNumber: Color? = nil,
        border: Color? = nil,
        property: Color? = nil,
        tag: Color? = nil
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
        self.lineNumber = lineNumber
        self.border = border
        self.property = property
        self.tag = tag
    }
}

/// What a code block is drawn in, each colour settled.
struct CodeBlockPaint: Hashable {
    /// The fill, or nil where the block has none of its own.
    let container: Color?
    var text: Color
    var comment: Color
    var keyword: Color
    var type: Color
    var string: Color
    var number: Color
    var punctuation: Color
    var annotation: Color
    var lineNumber: Color
    let border: Color
    /// The focus ring: the theme's on its own grounds, and on a fill what is written there.
    let ring: Color
    var property: Color
    var tag: Color

    /// - Parameter around: What is written on the fill the block stands on, or nil on the theme's own grounds.
    init(_ own: PantrixCodeBlockColors?, around: Color?, in theme: PantrixColors) {
        let ground = DocumentGround(own?.container, around: around, in: theme)
        let written = own?.text ?? ground.written
        func themed(_ role: Color) -> Color { ground.isTheThemes ? role : written }
        container = ground.container
        text = written
        comment = own?.comment ?? themed(theme.textSecondary)
        let keyword = own?.keyword ?? themed(theme.primary.color)
        self.keyword = keyword
        let type = own?.type ?? themed(theme.info.color)
        self.type = type
        string = own?.string ?? themed(theme.success.color)
        number = own?.number ?? themed(theme.warning.color)
        punctuation = own?.punctuation ?? themed(theme.textSecondary)
        annotation = own?.annotation ?? themed(theme.textSecondary)
        lineNumber = own?.lineNumber ?? themed(theme.textSecondary)
        border = own?.border ?? (ground.isTheThemes ? theme.divider : written.asLineOnAFill)
        ring = themed(theme.focusRing)
        property = own?.property ?? type
        tag = own?.tag ?? keyword
    }

    /// The colour a token of a kind is written in.
    func color(of kind: PantrixCodeTokenKind) -> Color {
        switch kind {
        case .plain: text
        case .comment: comment
        case .keyword: keyword
        case .type: type
        case .stringLiteral: string
        case .number: number
        case .punctuation: punctuation
        case .annotation: annotation
        case .property: property
        case .tag: tag
        }
    }

    /// These colours for a line on the soft fill of a role: everything on it is in the one colour the theme pairs with
    /// that fill.
    func on(_ role: PantrixColor) -> CodeBlockPaint { written(in: role.onContainer) }

    /// These colours with everything that is written in one.
    func written(in ink: Color) -> CodeBlockPaint {
        var paint = self
        for part: WritableKeyPath<CodeBlockPaint, Color> in [
            \.text, \.comment, \.keyword, \.type, \.string, \.number, \.punctuation, \.annotation, \.lineNumber,
            \.property, \.tag
        ] { paint[keyPath: part] = ink }
        return paint
    }

    var pairs: [PantrixContrastPair] {
        let inks = [
            ("text", text), ("comment", comment), ("keyword", keyword), ("type", type), ("string", string),
            ("number", number), ("punctuation", punctuation), ("annotation", annotation), ("lineNumber", lineNumber),
            ("property", property), ("tag", tag)
        ]
        return inks.map { .init("\($0) on container", $1, on: container ?? .clear, need: .text) }
    }
}
