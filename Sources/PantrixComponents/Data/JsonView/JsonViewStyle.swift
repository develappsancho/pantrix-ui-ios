import PantrixFoundation
import SwiftUI

/// `PantrixJsonView`'s geometry: the room around its lines, how far a level is set in, and the edge.
public struct PantrixJsonViewStyle: PantrixStyleKey {
    /// The corners of the view.
    public var shape: PantrixShapeSpec?
    /// The room between the view's sides and its lines. A press is drawn across it, to the sides.
    public var horizontalPadding: CGFloat?
    /// The room over the first line and under the last.
    public var verticalPadding: CGFloat?
    /// The room over and under the words of each line.
    public var linePadding: CGFloat?
    /// How far each level is set in from the one that holds it. Where lines go on under themselves, a line is set in by
    /// no more than half the room it has.
    public var indent: CGFloat?
    /// How large the chevron before a line that folds is.
    public var chevronSize: PantrixIconSizeSpec?
    /// The room between that chevron and the line's words. Every line leaves the chevron's room, so that the names of
    /// one level start under one another.
    public var chevronGap: CGFloat?
    /// How wide the edge around the view is. Zero draws none.
    public var borderWidth: CGFloat?
    /// How wide the lines are that run down from an open object or array, under its chevron. Zero draws none.
    public var guideWidth: CGFloat?

    /// A style that sets what it is given of `shape`, `horizontalPadding`, `verticalPadding`, `linePadding`, `indent`,
    /// `chevronSize`, `chevronGap`, `borderWidth` and `guideWidth`.
    public init(
        shape: PantrixShapeSpec? = nil,
        horizontalPadding: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        linePadding: CGFloat? = nil,
        indent: CGFloat? = nil,
        chevronSize: PantrixIconSizeSpec? = nil,
        chevronGap: CGFloat? = nil,
        borderWidth: CGFloat? = nil,
        guideWidth: CGFloat? = nil
    ) {
        self.shape = shape
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.linePadding = linePadding
        self.indent = indent
        self.chevronSize = chevronSize
        self.chevronGap = chevronGap
        self.borderWidth = borderWidth
        self.guideWidth = guideWidth
    }

    public static let name = "jsonView"

    public static let preset = PantrixJsonViewStyle(
        shape: .large,
        horizontalPadding: 12,
        verticalPadding: 8,
        linePadding: 4,
        indent: 12,
        chevronSize: .medium,
        chevronGap: 4,
        borderWidth: 1,
        guideWidth: 1
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixJsonViewStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixJsonViewStyle(
            shape: overrides.shape("jsonView.shape"),
            horizontalPadding: overrides.dimension("jsonView.horizontalPadding"),
            verticalPadding: overrides.dimension("jsonView.verticalPadding"),
            linePadding: overrides.dimension("jsonView.linePadding"),
            indent: overrides.dimension("jsonView.indent"),
            chevronSize: overrides.iconSize("jsonView.chevronSize"),
            chevronGap: overrides.dimension("jsonView.chevronGap"),
            borderWidth: overrides.dimension("jsonView.borderWidth"),
            guideWidth: overrides.dimension("jsonView.guideWidth")
        )
    }

    public func merged(with other: PantrixJsonViewStyle?) -> PantrixJsonViewStyle {
        PantrixJsonViewStyle(
            shape: other?.shape ?? shape,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            linePadding: other?.linePadding ?? linePadding,
            indent: other?.indent ?? indent,
            chevronSize: other?.chevronSize ?? chevronSize,
            chevronGap: other?.chevronGap ?? chevronGap,
            borderWidth: other?.borderWidth ?? borderWidth,
            guideWidth: other?.guideWidth ?? guideWidth
        )
    }

    /// The rooms and the indent follow the density. The chevron, the widths of the edge and of the guides, and the
    /// corners do not.
    public func scaled(by scale: CGFloat) -> PantrixJsonViewStyle {
        var style = self
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.verticalPadding = verticalPadding.scaled(by: scale)
        style.linePadding = linePadding.scaled(by: scale)
        style.indent = indent.scaled(by: scale)
        style.chevronGap = chevronGap.scaled(by: scale)
        return style
    }
}

/// What a `PantrixJsonView` is painted with, for a view that does not take the theme's colours: a colour that is set is
/// used, and one that is left out stays the theme's.
///
/// On the theme's own grounds each kind of value has a colour of its own, from the theme's roles. On another fill those
/// colours are not known to read: everything is written in the one colour that does.
public struct PantrixJsonViewColors: Hashable, Sendable {
    /// The fill behind the lines: the theme's `surface`. `.clear` leaves what is behind the view to show.
    public var container: Color?
    /// A member's name, and the press on a line: the theme's `textPrimary`.
    public var key: Color?
    /// A string: the theme's success role.
    public var string: Color?
    /// A number: the theme's warning role.
    public var number: Color?
    /// `true`, `false` and `null`: the theme's primary role.
    public var literal: Color?
    /// The brackets, the colons and the commas, the chevrons, the line numbers and how many things a folded value
    /// holds: the theme's `textSecondary`.
    public var punctuation: Color?
    /// The edge around the view: the theme's `divider`, and on a fill a share of what is written there.
    public var border: Color?
    /// The lines that run down from an open object or array: as the `border` is.
    public var guide: Color?
    /// What is laid behind the letters a search found: the theme's warning role softened, written in what the theme
    /// pairs with it.
    public var match: Color?
    /// The fill of the line that is selected: the theme's primary role softened.
    public var selectedContainer: Color?
    /// Everything written on the selected line: what the theme pairs with its fill.
    public var selectedContent: Color?

    /// Colours that set what they are given of `container`, `key`, `string`, `number`, `literal`, `punctuation`,
    /// `border`, `guide`, `match`, `selectedContainer` and `selectedContent`.
    public init(
        container: Color? = nil,
        key: Color? = nil,
        string: Color? = nil,
        number: Color? = nil,
        literal: Color? = nil,
        punctuation: Color? = nil,
        border: Color? = nil,
        guide: Color? = nil,
        match: Color? = nil,
        selectedContainer: Color? = nil,
        selectedContent: Color? = nil
    ) {
        self.container = container
        self.key = key
        self.string = string
        self.number = number
        self.literal = literal
        self.punctuation = punctuation
        self.border = border
        self.guide = guide
        self.match = match
        self.selectedContainer = selectedContainer
        self.selectedContent = selectedContent
    }
}

/// What a JSON view is drawn in, each colour settled.
struct JsonViewPaint: Hashable {
    /// The fill, or nil where the view has none of its own.
    let container: Color?
    var key: Color
    var string: Color
    var number: Color
    var literal: Color
    var punctuation: Color
    let border: Color
    let guide: Color
    let match: Color
    /// The letters a search found, or nil where they keep their own colour.
    let onMatch: Color?
    /// The note over a text that is not JSON.
    let fault: Color
    var ring: Color
    let selectedContainer: Color
    let selectedContent: Color

    /// - Parameter around: What is written on the fill the view stands on, or nil on the theme's own grounds.
    init(_ own: PantrixJsonViewColors?, around: Color?, in theme: PantrixColors) {
        let ground = DocumentGround(own?.container, around: around, in: theme)
        let line = ground.line(in: theme)
        let primary = theme.primary
        container = ground.container
        key = own?.key ?? ground.written
        string = own?.string ?? ground.themed(theme.success.color)
        number = own?.number ?? ground.themed(theme.warning.color)
        literal = own?.literal ?? ground.themed(primary.color)
        punctuation = own?.punctuation ?? ground.themed(theme.textSecondary)
        border = own?.border ?? line
        guide = own?.guide ?? line
        match = own?.match ?? (ground.isTheThemes ? theme.warning.container : line)
        // What no role has is laid under letters that stay as they are.
        onMatch = theme.contentColor(for: match)
        fault = ground.themed(theme.danger.color)
        ring = ground.themed(theme.focusRing)
        selectedContainer = own?.selectedContainer ?? primary.container
        selectedContent =
            own?.selectedContent
            ?? theme.contentColor(on: own?.selectedContainer, usual: primary.container, otherwise: primary.onContainer)
    }

    /// These colours for the line that is selected. What a search found keeps its own mark.
    var forTheSelected: JsonViewPaint {
        var paint = self
        for part: WritableKeyPath<JsonViewPaint, Color> in [
            \.key, \.string, \.number, \.literal, \.punctuation, \.ring
        ] { paint[keyPath: part] = selectedContent }
        return paint
    }

    /// The colour a value that holds no other is written in.
    func color(of kind: JsonKind) -> Color {
        switch kind {
        case .string: string
        case .number: number
        case .literal: literal
        }
    }

    var pairs: [PantrixContrastPair] {
        let ground = container ?? .clear
        let inks = [
            ("key", key), ("string", string), ("number", number), ("literal", literal), ("punctuation", punctuation),
            ("fault", fault)
        ]
        return inks.map { .init("\($0) on container", $1, on: ground, need: .text) } + [
            .init("onMatch on match", onMatch ?? key, on: match, need: .text),
            .init("selectedContent on selectedContainer", selectedContent, on: selectedContainer, need: .text)
        ]
    }
}
