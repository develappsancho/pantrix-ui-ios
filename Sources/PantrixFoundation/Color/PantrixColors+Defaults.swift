import SwiftUI

extension PantrixColors {
    /// Pantrix's own light colours: what a theme given no preset is drawn in while it is light.
    public static let light = PantrixColors(
        primary: PantrixColor(
            color: PantrixPalette.blue.shade600,
            onColor: .white,
            container: PantrixPalette.blue.shade100,
            onContainer: PantrixPalette.blue.shade800
        ),
        // 700 rather than 600 where white on 600 is under 4.5:1: 3.30 on green, 3.68 on cyan, 3.19 on amber.
        success: PantrixColor(
            color: PantrixPalette.green.shade700,
            onColor: .white,
            container: PantrixPalette.green.shade100,
            onContainer: PantrixPalette.green.shade900
        ),
        info: PantrixColor(
            color: PantrixPalette.cyan.shade700,
            onColor: .white,
            container: PantrixPalette.cyan.shade100,
            onContainer: PantrixPalette.cyan.shade900
        ),
        warning: PantrixColor(
            color: PantrixPalette.amber.shade700,
            onColor: .white,
            container: PantrixPalette.amber.shade100,
            onContainer: PantrixPalette.amber.shade900
        ),
        danger: PantrixColor(
            color: PantrixPalette.red.shade600,
            onColor: .white,
            container: PantrixPalette.red.shade100,
            onContainer: PantrixPalette.red.shade900
        ),
        neutral: PantrixColor(
            color: PantrixPalette.slate.shade600,
            onColor: .white,
            container: PantrixPalette.slate.shade100,
            onContainer: PantrixPalette.slate.shade900
        ),
        background: PantrixPalette.slate.shade50,
        surface: .white,
        onSurface: PantrixPalette.slate.shade900,
        disabledContainer: PantrixPalette.slate.shade200,
        disabledContent: PantrixPalette.slate.shade400,
        textPrimary: PantrixPalette.slate.shade900,
        textSecondary: PantrixPalette.slate.shade600,
        textDisabled: PantrixPalette.slate.shade400,
        textInverse: .white,
        // A box's edge, soft by design: 1.48:1 on the surface.
        border: PantrixPalette.slate.shade300,
        borderHover: PantrixPalette.slate.shade400,
        // At 3:1 against what it stands on (WCAG 1.4.11): 4.76:1 on the surface and 4.55:1 on the background.
        borderStrong: PantrixPalette.slate.shade500,
        divider: PantrixPalette.slate.shade200,
        focusRing: PantrixPalette.blue.shade500,
        scrim: Color(hex: 0x000000, opacity: Double(0x52) / 255),
        // A hue's 600 where that is at 3:1 on both grounds, and a step lighter or darker where the colour before it or
        // after it is too near for an eye that does not tell red from green, or blue from yellow.
        chart: [
            PantrixPalette.blue.shade600,
            PantrixPalette.orange.shade600,
            PantrixPalette.emerald.shade600,
            PantrixPalette.red.shade700,
            PantrixPalette.pink.shade500,
            PantrixPalette.teal.shade700,
            PantrixPalette.indigo.shade700,
            PantrixPalette.rose.shade600,
            PantrixPalette.amber.shade700,
            PantrixPalette.sky.shade600
        ]
    )

    /// Pantrix's own dark colours: what a theme given no preset is drawn in while it is dark.
    public static let dark = PantrixColors(
        primary: PantrixColor(
            color: PantrixPalette.blue.shade400,
            onColor: PantrixPalette.blue.shade950,
            container: PantrixPalette.blue.shade900,
            onContainer: PantrixPalette.blue.shade100
        ),
        success: PantrixColor(
            color: PantrixPalette.green.shade400,
            onColor: PantrixPalette.green.shade950,
            container: PantrixPalette.green.shade900,
            onContainer: PantrixPalette.green.shade100
        ),
        info: PantrixColor(
            color: PantrixPalette.cyan.shade400,
            onColor: PantrixPalette.cyan.shade950,
            container: PantrixPalette.cyan.shade900,
            onContainer: PantrixPalette.cyan.shade100
        ),
        warning: PantrixColor(
            color: PantrixPalette.amber.shade400,
            onColor: PantrixPalette.amber.shade950,
            container: PantrixPalette.amber.shade900,
            onContainer: PantrixPalette.amber.shade100
        ),
        danger: PantrixColor(
            color: PantrixPalette.red.shade400,
            onColor: PantrixPalette.red.shade950,
            container: PantrixPalette.red.shade900,
            onContainer: PantrixPalette.red.shade100
        ),
        neutral: PantrixColor(
            color: PantrixPalette.slate.shade400,
            onColor: PantrixPalette.slate.shade950,
            container: PantrixPalette.slate.shade800,
            onContainer: PantrixPalette.slate.shade100
        ),
        background: PantrixPalette.slate.shade950,
        surface: PantrixPalette.slate.shade900,
        onSurface: PantrixPalette.slate.shade50,
        disabledContainer: PantrixPalette.slate.shade800,
        disabledContent: PantrixPalette.slate.shade600,
        textPrimary: PantrixPalette.slate.shade50,
        textSecondary: PantrixPalette.slate.shade400,
        textDisabled: PantrixPalette.slate.shade600,
        textInverse: PantrixPalette.slate.shade950,
        // The light set's soft edge on a dark ground: 1.72:1 on the surface.
        border: PantrixPalette.slate.shade700,
        borderHover: PantrixPalette.slate.shade600,
        borderStrong: PantrixPalette.slate.shade500,
        divider: PantrixPalette.slate.shade800,
        focusRing: PantrixPalette.blue.shade400,
        scrim: Color(hex: 0x000000, opacity: Double(0x99) / 255),
        // The light set's hues in its order, so that a series keeps its hue when the theme turns.
        chart: [
            PantrixPalette.blue.shade400,
            PantrixPalette.orange.shade500,
            PantrixPalette.emerald.shade300,
            PantrixPalette.red.shade500,
            PantrixPalette.pink.shade300,
            PantrixPalette.teal.shade500,
            PantrixPalette.indigo.shade300,
            PantrixPalette.rose.shade400,
            PantrixPalette.amber.shade300,
            PantrixPalette.sky.shade300
        ]
    )
}
