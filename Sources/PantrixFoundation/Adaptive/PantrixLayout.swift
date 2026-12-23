import SwiftUI

/// A page's grid at one width: its margins, its columns and what stands between them.
public struct PantrixLayout: Hashable, Sendable {
    /// What stands between the page's content and the window's sides.
    public var margin: CGFloat
    /// What stands between two columns.
    public var gutter: CGFloat
    /// How many columns the grid has.
    public var columns: Int
    /// The widest the page's content is, or nil for as wide as the window: a line of text that runs across a large
    /// screen is hard to read.
    public var maxContentWidth: CGFloat?

    /// - Parameters:
    ///   - margin: What stands between the page's content and the window's sides.
    ///   - gutter: What stands between two columns.
    ///   - columns: How many columns the grid has.
    ///   - maxContentWidth: The widest the page's content is, or nil for as wide as the window.
    public init(margin: CGFloat, gutter: CGFloat, columns: Int = 4, maxContentWidth: CGFloat? = nil) {
        precondition(columns >= 1, "A grid has one column or more: \(columns)")
        self.margin = margin
        self.gutter = gutter
        self.columns = columns
        self.maxContentWidth = maxContentWidth
    }

    /// The grid with its margin and its gutter multiplied, as the density multiplies them.
    ///
    /// - Parameter factor: What they are multiplied by.
    public func scaled(by factor: CGFloat) -> PantrixLayout {
        var scaled = self
        scaled.margin *= factor
        scaled.gutter *= factor
        return scaled
    }

    /// How wide a part is that spans some of the columns.
    ///
    /// - Parameters:
    ///   - available: The room all the columns share.
    ///   - span: How many of them the part spans.
    public func spanWidth(available: CGFloat, span: Int) -> CGFloat {
        precondition((1...columns).contains(span), "A part spans 1 to \(columns) columns: \(span)")
        let column = max(0, (available - gutter * CGFloat(columns - 1)) / CGFloat(columns))
        return column * CGFloat(span) + gutter * CGFloat(span - 1)
    }
}

/// The page's grid at each width of a window.
public struct PantrixLayouts: Hashable, Sendable {
    /// The grid of a narrow window.
    public var compact: PantrixLayout
    /// The grid of a medium one.
    public var medium: PantrixLayout
    /// The grid of an expanded one.
    public var expanded: PantrixLayout
    /// The grid of a large one.
    public var large: PantrixLayout
    /// The grid of an extra large one.
    public var extraLarge: PantrixLayout

    /// Makes the grids of `compact`, `medium`, `expanded`, `large` and `extraLarge` windows: Pantrix's own but for the
    /// ones that are given, the last one `large`'s.
    public init(
        compact: PantrixLayout = PantrixLayout(margin: 16, gutter: 16, columns: 4),
        medium: PantrixLayout = PantrixLayout(margin: 24, gutter: 16, columns: 8),
        expanded: PantrixLayout = PantrixLayout(margin: 24, gutter: 24, columns: 12),
        large: PantrixLayout = PantrixLayout(margin: 32, gutter: 24, columns: 12, maxContentWidth: 1040),
        extraLarge: PantrixLayout? = nil
    ) {
        self.compact = compact
        self.medium = medium
        self.expanded = expanded
        self.large = large
        self.extraLarge = extraLarge ?? large
    }

    /// The grid of a width.
    ///
    /// - Parameter widthClass: How wide the window is.
    public func forWidth(_ widthClass: PantrixWindowWidthClass) -> PantrixLayout {
        switch widthClass {
        case .compact: compact
        case .medium: medium
        case .expanded: expanded
        case .large: large
        case .extraLarge: extraLarge
        }
    }

    /// The grids with their margins and gutters multiplied, as the density multiplies them.
    ///
    /// - Parameter factor: What they are multiplied by.
    public func scaled(by factor: CGFloat) -> PantrixLayouts {
        PantrixLayouts(
            compact: compact.scaled(by: factor),
            medium: medium.scaled(by: factor),
            expanded: expanded.scaled(by: factor),
            large: large.scaled(by: factor),
            extraLarge: extraLarge.scaled(by: factor)
        )
    }
}

extension View {
    /// Keeps a page's content as narrow as the theme's grid has it in a wide window, and gives the rest of the room to
    /// its side.
    ///
    /// - Parameter alignment: Where the content stands in the room.
    public func maxContentWidth(alignment: HorizontalAlignment = .leading) -> some View {
        modifier(MaxContentWidth(alignment: Alignment(horizontal: alignment, vertical: .center)))
    }
}

private struct MaxContentWidth: ViewModifier {
    let alignment: Alignment
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    func body(content: Content) -> some View {
        // One view whether the window has a widest or not: one in a branch of its own would begin anew, and forget all
        // it remembers, as an iPad is turned.
        let widest = theme.layout(for: window).maxContentWidth
        content.frame(maxWidth: widest, alignment: alignment)
            .frame(maxWidth: widest == nil ? nil : .infinity, alignment: alignment)
    }
}
