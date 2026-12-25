import PantrixFoundation
import SwiftUI

/// A themed background that gives everything inside it the content colour that reads on it.
///
/// What it holds draws in its `contentColor`, or else in the colour that reads on its `color` where that is a role's
/// fill: a `PantrixText` or a `PantrixIcon` inside takes it without being told. On the theme's `surface`, on its
/// `background` and on a colour the theme does not have, the surface gives none, whatever it stands on itself: each
/// component inside draws in its own default, a text in `textPrimary` and an icon in `onSurface`.
///
/// ```swift
/// PantrixSurface(color: theme.colors.primary.container) {
///     PantrixText(String(localized: "Your trial ends soon")).padding(theme.spacing.lg)
/// }
/// ```
public struct PantrixSurface<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    private let color: Color?
    private let contentColor: Color?
    private let shape: PantrixShape?
    private let border: Color?
    private let elevation: CGFloat
    private let shadow: PantrixShadow
    private let content: Content

    /// - Parameters:
    ///   - color: The surface's fill: the theme's `surface` unless given.
    ///   - contentColor: The colour what it holds is drawn in: the one that reads on `color` unless given.
    ///   - shape: The surface's outline, which its content is clipped to: the theme's `md` unless given.
    ///   - border: The colour of a line of one point round the surface, or nil for none.
    ///   - elevation: How far the surface stands off what is under it, which its shadow shows.
    ///   - shadow: A shadow drawn as a web page draws one, offset, blurred and coloured. It goes with `elevation` or
    ///     in its place, as the design writes its shadows.
    ///   - content: What the surface holds.
    public init(
        color: Color? = nil,
        contentColor: Color? = nil,
        shape: PantrixShape? = nil,
        border: Color? = nil,
        elevation: CGFloat = 0,
        shadow: PantrixShadow = .none,
        @ViewBuilder content: () -> Content
    ) {
        self.color = color
        self.contentColor = contentColor
        self.shape = shape
        self.border = border
        self.elevation = elevation
        self.shadow = shadow
        self.content = content()
    }

    public var body: some View {
        let fill = color ?? theme.colors.surface
        let outline = shape ?? theme.shapes.md
        ZStack(alignment: .topLeading) { content }
            // Given where there is none too: a surface on a fill is a ground again, and what the fill gave its content
            // does not read on it.
            .environment(\.pantrixContentColor, contentColor ?? theme.colors.contentColor(for: fill))
            .background(fill)
            .clipShape(outline)
            .edge(border, width: hairline, in: outline)
            .pantrixShadow(.elevation(elevation), in: outline)
            .pantrixShadow(shadow, in: outline)
    }
}
