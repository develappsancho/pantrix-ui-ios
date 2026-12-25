import PantrixFoundation
import SwiftUI

/// How the panes of a `PantrixTwoPane` stand.
public enum PantrixTwoPaneOrientation: CaseIterable, Hashable, Sendable {
    /// Side by side, the first where a line of text starts.
    case sideBySide
    /// One above the other, the first on top.
    case stacked
}

/// How much of the room a pane takes along the split.
public enum PantrixPaneSize: Hashable, Sendable {
    /// A share of the room, from 0 to 1.
    case fraction(CGFloat)
    /// So many points.
    case fixed(CGFloat)

    /// How long the pane is in a room, past the gap.
    fileprivate func length(in room: CGFloat) -> CGFloat {
        switch self {
        case .fraction(let share): share * room
        case .fixed(let points): points
        }
    }

    /// A length told as this size is.
    fileprivate func like(_ length: CGFloat, in room: CGFloat) -> PantrixPaneSize {
        switch self {
        case .fraction: .fraction(room > 0 ? min(max(length / room, 0), 1) : 0)
        case .fixed: .fixed(length)
        }
    }
}

/// Two panes that share a room, side by side or one above the other, by a share or by a width of the first.
///
/// Where a fold runs through the room between them the panes take its two sides. Given a binding for the first pane's
/// size, a handle between the two resizes it.
///
/// What a pane holds reads the pane's own room as its `pantrixWindow`, with the folds of the window around.
///
/// ```swift
/// PantrixTwoPane(firstSize: $listSize) { OrderList() } second: { OrderDetail() }
/// ```
public struct PantrixTwoPane<First: View, Second: View>: View {
    private var around = Surroundings()
    @Environment(\.pantrixWindow) private var window
    @Environment(\.layoutDirection) private var direction
    @State private var size = CGSize.zero
    @State private var grip = PaneGrip()
    private let orientation: PantrixTwoPaneOrientation
    private let firstSize: PantrixPaneSize
    private let gap: CGFloat?
    private let handleColors: PantrixPaneHandleColors?
    private let tagKey: String?
    private let onFirstSizeChange: ((PantrixPaneSize) -> Void)?
    private let first: First
    private let second: Second

    /// - Parameters:
    ///   - orientation: How the panes stand.
    ///   - firstSize: How much of the room the first pane takes: half unless given.
    ///   - gap: The room between the panes: the layout's gutter unless given.
    ///   - tagKey: The automation key: the panes are `TwoPane_<tagKey>`. Without one they have no tag.
    ///   - first: The first pane.
    ///   - second: The second.
    public init(
        orientation: PantrixTwoPaneOrientation = .sideBySide,
        firstSize: PantrixPaneSize = .fraction(0.5),
        gap: CGFloat? = nil,
        tagKey: String? = nil,
        @ViewBuilder first: () -> First,
        @ViewBuilder second: () -> Second
    ) {
        self.orientation = orientation
        self.firstSize = firstSize
        self.gap = gap
        handleColors = nil
        self.tagKey = tagKey
        onFirstSizeChange = nil
        self.first = first()
        self.second = second()
    }

    /// Makes two panes with a handle between them that resizes the first.
    ///
    /// - Parameters:
    ///   - orientation: How the panes stand.
    ///   - firstSize: How much of the room the first pane takes. It keeps the kind it was given as it is dragged.
    ///   - gap: The room between the panes: the layout's gutter unless given.
    ///   - handleColors: The colours of the handle's bar, each one left out the theme's.
    ///   - tagKey: The automation key: the panes are `TwoPane_<tagKey>` and the handle `TwoPaneHandle_<tagKey>`.
    ///   - first: The first pane.
    ///   - second: The second.
    public init(
        orientation: PantrixTwoPaneOrientation = .sideBySide,
        firstSize: Binding<PantrixPaneSize>,
        gap: CGFloat? = nil,
        handleColors: PantrixPaneHandleColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder first: () -> First,
        @ViewBuilder second: () -> Second
    ) {
        self.orientation = orientation
        self.firstSize = firstSize.wrappedValue
        self.gap = gap
        self.handleColors = handleColors
        self.tagKey = tagKey
        onFirstSizeChange = { firstSize.wrappedValue = $0 }
        self.first = first()
        self.second = second()
    }

    public var body: some View {
        let gap = gap ?? around.theme.layout(for: window).gutter
        let isSideBySide = orientation == .sideBySide
        PantrixFoldsReader { folds in
            let strip = PaneStretch.strip(
                of: folds,
                isSideBySide: isSideBySide,
                length: size.width,
                direction: direction
            )
            let panes = windows(gap: gap, strip: strip)
            TwoPaneLayout(isSideBySide: isSideBySide, firstSize: firstSize, gap: gap, strip: strip) {
                pane(first, window: panes?.first)
                pane(second, window: panes?.second)
                // A fold that parts the room places the panes itself.
                if onFirstSizeChange != nil, strip == nil { handle(gap, isSideBySide) }
            }
            .gripped(by: grip)
        }
        .onGeometryChange(for: CGSize.self, of: \.size) { size = $0 }
        .accessibilityElement(children: .contain)
        .pantrixTestTag(around.tag("TwoPane", tagKey))
    }

    /// What each of the two panes is told is its window, or nil before the room is known.
    private func windows(gap: CGFloat, strip: PaneStretch?) -> (first: PantrixWindow, second: PantrixWindow)? {
        guard size != .zero else { return nil }
        let isSideBySide = orientation == .sideBySide
        let panes = PanePair(length: isSideBySide ? size.width : size.height, first: firstSize, gap: gap, strip: strip)
        func own(_ stretch: PaneStretch) -> PantrixWindow {
            var pane = window
            pane.size =
                isSideBySide
                ? CGSize(width: stretch.length, height: size.height) : CGSize(width: size.width, height: stretch.length)
            return pane
        }
        return (own(panes.first), own(panes.second))
    }

    private func pane(_ content: some View, window own: PantrixWindow?) -> some View {
        ZStack(alignment: .topLeading) { content }
            .frame(
                maxWidth: .infinity,
                maxHeight: orientation == .sideBySide ? nil : .infinity,
                alignment: .topLeading
            )
            .environment(\.pantrixWindow, own ?? window)
    }

    private func handle(_ gap: CGFloat, _ isSideBySide: Bool) -> some View {
        // A pane's handle has one look in a theme: a list's in a list and detail scaffold.
        let style = around.theme.style(PantrixListDetailScaffoldStyle.self)
        let length = isSideBySide ? size.width : size.height
        let room = max(0, length - gap)
        return PaneHandle(
            span: PaneWidth(firstSize.length(in: room), in: length, gap: gap, least: 120, otherLeast: 120),
            room: length,
            growsTowardsEnd: true,
            isStacked: !isSideBySide,
            gap: gap,
            grip: grip,
            name: around.theme.strings.paneSize,
            look: style.handle(handleColors),
            tag: around.tag("TwoPaneHandle", tagKey)
        ) {
            onFirstSizeChange?(firstSize.like($0, in: room))
        }
        .zIndex(1)
    }
}

extension PanePair {
    /// The two panes of a room, the first as long as it is told to be past the gap.
    fileprivate init(length: CGFloat, first: PantrixPaneSize, gap: CGFloat, strip: PaneStretch?) {
        self.init(length: length, first: first.length(in: max(0, length - gap)), gap: gap, strip: strip)
    }
}

private struct TwoPaneLayout: Layout {
    let isSideBySide: Bool
    let firstSize: PantrixPaneSize
    let gap: CGFloat
    let strip: PaneStretch?

    private func panes(_ length: CGFloat) -> PanePair {
        PanePair(length: length, first: firstSize, gap: gap, strip: strip)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let whole = proposal.replacingUnspecifiedDimensions(by: CGSize(width: 0, height: 0))
        let panes = panes(isSideBySide ? whole.width : whole.height)
        func across(_ index: Int, _ stretch: PaneStretch) -> CGFloat {
            let room =
                isSideBySide
                ? ProposedViewSize(width: stretch.length, height: proposal.height)
                : ProposedViewSize(width: proposal.width, height: stretch.length)
            let size = subviews[index].sizeThatFits(room)
            return isSideBySide ? size.height : size.width
        }
        let widest = max(across(0, panes.first), across(1, panes.second))
        return isSideBySide
            ? CGSize(width: whole.width, height: proposal.height.map { max($0, widest) } ?? widest)
            : CGSize(width: proposal.width.map { max($0, widest) } ?? widest, height: whole.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let panes = panes(isSideBySide ? bounds.width : bounds.height)
        func place(_ index: Int, _ stretch: PaneStretch) {
            let origin =
                isSideBySide
                ? CGPoint(x: bounds.minX + stretch.start, y: bounds.minY)
                : CGPoint(x: bounds.minX, y: bounds.minY + stretch.start)
            subviews[index].place(
                at: origin,
                proposal: isSideBySide
                    ? ProposedViewSize(width: stretch.length, height: bounds.height)
                    : ProposedViewSize(width: bounds.width, height: stretch.length)
            )
        }
        place(0, panes.first)
        place(1, panes.second)
        guard subviews.count > 2 else { return }
        subviews[2].place(
            at: isSideBySide
                ? CGPoint(x: bounds.minX + panes.middle, y: bounds.midY)
                : CGPoint(x: bounds.midX, y: bounds.minY + panes.middle),
            anchor: .center,
            proposal: ProposedViewSize(bounds.size)
        )
    }
}
