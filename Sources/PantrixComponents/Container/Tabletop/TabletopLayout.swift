import PantrixFoundation
import SwiftUI

/// Where a `PantrixTabletopLayout`'s controls are while no fold parts its room.
public enum PantrixTabletopControls: CaseIterable, Hashable, Sendable {
    /// Under the content, as tall as they are.
    case below
    /// Over the content, at its bottom: the content takes the whole room, as a video's does.
    case overlay
}

/// How a `PantrixTabletopLayout` lays out its two parts, as the fold of its room has it.
public enum PantrixTabletopArrangement: CaseIterable, Hashable, Sendable {
    /// No fold parts the room.
    case flat
    /// A folding iPhone laid on a table: the content fills the half above the fold, the controls the half below.
    case tabletop
    /// One held like a book: the content before the fold, the controls past it.
    case book
}

/// Content that is looked at and the controls that are touched, laid out for how a folding iPhone is held: on a table
/// the content fills the half above the fold and the controls the half below, where the hands are.
///
/// ```swift
/// PantrixTabletopLayout(flatControls: .overlay) { _ in Video() } controls: { arrangement in
///     Player(isLarge: arrangement == .tabletop)
/// }
/// ```
public struct PantrixTabletopLayout<Content: View, Controls: View>: View {
    private var around = Surroundings()
    @Environment(\.layoutDirection) private var direction
    private let flatControls: PantrixTabletopControls
    private let tagKey: String?
    private let content: (PantrixTabletopArrangement) -> Content
    private let controls: (PantrixTabletopArrangement) -> Controls

    /// - Parameters:
    ///   - flatControls: Where the controls are while no fold parts the room.
    ///   - tagKey: The automation key: the layout is `TabletopLayout_<tagKey>`, and its parts
    ///     `TabletopContent_<tagKey>` and `TabletopControls_<tagKey>`. Without one they have no tag.
    ///   - content: What is looked at, given how the two are laid out.
    ///   - controls: What is touched, given the same.
    public init(
        flatControls: PantrixTabletopControls = .below,
        tagKey: String? = nil,
        @ViewBuilder content: @escaping (_ arrangement: PantrixTabletopArrangement) -> Content,
        @ViewBuilder controls: @escaping (_ arrangement: PantrixTabletopArrangement) -> Controls
    ) {
        self.flatControls = flatControls
        self.tagKey = tagKey
        self.content = content
        self.controls = controls
    }

    public var body: some View {
        PantrixFoldsReader { folds in
            let fold = folds.first(where: \.isSeparating)
            let arrangement: PantrixTabletopArrangement =
                switch fold?.orientation {
                case .horizontal: .tabletop
                case .vertical: .book
                case nil: .flat
                }
            TabletopParts(
                arrangement: arrangement,
                areControlsOver: flatControls == .overlay,
                folds: folds,
                direction: direction
            ) {
                // One view each, whatever is in it.
                ZStack { content(arrangement) }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .scaffoldPane(tag: around.tag("TabletopContent", tagKey), title: nil)
                ZStack { controls(arrangement) }
                    .frame(maxWidth: .infinity, maxHeight: arrangement == .flat ? nil : .infinity)
                    .scaffoldPane(tag: around.tag("TabletopControls", tagKey), title: nil)
                    .zIndex(1)
            }
        }
        .accessibilityElement(children: .contain)
        .pantrixTestTag(around.tag("TabletopLayout", tagKey))
    }
}

private struct TabletopParts: Layout {
    let arrangement: PantrixTabletopArrangement
    let areControlsOver: Bool
    let folds: [PantrixWindowFold]
    let direction: LayoutDirection

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        func place(_ index: Int, _ rect: CGRect) {
            subviews[index].place(at: rect.origin, proposal: ProposedViewSize(rect.size))
        }
        guard arrangement != .flat else {
            let size = subviews[1].sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            let height = min(size.height, bounds.height)
            var content = bounds
            if !areControlsOver { content.size.height -= height }
            place(0, content)
            place(1, CGRect(x: bounds.minX, y: bounds.maxY - height, width: bounds.width, height: height))
            return
        }
        let isSideBySide = arrangement == .book
        let length = isSideBySide ? bounds.width : bounds.height
        let strip = PaneStretch.strip(of: folds, isSideBySide: isSideBySide, length: length, direction: direction)
        let panes = PanePair(length: length, first: length / 2, gap: 0, strip: strip)
        for (index, stretch) in [panes.first, panes.second].enumerated() {
            place(
                index,
                isSideBySide
                    ? CGRect(
                        x: bounds.minX + stretch.start,
                        y: bounds.minY,
                        width: stretch.length,
                        height: bounds.height
                    )
                    : CGRect(
                        x: bounds.minX,
                        y: bounds.minY + stretch.start,
                        width: bounds.width,
                        height: stretch.length
                    )
            )
        }
    }
}
