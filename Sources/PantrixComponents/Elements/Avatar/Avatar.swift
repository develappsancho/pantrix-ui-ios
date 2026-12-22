import PantrixFoundation
import SwiftUI

/// The role an avatar without a picture is filled in: people told apart by a colour, or a state.
public enum PantrixAvatarTone: CaseIterable, Hashable, Sendable {
    /// The brand's.
    case primary
    /// The colour of something to know.
    case info
    /// The colour of something that went well.
    case success
    /// The colour of something that needs a look.
    case warning
    /// The colour of something that went wrong.
    case danger
    /// No more than a ground for the initials.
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

/// A person or a thing as a small round picture: its photo, or its initials while there is none, or an icon.
///
/// The initials and the icon stand under the picture, and show while it is not there yet.
///
/// ```swift
/// PantrixAvatar(accessibilityLabel: user.name, initials: user.initials) {
///     AsyncImage(url: user.photo) { $0.resizable().scaledToFill() } placeholder: { Color.clear }
/// }
/// ```
public struct PantrixAvatar<Picture: View>: View {
    private var around = Surroundings()
    private let accessibilityLabel: String?
    private let initials: String?
    private let icon: PantrixVector?
    private let tone: PantrixAvatarTone
    private let colors: PantrixAvatarColors?
    private let style: PantrixAvatarStyle?
    private let size: CGFloat?
    private let tagKey: String?
    private let image: Picture

    /// - Parameters:
    ///   - accessibilityLabel: Who or what it is, for a screen reader, or nil where the name is written beside it,
    ///     which hides the avatar from them.
    ///   - initials: The letters that stand for a name. The first two are written.
    ///   - icon: What stands where there are no initials.
    ///   - tone: The role the avatar is filled in.
    ///   - colors: The avatar's own colours, in place of its tone's.
    ///   - style: This avatar's own changes to the theme's `PantrixAvatarStyle`.
    ///   - size: The avatar's width and height: its style's unless given.
    ///   - tagKey: The avatar's automation key: the avatar is `Avatar_<tagKey>`. Without one it has no tag.
    ///   - image: The picture, which fills the avatar and is cut to its shape.
    public init(
        accessibilityLabel: String?,
        initials: String? = nil,
        icon: PantrixVector? = nil,
        tone: PantrixAvatarTone = .neutral,
        colors: PantrixAvatarColors? = nil,
        style: PantrixAvatarStyle? = nil,
        size: CGFloat? = nil,
        tagKey: String? = nil,
        @ViewBuilder image: () -> Picture = { EmptyView() }
    ) {
        self.accessibilityLabel = accessibilityLabel
        self.initials = initials
        self.icon = icon
        self.tone = tone
        self.colors = colors
        self.style = style
        self.size = size
        self.tagKey = tagKey
        self.image = image()
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixAvatarStyle.self, override: style)
        let role = tone.role(in: theme.colors)
        let container = colors?.container ?? role.color
        let content =
            colors?.content
            ?? theme.colors.contentColor(on: colors?.container, usual: role.color, otherwise: role.onColor)
        let side = size ?? resolved.size ?? 0
        let shape = theme.shape(resolved.shape ?? .full)
        let letters = Self.firstLetters(of: initials ?? "")
        container
            .overlay { face(letters, side: side, resolved, content) }
            .overlay { image }
            .frame(width: side, height: side)
            .clipShape(shape)
            // Over a picture that fills the avatar.
            .edge(colors?.border, width: resolved.borderWidth ?? 0, in: shape)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel ?? "")
            .accessibilityAddTraits(.isImage)
            .accessibilityHidden(accessibilityLabel == nil)
            .checkName("Avatar", name: accessibilityLabel)
            .checkContrast("Avatar") { [hasIcon = icon != nil] in
                // Initials are words and an icon is a mark. An avatar of neither draws nothing on its fill.
                guard !letters.isEmpty || hasIcon else { return [] }
                return [.init("content on container", content, on: container, need: letters.isEmpty ? .mark : .text)]
            }
            .pantrixTestTag(around.tag("Avatar", tagKey))
    }

    @ViewBuilder
    private func face(
        _ letters: String,
        side: CGFloat,
        _ style: PantrixAvatarStyle,
        _ content: Color
    ) -> some View {
        if !letters.isEmpty {
            let label = around.theme.typography.label
            let type = PantrixTextStyle(
                family: label.family,
                weight: style.initialsWeight ?? label.weight,
                size: side * (style.initialsScale ?? 0),
                // Two letters are one line, which is as tall as the font has it.
                lineHeight: side,
                letterSpacing: label.letterSpacing
            )
            let measured = type.resolved(for: .large)
            PantrixText(letters, style: type, color: content, maxLines: 1)
                .fixedSize()
                // In the middle by its capitals and not by its line, which has more room over them than under.
                .offset(y: measured.size * Self.halfACapital - measured.baseline)
                // The letters are a share of the avatar, which does not grow with a reader's type.
                .dynamicTypeSize(.large)
        } else if let icon {
            PantrixIcon(icon, size: side * (style.iconScale ?? 0), tint: content)
        }
    }

    /// Half of a capital's height, in the type's size.
    private static var halfACapital: CGFloat { 0.36 }

    /// The two letters an avatar writes, each with the marks that belong to it: a flag and a face with a skin tone are
    /// one.
    static func firstLetters(of initials: String) -> String { String(initials.filter { !$0.isWhitespace }.prefix(2)) }
}
