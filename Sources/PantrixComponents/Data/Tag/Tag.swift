import PantrixFoundation
import SwiftUI

/// What a tag means: one of the theme's colour roles, so that a brand changes every tag at once.
///
/// The tone chooses the role, and `PantrixTagVariant` how much of it the tag wears. A tone says nothing by itself: a
/// screen reader hears the tag's words and not its colour, so what the colour means has to be in the words.
public enum PantrixTagTone: CaseIterable, Hashable, Sendable {
    /// The brand's colour: the tag that matters most in a row of them.
    case primary
    /// Something worth knowing that is neither good nor bad: a type, a channel.
    case info
    /// Something that worked or is well: paid, in stock, passing.
    case success
    /// Something to look at before it becomes a problem: expiring, low stock.
    case warning
    /// Something that failed or cannot be undone: overdue, rejected.
    case danger
    /// A category with no judgement in it: a topic, a version.
    case neutral

    func role(in colors: PantrixColors) -> PantrixColor {
        switch self {
        case .primary: colors.primary
        case .info: colors.info
        case .success: colors.success
        case .warning: colors.warning
        case .danger: colors.danger
        case .neutral: colors.neutral
        }
    }
}

/// How much of the page a tag takes: its weight, not its meaning.
public enum PantrixTagVariant: CaseIterable, Hashable, Sendable {
    /// The role's pale fill, written in the colour the theme pairs with it: read without shouting.
    case soft
    /// The role's full colour, written in its pair: for the one state a row is about.
    case solid
    /// No fill, and an edge and the words in the role's full colour: for a page that has colour in it already. On a
    /// fill that is not the theme's ground, the edge and the words are in what is written there.
    case outline
}

/// How large a tag is: its height, the room round its words, its icon and dot, and its words' type.
public enum PantrixTagSize: CaseIterable, Hashable, Sendable {
    /// The smallest tag: a state set in capitals beside a name.
    case extraSmall
    /// A small tag: a role or a count beside a name.
    case small
    /// The tag of a row or a cell: what a tag is unless told.
    case medium
    /// A large tag, which stands alone over a pane or beside a page's title.
    case large
}

/// A short label on a piece of data: a status, a category, a version.
///
/// A tag is read. Something that is removed or chosen is a chip, and a count or a dot on another element is a badge.
/// Pressed by nothing, a tag takes no touch target and is lower than a chip: it stands inside a row without taking it
/// over. Given an `action`, a tag that says how something stands also opens what changes it, a menu of the choices,
/// with a chevron as its `trailingIcon`. It keeps its own size, so that a tight row keeps its height, and is pressed
/// from a little past its edges, as far as a finger needs.
///
/// The words carry the meaning, not the colour: "Overdue" in the danger tone says the same to someone who cannot see
/// that it is red.
///
/// ```swift
/// PantrixTag(String(localized: "Overdue"), tone: .danger, dot: true, tagKey: "state")
/// ```
public struct PantrixTag<Leading: View>: View {
    private var around = Surroundings()
    private let text: String
    private let tone: PantrixTagTone
    private let variant: PantrixTagVariant
    private let icon: PantrixVector?
    private let dot: Bool
    private let accessibilityLabel: String?
    private let style: PantrixTagStyle?
    private let colors: PantrixTagColors?
    private let textStyle: PantrixTextStyle?
    private let trailingIcon: PantrixVector?
    private let size: PantrixTagSize
    private let pulse: Bool
    private let tagKey: String?
    private let action: (() -> Void)?
    private let leading: Leading

    /// - Parameters:
    ///   - text: What the tag says: a word or two, on one line that is cut where the room ends.
    ///   - tone: The colour role the tag is drawn in.
    ///   - variant: How much of the role the tag wears.
    ///   - icon: What stands before the words, in their colour. It says nothing to a screen reader.
    ///   - dot: Whether a small disc in the role's full colour stands before the words, where there is no `icon`: a
    ///     status a row is in.
    ///   - accessibilityLabel: What a screen reader says for the tag in place of its words.
    ///   - style: This tag's own changes to the theme's `PantrixTagStyle`.
    ///   - colors: The tag's own colours, in place of its tone's.
    ///   - textStyle: What the words are set in, over their size's type, as a type of the app's own in capitals is. Its
    ///     colour is not used: that is the tag's.
    ///   - trailingIcon: What stands after the words, in their colour: the chevron of a tag that opens a menu.
    ///   - size: How large the tag is.
    ///   - pulse: Whether a ring grows out of the dot and fades, again and again: the mark of something live. It takes
    ///     no room, and is not drawn while less motion is asked for.
    ///   - tagKey: The tag's automation key: it is `Tag_<tagKey>`. Without one it has no tag.
    ///   - action: Runs when the tag is pressed, which makes it a button. Nil is a tag that is only read.
    ///   - leading: What stands before the words in place of `icon` and `dot`: a mark of the app's own, as a
    ///     workspace's initials on a small tile. It has its own size, and the tag grows to hold it.
    public init(
        _ text: String,
        tone: PantrixTagTone = .neutral,
        variant: PantrixTagVariant = .soft,
        icon: PantrixVector? = nil,
        dot: Bool = false,
        accessibilityLabel: String? = nil,
        style: PantrixTagStyle? = nil,
        colors: PantrixTagColors? = nil,
        textStyle: PantrixTextStyle? = nil,
        trailingIcon: PantrixVector? = nil,
        size: PantrixTagSize = .medium,
        pulse: Bool = false,
        tagKey: String? = nil,
        action: (() -> Void)? = nil,
        @ViewBuilder leading: () -> Leading = { EmptyView() }
    ) {
        self.text = text
        self.tone = tone
        self.variant = variant
        self.icon = icon
        self.dot = dot
        self.accessibilityLabel = accessibilityLabel
        self.style = style
        self.colors = colors
        self.textStyle = textStyle
        self.trailingIcon = trailingIcon
        self.size = size
        self.pulse = pulse
        self.tagKey = tagKey
        self.action = action
        self.leading = leading()
    }

    public var body: some View {
        let theme = around.theme
        let look = theme.style(PantrixTagStyle.self, override: style)
        let paint = TagPaint(colors, tone, variant, around: around.written, in: theme.colors)
        let shape = theme.shape(look.shape ?? .full)
        let tag = around.tag("Tag", tagKey)
        pressed(look, paint, shape, tag)
            .checkName("Tag", name: accessibilityLabel ?? text)
            .checkContrast("Tag") {
                [.init("content on container", paint.content, on: paint.container ?? .clear, need: .text)]
            }
            .pantrixTestTag(tag)
    }

    @ViewBuilder
    private func pressed(_ look: PantrixTagStyle, _ paint: TagPaint, _ shape: PantrixShape, _ tag: String?) -> some View
    {
        let drawn = face(look, look[size], paint, shape)
        if let action {
            let target = around.theme.platform.minTouchTarget
            Button {
                around.track("Tag", "click", tag: tag)
                action()
            } label: {
                drawn
            }
            .buttonStyle(
                PressStyle { label, state in
                    label
                        .overlay { PressCover(state: state, ink: paint.content, shape: shape) }
                        .focusRing(
                            state.isFocused,
                            shape: shape,
                            color: around.ring,
                            width: around.theme.platform.focusRingWidth
                        )
                        .pressReach(min: target, beyond: CGSize(width: target / 2, height: target / 2))
                }
            )
            .modifier(AccessibilityName(accessibilityLabel))
        } else {
            drawn.accessibilityElement(children: .combine).modifier(AccessibilityName(accessibilityLabel))
        }
    }

    private func face(
        _ look: PantrixTagStyle,
        _ size: PantrixTagSizeStyle,
        _ paint: TagPaint,
        _ shape: PantrixShape
    ) -> some View {
        let theme = around.theme
        let iconSize = theme.iconSize(size.iconSize ?? .small)
        let type = theme.typography[size.textRole ?? .footnote]
            .merged(with: PantrixTextStyle(weight: size.textWeight)).merged(with: textStyle?.withNoColor)
        return HStack(spacing: size.iconPadding) {
            if Leading.self != EmptyView.self {
                leading.environment(\.pantrixContentColor, paint.content)
            } else if let icon {
                PantrixIcon(icon, size: iconSize, tint: paint.content)
            } else if dot {
                Circle().fill(paint.dot)
                    .background { if pulse { Pulse(color: paint.dot) } }
                    .frame(width: size.dotSize, height: size.dotSize)
                    .accessibilityHidden(true)
            }
            PantrixText(text, style: type, color: paint.content, maxLines: 1, role: .label)
            if let trailingIcon { PantrixIcon(trailingIcon, size: iconSize, tint: paint.content) }
        }
        .padding(.horizontal, size.horizontalPadding)
        .frame(minHeight: size.height)
        .background { if let container = paint.container { shape.fill(container) } }
        .edge(paint.border, width: look.borderWidth ?? 0, in: shape, dash: look.borderDash)
    }
}
