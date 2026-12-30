import PantrixFoundation
import SwiftUI

/// The line a `PantrixListItem` draws under itself, which parts it from the row under it.
public enum PantrixListItemDivider: CaseIterable, Hashable, Sendable {
    /// No line: the rows are parted by their room, or by what the list draws between them.
    case none
    /// A line under the whole row, from one side to the other.
    case full
    /// A line under the row from where its text starts, past what leads it, as iOS's lists draw theirs.
    case inset
}

/// How tall a `PantrixListItem` is at the least: four steps of one family, which a screen chooses by what the row is
/// for. A row of two or three lines is a step's own taller one.
public enum PantrixListItemSize: CaseIterable, Hashable, Sendable {
    /// The densest row: an item of a menu, among others like it.
    case extraSmall
    /// A dense row: a pane's actions, a list read at a glance.
    case small
    /// The platform's own row: what a list item is unless told.
    case medium
    /// A tall row: one that leads with a larger mark, or reads a figure.
    case large
}

/// Which control a `PantrixListItem` that takes `checked` is as a whole.
public enum PantrixListItemControl: CaseIterable, Hashable, Sendable {
    /// A switch: a setting that is on or off and takes effect at once.
    case `switch`
    /// A checkbox: one of several rows of which any may be chosen, or a choice a form is sent with.
    case checkbox
}

/// A row of a list: a title, with what leads it, what ends it and a line or two under it, as a list of messages, of
/// settings or of results has.
///
/// What `leading` and `trailing` hold stands beside the text, in the middle of a row of one or two lines and at the top
/// of a row of three. A `chevron` says the row leads on.
///
/// A row with an `action` is pressed as one target. A `selected` row is filled in the primary role's container and
/// written in what is paired with it, and says so to a screen reader, which hears the row as one: the overline, the
/// title, the trailing text and the supporting text, in that order. What stands in `trailing` and `supportingLeading`,
/// a switch, a button or a tag, stays one of its own. A row that is the switch or the checkbox itself, pressed anywhere
/// on it, is made with `checked`.
///
/// ```swift
/// PantrixListItem(
///     message.from,
///     supportingText: message.subject,
///     trailingText: message.time,
///     selected: message.id == open,
///     divider: .inset
/// ) {
///     open = message.id
/// } leading: {
///     PantrixAvatar(accessibilityLabel: nil, initials: message.from)
/// }
/// ```
public struct PantrixListItem<Leading: View, Trailing: View>: View {
    private var around = Surroundings()
    /// How far from the row's leading edge its text starts.
    @State private var textStart: CGFloat = 0
    @Environment(\.layoutDirection) private var direction
    @Kept private var words: ListItemWords
    private let chevron: Bool
    private let selected: Bool
    private let divider: PantrixListItemDivider
    private let style: PantrixListItemStyle?
    private let colors: PantrixListItemColors?
    private let size: PantrixListItemSize
    private let tagKey: String?
    private let action: (() -> Void)?
    private let leading: Leading
    private let trailing: Trailing
    /// What the row turns, where it is a switch or a checkbox as a whole.
    private var toggle: ListItemToggle?

    /// - Parameters:
    ///   - headline: What the row is, in a few words: its name for a screen reader.
    ///   - supportingText: A line or two under the title, in a smaller and quieter type: what the row says more.
    ///   - overline: A short line over the title, in the theme's caption: a category, a date.
    ///   - trailingText: A short text at the end of the title's line, on its baseline: a time, a count, a setting's
    ///     value.
    ///   - chevron: Whether a chevron ends the row, after `trailing`, for a row that leads on to another screen.
    ///   - selected: Whether the row is the one chosen, as the message shown beside a list is.
    ///   - divider: The line the row draws under itself.
    ///   - supportingMaxLines: How many lines `supportingText` runs to before it is cut.
    ///   - style: This row's own changes to the theme's `PantrixListItemStyle`.
    ///   - colors: The row's own colours, in place of the theme's.
    ///   - headlineStyle: What the title is set in: the style's `headlineRole` unless given.
    ///   - supportingTextStyle: What the supporting text is set in: the style's `supportingRole` unless given.
    ///   - trailingTextStyle: What `trailingText` is set in: as the supporting text is unless given.
    ///   - size: How tall the row is at the least.
    ///   - headlineMaxLines: How many lines the title runs to before it is cut, or nil for as many as it needs.
    ///   - tagKey: The row's automation key: it is `ListItem_<tagKey>`.
    ///   - action: Runs when the row is pressed. Nil is a row that is read and not pressed.
    ///   - leading: What leads the row: an icon, an avatar, a picture. It is given the row's quiet colour.
    ///   - trailing: What ends the row: a badge, a button, a switch. It is given the row's quiet colour.
    ///   - supportingLeading: What stands before `supportingText` on its line: a tag, a small icon, a dot. It is given
    ///     the row's quiet colour and stands in the middle of the text's first line, and where the two have no room it
    ///     is the text that is cut.
    public init<SupportingLeading: View>(
        _ headline: String,
        supportingText: String? = nil,
        overline: String? = nil,
        trailingText: String? = nil,
        chevron: Bool = false,
        selected: Bool = false,
        divider: PantrixListItemDivider = .none,
        supportingMaxLines: Int = 2,
        style: PantrixListItemStyle? = nil,
        colors: PantrixListItemColors? = nil,
        headlineStyle: PantrixTextStyle? = nil,
        supportingTextStyle: PantrixTextStyle? = nil,
        trailingTextStyle: PantrixTextStyle? = nil,
        size: PantrixListItemSize = .medium,
        headlineMaxLines: Int? = nil,
        tagKey: String? = nil,
        action: (() -> Void)? = nil,
        @ViewBuilder leading: () -> Leading = { EmptyView() },
        @ViewBuilder trailing: () -> Trailing = { EmptyView() },
        @ViewBuilder supportingLeading: @escaping () -> SupportingLeading = { EmptyView() }
    ) {
        self.init(
            AttributedString(headline),
            supportingText: supportingText,
            overline: overline,
            trailingText: trailingText,
            chevron: chevron,
            selected: selected,
            divider: divider,
            supportingMaxLines: supportingMaxLines,
            style: style,
            colors: colors,
            headlineStyle: headlineStyle,
            supportingTextStyle: supportingTextStyle,
            trailingTextStyle: trailingTextStyle,
            size: size,
            headlineMaxLines: headlineMaxLines,
            tagKey: tagKey,
            action: action,
            leading: leading,
            trailing: trailing,
            supportingLeading: supportingLeading
        )
    }

    /// Makes a row whose title has more in it than words: a word marked where a search found it, a part in bold.
    ///
    /// - Parameters:
    ///   - headline: What the row is, with its attributes: its name for a screen reader.
    ///   - supportingText: A line or two under the title: what the row says more.
    ///   - overline: A short line over the title: a category, a date.
    ///   - trailingText: A short text at the end of the title's line, on its baseline.
    ///   - chevron: Whether a chevron ends the row, for a row that leads on to another screen.
    ///   - selected: Whether the row is the one chosen.
    ///   - divider: The line the row draws under itself.
    ///   - supportingMaxLines: How many lines `supportingText` runs to before it is cut.
    ///   - style: This row's own changes to the theme's `PantrixListItemStyle`.
    ///   - colors: The row's own colours, in place of the theme's.
    ///   - headlineStyle: What the title is set in: the style's `headlineRole` unless given.
    ///   - supportingTextStyle: What the supporting text is set in: the style's `supportingRole` unless given.
    ///   - trailingTextStyle: What `trailingText` is set in: as the supporting text is unless given.
    ///   - size: How tall the row is at the least.
    ///   - headlineMaxLines: How many lines the title runs to before it is cut, or nil for as many as it needs.
    ///   - tagKey: The row's automation key: it is `ListItem_<tagKey>`.
    ///   - action: Runs when the row is pressed. Nil is a row that is read and not pressed.
    ///   - leading: What leads the row: an icon, an avatar, a picture.
    ///   - trailing: What ends the row: a badge, a button, a switch.
    ///   - supportingLeading: What stands before `supportingText` on its line: a tag, a small icon, a dot.
    public init<SupportingLeading: View>(
        _ headline: AttributedString,
        supportingText: String? = nil,
        overline: String? = nil,
        trailingText: String? = nil,
        chevron: Bool = false,
        selected: Bool = false,
        divider: PantrixListItemDivider = .none,
        supportingMaxLines: Int = 2,
        style: PantrixListItemStyle? = nil,
        colors: PantrixListItemColors? = nil,
        headlineStyle: PantrixTextStyle? = nil,
        supportingTextStyle: PantrixTextStyle? = nil,
        trailingTextStyle: PantrixTextStyle? = nil,
        size: PantrixListItemSize = .medium,
        headlineMaxLines: Int? = nil,
        tagKey: String? = nil,
        action: (() -> Void)? = nil,
        @ViewBuilder leading: () -> Leading = { EmptyView() },
        @ViewBuilder trailing: () -> Trailing = { EmptyView() },
        @ViewBuilder supportingLeading: @escaping () -> SupportingLeading = { EmptyView() }
    ) {
        words = ListItemWords(
            title: headline,
            supporting: supportingText,
            overline: overline,
            trailing: trailingText,
            titleStyle: headlineStyle,
            supportingStyle: supportingTextStyle,
            trailingStyle: trailingTextStyle,
            titleLines: headlineMaxLines,
            supportingLines: supportingMaxLines,
            supportingMark: slot(supportingLeading)
        )
        self.chevron = chevron
        self.selected = selected
        self.divider = divider
        self.style = style
        self.colors = colors
        self.size = size
        self.tagKey = tagKey
        self.action = action
        self.leading = leading()
        self.trailing = trailing()
    }

    public var body: some View {
        let theme = around.theme
        let look = theme.style(PantrixListItemStyle.self, override: style)
        let paint = ListItemPaint(
            colors,
            isSelected: selected,
            isEnabled: around.isEnabled,
            around: around.written,
            in: theme.colors
        )
        let shape = theme.shape(look.shape ?? .fixed(.rectangle))
        let tag = around.tag("ListItem", tagKey)
        row(look, paint)
            .padding(.horizontal, look.horizontalPadding)
            .padding(.vertical, look.verticalPadding)
            .frame(minHeight: leastHeight(look[size]))
            .coordinateSpace(.named(rowSpace))
            .modifier(
                RowPress(
                    paint: RowPaint(fill: paint.fill, ink: paint.ink, ring: paint.ring, shape: shape),
                    label: spoken,
                    isSelected: selected,
                    state: toggle.map { $0.isOn ? theme.strings.on : theme.strings.off },
                    tag: tag,
                    action: press(tag)
                )
            )
            .overlay(alignment: .bottomLeading) { line(paint) }
            .checkName("ListItem", name: String(words.title.characters))
            .checkContrast("ListItem") { [isEnabled = around.isEnabled] in
                guard isEnabled else { return [] }
                return [
                    .init("title on its fill", paint.ink, on: paint.fill ?? .clear, need: .text),
                    .init("supporting text on its fill", paint.quiet, on: paint.fill ?? .clear, need: .text)
                ]
            }
    }

    private func press(_ tag: String?) -> (() -> Void)? {
        if let toggle {
            guard !toggle.isReadOnly else { return nil }
            return {
                let isOn = !toggle.isOn
                around.theme.haptics.perform(isOn ? .toggleOn : .toggleOff)
                around.track("ListItem", "toggle", tag: tag, props: ["checked": "\(isOn)"])
                toggle.checked.wrappedValue = isOn
            }
        }
        return action.map { action in
            {
                around.track("ListItem", "click", tag: tag)
                action()
            }
        }
    }

    /// The least height of the row, and never under the platform's touch target where it is pressed.
    private func leastHeight(_ style: PantrixListItemSizeStyle) -> CGFloat {
        let least =
            switch words.count {
            case 1: style.oneLineHeight
            case 2: style.twoLineHeight
            default: style.threeLineHeight
            }
        let isPressed = action != nil || toggle?.isReadOnly == false
        return max(least ?? 0, isPressed ? around.theme.platform.minTouchTarget : 0)
    }

    private var spoken: String {
        around.theme.strings.listed(
            words.overline,
            String(words.title.characters),
            words.trailing,
            words.supporting
        )
    }

    private func row(_ look: PantrixListItemStyle, _ paint: ListItemPaint) -> some View {
        let asTheRow = PressedAsTheRow(action: around.isEnabled ? press(around.tag("ListItem", tagKey)) : nil)
        // A row of three lines is read from its top, and what leads it stands there; a row of fewer, in its middle.
        return HStack(alignment: words.count > 2 ? .top : .center, spacing: look.gap) {
            if let toggle, toggle.position == .start { ControlMark(toggle: toggle) }
            if Leading.self != EmptyView.self {
                leading.environment(\.pantrixContentColor, paint.quiet).seenOnly()
            }
            ListItemText(words: words, look: look, paint: paint, asTheRow: asTheRow)
                .frame(maxWidth: .infinity, alignment: .leading)
                .onGeometryChange(for: CGFloat.self) { [direction] place in
                    guard let row = place.bounds(of: .named(rowSpace)) else { return 0 }
                    return direction == .rightToLeft ? row.maxX - place.size.width : -row.minX
                } action: {
                    textStart = $0
                }
            if Trailing.self != EmptyView.self {
                trailing.environment(\.pantrixContentColor, paint.quiet).modifier(asTheRow)
            }
            if let toggle, toggle.position == .end { ControlMark(toggle: toggle) }
            if chevron {
                PantrixIcon(.chevronForward, size: around.theme.iconSize(look.chevronSize ?? .large), tint: paint.quiet)
                    .seenOnly()
            }
        }
    }

    @ViewBuilder
    private func line(_ paint: ListItemPaint) -> some View {
        if divider != .none {
            paint.divider.frame(height: hairline)
                .padding(.leading, divider == .inset ? textStart : 0)
                .accessibilityHidden(true)
        }
    }
}

extension PantrixListItem where Trailing == EmptyView {
    /// Makes a row that is a switch or a checkbox as a whole: a setting among settings that lead on, or one of several
    /// rows to be chosen.
    ///
    /// It is laid out as every other row is, so that a page of settings lines up whatever each row does. A press
    /// anywhere on it turns it, and a screen reader hears one control, named by the row's words, that says whether it
    /// is on. A row with a switch in `trailing` is two things instead: a row, and a switch at its end that is pressed
    /// by itself.
    ///
    /// ```swift
    /// PantrixListItem(
    ///     String(localized: "Dark mode"),
    ///     checked: $settings.isDark,
    ///     supportingText: String(localized: "Follows the device unless it is on"),
    ///     tagKey: "dark_mode"
    /// )
    /// ```
    ///
    /// - Parameters:
    ///   - headline: What the row is, in a few words: the control's name for a screen reader.
    ///   - checked: Whether the control is on.
    ///   - readOnly: Whether it only shows what was chosen: it takes no press and no focus, and is not drawn as
    ///     disabled.
    ///   - control: Which control the row is: a switch, as a setting is, or a checkbox, as one of several rows is.
    ///   - controlPosition: Where the control stands: at the row's end, or before everything else in it.
    ///   - supportingText: A line or two under the title, in a smaller and quieter type: what the setting does.
    ///   - overline: A short line over the title, in the theme's caption.
    ///   - trailingText: A short text at the end of the title's line, on its baseline: what the setting comes to now.
    ///   - divider: The line the row draws under itself.
    ///   - supportingMaxLines: How many lines `supportingText` runs to before it is cut.
    ///   - style: This row's own changes to the theme's `PantrixListItemStyle`.
    ///   - colors: The row's own colours, in place of the theme's. The control is in the theme's.
    ///   - headlineStyle: What the title is set in: the style's `headlineRole` unless given.
    ///   - supportingTextStyle: What the supporting text is set in: the style's `supportingRole` unless given.
    ///   - trailingTextStyle: What `trailingText` is set in: as the supporting text is unless given.
    ///   - size: How tall the row is at the least.
    ///   - headlineMaxLines: How many lines the title runs to before it is cut, or nil for as many as it needs.
    ///   - tagKey: The row's automation key: it is `ListItem_<tagKey>`.
    ///   - leading: What leads the row: an icon, an avatar, a picture. It is given the row's quiet colour.
    ///   - supportingLeading: What stands before `supportingText` on its line: a tag, a small icon, a dot.
    public init<SupportingLeading: View>(
        _ headline: String,
        checked: Binding<Bool>,
        readOnly: Bool = false,
        control: PantrixListItemControl = .switch,
        controlPosition: PantrixControlPosition = .end,
        supportingText: String? = nil,
        overline: String? = nil,
        trailingText: String? = nil,
        divider: PantrixListItemDivider = .none,
        supportingMaxLines: Int = 2,
        style: PantrixListItemStyle? = nil,
        colors: PantrixListItemColors? = nil,
        headlineStyle: PantrixTextStyle? = nil,
        supportingTextStyle: PantrixTextStyle? = nil,
        trailingTextStyle: PantrixTextStyle? = nil,
        size: PantrixListItemSize = .medium,
        headlineMaxLines: Int? = nil,
        tagKey: String? = nil,
        @ViewBuilder leading: () -> Leading = { EmptyView() },
        @ViewBuilder supportingLeading: @escaping () -> SupportingLeading = { EmptyView() }
    ) {
        self.init(
            headline,
            supportingText: supportingText,
            overline: overline,
            trailingText: trailingText,
            divider: divider,
            supportingMaxLines: supportingMaxLines,
            style: style,
            colors: colors,
            headlineStyle: headlineStyle,
            supportingTextStyle: supportingTextStyle,
            trailingTextStyle: trailingTextStyle,
            size: size,
            headlineMaxLines: headlineMaxLines,
            tagKey: tagKey,
            leading: leading,
            supportingLeading: supportingLeading
        )
        toggle = ListItemToggle(checked: checked, isReadOnly: readOnly, control: control, position: controlPosition)
    }
}

/// What a row that is a control as a whole turns.
private struct ListItemToggle {
    let checked: Binding<Bool>
    let isReadOnly: Bool
    let control: PantrixListItemControl
    let position: PantrixControlPosition

    var isOn: Bool { checked.wrappedValue }
}

/// The control as it is drawn, for the row that is it: it takes no press and says nothing.
private struct ControlMark: View {
    let toggle: ListItemToggle
    private var around = Surroundings()

    init(toggle: ListItemToggle) { self.toggle = toggle }

    var body: some View {
        Group {
            switch toggle.control {
            case .switch: SwitchMark(isOn: toggle.isOn)
            case .checkbox:
                CheckboxBox(
                    state: toggle.isOn ? .on : .off,
                    paint: CheckboxPaint(nil, in: around.colors, isEnabled: around.isEnabled, isInError: false),
                    style: around.theme.style(PantrixCheckboxStyle.self),
                    isFocused: false
                )
            }
        }
        .seenOnly()
    }
}

/// The row's own coordinates, by name.
private let rowSpace = "PantrixListItem"

/// What a row says, and what each part of it is set in where that is not the style's.
struct ListItemWords {
    let title: AttributedString
    let supporting: String?
    let overline: String?
    let trailing: String?
    let titleStyle: PantrixTextStyle?
    let supportingStyle: PantrixTextStyle?
    let trailingStyle: PantrixTextStyle?
    let titleLines: Int?
    let supportingLines: Int
    /// What stands before the supporting text on its line.
    let supportingMark: (() -> AnyView)?

    /// How many lines one over the other they are, each counted once however long it is.
    var count: Int { 1 + (overline == nil ? 0 : 1) + (supporting == nil && supportingMark == nil ? 0 : 1) }
}

/// The overline, the title with its trailing text on its line, and the supporting text with what leads it, one under
/// another. The words are only seen: the row says them.
private struct ListItemText: View {
    let words: ListItemWords
    let look: PantrixListItemStyle
    let paint: ListItemPaint
    let asTheRow: PressedAsTheRow
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let types = theme.typography
        let supporting = words.supportingStyle ?? types[look.supportingRole ?? .label]
        VStack(alignment: .leading, spacing: 0) {
            if let overline = words.overline {
                PantrixText(overline, style: types.caption, color: paint.quiet, maxLines: 1).seenOnly()
            }
            HStack(alignment: .firstTextBaseline, spacing: theme.spacing.sm) {
                PantrixText(
                    words.title,
                    style: words.titleStyle ?? types[look.headlineRole ?? .body],
                    color: paint.ink,
                    maxLines: words.titleLines
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                if let trailing = words.trailing {
                    PantrixText(trailing, style: words.trailingStyle ?? supporting, color: paint.quiet, maxLines: 1)
                        .layoutPriority(1)
                }
            }
            .seenOnly()
            if let mark = words.supportingMark {
                // The mark and the text stand in each other's middle over the text's first line, and the text takes the
                // room the mark leaves.
                let baseline = supporting.resolved(for: typeSize).baseline
                HStack(alignment: .firstTextBaseline, spacing: theme.spacing.sm) {
                    mark()
                        .environment(\.pantrixContentColor, paint.quiet)
                        .modifier(asTheRow)
                        .layoutPriority(1)
                        .onTheFirstLine(baseline)
                    supportingText(supporting)
                }
            } else {
                supportingText(supporting)
            }
        }
    }

    @ViewBuilder
    private func supportingText(_ style: PantrixTextStyle) -> some View {
        if let text = words.supporting {
            PantrixText(text, style: style, color: paint.quiet, maxLines: words.supportingLines).seenOnly()
        }
    }
}

/// Has a press on what ends a row be the row's, where no control there takes it for its own.
struct PressedAsTheRow: ViewModifier {
    let action: (() -> Void)?

    func body(content: Content) -> some View {
        content.gesture(TapGesture().onEnded { action?() }, isEnabled: action != nil)
    }
}
