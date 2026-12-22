import PantrixFoundation
import SwiftUI

/// `PantrixSegmentButton`'s geometry: the track, the pill that slides inside it, and the room each segment gives its
/// label.
///
/// The pill has no shape of its own: it is the track's with each corner smaller by the room between them, so that the
/// two curve round the same centres on every brand's shape scale.
public struct PantrixSegmentButtonStyle: PantrixStyleKey {
    /// The track's shape.
    public var shape: PantrixShapeSpec?
    /// The track's height. A label set larger than it has room for makes the track taller.
    public var height: CGFloat?
    /// The room between the track's edge and the pill.
    public var trackPadding: CGFloat?
    /// The room on each side of a segment's label.
    public var segmentPadding: CGFloat?
    /// The room between a segment's icon and its label.
    public var iconGap: CGFloat?
    /// The width and height of a segment's icon.
    public var iconSize: PantrixIconSizeSpec?
    /// The width of the edge drawn inside the track: none on Pantrix's own.
    public var borderWidth: CGFloat?
    /// The room between two segments: none on Pantrix's own.
    public var segmentGap: CGFloat?
    /// The shadow under the pill: none on Pantrix's own.
    public var pillShadow: PantrixShadowSpec?
    /// The role of the type scale the labels are set in: `label` unless given.
    public var labelRole: PantrixTypeRole?
    /// The labels' weight: their role's own unless given.
    public var labelWeight: Font.Weight?

    /// A style that sets what it is given of `shape`, `height`, `trackPadding`, `segmentPadding`, `iconGap`,
    /// `iconSize`, `borderWidth`, `segmentGap`, `pillShadow`, `labelRole` and `labelWeight`.
    public init(
        shape: PantrixShapeSpec? = nil,
        height: CGFloat? = nil,
        trackPadding: CGFloat? = nil,
        segmentPadding: CGFloat? = nil,
        iconGap: CGFloat? = nil,
        iconSize: PantrixIconSizeSpec? = nil,
        borderWidth: CGFloat? = nil,
        segmentGap: CGFloat? = nil,
        pillShadow: PantrixShadowSpec? = nil,
        labelRole: PantrixTypeRole? = nil,
        labelWeight: Font.Weight? = nil
    ) {
        self.shape = shape
        self.height = height
        self.trackPadding = trackPadding
        self.segmentPadding = segmentPadding
        self.iconGap = iconGap
        self.iconSize = iconSize
        self.borderWidth = borderWidth
        self.segmentGap = segmentGap
        self.pillShadow = pillShadow
        self.labelRole = labelRole
        self.labelWeight = labelWeight
    }

    public static let name = "segmentButton"

    public static let preset = PantrixSegmentButtonStyle(
        shape: .medium,
        height: 32,
        trackPadding: 2,
        segmentPadding: 12,
        iconGap: 6,
        iconSize: .medium
    )

    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> PantrixSegmentButtonStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixSegmentButtonStyle(
            shape: overrides.shape("segmentButton.shape"),
            height: overrides.dimension("segmentButton.height"),
            trackPadding: overrides.dimension("segmentButton.trackPadding"),
            segmentPadding: overrides.dimension("segmentButton.segmentPadding"),
            iconGap: overrides.dimension("segmentButton.iconGap"),
            iconSize: overrides.iconSize("segmentButton.iconSize")
        )
    }

    public func merged(with other: PantrixSegmentButtonStyle?) -> PantrixSegmentButtonStyle {
        PantrixSegmentButtonStyle(
            shape: other?.shape ?? shape,
            height: other?.height ?? height,
            trackPadding: other?.trackPadding ?? trackPadding,
            segmentPadding: other?.segmentPadding ?? segmentPadding,
            iconGap: other?.iconGap ?? iconGap,
            iconSize: other?.iconSize ?? iconSize,
            borderWidth: other?.borderWidth ?? borderWidth,
            segmentGap: other?.segmentGap ?? segmentGap,
            pillShadow: other?.pillShadow ?? pillShadow,
            labelRole: other?.labelRole ?? labelRole,
            labelWeight: other?.labelWeight ?? labelWeight
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixSegmentButtonStyle {
        var style = self
        style.height = height.map { $0 * scale }
        style.trackPadding = trackPadding.map { $0 * scale }
        style.segmentPadding = segmentPadding.map { $0 * scale }
        style.iconGap = iconGap.map { $0 * scale }
        style.segmentGap = segmentGap.map { $0 * scale }
        return style
    }
}

/// What a `PantrixSegmentButton` is painted with, for one that does not take the theme's: a colour that is set is used,
/// and one that is left out stays the theme's role.
public struct PantrixSegmentButtonColors: Hashable, Sendable {
    /// The track the segments stand on: the neutral role's `container`.
    public var track: Color?
    /// The pill under the chosen segment: the theme's `surface`.
    public var pill: Color?
    /// The label and the icon of the chosen segment: the theme's `primary`, or the colour that reads on a `pill` that
    /// is given.
    public var selectedContent: Color?
    /// The label and the icon of the other segments: the theme's `textSecondary`, or the colour that reads on a `track`
    /// that is given.
    public var unselectedContent: Color?
    /// The edge inside the track, where its style gives the edge a width: the theme's `border`.
    public var border: Color?

    /// Colours that set what they are given of `track`, `pill`, `selectedContent`, `unselectedContent` and `border`.
    public init(
        track: Color? = nil,
        pill: Color? = nil,
        selectedContent: Color? = nil,
        unselectedContent: Color? = nil,
        border: Color? = nil
    ) {
        self.track = track
        self.pill = pill
        self.selectedContent = selectedContent
        self.unselectedContent = unselectedContent
        self.border = border
    }
}

/// What a segment button is painted with, nothing left out.
struct SegmentPaint: Hashable {
    let track: Color
    let pill: Color
    let selected: Color
    let unselected: Color
    let border: Color

    init(_ own: PantrixSegmentButtonColors?, in theme: PantrixColors) {
        track = own?.track ?? theme.neutral.container
        pill = own?.pill ?? theme.surface
        selected =
            own?.selectedContent
            ?? theme.contentColor(on: own?.pill, usual: theme.surface, otherwise: theme.primary.color)
        unselected =
            own?.unselectedContent
            ?? theme.contentColor(on: own?.track, usual: theme.neutral.container, otherwise: theme.textSecondary)
        border = own?.border ?? theme.border
    }
}
