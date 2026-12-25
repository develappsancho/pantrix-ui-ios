import PantrixFoundation
import SwiftUI

/// How far the rows of a view that scrolls up and down have gone: what a key has them go on from.
struct RowsGone: Equatable {
    /// How far they are from their top, and how far they can be.
    var offset: CGFloat = 0
    var range: CGFloat = 0
    /// How tall the window is that they are seen through.
    var window: CGFloat = 0

    /// Where a key takes the rows: an arrow a row on, Page Up and Page Down a window, Home and End to the two ends. Nil
    /// for a key that is not theirs, and for one that has nowhere to go: that is left to what is around the view.
    ///
    /// - Parameters:
    ///   - key: The key.
    ///   - row: How tall a row is.
    func target(of key: KeyEquivalent, row: CGFloat) -> CGFloat? {
        let to: CGFloat
        switch key {
        case .upArrow: to = offset - row
        case .downArrow: to = offset + row
        case .pageUp: to = offset - window
        case .pageDown: to = offset + window
        case .home: to = 0
        case .end: to = range
        default: return nil
        }
        let within = min(max(0, to), range)
        return abs(within - offset) < 0.5 ? nil : within
    }

    /// Which way an arrow goes along the columns, more than nought for on, or nil for a key that is not theirs. The
    /// columns start at the right where the view is read from there.
    static func sideways(_ key: KeyEquivalent, isFromTheRight: Bool) -> CGFloat? {
        switch key {
        case .rightArrow: isFromTheRight ? -1 : 1
        case .leftArrow: isFromTheRight ? 1 : -1
        default: nil
        }
    }
}

extension RowsGone {
    fileprivate init(_ scroll: ScrollGeometry) {
        window = scroll.containerSize.height - scroll.contentInsets.top - scroll.contentInsets.bottom
        range = max(0, scroll.contentSize.height - window)
        offset = scroll.contentOffset.y + scroll.contentInsets.top
    }
}

/// Lets a keyboard scroll a view that holds rows and columns, more of them than are in view: the rows are one stop of
/// their own while there is something to scroll, with the focus ring inside their edges. What the rows hold keeps its
/// own keys: these answer only while the focus is on the rows themselves. A key they do not take goes on to the view
/// around them.
struct ScrolledByKeys: ViewModifier {
    /// How far a press of an arrow scrolls the rows: the height of one.
    let row: CGFloat
    /// What the columns are scrolled by, or nil for a view without any.
    let columns: SidewaysScroll?
    let ring: Color
    /// Whether they are a stop with nothing to scroll as well, for the view around them has keys of its own.
    var isStop = false
    @State private var place = Place()
    @State private var position = ScrollPosition()
    /// Whether there are more rows than are in view.
    @State private var hasMore = false
    @State private var keys = KeysHeld()
    @FocusState private var holdsTheKeys: Bool
    @FocusState private var isInside: Bool
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.layoutDirection) private var direction
    /// How far the columns go at one press of an arrow.
    private static let step: CGFloat = 80

    /// Where the rows are, which changes at every frame of a scroll and draws nothing again.
    private final class Place {
        var rows = RowsGone()
        /// Where the last key sent them, and when: a key that is held goes on from there, and not from where they are
        /// on their way.
        var heading: (offset: CGFloat, at: ContinuousClock.Instant)?
    }

    func body(content: Content) -> some View {
        content
            .scrollPosition($position)
            .onScrollGeometryChange(for: RowsGone.self) {
                RowsGone($0)
            } action: { [place] _, rows in
                place.rows = rows
                hasMore = rows.range > 0.5
            }
            .focused($isInside)
            .takesKeys(
                isStop || hasMore || (columns?.range ?? 0) > 0,
                holds: $holdsTheKeys,
                keys: $keys,
                holdsFields: true
            ) {
                pressed($0)
            }
            .focusRing(
                keys.isShown && !isInside,
                shape: .rectangle,
                color: ring,
                width: theme.platform.focusRingWidth,
                inset: true
            )
    }

    /// Scrolls what a key asks for, and says whether there was that way to go.
    private func pressed(_ press: KeyPress) -> Bool {
        guard !isInside, press.modifiers.isDisjoint(with: [.command, .control, .option, .shift]) else { return false }
        if let way = RowsGone.sideways(press.key, isFromTheRight: direction == .rightToLeft) {
            return columns?.step(by: way * Self.step) ?? false
        }
        var rows = place.rows
        if let heading = place.heading, heading.at.duration(to: .now) < .milliseconds(300) {
            rows.offset = heading.offset
        }
        guard let to = rows.target(of: press.key, row: row) else { return false }
        place.heading = (to, .now)
        withAnimation(theme.motion.animation(theme.motion.fast)) { position.scrollTo(y: to) }
        return true
    }
}
