import PantrixFoundation
import SwiftUI

/// How far something is, as a ring that fills from twelve o'clock on, with what it says in the middle.
///
/// ```swift
/// PantrixProgressCircle(value: 62, accessibilityLabel: String(localized: "Storage")) {
///     PantrixText(theme.strings.percent(0.62), style: theme.typography.footnote)
/// }
/// ```
public struct PantrixProgressCircle<Content: View>: View {
    private var around = Surroundings()
    private let value: Double
    private let max: Double
    package let color: Color?
    package let trackColor: Color?
    private let accessibilityLabel: String?
    package let style: PantrixProgressCircleStyle?
    package let tagKey: String?
    private let content: Content

    /// - Parameters:
    ///   - value: How much there is. Less than nothing is drawn as nothing, and more than the whole as the whole.
    ///   - max: How much the whole is.
    ///   - color: The ring's colour, or nil for the content colour of where it stands, or the brand's.
    ///   - trackColor: The colour of what is left, or nil for a share of the ring's.
    ///   - accessibilityLabel: What it is the progress of, for a screen reader, which hears the share after it.
    ///   - style: This circle's own changes to the theme's `PantrixProgressCircleStyle`.
    ///   - tagKey: The circle's automation key: it is `ProgressCircle_<tagKey>`. Without one it has no tag.
    ///   - content: What stands in the middle.
    public init(
        value: Double,
        max: Double = 100,
        color: Color? = nil,
        trackColor: Color? = nil,
        accessibilityLabel: String? = nil,
        style: PantrixProgressCircleStyle? = nil,
        tagKey: String? = nil,
        @ViewBuilder content: () -> Content = { EmptyView() }
    ) {
        precondition(max.isFinite && max > 0, "The whole a progress circle fills is more than nought, and was \(max)")
        self.value = value
        self.max = max
        self.color = color
        self.trackColor = trackColor
        self.accessibilityLabel = accessibilityLabel
        self.style = style
        self.tagKey = tagKey
        self.content = content()
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixProgressCircleStyle.self, override: style)
        let ring = color ?? around.contentColor ?? theme.colors.primary.color
        let stroke = resolved.strokeWidth ?? 0
        let share = share
        ZStack { content }
            .padding(stroke)
            .frame(width: resolved.size, height: resolved.size)
            .background {
                ZStack {
                    Ring(share: 1, stroke: stroke, isRound: false).fill(trackColor ?? ring.opacity(Self.track))
                    Ring(share: share, stroke: stroke, isRound: true).fill(ring)
                        .animation(theme.motion.animation(theme.motion.normal), value: share)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel ?? "")
            .accessibilityValue(theme.strings.percent(share))
            .checkName("ProgressCircle", name: accessibilityLabel)
            .pantrixTestTag(around.tag("ProgressCircle", tagKey))
    }

    /// How much of the ring's colour what is left is drawn in.
    package static var track: Double { 0.2 }

    /// How much of the whole the circle shows.
    package var share: Double { Self.share(of: value, in: max) }

    /// How much of the whole there is, from 0 to 1.
    static func share(of value: Double, in whole: Double) -> Double {
        value.isNaN ? 0 : min(1, Swift.max(0, value / whole))
    }
}

/// A part of a ring, from twelve o'clock on.
private struct Ring: Shape {
    var share: Double
    let stroke: CGFloat
    /// Whether its ends are round.
    let isRound: Bool

    var animatableData: Double {
        get { share }
        set { share = newValue }
    }

    /// A clock runs the same way in every language.
    var layoutDirectionBehavior: LayoutDirectionBehavior { .fixed }

    func path(in rect: CGRect) -> Path {
        guard share > 0 else { return Path() }
        let across = min(rect.width, rect.height)
        // A ring as thick as it is wide would have no hole in it.
        let thick = min(stroke, across / 4)
        var arc = Path()
        arc.addArc(
            center: CGPoint(x: rect.midX, y: rect.midY),
            radius: (across - thick) / 2,
            startAngle: .degrees(-90),
            endAngle: .degrees(-90 + 360 * min(share, 0.9999)),
            clockwise: false
        )
        if share >= 1 { arc.closeSubpath() }
        return arc.strokedPath(StrokeStyle(lineWidth: thick, lineCap: isRound ? .round : .butt))
    }
}
