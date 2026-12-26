import PantrixFoundation
import SwiftUI

/// `PantrixListDetailScaffold`'s geometry: how wide the list and the extra pane are beside the detail, how narrow a
/// drag of the handle may make the list and the detail, and the handle itself.
public struct PantrixListDetailScaffoldStyle: PantrixStyleKey {
    /// How wide the list is beside the detail until its handle is dragged.
    public var listWidth: CGFloat?
    /// The narrowest a drag of the handle makes the list.
    public var minListWidth: CGFloat?
    /// The narrowest the detail is let be beside the list.
    public var minDetailWidth: CGFloat?
    /// How wide the extra pane is beside the detail, where there is room for three panes.
    public var extraWidth: CGFloat?
    /// The room between the panes: the layout's gutter unless given.
    public var gap: CGFloat?
    /// How thick the handle's bar is.
    public var handleWidth: CGFloat?
    /// How long the handle's bar is.
    public var handleHeight: CGFloat?
    /// How wide the strip is that a finger catches the handle by.
    public var handleTarget: CGFloat?

    /// A style that sets what it is given of `listWidth`, `minListWidth`, `minDetailWidth`, `extraWidth`, `gap`,
    /// `handleWidth`, `handleHeight` and `handleTarget`.
    public init(
        listWidth: CGFloat? = nil,
        minListWidth: CGFloat? = nil,
        minDetailWidth: CGFloat? = nil,
        extraWidth: CGFloat? = nil,
        gap: CGFloat? = nil,
        handleWidth: CGFloat? = nil,
        handleHeight: CGFloat? = nil,
        handleTarget: CGFloat? = nil
    ) {
        self.listWidth = listWidth
        self.minListWidth = minListWidth
        self.minDetailWidth = minDetailWidth
        self.extraWidth = extraWidth
        self.gap = gap
        self.handleWidth = handleWidth
        self.handleHeight = handleHeight
        self.handleTarget = handleTarget
    }

    public static let name = "listDetailScaffold"

    public static let preset = PantrixListDetailScaffoldStyle(
        listWidth: 360,
        minListWidth: 240,
        minDetailWidth: 320,
        extraWidth: 360,
        handleWidth: 4,
        handleHeight: 48,
        handleTarget: 44
    )

    public static func brandOverride(
        _ overrides: PantrixComponentTokenOverrides
    ) -> PantrixListDetailScaffoldStyle? {
        guard overrides.hasOverrides(for: name) else { return nil }
        return PantrixListDetailScaffoldStyle(
            listWidth: overrides.dimension("listDetailScaffold.listWidth"),
            minListWidth: overrides.dimension("listDetailScaffold.minListWidth"),
            minDetailWidth: overrides.dimension("listDetailScaffold.minDetailWidth"),
            extraWidth: overrides.dimension("listDetailScaffold.extraWidth"),
            gap: overrides.dimension("listDetailScaffold.gap"),
            handleWidth: overrides.dimension("listDetailScaffold.handleWidth"),
            handleHeight: overrides.dimension("listDetailScaffold.handleHeight"),
            handleTarget: overrides.dimension("listDetailScaffold.handleTarget")
        )
    }

    public func merged(with other: PantrixListDetailScaffoldStyle?) -> PantrixListDetailScaffoldStyle {
        PantrixListDetailScaffoldStyle(
            listWidth: other?.listWidth ?? listWidth,
            minListWidth: other?.minListWidth ?? minListWidth,
            minDetailWidth: other?.minDetailWidth ?? minDetailWidth,
            extraWidth: other?.extraWidth ?? extraWidth,
            gap: other?.gap ?? gap,
            handleWidth: other?.handleWidth ?? handleWidth,
            handleHeight: other?.handleHeight ?? handleHeight,
            handleTarget: other?.handleTarget ?? handleTarget
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixListDetailScaffoldStyle {
        var style = self
        style.gap = gap.scaled(by: scale)
        return style
    }

    /// How many panes stand side by side: as many as the room's class says, and two at the least at a fold that runs
    /// from top to bottom.
    ///
    /// A folding iPhone opened flat is an expanded window, of which the clock's column and a rail leave the scaffold
    /// less than an expanded room: there the panes are two where each has its least width.
    func paneCount(in room: PantrixWindow, folds: [PantrixWindowFold], gap: CGFloat, maxPanes: Int) -> Int {
        let byWidth = room.paneCount(maxPanes: maxPanes)
        let isRoomy = room.size.width - gap >= (minListWidth ?? 0) + (minDetailWidth ?? 0)
        let isFolded = folds.contains { $0.orientation == .vertical && ($0.isSeparating || isRoomy) }
        return isFolded ? max(byWidth, 2) : byWidth
    }

    func handle(_ colors: PantrixPaneHandleColors?) -> PaneHandleLook {
        PaneHandleLook(
            width: handleWidth ?? 0,
            height: handleHeight ?? 0,
            target: handleTarget ?? 0,
            colors: colors
        )
    }
}
