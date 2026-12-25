import PantrixFoundation
import SwiftUI

/// Which side of the main content a `PantrixSupportingPaneScaffold`'s supporting pane stands at.
public enum PantrixSupportingPaneSide: CaseIterable, Hashable, Sendable {
    /// Before the main content, where a line of text starts.
    case start
    /// After the main content.
    case end
}

/// `PantrixSupportingPaneScaffold`'s geometry: how wide the supporting pane is beside the main content, how narrow a
/// drag of the handle may make either, and the handle itself.
public struct PantrixSupportingPaneScaffoldStyle: PantrixStyleKey {
    /// How wide the supporting pane is beside the main content until its handle is dragged, and the side sheet it is
    /// shown in where there is no room beside.
    public var supportingWidth: CGFloat?
    /// The narrowest a drag of the handle makes the supporting pane.
    public var minSupportingWidth: CGFloat?
    /// The narrowest the main content is let be beside the supporting pane. A room that is too narrow for both at their
    /// narrowest shows the supporting pane over the main content.
    public var minMainWidth: CGFloat?
    /// The room between the panes: the layout's gutter unless given.
    public var gap: CGFloat?
    /// How thick the handle's bar is.
    public var handleWidth: CGFloat?
    /// How long the handle's bar is.
    public var handleHeight: CGFloat?
    /// How wide the strip is that a finger catches the handle by.
    public var handleTarget: CGFloat?
    /// Which side of the main content the supporting pane stands at: the end unless told.
    public var side: PantrixSupportingPaneSide?
    /// The narrowest room the supporting pane stands beside the main content in: an expanded one unless told.
    public var besideFrom: PantrixWindowWidthClass?

    /// A style that sets what it is given of `supportingWidth`, `minSupportingWidth`, `minMainWidth`, `gap`,
    /// `handleWidth`, `handleHeight`, `handleTarget`, `side` and `besideFrom`.
    public init(
        supportingWidth: CGFloat? = nil,
        minSupportingWidth: CGFloat? = nil,
        minMainWidth: CGFloat? = nil,
        gap: CGFloat? = nil,
        handleWidth: CGFloat? = nil,
        handleHeight: CGFloat? = nil,
        handleTarget: CGFloat? = nil,
        side: PantrixSupportingPaneSide? = nil,
        besideFrom: PantrixWindowWidthClass? = nil
    ) {
        self.supportingWidth = supportingWidth
        self.minSupportingWidth = minSupportingWidth
        self.minMainWidth = minMainWidth
        self.gap = gap
        self.handleWidth = handleWidth
        self.handleHeight = handleHeight
        self.handleTarget = handleTarget
        self.side = side
        self.besideFrom = besideFrom
    }

    public static let name = "supportingPaneScaffold"

    public static let preset = PantrixSupportingPaneScaffoldStyle(
        supportingWidth: 360,
        minSupportingWidth: 240,
        minMainWidth: 360,
        handleWidth: 4,
        handleHeight: 48,
        handleTarget: 44
    )

    public static func brandOverride(
        _ overrides: PantrixComponentTokenOverrides
    ) -> PantrixSupportingPaneScaffoldStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixSupportingPaneScaffoldStyle(
            supportingWidth: overrides.dimension("supportingPaneScaffold.supportingWidth"),
            minSupportingWidth: overrides.dimension("supportingPaneScaffold.minSupportingWidth"),
            minMainWidth: overrides.dimension("supportingPaneScaffold.minMainWidth"),
            gap: overrides.dimension("supportingPaneScaffold.gap"),
            handleWidth: overrides.dimension("supportingPaneScaffold.handleWidth"),
            handleHeight: overrides.dimension("supportingPaneScaffold.handleHeight"),
            handleTarget: overrides.dimension("supportingPaneScaffold.handleTarget")
        )
    }

    public func merged(with other: PantrixSupportingPaneScaffoldStyle?) -> PantrixSupportingPaneScaffoldStyle {
        PantrixSupportingPaneScaffoldStyle(
            supportingWidth: other?.supportingWidth ?? supportingWidth,
            minSupportingWidth: other?.minSupportingWidth ?? minSupportingWidth,
            minMainWidth: other?.minMainWidth ?? minMainWidth,
            gap: other?.gap ?? gap,
            handleWidth: other?.handleWidth ?? handleWidth,
            handleHeight: other?.handleHeight ?? handleHeight,
            handleTarget: other?.handleTarget ?? handleTarget,
            side: other?.side ?? side,
            besideFrom: other?.besideFrom ?? besideFrom
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixSupportingPaneScaffoldStyle {
        var style = self
        style.gap = gap.scaled(by: scale)
        return style
    }
}
