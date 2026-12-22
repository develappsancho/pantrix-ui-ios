import SwiftUI

/// Nine type roles: eight from the largest to the smallest, and `code` beside them, a label's size in a monospaced
/// family.
///
/// `display > headline > title > callout > body > label > footnote > caption`
public struct PantrixTypography: Hashable, Sendable {
    /// Page title. Typically one a screen.
    public var display: PantrixTextStyle
    /// Section heading.
    public var headline: PantrixTextStyle
    /// Card, panel or dialog title.
    public var title: PantrixTextStyle
    /// Emphasised body: a lead paragraph, an empty state's description.
    public var callout: PantrixTextStyle
    /// Body text: a paragraph, a description, what a field is typed in.
    public var body: PantrixTextStyle
    /// Control label: button, navigation item, form field label, tab. The base text, which a text given no style is set
    /// in.
    public var label: PantrixTextStyle
    /// Supporting text: a form's help, an error's explanation.
    public var footnote: PantrixTextStyle
    /// Metadata: a timestamp, a counter, a table cell's detail.
    public var caption: PantrixTextStyle
    /// Text that is an identity: a code block's lines, a JSON view, an event's name.
    public var code: PantrixTextStyle

    /// Makes a scale of its nine roles: `display`, `headline`, `title`, `callout`, `body`, `label`, `footnote`,
    /// `caption` and `code`.
    public init(
        display: PantrixTextStyle,
        headline: PantrixTextStyle,
        title: PantrixTextStyle,
        callout: PantrixTextStyle,
        body: PantrixTextStyle,
        label: PantrixTextStyle,
        footnote: PantrixTextStyle,
        caption: PantrixTextStyle,
        code: PantrixTextStyle
    ) {
        self.display = display
        self.headline = headline
        self.title = title
        self.callout = callout
        self.body = body
        self.label = label
        self.footnote = footnote
        self.caption = caption
        self.code = code
    }

    /// Pantrix's type scale in families of an app's own: the scale's sizes and weights, in another face.
    ///
    /// - Parameters:
    ///   - family: What every role is set in but the ones below.
    ///   - headingFamily: What `display`, `headline` and `title` are set in: `family` unless given.
    ///   - codeFamily: What `code` is set in: the system's monospaced face unless given.
    public init(
        family: PantrixFontFamily,
        headingFamily: PantrixFontFamily? = nil,
        codeFamily: PantrixFontFamily = .monospaced
    ) {
        func style(
            _ family: PantrixFontFamily,
            _ weight: Font.Weight,
            size: CGFloat,
            lineHeight: CGFloat,
            letterSpacing: CGFloat = 0
        ) -> PantrixTextStyle {
            PantrixTextStyle(
                family: family,
                weight: weight,
                size: size,
                lineHeight: lineHeight,
                letterSpacing: letterSpacing
            )
        }
        let heading = headingFamily ?? family
        self.init(
            display: style(heading, .bold, size: 36, lineHeight: 42, letterSpacing: -0.75),
            headline: style(heading, .bold, size: 28, lineHeight: 34, letterSpacing: -0.5),
            title: style(heading, .semibold, size: 22, lineHeight: 28, letterSpacing: -0.2),
            callout: style(family, .medium, size: 18, lineHeight: 26),
            body: style(family, .medium, size: 16, lineHeight: 24),
            label: style(family, .medium, size: 14, lineHeight: 20),
            footnote: style(family, .medium, size: 12, lineHeight: 16),
            caption: style(family, .medium, size: 11, lineHeight: 14, letterSpacing: 0.1),
            code: style(codeFamily, .medium, size: 14, lineHeight: 20)
        )
    }

    /// Pantrix's type scale in a typeface of an app's own, and its `code` in another where one is given.
    ///
    /// - Parameters:
    ///   - typeface: What every role but `code` is set in.
    ///   - codeTypeface: What `code` is set in: the system's monospaced face unless given.
    public init(typeface: PantrixTypeface, codeTypeface: PantrixTypeface? = nil) {
        self.init(
            family: .typeface(typeface),
            codeFamily: codeTypeface.map(PantrixFontFamily.typeface) ?? .monospaced
        )
    }

    /// Pantrix's type scale in its own face, Plus Jakarta Sans.
    public static let standard = PantrixTypography(typeface: .standard)

    /// The style of a role on this scale.
    ///
    /// - Parameter role: The role.
    public subscript(role: PantrixTypeRole) -> PantrixTextStyle {
        switch role {
        case .display: display
        case .headline: headline
        case .title: title
        case .callout: callout
        case .body: body
        case .label: label
        case .footnote: footnote
        case .caption: caption
        case .code: code
        }
    }
}

/// A role of the type scale, by its job: what a component's style names where it says which type a text of it is set
/// in, without holding a typeface.
public enum PantrixTypeRole: CaseIterable, Hashable, Sendable {
    /// The scale's `display`.
    case display
    /// The scale's `headline`.
    case headline
    /// The scale's `title`.
    case title
    /// The scale's `callout`.
    case callout
    /// The scale's `body`.
    case body
    /// The scale's `label`.
    case label
    /// The scale's `footnote`.
    case footnote
    /// The scale's `caption`.
    case caption
    /// The scale's `code`.
    case code
}
