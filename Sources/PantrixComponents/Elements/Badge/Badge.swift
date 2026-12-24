import PantrixFoundation
import SwiftUI

/// What a badge says by its colour.
public enum PantrixBadgeTone: CaseIterable, Hashable, Sendable {
    /// The brand's: something new.
    case primary
    /// Something to know.
    case info
    /// Something went well, or is on.
    case success
    /// Something needs a look.
    case warning
    /// Something waits for an answer: the tone of a count of unread messages.
    case danger
    /// Nothing more than its number.
    case neutral

    func role(in colors: PantrixColors) -> PantrixColor {
        switch self {
        case .primary: colors.primary
        case .info: colors.info
        case .success: colors.success
        case .warning: colors.warning
        case .danger: colors.danger
        case .neutral: colors.neutral
        }
    }
}

/// The shape of what a badge stands on, which says where its corner is.
public enum PantrixBadgeOverlap: CaseIterable, Hashable, Sendable {
    /// A rectangle: the badge stands on its very corner.
    case rectangular
    /// A circle: the badge stands on its line, nearer to the middle than the corner of its room is.
    case circular
}

/// A small mark on something: a dot that says there is something new, or how many.
///
/// ```swift
/// PantrixBadgedBox { PantrixIcon(.bell) } badge: {
///     PantrixBadge(count: unread, accessibilityLabel: String(localized: "\(unread) unread"))
/// }
/// ```
public struct PantrixBadge: View {
    private var around = Surroundings()
    @Environment(\.dynamicTypeSize) private var typeSize
    private let count: Int?
    private let maxCount: Int
    private let tone: PantrixBadgeTone
    private let colors: PantrixBadgeColors?
    private let style: PantrixBadgeStyle?
    private let accessibilityLabel: String?
    private let compact: Bool
    private let pulse: Bool
    private let tagKey: String?

    /// - Parameters:
    ///   - count: The number the badge shows, or nil for a dot. One under nought is shown as nought.
    ///   - maxCount: The largest number that is written out. A larger one is written `99+`.
    ///   - tone: What the badge says by its colour.
    ///   - colors: The badge's own colours, in place of its tone's.
    ///   - style: This badge's own changes to the theme's `PantrixBadgeStyle`.
    ///   - accessibilityLabel: What a screen reader says for the badge: "3 unread", or "Unread", after which it reads
    ///     the number. A badge without it is hidden from them, for one whose meaning is in the name of what it stands
    ///     on.
    ///   - compact: Whether a large number is written short, `1.2K`, in place of `99+`.
    ///   - pulse: Whether a dot has a ring that grows out from it, for something that is going on now.
    ///   - tagKey: The badge's automation key: the badge is `Badge_<tagKey>`. Without one it has no tag.
    public init(
        count: Int? = nil,
        maxCount: Int = 99,
        tone: PantrixBadgeTone = .danger,
        colors: PantrixBadgeColors? = nil,
        style: PantrixBadgeStyle? = nil,
        accessibilityLabel: String? = nil,
        compact: Bool = false,
        pulse: Bool = false,
        tagKey: String? = nil
    ) {
        precondition(maxCount > 0, "The largest number a badge writes out is more than nought, and was \(maxCount)")
        self.count = count
        self.maxCount = maxCount
        self.tone = tone
        self.colors = colors
        self.style = style
        self.accessibilityLabel = accessibilityLabel
        self.compact = compact
        self.pulse = pulse
        self.tagKey = tagKey
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixBadgeStyle.self, override: style)
        let role = tone.role(in: theme.colors)
        let container = colors?.container ?? role.color
        let content =
            colors?.content
            ?? theme.colors.contentColor(on: colors?.container, usual: role.color, otherwise: role.onColor)
        let number = Self.number(count, maxCount: maxCount, compact: compact, in: theme.strings)
        mark(number, resolved, content)
            .background { Capsule().fill(container) }
            .background { if pulse, number == nil { Pulse(color: container) } }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel ?? "")
            .accessibilityValue(isSaid(number, theme.strings) ? "" : number ?? "")
            .accessibilityHidden(accessibilityLabel == nil)
            .checkName("Badge", name: accessibilityLabel)
            // A number is read on the badge. A dot is a mark of its colour on what it stands on.
            .checkContrast("Badge") {
                number == nil
                    ? [.init("container on its ground", container, on: .clear, need: .mark)]
                    : [.init("content on container", content, on: container, need: .text)]
            }
            .pantrixTestTag(around.tag("Badge", tagKey))
    }

    /// Whether the badge's words say how many themselves, as "3 unread" does: the number is not read a second time.
    private func isSaid(_ number: String?, _ strings: PantrixStrings) -> Bool {
        guard let number, let count, let words = accessibilityLabel else { return false }
        // "More than 99 unread" says what "99+" does.
        return [number, strings.number(count), "\(count)", strings.number(min(count, maxCount))].contains { digits in
            // The 1 of "12 unread" is not a 1.
            words.ranges(of: digits).contains { place in
                words[..<place.lowerBound].last?.isNumber != true && words[place.upperBound...].first?.isNumber != true
            }
        }
    }

    @ViewBuilder
    private func mark(_ number: String?, _ style: PantrixBadgeStyle, _ content: Color) -> some View {
        if let number {
            var type = around.theme.typography.caption
            let _ = type.lineHeight = nil
            let measured = type.resolved(for: typeSize)
            let height = max(style.height ?? 0, measured.naturalLineHeight)
            PantrixText(number, style: type, color: content, maxLines: 1)
                .fixedSize()
                // In the middle by its digits and not by its line, which has more room over them than under.
                .offset(y: measured.size * Self.halfACapital - measured.baseline)
                // One digit sits in a circle, however wide its face draws it.
                .padding(.horizontal, number.count == 1 ? 0 : style.horizontalPadding ?? 0)
                .frame(minWidth: max(style.minWidth ?? 0, height), minHeight: height, maxHeight: height)
        } else {
            Color.clear.frame(width: style.dotSize, height: style.dotSize)
        }
    }

    /// Half of a capital's height, in the type's size.
    private static let halfACapital: CGFloat = 0.36

    /// What a badge writes for a count, or nil for a dot.
    static func number(_ count: Int?, maxCount: Int, compact: Bool, in strings: PantrixStrings) -> String? {
        guard let count = count.map({ max(0, $0) }) else { return nil }
        if compact { return strings.compact(Double(count)) }
        return count > maxCount ? "\(strings.number(maxCount))+" : strings.number(count)
    }
}

/// The count or the dot on an item of a navigation bar, a tab or a sidebar.
public struct PantrixItemBadge: Hashable, Sendable {
    /// What a screen reader says for the badge after the item's name: "3 unread". Nil hides it from them.
    public let accessibilityLabel: String?
    /// The number the badge shows, or nil for a dot.
    public let count: Int?
    /// What the badge says by its colour.
    public let tone: PantrixBadgeTone
    /// The badge's own colours, in place of its tone's.
    public let colors: PantrixBadgeColors?
    /// The largest number that is written out.
    public let maxCount: Int
    /// Whether a large number is written short, `1.2K`, in place of `99+`.
    public let compact: Bool

    /// - Parameters:
    ///   - accessibilityLabel: What a screen reader says for the badge after the item's name, or nil to hide it from
    ///     them.
    ///   - count: The number the badge shows, or nil for a dot.
    ///   - tone: What the badge says by its colour.
    ///   - colors: The badge's own colours, in place of its tone's.
    ///   - maxCount: The largest number that is written out.
    ///   - compact: Whether a large number is written short.
    public init(
        accessibilityLabel: String?,
        count: Int? = nil,
        tone: PantrixBadgeTone = .danger,
        colors: PantrixBadgeColors? = nil,
        maxCount: Int = 99,
        compact: Bool = false
    ) {
        precondition(maxCount > 0, "The largest number a badge writes out is more than nought, and was \(maxCount)")
        self.accessibilityLabel = accessibilityLabel
        self.count = count
        self.tone = tone
        self.colors = colors
        self.maxCount = maxCount
        self.compact = compact
    }
}

/// Something with a badge on its corner. The badge takes no room: the box is as large as what it stands on.
public struct PantrixBadgedBox<Content: View, Badge: View>: View {
    private let alignment: SwiftUI.Alignment
    private let overlap: PantrixBadgeOverlap
    private let content: Content
    private let badge: Badge

    /// - Parameters:
    ///   - alignment: The corner the badge stands on, or the edge.
    ///   - overlap: The shape of what it stands on.
    ///   - content: What the badge stands on.
    ///   - badge: The badge.
    public init(
        alignment: SwiftUI.Alignment = .topTrailing,
        overlap: PantrixBadgeOverlap = .rectangular,
        @ViewBuilder content: () -> Content,
        @ViewBuilder badge: () -> Badge
    ) {
        self.alignment = alignment
        self.overlap = overlap
        self.content = content()
        self.badge = badge()
    }

    public var body: some View {
        BadgeOnItsCorner(place: BadgePlace(alignment: alignment, overlap: overlap)) {
            ZStack { content }
            ZStack { badge }
        }
    }
}

/// Where a badge stands on what it is the badge of.
struct BadgePlace: Equatable {
    /// How far along and down the box the badge's corner is, from 0 to 1.
    let point: UnitPoint
    let overlap: PantrixBadgeOverlap

    init(alignment: SwiftUI.Alignment, overlap: PantrixBadgeOverlap) {
        let x: CGFloat =
            switch alignment.horizontal {
            case .leading: 0
            case .trailing: 1
            default: 0.5
            }
        let y: CGFloat =
            switch alignment.vertical {
            case .top: 0
            case .bottom: 1
            default: 0.5
            }
        point = UnitPoint(x: x, y: y)
        self.overlap = overlap
    }

    /// The badge's frame on a box.
    ///
    /// - Parameters:
    ///   - badge: The badge's size.
    ///   - box: The size of what it stands on.
    func frame(of badge: CGSize, on box: CGSize) -> CGRect {
        var at = CGPoint(x: point.x * box.width, y: point.y * box.height)
        if overlap == .circular {
            // How far towards each edge the point is: one at the edge, nothing in the middle. A corner is one both
            // ways, which is past the circle.
            let (across, down) = (point.x * 2 - 1, point.y * 2 - 1)
            let reach = max(1, hypot(across, down))
            at = CGPoint(x: (1 + across / reach) * box.width / 2, y: (1 + down / reach) * box.height / 2)
        }
        // A wide badge grows away from the box's middle, so that its end stays where a round one's is.
        let end = min(badge.width, badge.height)
        let x = point.x > 0.5 ? at.x - end / 2 : point.x < 0.5 ? at.x + end / 2 - badge.width : at.x - badge.width / 2
        return CGRect(origin: CGPoint(x: x, y: at.y - badge.height / 2), size: badge)
    }
}

private struct BadgeOnItsCorner: Layout {
    let place: BadgePlace

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        subviews[0].sizeThatFits(proposal)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews[0].place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
        // As large as it wants to be: a number squeezed into what it is the badge of could not be read.
        let badge = place.frame(of: subviews[1].sizeThatFits(.unspecified), on: bounds.size)
        subviews[1].place(
            at: CGPoint(x: bounds.minX + badge.minX, y: bounds.minY + badge.minY),
            proposal: ProposedViewSize(badge.size)
        )
    }

    /// The box stands in a row of texts as what the badge is on does.
    func explicitAlignment(
        of guide: VerticalAlignment,
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGFloat? {
        subviews[0].dimensions(in: ProposedViewSize(bounds.size))[explicit: guide]
    }
}

/// The badge of an item: a tab, a destination, a row of a sidebar.
struct ItemBadgeMark: View {
    let badge: PantrixItemBadge

    var body: some View {
        PantrixBadge(
            count: badge.count,
            maxCount: badge.maxCount,
            tone: badge.tone,
            colors: badge.colors,
            accessibilityLabel: badge.accessibilityLabel,
            compact: badge.compact
        )
        .layoutPriority(1)
    }
}
