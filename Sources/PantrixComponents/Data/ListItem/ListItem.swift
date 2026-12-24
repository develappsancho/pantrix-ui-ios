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

/// A row of a list: a title, with what leads it, what ends it and a line or two under it, as a list of messages, of
/// settings or of results has.
///
/// What `leading` and `trailing` hold stands beside the text, in the middle of a row of one or two lines and at the top
/// of a row of three. A `chevron` says the row leads on.
///
/// A row with an `action` is pressed as one target. A `selected` row is filled in the primary role's container and
/// written in what is paired with it, and says so to a screen reader, which hears the row as one: the overline, the
/// title, the trailing text and the supporting text, in that order. A control in `trailing`, a switch or a button,
/// stays one of its own.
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
    public init(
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
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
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
            trailing: trailing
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
    public init(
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
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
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
            supportingLines: supportingMaxLines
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
        action.map { action in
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
        return max(least ?? 0, action == nil ? 0 : around.theme.platform.minTouchTarget)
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
        // A row of three lines is read from its top, and what leads it stands there; a row of fewer, in its middle.
        HStack(alignment: words.count > 2 ? .top : .center, spacing: look.gap) {
            if Leading.self != EmptyView.self {
                leading.environment(\.pantrixContentColor, paint.quiet).seenOnly()
            }
            ListItemText(words: words, look: look, paint: paint)
                .frame(maxWidth: .infinity, alignment: .leading)
                .onGeometryChange(for: CGFloat.self) { [direction] place in
                    guard let row = place.bounds(of: .named(rowSpace)) else { return 0 }
                    return direction == .rightToLeft ? row.maxX - place.size.width : -row.minX
                } action: {
                    textStart = $0
                }
                .seenOnly()
            if Trailing.self != EmptyView.self {
                trailing.environment(\.pantrixContentColor, paint.quiet)
                    .modifier(PressedAsTheRow(action: around.isEnabled ? press(around.tag("ListItem", tagKey)) : nil))
            }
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

    /// How many lines one over the other they are, each counted once however long it is.
    var count: Int { 1 + (overline == nil ? 0 : 1) + (supporting == nil ? 0 : 1) }
}

/// The overline, the title with its trailing text on its line, and the supporting text, one under another.
private struct ListItemText: View {
    let words: ListItemWords
    let look: PantrixListItemStyle
    let paint: ListItemPaint
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let types = theme.typography
        let supporting = words.supportingStyle ?? types[look.supportingRole ?? .label]
        VStack(alignment: .leading, spacing: 0) {
            if let overline = words.overline {
                PantrixText(overline, style: types.caption, color: paint.quiet, maxLines: 1)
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
            if let text = words.supporting {
                PantrixText(text, style: supporting, color: paint.quiet, maxLines: words.supportingLines)
            }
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
