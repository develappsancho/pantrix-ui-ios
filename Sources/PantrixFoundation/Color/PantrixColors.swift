import SwiftUI

/// One colour role: the colour at full strength, a softer container of the same hue, and what is drawn on each.
public struct PantrixColor: Hashable, Sendable {
    /// The role at full strength: a solid button's fill.
    public var color: Color
    /// Text and icons on `color`.
    public var onColor: Color
    /// The role softened: a soft button's fill, a tinted area.
    public var container: Color
    /// Text and icons on `container`.
    public var onContainer: Color

    /// - Parameters:
    ///   - color: The role at full strength.
    ///   - onColor: What is drawn on it.
    ///   - container: The role softened.
    ///   - onContainer: What is drawn on that.
    public init(color: Color, onColor: Color, container: Color, onContainer: Color) {
        self.color = color
        self.onColor = onColor
        self.container = container
        self.onContainer = onContainer
    }

    /// What is drawn on one of the role's two fills, or nil for a colour that is neither.
    func contentColor(for fill: Color) -> Color? {
        if fill == color { return onColor }
        return fill == container ? onContainer : nil
    }
}

/// The colour roles a theme draws everything in: what a colour is for, and never what it looks like.
///
/// A theme of an app's own starts from one of the two built-in sets and changes what is its own:
///
/// ```swift
/// var colors = PantrixColors.light
/// colors.primary = PantrixColor(color: brand, onColor: .white, container: pale, onContainer: deep)
/// ```
public struct PantrixColors: Hashable, Sendable {
    /// The brand's role: the main action, and what is selected.
    public var primary: PantrixColor
    /// The role for what went well: a completed step, a saved change.
    public var success: PantrixColor
    /// The role for neutral information: a hint, a notice.
    public var info: PantrixColor
    /// The role for what needs attention before it becomes a problem.
    public var warning: PantrixColor
    /// The role for what went wrong or cannot be undone: an error, a destructive button.
    public var danger: PantrixColor
    /// The role with no hue of its own, for what should not draw the eye.
    public var neutral: PantrixColor
    /// The app's own backdrop, behind everything: what a scaffold fills.
    public var background: Color
    /// A raised or grouped area: a card, a sheet, a dialog, a menu, a sidebar, a text field's box.
    public var surface: Color
    /// What is drawn on the theme's own grounds, `background` and `surface` alike, that is not text: an icon nothing
    /// else gives a colour, the press drawn over a checkbox. A text there is `textPrimary`.
    public var onSurface: Color
    /// The fill of a control that cannot be used: a disabled button, a disabled switch's track.
    public var disabledContainer: Color
    /// What is drawn on `disabledContainer`, and the marks and edges of anything disabled.
    public var disabledContent: Color
    /// The main text: what a text is drawn in on the theme's own grounds unless it is given a colour. On a fill a text
    /// takes the colour that reads on the fill.
    public var textPrimary: Color
    /// Text of less weight: supporting text, a divider's label.
    public var textSecondary: Color
    /// The text of what cannot be used, where it stands on no fill: the label of a disabled checkbox, a disabled link.
    public var textDisabled: Color
    /// Text on a fill of the theme's opposite tone: white in the default light theme, all but black in the dark.
    public var textInverse: Color
    /// The edge of a box that holds what says what it is: a text field, a chip. A soft line by design, below the 3:1
    /// that WCAG 1.4.11 asks of an edge that alone marks a control; a product that has to meet it gives a stronger
    /// colour here.
    public var border: Color
    /// That edge under a pointer: a notch stronger than `border`.
    public var borderHover: Color
    /// The mark of a control that is nothing but its mark: a checkbox's box, a radio button's ring, a switch that is
    /// off. At 3:1 against what it stands on, so that the control is seen before it is chosen.
    public var borderStrong: Color
    /// A line between items or sections, lighter than `border`: it separates, and marks no control's edge.
    public var divider: Color
    /// The ring around what has keyboard focus.
    public var focusRing: Color
    /// The dimming laid over the app behind a modal: a dialog, a sheet, a drawer.
    public var scrim: Color
    /// The colours a chart draws its series in, in the order it hands them out.
    ///
    /// They say nothing of what a series is, as a role does: a series that went wrong is drawn in `danger`, by its own
    /// colour. The default sets have ten, each at 3:1 against the set's grounds, in an order that keeps those next to
    /// each other apart for every kind of colour vision.
    public var chart: [Color] {
        didSet { Self.require(chart) }
    }

    /// Makes a set of every role: `primary`, `success`, `info`, `warning`, `danger` and `neutral`, the grounds
    /// `background` and `surface` with `onSurface`, the disabled pair `disabledContainer` and `disabledContent`, the
    /// texts `textPrimary`, `textSecondary`, `textDisabled` and `textInverse`, the lines `border`, `borderHover`,
    /// `borderStrong` and `divider`, the `focusRing`, the `scrim`, and the colours of a `chart`, at least one.
    public init(
        primary: PantrixColor,
        success: PantrixColor,
        info: PantrixColor,
        warning: PantrixColor,
        danger: PantrixColor,
        neutral: PantrixColor,
        background: Color,
        surface: Color,
        onSurface: Color,
        disabledContainer: Color,
        disabledContent: Color,
        textPrimary: Color,
        textSecondary: Color,
        textDisabled: Color,
        textInverse: Color,
        border: Color,
        borderHover: Color,
        borderStrong: Color,
        divider: Color,
        focusRing: Color,
        scrim: Color,
        chart: [Color]
    ) {
        Self.require(chart)
        self.primary = primary
        self.success = success
        self.info = info
        self.warning = warning
        self.danger = danger
        self.neutral = neutral
        self.background = background
        self.surface = surface
        self.onSurface = onSurface
        self.disabledContainer = disabledContainer
        self.disabledContent = disabledContent
        self.textPrimary = textPrimary
        self.textSecondary = textSecondary
        self.textDisabled = textDisabled
        self.textInverse = textInverse
        self.border = border
        self.borderHover = borderHover
        self.borderStrong = borderStrong
        self.divider = divider
        self.focusRing = focusRing
        self.scrim = scrim
        self.chart = chart
    }

    private static func require(_ chart: [Color]) {
        precondition(!chart.isEmpty, "A chart draws its first series in the first of its colours: there is none")
    }

    /// The colour of a chart's series: the colours of `chart` in their order, and from the first again past the last.
    ///
    /// - Parameter index: The series' place, counted from nought.
    public func chartColor(_ index: Int) -> Color {
        chart[((index % chart.count) + chart.count) % chart.count]
    }

    /// Every role of the set, in the order they are declared.
    public var roles: [PantrixColor] { [primary, success, info, warning, danger, neutral] }

    /// Whether the set is a dark one: its background is nearer to black than to white.
    package var isDark: Bool { ColorComponents(background).luminance < 0.5 }

    /// The one colour that whatever is drawn on a fill takes: a role's `onColor` on its colour and its `onContainer` on
    /// its container.
    ///
    /// It is nil where the set has no one colour for it: on its own grounds, where a text and an icon each have a
    /// colour of their own, and on a colour the set does not have. It goes by the colour alone, and a theme may use one
    /// colour twice, so the disabled pair is looked at after every role; `onSurface` used as a fill, as a tooltip is
    /// filled, takes `textInverse`.
    ///
    /// - Parameter container: The fill.
    public func contentColor(for container: Color) -> Color? {
        if isGround(container) { return nil }
        if let content = roles.lazy.compactMap({ $0.contentColor(for: container) }).first { return content }
        if container == onSurface { return textInverse }
        return container == disabledContainer ? disabledContent : nil
    }

    /// The colour to draw on a fill a component was given, where it was given none for what is drawn on it.
    ///
    /// A caller that fills a chip with a role's colour and says no more means the role's content with it. On the set's
    /// background or its surface what a component draws is written as a text is there. A fill the set does not have
    /// says nothing of what reads on it, and its content is the caller's to give.
    ///
    /// - Parameters:
    ///   - given: The fill the caller gave, or nil where it gave none.
    ///   - usual: The fill the component has without being given one. Given again, it changes nothing.
    ///   - otherwise: What the component draws on its usual fill, and on a fill this set has no pair for.
    public func contentColor(on given: Color?, usual: Color, otherwise: Color) -> Color {
        guard let given, given != usual else { return otherwise }
        return contentColor(for: given) ?? (isGround(given) ? textPrimary : otherwise)
    }

    /// Whether a colour is one of the set's own grounds: its background, or its surface.
    package func isGround(_ color: Color) -> Bool { color == background || color == surface }
}
