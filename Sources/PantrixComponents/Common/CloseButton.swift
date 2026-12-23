import PantrixFoundation
import SwiftUI

/// A cross that closes what it stands in, laid out as its icon is: it lines up with the text beside it, and is pressed
/// in all the room a finger needs round it.
struct CloseButton: View {
    let size: PantrixButtonSize
    let ink: Color
    let tag: String?
    let action: () -> Void
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let style = theme.style(PantrixIconButtonStyle.self)
        let icon = theme.iconSize(style[size].iconSize ?? .medium)
        let target = max(theme.platform.minTouchTarget, style[size].size ?? 0)
        IconButtonCore(
            accessibilityLabel: theme.strings.close,
            variant: .text,
            size: size,
            shape: theme.shapes.full,
            colors: PantrixButtonColors(container: .clear, content: ink),
            tag: tag,
            touchTarget: theme.platform.minTouchTarget,
            style: style,
            action: action
        ) {
            PantrixIcon(.close, size: icon)
        }
        .padding((icon - target) / 2)
    }
}
