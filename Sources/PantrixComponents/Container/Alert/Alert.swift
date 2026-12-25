import PantrixFoundation
import SwiftUI

/// What an alert tells the person: one of the theme's colour roles, which also decides its icon and how it is
/// announced.
public enum PantrixAlertTone: CaseIterable, Hashable, Sendable {
    /// Something worth knowing that is neither good nor bad.
    case info
    /// Something that worked.
    case success
    /// Something to look at before it becomes a problem.
    case warning
    /// Something that failed. The one tone that interrupts what a screen reader is saying.
    case danger
    /// Something the app wants noticed, in the brand's colour, without an icon.
    case primary
    /// A note with no hue of its own, in the theme's grey, without an icon.
    case neutral

    func role(in colors: PantrixColors) -> PantrixColor {
        switch self {
        case .info: colors.info
        case .success: colors.success
        case .warning: colors.warning
        case .danger: colors.danger
        case .primary: colors.primary
        case .neutral: colors.neutral
        }
    }

    var icon: PantrixVector? {
        switch self {
        case .info: .info
        case .success: .success
        case .warning: .warning
        case .danger: .error
        case .primary, .neutral: nil
        }
    }
}

/// How an alert is drawn, so that it can be seen on whatever it stands on.
public enum PantrixAlertVariant: CaseIterable, Hashable, Sendable {
    /// The tone's pale fill: what a page wants.
    case soft
    /// An edge in the tone's colour and no fill: for a card or a dialog, whose own fill a pale one would be lost on.
    case outline
    /// The pale fill with a bar down its leading edge: for alerts one under another.
    case accent
}

/// Where an alert's action stands.
public enum PantrixAlertActionPlacement: CaseIterable, Hashable, Sendable {
    /// Under the message, at the end of the text's room: what a narrow window wants.
    case under
    /// At the alert's end, beside the text: for an alert of a line or two in a wide window.
    case end
}

/// A message about what the person is doing, shown beside the thing it is about: the form that was just sent, the row
/// that is about to be deleted.
///
/// It stands in the content and stays until the caller stops showing it. A message that comes and goes over the app is
/// a snackbar, and one the person has to answer a dialog.
///
/// ```swift
/// PantrixAlert(
///     String(localized: "Your card runs out this month."),
///     tone: .warning,
///     title: String(localized: "Check your payment"),
///     tagKey: "card"
/// ) {
///     PantrixButton(String(localized: "Update"), variant: .outline, size: .small) { update() }
/// }
/// ```
public struct PantrixAlert<Action: View>: View {
    private var around = Surroundings()
    @Environment(\.dynamicTypeSize) private var typeSize
    private let message: AttributedString
    private let tone: PantrixAlertTone
    private let variant: PantrixAlertVariant
    private let title: String?
    private let icon: PantrixVector?
    private let announces: Bool
    private let style: PantrixAlertStyle?
    private let colors: PantrixAlertColors?
    private let textStyle: PantrixTextStyle?
    private let actionPlacement: PantrixAlertActionPlacement
    private let tagKey: String?
    private let onDismiss: (() -> Void)?
    private let action: Action

    /// - Parameters:
    ///   - message: What happened, or what to know: a sentence or two.
    ///   - tone: What the alert tells: its colours, its icon and the way it is announced.
    ///   - variant: How it is drawn: a pale fill, an edge alone, or the fill with a bar.
    ///   - title: A line above the message, in a heavier type.
    ///   - icon: The mark before the text: the tone's own unless given.
    ///   - showIcon: Whether there is a mark at all. A primary and a neutral alert have none of their own.
    ///   - announce: Whether a screen reader is told as the alert appears or changes. Turn it off for one that was
    ///     there before the person came.
    ///   - style: This alert's own changes to the theme's `PantrixAlertStyle`.
    ///   - colors: The alert's own colours, in place of its tone's.
    ///   - textStyle: What the message is set in, and the title in its bold: the theme's `body` unless given.
    ///   - actionPlacement: Where `action` stands: under the message, or beside it.
    ///   - tagKey: The alert's automation key: it is `Alert_<tagKey>` and its close button `AlertClose_<tagKey>`.
    ///     Without one they have no tag.
    ///   - action: What the person can do about it: one or two small buttons.
    ///   - onDismiss: What the close button does, or nil for an alert without one.
    public init(
        _ message: String,
        tone: PantrixAlertTone = .info,
        variant: PantrixAlertVariant = .soft,
        title: String? = nil,
        icon: PantrixVector? = nil,
        showIcon: Bool = true,
        announce: Bool = true,
        style: PantrixAlertStyle? = nil,
        colors: PantrixAlertColors? = nil,
        textStyle: PantrixTextStyle? = nil,
        actionPlacement: PantrixAlertActionPlacement = .under,
        tagKey: String? = nil,
        @ViewBuilder action: () -> Action = { EmptyView() },
        onDismiss: (() -> Void)? = nil
    ) {
        self.init(
            AttributedString(message),
            tone: tone,
            variant: variant,
            title: title,
            icon: icon,
            showIcon: showIcon,
            announce: announce,
            style: style,
            colors: colors,
            textStyle: textStyle,
            actionPlacement: actionPlacement,
            tagKey: tagKey,
            action: action,
            onDismiss: onDismiss
        )
    }

    /// Makes an alert whose message has more in it than words: a value set as code, a word in bold, a link.
    ///
    /// - Parameters:
    ///   - message: What happened, or what to know.
    ///   - tone: What the alert tells: its colours, its icon and the way it is announced.
    ///   - variant: How it is drawn: a pale fill, an edge alone, or the fill with a bar.
    ///   - title: A line above the message, in a heavier type.
    ///   - icon: The mark before the text: the tone's own unless given.
    ///   - showIcon: Whether there is a mark at all.
    ///   - announce: Whether a screen reader is told as the alert appears or changes.
    ///   - style: This alert's own changes to the theme's `PantrixAlertStyle`.
    ///   - colors: The alert's own colours, in place of its tone's.
    ///   - textStyle: What the message is set in, and the title in its bold: the theme's `body` unless given.
    ///   - actionPlacement: Where `action` stands: under the message, or beside it.
    ///   - tagKey: The alert's automation key: it is `Alert_<tagKey>` and its close button `AlertClose_<tagKey>`.
    ///   - action: What the person can do about it: one or two small buttons.
    ///   - onDismiss: What the close button does, or nil for an alert without one.
    public init(
        _ message: AttributedString,
        tone: PantrixAlertTone = .info,
        variant: PantrixAlertVariant = .soft,
        title: String? = nil,
        icon: PantrixVector? = nil,
        showIcon: Bool = true,
        announce: Bool = true,
        style: PantrixAlertStyle? = nil,
        colors: PantrixAlertColors? = nil,
        textStyle: PantrixTextStyle? = nil,
        actionPlacement: PantrixAlertActionPlacement = .under,
        tagKey: String? = nil,
        @ViewBuilder action: () -> Action = { EmptyView() },
        onDismiss: (() -> Void)? = nil
    ) {
        self.message = message
        self.tone = tone
        self.variant = variant
        self.title = title
        self.icon = showIcon ? icon ?? tone.icon : nil
        announces = announce
        self.style = style
        self.colors = colors
        self.textStyle = textStyle
        self.actionPlacement = actionPlacement
        self.tagKey = tagKey
        self.onDismiss = onDismiss
        self.action = action()
    }

    private var isBeside: Bool { actionPlacement == .end && Action.self != EmptyView.self }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixAlertStyle.self, override: style)
        let paint = AlertPaint(colors, tone, variant, in: theme.colors)
        let shape = theme.shape(resolved.shape ?? .medium)
        let bar = variant == .accent ? resolved.accentWidth ?? 0 : 0
        parts(resolved, paint)
            // What stands on no fill is drawn as it is anywhere on what the alert stands on.
            .environment(\.pantrixContentColor, paint.content ?? around.contentColor)
            .tint(paint.content ?? around.contentColor ?? theme.colors.textPrimary)
            .padding(.horizontal, resolved.horizontalPadding ?? resolved.padding ?? 0)
            .padding(.vertical, resolved.verticalPadding ?? resolved.padding ?? 0)
            .padding(.leading, bar)
            .background(alignment: .leading) { paint.accent.frame(width: bar) }
            .background(paint.container)
            .clipShape(shape)
            .edge(paint.border, width: resolved.borderWidth ?? 0, in: shape)
            .accessibilityElement(children: .contain)
            .checkContrast("Alert") {
                (paint.content.map { [.init("content on container", $0, on: paint.container, need: .text)] } ?? [])
                    + [.init("accent on container", paint.accent, on: paint.container, need: .mark)]
            }
            .pantrixTestTag(around.tag("Alert", tagKey))
            .modifier(WayOut(isOn: onDismiss != nil, leave: dismiss))
            .onChange(of: words, initial: true) {
                if announces { announce(words, isUrgent: tone == .danger, waits: true) }
            }
    }

    /// What a screen reader says as the alert appears.
    private var words: String {
        [title, String(message.characters)].compactMap(\.self).joined(separator: around.theme.strings.sentenceSeparator)
    }

    private func parts(_ style: PantrixAlertStyle, _ paint: AlertPaint) -> some View {
        let theme = around.theme
        let gap = style.contentGap ?? 0
        let type = (textStyle ?? theme.typography.body).withNoColor
        let baseline = type.resolved(for: typeSize).baseline
        let size = theme.iconSize(style.iconSize ?? theme.style(PantrixIconStyle.self).size ?? .extraLarge)
        return HStack(alignment: isBeside ? .center : .firstTextBaseline, spacing: gap) {
            HStack(alignment: .firstTextBaseline, spacing: gap) {
                if let icon { PantrixIcon(icon, size: size, tint: paint.accent).onTheFirstLine(baseline) }
                text(style, type, title: paint.title, leastHeight: size)
            }
            if isBeside { actions(style) }
            if onDismiss != nil {
                CloseButton(
                    size: .small,
                    ink: paint.content ?? around.contentColor ?? theme.colors.onSurface,
                    tag: around.tag("AlertClose", tagKey),
                    action: dismiss
                )
                .onTheFirstLine(baseline)
            }
        }
    }

    /// The words, the first line as tall as the icon beside it: an alert without an icon is as tall as one with it.
    private func text(
        _ style: PantrixAlertStyle,
        _ type: PantrixTextStyle,
        title ink: Color?,
        leastHeight: CGFloat
    ) -> some View {
        let spacing = around.theme.spacing
        return VStack(alignment: .leading, spacing: spacing.xs) {
            VStack(alignment: .leading, spacing: spacing.xs) {
                if let title {
                    PantrixText(title, style: type.merged(with: PantrixTextStyle(weight: .bold)), color: ink)
                        .frame(minHeight: leastHeight)
                }
                PantrixText(message, style: type).frame(minHeight: title == nil ? leastHeight : nil)
            }
            // Heard as one, but for a message with a link in it, which has to be reached.
            .accessibilityElement(children: message.runs.contains { $0.link != nil } ? .contain : .combine)
            if !isBeside, Action.self != EmptyView.self {
                actions(style).padding(.top, spacing.xs).frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The buttons, as large as they are drawn: the room round the alert's text is not theirs to widen. A finger has
    /// the room it needs all the same, in the alert's own padding and up to the middle between two buttons.
    private func actions(_ style: PantrixAlertStyle) -> some View {
        var platform = around.theme.platform
        let gap = around.theme.spacing.sm
        let reach = PressesBeyond(
            min: platform.minTouchTarget,
            beyond: CGSize(width: gap / 2, height: style.verticalPadding ?? style.padding ?? 0)
        )
        platform.minTouchTarget = 0
        return PantrixTheme(platform: platform) {
            HStack(spacing: gap) { action }
        }
        .environment(\.pantrixContentColor, around.contentColor)
        .environment(\.pressesBeyond, reach)
    }

    private func dismiss() {
        around.track(
            "Alert",
            "dismiss",
            tag: around.tag("Alert", tagKey),
            props: ["tone": eventWord(tone), "variant": eventWord(variant)]
        )
        onDismiss?()
    }
}

extension PantrixTextStyle {
    /// This style without a colour of its own, for a text whose colour is its component's.
    var withNoColor: PantrixTextStyle {
        var style = self
        style.color = nil
        return style
    }
}

/// Lets a screen reader leave something with its own gesture, where it can be left.
private struct WayOut: ViewModifier {
    let isOn: Bool
    let leave: () -> Void

    func body(content: Content) -> some View {
        if isOn { content.accessibilityAction(.escape, leave) } else { content }
    }
}
