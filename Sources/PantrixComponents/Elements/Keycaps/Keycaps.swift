import PantrixFoundation
import SwiftUI

/// How large a shortcut's keycaps are.
public enum PantrixKeycapsSize: CaseIterable, Hashable, Sendable {
    /// In the `caption` type: at the end of a menu's row, in a tooltip.
    case small
    /// In the `footnote` type: in a list of shortcuts.
    case medium
}

/// A keyboard shortcut drawn as the caps of its keys, in the marks Apple writes them with: `⇧` `⌘` `K`.
///
/// The space bar is called by its name in the theme's language, and a shortcut that is a character is a cap with that
/// character. A screen reader hears the shortcut as one: "⇧⌘K".
public struct PantrixKeycaps: View {
    private var around = Surroundings()
    private let shortcut: PantrixShortcut
    private let size: PantrixKeycapsSize
    private let style: PantrixKeycapsStyle?
    private let colors: PantrixKeycapsColors?
    private let tagKey: String?

    /// - Parameters:
    ///   - shortcut: The shortcut.
    ///   - size: How large the caps are.
    ///   - style: These caps' own changes to the theme's `PantrixKeycapsStyle`.
    ///   - colors: The caps' own colours, in place of the theme's.
    ///   - tagKey: The caps' automation key: they are `Keycaps_<tagKey>`. Without one they have no tag.
    public init(
        shortcut: PantrixShortcut,
        size: PantrixKeycapsSize = .medium,
        style: PantrixKeycapsStyle? = nil,
        colors: PantrixKeycapsColors? = nil,
        tagKey: String? = nil
    ) {
        self.shortcut = shortcut
        self.size = size
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
    }

    public var body: some View {
        let container = colors?.container ?? around.colors.background
        let content = colors?.content ?? around.colors.textSecondary
        KeycapRow(
            keys: shortcut.keys(strings: around.theme.strings),
            size: size,
            style: style,
            container: container,
            border: colors?.border ?? around.colors.border,
            content: content
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(shortcut.written(strings: around.theme.strings))
        .checkContrast("Keycaps") { [.init("content on container", content, on: container, need: .text)] }
        .pantrixTestTag(around.tag("Keycaps", tagKey))
    }
}

/// Some keys' caps side by side, for a shortcut and for a component that names the keys it hears.
struct KeycapRow: View {
    @Environment(\.pantrixTheme) private var theme
    let keys: [String]
    let size: PantrixKeycapsSize
    let style: PantrixKeycapsStyle?
    let container: Color
    let border: Color
    let content: Color

    var body: some View {
        let resolved = theme.style(PantrixKeycapsStyle.self, override: style)
        let room = size == .small ? resolved.small : resolved.medium
        let shape = theme.shape(resolved.shape ?? .small)
        let type = size == .small ? theme.typography.caption : theme.typography.footnote
        // Two faces round their lines differently: the caps of a shortcut are all as tall as its tallest.
        HStack(spacing: resolved.gap) {
            ForEach(keys.indices, id: \.self) { index in
                PantrixText(
                    keys[index],
                    // The system's own face draws the signs all of one weight. The theme's has none of them, and what
                    // the system picks for each by itself does not draw them alike.
                    style: isSign(keys[index]) ? type.merged(with: PantrixTextStyle(family: .system)) : type,
                    color: content,
                    maxLines: 1,
                    role: .decorative
                )
                .fixedSize()
                .padding(.horizontal, room.horizontalPadding ?? 0)
                .padding(.vertical, room.verticalPadding ?? 0)
                .frame(minWidth: room.minWidth, maxHeight: .infinity)
                .background(container, in: shape)
                .edge(border, width: resolved.borderWidth ?? 0, in: shape)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Whether a key is written with a sign, `⌘` or `⇧`, and not with its letter or its name.
    private func isSign(_ key: String) -> Bool { key.allSatisfy { !$0.isASCII } }
}
