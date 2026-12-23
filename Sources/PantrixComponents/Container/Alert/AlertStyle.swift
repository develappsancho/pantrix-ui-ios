import PantrixFoundation
import SwiftUI

/// `PantrixAlert`'s geometry: its corners, the room round what it holds and between its parts, and the two lines its
/// variants draw.
public struct PantrixAlertStyle: PantrixStyleKey {
    /// The alert's corners.
    public var shape: PantrixShapeSpec?
    /// The room between the alert's edge and what it holds.
    public var padding: CGFloat?
    /// The room between the icon and the text, and between the text and the close button.
    public var contentGap: CGFloat?
    /// How thick the edge of an outlined alert is.
    public var borderWidth: CGFloat?
    /// How wide the bar of an accent alert is.
    public var accentWidth: CGFloat?
    /// The room between the alert's leading and trailing edges and what it holds, where it is not `padding`.
    public var horizontalPadding: CGFloat?
    /// The room between the alert's top and bottom edges and what it holds, where it is not `padding`.
    public var verticalPadding: CGFloat?
    /// How large the icon is: an icon's own size unless given.
    public var iconSize: PantrixIconSizeSpec?

    /// A style that sets what it is given of `shape`, `padding`, `contentGap`, `borderWidth`, `accentWidth`,
    /// `horizontalPadding`, `verticalPadding` and `iconSize`.
    public init(
        shape: PantrixShapeSpec? = nil,
        padding: CGFloat? = nil,
        contentGap: CGFloat? = nil,
        borderWidth: CGFloat? = nil,
        accentWidth: CGFloat? = nil,
        horizontalPadding: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil
    ) {
        self.shape = shape
        self.padding = padding
        self.contentGap = contentGap
        self.borderWidth = borderWidth
        self.accentWidth = accentWidth
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.iconSize = iconSize
    }

    public static let name = "alert"

    public static let preset = PantrixAlertStyle(
        shape: .medium,
        padding: 12,
        contentGap: 8,
        borderWidth: 1,
        accentWidth: 4
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixAlertStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixAlertStyle(
            shape: overrides.shape("alert.shape"),
            padding: overrides.dimension("alert.padding"),
            contentGap: overrides.dimension("alert.contentGap"),
            borderWidth: overrides.dimension("alert.borderWidth"),
            accentWidth: overrides.dimension("alert.accentWidth"),
            horizontalPadding: overrides.dimension("alert.horizontalPadding"),
            verticalPadding: overrides.dimension("alert.verticalPadding"),
            iconSize: overrides.iconSize("alert.iconSize")
        )
    }

    public func merged(with other: PantrixAlertStyle?) -> PantrixAlertStyle {
        PantrixAlertStyle(
            shape: other?.shape ?? shape,
            padding: other?.padding ?? padding,
            contentGap: other?.contentGap ?? contentGap,
            borderWidth: other?.borderWidth ?? borderWidth,
            accentWidth: other?.accentWidth ?? accentWidth,
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            iconSize: other?.iconSize ?? iconSize
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixAlertStyle {
        var style = self
        style.padding = padding.scaled(by: scale)
        style.contentGap = contentGap.scaled(by: scale)
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.verticalPadding = verticalPadding.scaled(by: scale)
        return style
    }
}

/// What a `PantrixAlert` is painted with, for one that does not take its tone's colours: a colour that is set is used,
/// and one that is left out stays the tone's.
public struct PantrixAlertColors: Hashable, Sendable {
    /// The alert's fill: the `container` of its tone's role, and none in an outlined alert.
    public var container: Color?
    /// The title and the message, what the action is drawn in unless it has a colour of its own, and the cross: the
    /// colour that reads on `container`.
    public var content: Color?
    /// What marks the tone: the icon, an outlined alert's edge unless `border` is given, and an accent alert's bar: the
    /// `color` of its tone's role.
    public var accent: Color?
    /// The edge all the way round the alert, where it is not the icon's colour.
    public var border: Color?
    /// The title, where it is written in a colour of its own.
    public var title: Color?

    /// Colours that set what they are given of `container`, `content`, `accent`, `border` and `title`.
    public init(
        container: Color? = nil,
        content: Color? = nil,
        accent: Color? = nil,
        border: Color? = nil,
        title: Color? = nil
    ) {
        self.container = container
        self.content = content
        self.accent = accent
        self.border = border
        self.title = title
    }
}

/// What an alert is painted with, every colour of it. What is nil is not the alert's to say, or is not drawn.
struct AlertPaint: Hashable {
    let container: Color
    let content: Color?
    let accent: Color
    let border: Color?
    let title: Color?

    init(
        _ own: PantrixAlertColors?,
        _ tone: PantrixAlertTone,
        _ variant: PantrixAlertVariant,
        in theme: PantrixColors
    ) {
        let role = tone.role(in: theme)
        let usual = variant == .outline ? Color.clear : role.container
        let written = variant == .outline ? nil : role.onContainer
        container = own?.container ?? usual
        if let given = own?.container, given != usual {
            content =
                own?.content ?? theme.contentColor(for: given) ?? (theme.isGround(given) ? theme.textPrimary : written)
            // On another role's fill the tone's own colour may not read: the marks take the colour it is paired with.
            accent = own?.accent ?? theme.contentColor(for: given) ?? role.color
        } else {
            content = own?.content ?? written
            accent = own?.accent ?? role.color
        }
        border = own?.border ?? (variant == .outline ? accent : nil)
        title = own?.title
    }
}
