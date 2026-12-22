import PantrixFoundation
import SwiftUI

/// A spinning arc that says something is in progress. It keeps still while the system asks for less motion.
///
/// It is drawn in the colour it is given, or else in the content colour of where it sits, as in a solid button, or else
/// in the brand's.
public struct PantrixSpinner: View {
    private var around = Surroundings()
    private let size: CGFloat?
    private let color: Color?
    private let accessibilityLabel: String?
    private let tagKey: String?

    /// - Parameters:
    ///   - size: The spinner's width and height: the theme's `PantrixSpinnerStyle` unless given.
    ///   - color: The arc's colour, or nil for the content colour of where it sits.
    ///   - accessibilityLabel: What a screen reader says for it: "loading" in its language unless given. Inside
    ///     something that says itself that it is loading, hide the spinner with SwiftUI's `.accessibilityHidden(true)`.
    ///   - tagKey: The spinner's automation key: the spinner is `Spinner_<tagKey>`. Without one it has no tag.
    public init(
        size: CGFloat? = nil,
        color: Color? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil
    ) {
        self.size = size
        self.color = color
        self.accessibilityLabel = accessibilityLabel
        self.tagKey = tagKey
    }

    public var body: some View {
        let side = size ?? around.theme.style(PantrixSpinnerStyle.self).size ?? 0
        TurningArc(isStill: around.theme.motion.reduceMotion)
            .foregroundStyle(color ?? around.contentColor ?? around.colors.primary.color)
            .frame(width: side, height: side)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel ?? around.theme.strings.loading)
            .accessibilityAddTraits(.updatesFrequently)
            .checkName("Spinner", name: accessibilityLabel)
            .pantrixTestTag(around.tag("Spinner", tagKey))
    }
}

private struct TurningArc: View {
    let isStill: Bool

    var body: some View {
        // The clock turns it, and not an animation of the view: it starts by itself wherever it comes up, and nothing
        // around it that is animated carries it along.
        TimelineView(.animation(paused: isStill)) { time in
            let turns = isStill ? 0 : time.date.timeIntervalSinceReferenceDate / Self.secondsATurn
            Arc().rotationEffect(.degrees(turns.truncatingRemainder(dividingBy: 1) * 360))
        }
    }

    private static let secondsATurn = 0.9
}

/// Three quarters of a circle, whose line grows with it: a small one in a button and a large one on an empty page read
/// as the same weight.
private struct Arc: Shape {
    var layoutDirectionBehavior: LayoutDirectionBehavior { .fixed }

    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let line = side / 9
        var arc = Path()
        arc.addArc(
            center: CGPoint(x: rect.midX, y: rect.midY),
            radius: (side - line) / 2,
            startAngle: .zero,
            endAngle: .degrees(270),
            clockwise: false
        )
        return arc.strokedPath(StrokeStyle(lineWidth: line, lineCap: .round))
    }
}
