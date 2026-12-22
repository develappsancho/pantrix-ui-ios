import PantrixFoundation
import SwiftUI

/// A file that was chosen, as a row: its name, its size or what went wrong with it, how far it is on its way, and a
/// cross that takes it away.
public struct PantrixFileItem: View {
    private var around = Surroundings()
    private let name: String
    private let size: Int?
    private let progress: Double?
    private let error: String?
    private let icon: PantrixVector
    private let style: PantrixFileItemStyle?
    private let tagKey: String?
    private let onRemove: (() -> Void)?

    /// - Parameters:
    ///   - name: The file's name. A long one is cut in its middle, so that its extension is seen.
    ///   - size: How many bytes the file has, or nil where it is not known.
    ///   - progress: How much of the file is there, from 0 to 1, or nil for no line that shows it.
    ///   - error: What went wrong, in place of the size, or nil.
    ///   - icon: What stands before the name.
    ///   - style: This row's own changes to the theme's `PantrixFileItemStyle`.
    ///   - tagKey: The row's automation key: the row is `FileItem_<tagKey>`, and its cross
    ///     `FileItem_<tagKey>.IconButton_remove`.
    ///   - onRemove: Takes the file away, or nil for a row without a cross.
    public init(
        name: String,
        size: Int? = nil,
        progress: Double? = nil,
        error: String? = nil,
        icon: PantrixVector = .file,
        style: PantrixFileItemStyle? = nil,
        tagKey: String? = nil,
        onRemove: (() -> Void)? = nil
    ) {
        self.name = name
        self.size = size
        self.progress = progress
        self.error = error
        self.icon = icon
        self.style = style
        self.tagKey = tagKey
        self.onRemove = onRemove
    }

    public var body: some View {
        let theme = around.theme
        let colors = theme.colors
        let resolved = theme.style(PantrixFileItemStyle.self, override: style)
        let shape = theme.shape(resolved.shape ?? .small)
        let faint = around.isEnabled ? nil : colors.textDisabled
        let danger = error == nil ? nil : colors.danger.color
        let tag = around.tag("FileItem", tagKey)
        HStack(spacing: resolved.gap) {
            PantrixIcon(
                icon,
                size: theme.iconSize(resolved.iconSize ?? .extraLarge),
                tint: faint ?? danger ?? colors.textSecondary
            )
            VStack(alignment: .leading, spacing: (resolved.gap ?? 0) / 2) {
                PantrixText(
                    name,
                    style: theme.typography.body,
                    color: faint ?? colors.textPrimary,
                    maxLines: 1,
                    overflow: .middle
                )
                if let detail = error ?? size.map(theme.strings.fileSize) {
                    PantrixText(
                        detail,
                        style: theme.typography.footnote,
                        color: faint ?? danger ?? colors.textSecondary,
                        maxLines: 2
                    )
                }
                if let progress { ProgressLine(share: min(1, max(0, progress)), height: resolved.progressHeight) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // One thing to hear: the name, and the size or what went wrong.
            .accessibilityElement(children: .combine)
            if let onRemove {
                PantrixIconButton(
                    .close,
                    accessibilityLabel: theme.strings.remove(name),
                    size: .small,
                    tagKey: "remove",
                    action: onRemove
                )
                .environment(\.pantrixTestScope, tag ?? around.scope)
            }
        }
        .padding(.horizontal, resolved.horizontalPadding ?? 0)
        .padding(.vertical, resolved.verticalPadding ?? 0)
        .frame(minHeight: resolved.minHeight)
        .background(colors.surface)
        .clipShape(shape)
        .edge(danger ?? colors.border, width: resolved.borderWidth ?? 0, in: shape)
        .accessibilityElement(children: .contain)
        .pantrixTestTag(tag)
    }
}

private struct ProgressLine: View {
    @Environment(\.pantrixTheme) private var theme
    let share: Double
    let height: CGFloat?

    var body: some View {
        theme.colors.primary.container
            .overlay {
                theme.colors.primary.color.scaleEffect(x: share, anchor: .leading)
                    .animation(theme.motion.animation(theme.motion.normal), value: share)
            }
            .frame(height: height)
            .clipShape(theme.shapes.full)
            .accessibilityElement()
            .accessibilityLabel(theme.strings.percent(share))
    }
}
