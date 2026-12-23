import PantrixFoundation
import SwiftUI

/// What a place shows while it has nothing to show: a list before its first item, a search that found nothing, a pane
/// that waits for a document. It says what the place is for and what to do there, in the middle across.
///
/// ```swift
/// PantrixEmptyState(
///     String(localized: "No orders yet"),
///     description: String(localized: "They are listed here once they come in."),
///     icon: .inbox
/// ) {
///     PantrixButton(String(localized: "New order")) { create() }
/// }
/// ```
public struct PantrixEmptyState<Action: View>: View {
    private var around = Surroundings()
    private let title: String
    private let description: String?
    private let icon: PantrixVector?
    private let style: PantrixEmptyStateStyle?
    private let colors: PantrixEmptyStateColors?
    private let tagKey: String?
    private let action: Action

    /// - Parameters:
    ///   - title: What the place has none of, or what it waits for.
    ///   - description: What to do there, in a line or two, or nil for the title alone.
    ///   - icon: What the place holds when it is not empty, drawn over the title in a circle, or nil for none.
    ///   - style: This empty state's own changes to the theme's `PantrixEmptyStateStyle`.
    ///   - colors: Its own colours, in place of the theme's.
    ///   - tagKey: Its automation key: it is `EmptyState_<tagKey>`. Without one it has no tag.
    ///   - action: What is done about it, under the words: the app's own button.
    public init(
        _ title: String,
        description: String? = nil,
        icon: PantrixVector? = nil,
        style: PantrixEmptyStateStyle? = nil,
        colors: PantrixEmptyStateColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder action: () -> Action = { EmptyView() }
    ) {
        self.title = title
        self.description = description
        self.icon = icon
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
        self.action = action()
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixEmptyStateStyle.self, override: style)
        let ink = colors?.icon ?? theme.colors.neutral.onContainer
        let circle = colors?.iconContainer ?? theme.colors.neutral.container
        VStack(spacing: 0) {
            if let icon {
                PantrixIcon(icon, size: theme.iconSize(resolved.iconSize ?? .extraLarge), tint: ink)
                    .frame(width: resolved.iconContainerSize, height: resolved.iconContainerSize)
                    .background(circle, in: theme.shape(resolved.iconShape ?? .full))
                    .padding(.bottom, resolved.iconGap)
            }
            words(resolved)
            if Action.self != EmptyView.self { action.padding(.top, resolved.actionGap) }
        }
        .padding(resolved.padding ?? 0)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
        .checkContrast("EmptyState") { [.init("icon on its circle", ink, on: circle, need: .mark)] }
        .pantrixTestTag(around.tag("EmptyState", tagKey))
    }

    private func words(_ style: PantrixEmptyStateStyle) -> some View {
        let theme = around.theme
        func type(_ role: PantrixTypeRole, _ weight: Font.Weight?) -> PantrixTextStyle {
            theme.typography[role].merged(with: PantrixTextStyle(weight: weight))
        }
        return VStack(spacing: style.textGap) {
            PantrixText(
                title,
                style: type(style.titleRole ?? .title, style.titleWeight),
                color: colors?.title ?? theme.colors.textPrimary,
                textAlign: .center
            )
            if let description {
                PantrixText(
                    description,
                    style: type(style.descriptionRole ?? .callout, style.descriptionWeight),
                    color: colors?.description ?? theme.colors.textSecondary,
                    textAlign: .center
                )
            }
        }
        .frame(maxWidth: style.maxTextWidth)
        .accessibilityElement(children: .combine)
    }
}
