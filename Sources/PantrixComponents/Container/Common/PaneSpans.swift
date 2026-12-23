import PantrixFoundation
import SwiftUI

/// A stretch along a split, from where a line of text starts or from the top.
struct PaneStretch: Equatable {
    var start: CGFloat
    var end: CGFloat

    var length: CGFloat { max(0, end - start) }

    /// The strip a fold keeps clear along a split, or nil for one that does not run across it.
    ///
    /// - Parameters:
    ///   - folds: The folds that run through the room, measured from its own corner.
    ///   - isSideBySide: Whether the panes stand side by side.
    ///   - length: How long the room is along the split.
    ///   - direction: Which way the language runs.
    static func strip(
        of folds: [PantrixWindowFold],
        isSideBySide: Bool,
        length: CGFloat,
        direction: LayoutDirection
    ) -> PaneStretch? {
        let across: PantrixFoldOrientation = isSideBySide ? .vertical : .horizontal
        guard let fold = folds.first(where: { $0.isSeparating && $0.orientation == across }) else { return nil }
        let strip = fold.clearance
        guard isSideBySide else { return PaneStretch(start: strip.minY, end: strip.maxY) }
        return direction == .leftToRight
            ? PaneStretch(start: strip.minX, end: strip.maxX)
            : PaneStretch(start: length - strip.maxX, end: length - strip.minX)
    }
}

/// Where two panes stand along a split.
struct PanePair: Equatable {
    var first: PaneStretch
    var second: PaneStretch

    /// The two sides of a fold where there is one, and otherwise the first as long as it asks to be.
    init(length: CGFloat, first wanted: CGFloat, gap: CGFloat, strip: PaneStretch?) {
        if let strip {
            first = PaneStretch(start: 0, end: min(max(strip.start, 0), length))
            second = PaneStretch(start: min(max(strip.end, 0), length), end: length)
        } else {
            let room = max(0, length - gap)
            let own = min(max(wanted, 0), room)
            first = PaneStretch(start: 0, end: own)
            second = PaneStretch(start: length - (room - own), end: length)
        }
    }

    /// The middle of what stands between them.
    var middle: CGFloat { (first.end + second.start) / 2 }
}

/// How wide a pane is that a handle resizes, and how far it may be dragged.
struct PaneWidth: Equatable {
    var width: CGFloat
    var least: CGFloat
    var most: CGFloat

    /// - Parameters:
    ///   - wanted: How wide the pane asks to be.
    ///   - room: How long the split is.
    ///   - gap: The room between the panes.
    ///   - least: The narrowest the pane is let be.
    ///   - otherLeast: The narrowest the other pane is let be, which comes before this one's.
    ///   - extra: The room a third pane takes, its gap with it.
    init(
        _ wanted: CGFloat,
        in room: CGFloat,
        gap: CGFloat,
        least: CGFloat,
        otherLeast: CGFloat,
        extra: CGFloat = 0
    ) {
        most = max(0, room - gap - otherLeast - extra)
        self.least = min(least, most)
        width = min(max(wanted, self.least), most)
    }
}
