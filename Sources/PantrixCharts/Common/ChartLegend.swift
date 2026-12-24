import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A chart's legend: where the names of its series stand, each beside a sample of how the series is drawn.
///
/// A chart of one series has no legend: what the one line is belongs in the words around the chart. `always` gives it
/// one all the same.
///
/// An entry is a switch for its series. Pressed, it takes the series out of the chart, and the chart is drawn for the
/// series that are left; pressed again, it brings the series back. The entry stays, drawn faint, so that what was taken
/// out can be brought back. A screen reader hears each entry as a switch, with the series' name and whether it is on.
public struct PantrixChartLegend: Hashable, Sendable {
    /// Which side of the chart the legend stands on. Above and under it the entries stand in a row, on as many lines as
    /// they need; beside it they stand under each other.
    public var position: PantrixChartLegendPosition
    /// Where in the room it has the legend stands: along the chart's width above and under it, and from the chart's top
    /// beside it.
    public var alignment: PantrixChartLegendAlignment
    /// Whether pressing an entry takes its series out of the chart and brings it back.
    public var toggles: Bool
    /// Whether a chart of one series has a legend too.
    public var always: Bool

    /// - Parameters:
    ///   - position: Which side of the chart the legend stands on.
    ///   - alignment: Where in the room it has the legend stands.
    ///   - toggles: Whether pressing an entry takes its series out of the chart and brings it back.
    ///   - always: Whether a chart of one series has a legend too.
    public init(
        position: PantrixChartLegendPosition = .bottom,
        alignment: PantrixChartLegendAlignment = .center,
        toggles: Bool = true,
        always: Bool = false
    ) {
        self.position = position
        self.alignment = alignment
        self.toggles = toggles
        self.always = always
    }

    /// Whether it stands beside the chart, and not above or under it.
    var isBeside: Bool { position == .start || position == .end }
    /// Whether a reader comes to it before the chart.
    var leads: Bool { position == .top || position == .start }
}

/// Which side of a chart its legend stands on.
public enum PantrixChartLegendPosition: Hashable, Sendable, CaseIterable {
    /// Over the chart.
    case top
    /// Under the chart: where a legend stands unless told.
    case bottom
    /// Where lines start: the left of the chart, and the right in a language read from the right.
    case start
    /// Where lines end.
    case end
}

/// Where a legend stands in the room it has along its side of the chart.
public enum PantrixChartLegendAlignment: Hashable, Sendable, CaseIterable {
    /// At the start of its side: the left, and the right in a language read from the right.
    case start
    /// In the middle of its side: where it stands unless told.
    case center
    /// At the end of its side.
    case end
}

/// A series as its legend shows it.
struct LegendEntry {
    let key: String
    let name: String
    let color: Color
    var swatch: Swatch
    /// Whether it is in the chart, or has been taken out of it.
    let isShown: Bool

    /// The sample and its colour: faint, and of one colour, where its series is taken out of the chart.
    func sample(_ paint: ChartPaint) -> (Swatch, Color) {
        guard !isShown else { return (swatch, color) }
        var faint = swatch
        faint.split = nil
        return (faint, paint.disabled)
    }
}

/// The legend's entries: in a row that takes as many lines as it needs where the legend stands above or under the
/// chart, and under each other where it stands beside it.
struct LegendView: View {
    let entries: [LegendEntry]
    let legend: PantrixChartLegend
    let look: ChartLook
    let toggle: (String) -> Void

    var body: some View {
        let gap = look.style.legendItemGap ?? 0
        if legend.isBeside {
            VStack(alignment: .leading, spacing: gap / 2) { list }
        } else {
            let along: HorizontalAlignment =
                switch legend.alignment {
                case .start: .leading
                case .center: .center
                case .end: .trailing
                }
            FlowLayout(spacing: gap, lineSpacing: gap / 2, alignment: along) { list }
                .frame(maxWidth: .infinity, alignment: Alignment(horizontal: along, vertical: .center))
        }
    }

    private var list: some View {
        ForEach(entries, id: \.key) { LegendEntryView(entry: $0, toggles: legend.toggles, look: look, toggle: toggle) }
    }
}

private struct LegendEntryView: View {
    let entry: LegendEntry
    let toggles: Bool
    let look: ChartLook
    let toggle: (String) -> Void
    @Environment(\.pantrixTheme) private var theme

    /// The room at the sides of an entry, between its edge and what it holds: where its press is drawn.
    private static let inset: CGFloat = 4

    var body: some View {
        let ink = entry.isShown ? look.paint.label : look.paint.disabled
        let (swatch, color) = entry.sample(look.paint)
        let content = HStack(spacing: look.style.swatchGap ?? 0) {
            SwatchView(swatch: swatch, color: color, look: look, ground: look.paint.ground)
            PantrixText(entry.name, style: theme.typography.footnote, color: ink, maxLines: 1, role: .label)
        }
        .padding(Self.inset)
        let tag = look.tag.map { "\($0).Legend_\(entry.key)" }
        if toggles {
            Button {
                toggle(entry.key)
            } label: {
                content
            }
            .buttonStyle(
                PressStyle { label, state in
                    label
                        .background { PressCover(state: state, ink: ink, shape: theme.shapes.sm) }
                        // It takes no more of the chart's room than it looks, and a finger is given more to hit.
                        .pressReach(
                            min: theme.platform.minTouchTarget,
                            beyond: CGSize(
                                width: (look.style.legendItemGap ?? 0) / 2,
                                height: theme.platform.minTouchTarget
                            )
                        )
                        .focusRing(
                            state.isFocused,
                            shape: theme.shapes.sm,
                            color: look.paint.ring,
                            width: theme.platform.focusRingWidth
                        )
                }
            )
            .accessibilityRepresentation {
                Toggle(entry.name, isOn: Binding(get: { entry.isShown }, set: { _ in toggle(entry.key) }))
            }
            .pantrixTestTag(tag)
        } else {
            content.accessibilityElement(children: .combine).pantrixTestTag(tag)
        }
    }
}
