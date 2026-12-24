import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A chart's tooltip: the values at the place that is pointed at, on a small card beside it.
///
/// It comes up under a pointer, where a finger touches the chart or is drawn along it, and at the place the arrow keys
/// have gone to. It goes when the pointer leaves, at a second touch on the place, and at Escape. It stands inside the
/// chart, beside the place and on the side that has room for it. In a chart too narrow to have room on either side it
/// stands over the place, at the end of the plot that the place's values are not at. It takes no press: what is under
/// it is pressed as if it were not there.
///
/// A tooltip that pins stays where a place is pressed: a press on another place moves it there, and a close at its
/// head, Escape and a second touch on the place close it. A place the screen sets as the chart state's `selection`, or
/// the keys go to, is held the same way.
///
/// Nil in its place shows none. The place pointed at is still marked, and still told to the chart's state.
public struct PantrixChartTooltip {
    /// Whether the tooltip is of the place, with the value every series has there, or of the one series nearest the
    /// pointer. Together is how a chart is read at a place, and under a finger it asks for no aim; apart suits a chart
    /// whose series are read each on its own.
    public let shared: Bool
    /// Whether the place is marked across the chart: by a line through it, and in a chart with bars by a shade over its
    /// band.
    public let crosshair: Bool
    /// How a value is written in the tooltip and to a screen reader, where that is not how the axis writes it. Left
    /// out, the axis' `format` writes them, and the theme's language where the axis has none.
    public let format: ((Double) -> String)?
    /// Whether a press holds the tooltip open, with a close at its head, until the reader closes it or presses another
    /// place.
    public let pin: Bool
    /// The card's own content, in the place of the heading and the rows.
    let content: (([PantrixChartPoint]) -> AnyView)?

    /// - Parameters:
    ///   - shared: Whether the tooltip is of the place, with the value every series has there, or of the one series
    ///     nearest the pointer.
    ///   - crosshair: Whether the place is marked across the chart.
    ///   - format: How a value is written in the tooltip and to a screen reader, or nil for the axis' way.
    ///   - pin: Whether a press holds the tooltip open until the reader closes it.
    ///   - content: The card's own content, in the place of the heading and the rows: given the values at the place,
    ///     the one pointed at where the series are told apart. The card around it stays the chart's. Written with its
    ///     name, `PantrixChartTooltip(content: { … })`: a closure alone after the call is `format`.
    public init<Content: View>(
        shared: Bool = true,
        crosshair: Bool = true,
        format: ((Double) -> String)? = nil,
        pin: Bool = false,
        @ViewBuilder content: @escaping (_ points: [PantrixChartPoint]) -> Content = emptySlot
    ) {
        self.shared = shared
        self.crosshair = crosshair
        self.format = format
        self.pin = pin
        self.content = Content.self == EmptyView.self ? nil : { AnyView(content($0)) }
    }
}

/// The card: the place as its heading, where it has one, and under it a row for each value, with the sample of its
/// series, the series' name and the value. One thing to a screen reader, which hears the place and its values together.
/// A card held open by a press has a close at its head.
///
/// The card is no taller than the chart gives it room for. Where its rows do not all fit, it shows as many as do and
/// says under them how many it leaves out.
struct TooltipCard: View {
    let heading: String?
    let points: [PantrixChartPoint]
    let swatches: [Swatch]
    var content: (([PantrixChartPoint]) -> AnyView)?
    let look: ChartLook
    /// How much room the chart gives it.
    let room: CGSize
    var close: (() -> Void)?
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let style = look.style
        PantrixSurface(
            color: look.paint.tooltipContainer,
            shape: theme.shape(style.tooltipShape ?? .medium),
            border: look.paint.tooltipBorder,
            elevation: style.tooltipElevation ?? 0
        ) {
            HStack(alignment: .top, spacing: 0) {
                VStack(alignment: .leading, spacing: gap) {
                    if let content { content(points) } else { lines }
                }
                .padding(.horizontal, style.tooltipHorizontalPadding)
                .padding(.vertical, style.tooltipVerticalPadding)
                if let close { closeButton(close) }
            }
        }
        // As wide as its widest line, and no wider than the chart.
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: close == nil ? .combine : .contain)
        .allowsHitTesting(close != nil)
        .pantrixTestTag(look.tag.map { "\($0).Tooltip" })
    }

    private var gap: CGFloat { (look.style.tooltipVerticalPadding ?? 0) / 2 }

    @ViewBuilder
    private var lines: some View {
        let type = theme.typography.footnote
        let shown = fitting
        if let heading {
            var medium = type
            let _ = medium.weight = .medium
            PantrixText(heading, style: medium, color: look.paint.tooltipText, maxLines: 1)
        }
        ForEach(points.indices.prefix(shown), id: \.self) { index in
            TooltipRow(point: points[index], swatch: swatches[index], look: look)
        }
        if shown < points.count {
            PantrixText(
                theme.strings.more(points.count - shown),
                style: type,
                color: look.paint.tooltipLabel,
                maxLines: 1
            )
        }
    }

    /// How many rows the card has room for: all of them where they fit, and otherwise as many as fit with one more line
    /// under them. One at the least, where there is one.
    private var fitting: Int {
        let line = theme.typography.footnote.resolved(for: typeSize).lineHeight.rounded(.up)
        let row = max(line, Swatch.height) + gap
        let tall = heading == nil ? -gap : line
        let room = room.height - 2 * (look.style.tooltipVerticalPadding ?? 0)
        guard points.count > 0, tall + CGFloat(points.count) * row > room else { return points.count }
        return Int((room - tall) / row - 1).clamped(to: 1...points.count)
    }

    private func closeButton(_ close: @escaping () -> Void) -> some View {
        PantrixIconButton(
            .close,
            accessibilityLabel: theme.strings.close,
            size: .extraSmall,
            colors: PantrixButtonColors(container: .clear, content: look.paint.tooltipLabel),
            action: close
        )
        .unreported()
        .pantrixTestTag(look.tag.map { "\($0).Tooltip.Close" })
    }
}

/// A row of the card: the sample of the value's series, the series' name and the value, at its end.
private struct TooltipRow: View {
    let point: PantrixChartPoint
    let swatch: Swatch
    let look: ChartLook
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let style = look.style
        let type = theme.typography.footnote
        var strong = type
        strong.weight = .semibold
        return HStack(spacing: style.swatchGap ?? 0) {
            SwatchView(swatch: swatch, color: point.color, look: look, ground: look.paint.tooltipContainer)
            NameAndValue(gap: (style.tooltipHorizontalPadding ?? 0) + (style.swatchGap ?? 0)) {
                PantrixText(point.name, style: type, color: look.paint.tooltipLabel, maxLines: 1)
                PantrixText(point.text, style: strong, color: look.paint.tooltipText, maxLines: 1)
            }
        }
    }
}

/// A name and a value on one line, the value at the end. Where the two do not fit, the name has what the value leaves,
/// and never less than two fifths of the line unless it is shorter than that itself: past that it is the value that is
/// cut.
private struct NameAndValue: Layout {
    let gap: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let ideal = sizes.map(\.width).reduce(gap, +)
        return CGSize(width: min(max(proposal.width ?? ideal, 0), .infinity), height: sizes.map(\.height).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let (name, value) = (subviews[0], subviews[1])
        let wants = name.sizeThatFits(.unspecified).width
        let keeps = min(wants, bounds.width * 0.4)
        let said = value.sizeThatFits(ProposedViewSize(width: max(bounds.width - keeps - gap, 0), height: nil))
        name.place(
            at: CGPoint(x: bounds.minX, y: bounds.midY),
            anchor: .leading,
            proposal: ProposedViewSize(width: max(bounds.width - said.width - gap, 0), height: nil)
        )
        value.place(at: CGPoint(x: bounds.maxX, y: bounds.midY), anchor: .trailing, proposal: ProposedViewSize(said))
    }
}

/// Stands a tooltip in a chart's box, where a rule says a card of its size goes.
struct TooltipPlace: Layout {
    /// A layout is asked on the main actor alone, where the chart lives that the rule reads.
    nonisolated(unsafe) let corner: (CGSize) -> CGPoint

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions(by: .zero)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let card = subviews.first else { return }
        let ideal = card.sizeThatFits(.unspecified)
        let size = card.sizeThatFits(ProposedViewSize(width: min(ideal.width, bounds.width), height: nil))
        let corner = corner(size)
        card.place(
            at: CGPoint(x: bounds.minX + corner.x, y: bounds.minY + corner.y),
            proposal: ProposedViewSize(size)
        )
    }
}
