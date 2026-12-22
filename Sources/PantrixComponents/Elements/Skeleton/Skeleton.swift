import PantrixFoundation
import SwiftUI

/// What a skeleton is drawn in: a colour that is set is used, and one that is left out is the one of the screen around,
/// or the theme's.
public struct PantrixSkeletonColors: Hashable, Sendable {
    /// The block itself: the theme's `disabledContent`.
    public var base: Color?
    /// The light that passes over it: the theme's `divider`.
    public var highlight: Color?

    /// Colours that set what they are given of `base` and `highlight`.
    public init(base: Color? = nil, highlight: Color? = nil) {
        self.base = base
        self.highlight = highlight
    }

    func merged(over around: PantrixSkeletonColors) -> PantrixSkeletonColors {
        PantrixSkeletonColors(base: base ?? around.base, highlight: highlight ?? around.highlight)
    }
}

extension EnvironmentValues {
    /// What the skeletons inside are drawn in.
    @Entry fileprivate var skeletonColors = PantrixSkeletonColors()
}

extension View {
    /// Draws the skeletons inside in colours of their own, over the ones around: on a coloured card, where the theme's
    /// would not be seen.
    ///
    /// - Parameter colors: The colours.
    public func pantrixSkeletonColors(_ colors: PantrixSkeletonColors) -> some View {
        transformEnvironment(\.skeletonColors) { $0 = colors.merged(over: $0) }
    }
}

/// A block that stands where something is still loading: as large as it is given room for, `.frame(width: 120, height:
/// 16)`.
///
/// A light passes over it, and stands still while the system asks for less motion.
public struct PantrixSkeleton: View {
    private var around = Surroundings()
    @Environment(\.skeletonColors) private var colorsAround
    private let shape: PantrixShape?
    private let colors: PantrixSkeletonColors?
    private let accessibilityLabel: String?
    private let tagKey: String?

    /// - Parameters:
    ///   - shape: The block's shape: the theme's `xs` unless given.
    ///   - colors: The block's own colours, in place of the ones around.
    ///   - accessibilityLabel: What a screen reader says for it: "loading" in its language unless given. Of several
    ///     blocks of one thing let one speak, and hide the others with SwiftUI's `.accessibilityHidden(true)`.
    ///   - tagKey: The skeleton's automation key: it is `Skeleton_<tagKey>`. Without one it has no tag.
    public init(
        shape: PantrixShape? = nil,
        colors: PantrixSkeletonColors? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil
    ) {
        self.shape = shape
        self.colors = colors
        self.accessibilityLabel = accessibilityLabel
        self.tagKey = tagKey
    }

    public var body: some View {
        let own = (colors ?? PantrixSkeletonColors()).merged(over: colorsAround)
        Shimmer(
            base: own.base ?? around.colors.disabledContent,
            highlight: own.highlight ?? around.colors.divider,
            isStill: around.theme.motion.reduceMotion
        )
        .clipShape(shape ?? around.theme.shapes.xs)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel ?? around.theme.strings.loading)
        .checkName("Skeleton", name: accessibilityLabel)
        .pantrixTestTag(around.tag("Skeleton", tagKey))
    }
}

/// Lines of a text that is still loading, the last one shorter, as a paragraph ends.
public struct PantrixSkeletonText: View {
    private var around = Surroundings()
    private let lines: Int
    private let lineHeight: CGFloat?
    private let colors: PantrixSkeletonColors?
    private let accessibilityLabel: String?
    private let tagKey: String?

    /// - Parameters:
    ///   - lines: How many lines there are.
    ///   - lineHeight: How tall each is: the spacing scale's `md` unless given.
    ///   - colors: The lines' own colours, in place of the ones around.
    ///   - accessibilityLabel: What a screen reader says for them all, once: "loading" in its language unless given.
    ///   - tagKey: The lines' automation key: they are `SkeletonText_<tagKey>`. Without one they have no tag.
    public init(
        lines: Int,
        lineHeight: CGFloat? = nil,
        colors: PantrixSkeletonColors? = nil,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil
    ) {
        precondition(lines > 0, "A text has a line at the least, and was given \(lines)")
        self.lines = lines
        self.lineHeight = lineHeight
        self.colors = colors
        self.accessibilityLabel = accessibilityLabel
        self.tagKey = tagKey
    }

    public var body: some View {
        let height = lineHeight ?? around.theme.spacing.md
        VStack(alignment: .leading, spacing: around.theme.spacing.sm) {
            ForEach(0..<lines, id: \.self) { line in
                PantrixSkeleton(colors: colors)
                    .frame(height: height)
                    .containerShare(line == lines - 1 ? Self.lastLine : 1)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel ?? around.theme.strings.loading)
        .checkName("SkeletonText", name: accessibilityLabel)
        .pantrixTestTag(around.tag("SkeletonText", tagKey))
    }

    /// How much of the width the last line takes.
    private static let lastLine: CGFloat = 0.6
}

extension View {
    /// Gives a view a share of the width it is offered, from its start.
    fileprivate func containerShare(_ share: CGFloat) -> some View { ShareOfTheWidth(share: share) { self } }
}

private struct ShareOfTheWidth: Layout {
    let share: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let own = subviews[0].sizeThatFits(
            ProposedViewSize(width: proposal.width.map { $0 * share }, height: proposal.height)
        )
        return CGSize(width: proposal.width ?? own.width, height: own.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews[0].place(
            at: bounds.origin,
            proposal: ProposedViewSize(width: bounds.width * share, height: bounds.height)
        )
    }
}

private struct Shimmer: View {
    let base: Color
    let highlight: Color
    let isStill: Bool

    var body: some View {
        if isStill {
            base
        } else {
            TimelineView(.animation) { time in
                LinearGradient(
                    stops: [
                        .init(color: base, location: 0),
                        .init(color: highlight, location: Self.place(at: time.date.timeIntervalSinceReferenceDate)),
                        .init(color: base, location: 1)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            }
        }
    }

    /// Where the light is: from one side to the other and back, and never quite at an edge.
    static func place(at seconds: TimeInterval) -> CGFloat {
        let turn = (seconds / secondsAcross).truncatingRemainder(dividingBy: 2)
        let across = UnitCurve.easeInOut.value(at: turn < 1 ? turn : 2 - turn)
        return min(0.9, max(0.1, across))
    }

    private static let secondsAcross = 0.9
}
