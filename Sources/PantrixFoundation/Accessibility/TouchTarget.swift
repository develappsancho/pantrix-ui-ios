import SwiftUI

extension View {
    /// Gives a control at least the room a finger needs, and has it pressed in all of it.
    ///
    /// The control is drawn at its own size in the middle. While the theme's diagnostics are on, a control that is
    /// given less room than it needs is reported.
    ///
    /// - Parameter min: The least room, each way: `theme.platform.minTouchTarget`.
    public func minTouchTarget(_ min: CGFloat) -> some View {
        frame(minWidth: min, minHeight: min)
            .contentShape(.rect)
            .modifier(TouchTargetCheck(min: min, beyond: .zero))
    }

    /// Has the theme's diagnostics report a control that is pressed in less than a finger needs, for one that takes no
    /// more room than it draws and is pressed a little beyond it.
    ///
    /// - Parameters:
    ///   - min: The least a control is pressed in, each way.
    ///   - beyond: How far beyond its own edges the control may be pressed, on each side.
    public func checkTouchTarget(min: CGFloat, beyond: CGSize) -> some View {
        modifier(TouchTargetCheck(min: min, beyond: beyond))
    }
}

/// How far past its edge a control of a size is pressed: as far as it lacks, and no further than it may.
func touchReach(size: CGFloat, min: CGFloat, beyond: CGFloat) -> CGFloat {
    Swift.min(beyond, Swift.max(0, min - size) / 2)
}

private struct TouchTargetCheck: ViewModifier {
    let min: CGFloat
    let beyond: CGSize
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixTestTag) private var tag
    @Environment(\.pantrixTestScope) private var screen
    @State private var size: CGSize?

    func body(content: Content) -> some View {
        content
            .background {
                if theme.diagnostics.isOn {
                    Color.clear.onGeometryChange(for: CGSize.self) {
                        $0.size
                    } action: {
                        size = $0
                    }
                }
            }
            .suspecting(theme.diagnostics.isOn ? suspicions : [])
    }

    private var suspicions: [Suspicion] {
        // A view with no size at all is in a window that has none yet: nobody sees a control there.
        guard let size, size.width > 0, size.height > 0 else { return [] }
        let width = size.width + 2 * touchReach(size: size.width, min: min, beyond: beyond.width)
        let height = size.height + 2 * touchReach(size: size.height, min: min, beyond: beyond.height)
        // A size is laid out to a third of a point on some screens.
        guard width < min - 0.5 || height < min - 0.5 else { return [] }
        let component = tag.flatMap(componentOf)
        let (across, down, needed) = (Int(width.rounded()), Int(height.rounded()), Int(min.rounded()))
        return [
            Suspicion(
                key: "smallTouchTarget \(tag ?? "") \(screen ?? "") \(across)x\(down)",
                lasting: .milliseconds(500),
                finding: PantrixFinding(
                    check: .smallTouchTarget,
                    component: component,
                    testTag: tag,
                    screen: screen,
                    message:
                        "\(component ?? "A control") is pressed in \(across)x\(down) points, less than the \(needed) "
                        + "points a finger needs. Give it more room.",
                    values: ["width": "\(across)", "height": "\(down)", "needed": "\(needed)"]
                )
            )
        ]
    }
}
