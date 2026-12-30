import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What stands about a chart that is pointed at part by part.
struct MarksFrame {
    /// Where what stands at the chart's side stands, and what it is: the names of its parts, or the scale its colours
    /// are read by.
    var legend: PantrixChartLegend?
    var side: AnyView?
    /// What stands under the chart in its file, as wide as the chart.
    var under: ((_ width: CGFloat) -> Sheet?)?
    var export: PantrixChartExport?
    /// What the chart shows while it has nothing to show, in the place of the theme's words for it.
    var empty: (() -> AnyView)?
    /// What stands in the chart's hole.
    var center: (() -> AnyView)?
    /// How tall the chart is where nothing says, for one that is not as tall as its style's `height`.
    var height: ChartHeight?
    /// What the plot is laid out with: what stands at the ends of a funnel's stages.
    var around: ((AnyView) -> AnyView)?
}

/// Where a chart was last laid out: what a file of it is made of.
@MainActor
final class MarksHolder {
    var marks: (any Marks)?
    var size = CGSize.zero
}

/// A chart that is pointed at part by part: its legend, its buttons, what it draws, the boxes a screen reader finds its
/// parts by, and the tooltip of the one that is pointed at.
struct MarksChart: View {
    let look: ChartLook
    /// What a screen reader is told the chart is.
    let label: String
    let pointing: Pointing
    let writing: Writing
    let frame: MarksFrame
    /// The values the chart shows, and what they are told apart by, for the way from one to the next.
    var runs: ValuesInMotion.Runs = [:]
    var places: [AnyHashable] = []
    /// Lays the chart out in a box of a size.
    let lay: (_ size: CGSize) -> any Marks
    @State private var holder = MarksHolder()
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let report = pointing.report
        ChartFrame(style: look.style, legend: frame.side == nil ? nil : frame.legend, height: frame.height) {
            if frame.legend?.leads == true { frame.side?.chartSlot(.legend) }
            if pointing.zoom?.buttons == true || frame.export != nil {
                HStack(spacing: ToolButton.gap) {
                    if let zoom = pointing.zoom, zoom.buttons {
                        ZoomButtons(
                            zoom: zoom,
                            state: pointing.state,
                            report: report,
                            look: look,
                            goesUpToo: pointing.zoomsValues
                        )
                    }
                    if let export = frame.export {
                        ExportButton(
                            export: export,
                            look: look,
                            report: report,
                            isInARow: pointing.zoom?.buttons == true,
                            picture: picture
                        )
                    }
                }
                .chartSlot(.tools)
            }
            let plot = MarksPlot(
                look: look,
                label: label,
                pointing: pointing,
                writing: writing,
                frame: frame,
                runs: runs,
                places: places,
                holder: holder,
                lay: lay
            )
            if let around = frame.around { around(AnyView(plot)).chartSlot(.plot) } else { plot.chartSlot(.plot) }
            if frame.legend?.leads == false { frame.side?.chartSlot(.legend) }
        }
        .accessibilityElement(children: .contain)
        .checkContrast(report.component) { look.pairs }
        .pantrixTestTag(look.tag)
    }

    private func picture() -> ChartPicture? {
        guard let marks = holder.marks else { return nil }
        let plot = Sheet(size: holder.size)
        marks.draw(on: plot, MarksMoment(), pointed: nil)
        if marks.isEmpty {
            plot.writeNoData(writing.words(theme.strings.noData), about: marks.center, look.tint(look.paint.label))
        }
        return ChartPicture(plot: plot, under: frame.under?(holder.size.width))
    }
}

/// What a chart draws, one stop for the keys and to a screen reader the chart's description.
struct MarksPlot: View {
    let look: ChartLook
    let label: String
    /// What it is tagged by, after the chart's own tag.
    var part = "Plot"
    let pointing: Pointing
    let writing: Writing
    let frame: MarksFrame
    var runs: ValuesInMotion.Runs = [:]
    var places: [AnyHashable] = []
    let holder: MarksHolder
    let lay: (CGSize) -> any Marks
    @State private var motion = ValuesInMotion()
    @State private var hand: MarksHand?
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.layoutDirection) private var direction

    var body: some View {
        let hand = hand ?? MarksHand(pointing)
        GeometryReader { proxy in
            let size = proxy.size
            let marks = lay(size)
            let _ = (hand.marks, hand.pointing, holder.marks, holder.size) = (marks, pointing, marks, size)
            ZStack(alignment: .topLeading) {
                drawing(marks, size, hand)
                if let center = frame.center, let hole = marks.hole, !marks.isEmpty {
                    center()
                        .environment(\.layoutDirection, direction)
                        .frame(width: hole.width, height: hole.height)
                        .offset(x: hole.minX, y: hole.minY)
                }
                stops(marks)
                if let tooltip = pointing.tooltip {
                    MarksTooltip(marks: marks, size: size, state: pointing.state, tooltip: tooltip)
                }
            }
            // The chart is laid out by itself whichever way lines go, and stands on the screen as it was laid out.
            .environment(\.layoutDirection, .leftToRight)
        }
        .onAppear { if self.hand == nil { self.hand = hand } }
    }

    private func drawing(_ marks: any Marks, _ size: CGSize, _ hand: MarksHand) -> some View {
        let strings = theme.strings
        let noData = marks.isEmpty && frame.empty == nil ? strings.noData : nil
        return InMotion(motion: motion, runs: runs, places: places) { shown in
            MarksCanvas(
                marks: marks,
                size: size,
                moment: MarksMoment(shown: shown, motion: motion),
                noData: noData.map { writing.words($0) },
                state: pointing.state
            )
        }
        .modifier(
            ChartTouch(
                hand: hand,
                look: look,
                part: part,
                hasKeys: marks.hasKeys,
                label: [label, noData].compactMap(\.self).joined(separator: strings.sentenceSeparator),
                seen: marks.viewport?.said,
                isRightToLeft: direction == .rightToLeft
            )
        )
        .overlay(alignment: .topLeading) {
            if marks.isEmpty, let empty = frame.empty {
                empty()
                    .environment(\.layoutDirection, direction)
                    .position(marks.center)
                    .pantrixTestTag(look.tag.map { "\($0).Empty" })
            }
        }
    }

    /// The boxes a screen reader finds the chart's parts by. A chart of more parts than it could stop at has none.
    @ViewBuilder
    private func stops(_ marks: any Marks) -> some View {
        let stops = marks.stops
        if stops.count <= mostStops {
            ForEach(stops) { stop in
                Color.clear
                    .frame(width: stop.box.width, height: stop.box.height)
                    .accessibilityElement()
                    .accessibilityLabel(stop.said)
                    .accessibilityAddTraits(stop.isSelected ? .isSelected : [])
                    .modifier(Pressed(action: press(stop, marks)))
                    .pantrixTestTag(look.tag.map { "\($0).\(stop.id)" })
                    .offset(x: stop.box.minX, y: stop.box.minY)
                    .allowsHitTesting(false)
            }
        }
    }

    private func press(_ stop: MarkStop, _ marks: any Marks) -> (() -> Void)? {
        guard let onSelect = pointing.onSelect, let point = marks.point(of: stop.selection, near: nil) else {
            return nil
        }
        return {
            pointing.state.selection = stop.selection
            onSelect(point)
            pointing.report.selected(marks.reported(point, stop.selection))
        }
    }
}

/// What a chart draws at a moment. It alone reads the part that is pointed at.
private struct MarksCanvas: View {
    let marks: any Marks
    let size: CGSize
    let moment: MarksMoment
    let noData: Words?
    let state: PantrixChartState

    var body: some View {
        let sheet = Sheet(size: size)
        marks.draw(on: sheet, moment, pointed: state.selection)
        if let noData { sheet.writeNoData(noData, about: marks.center, marks.look.tint(marks.look.paint.label)) }
        return SheetView(sheet: sheet)
    }
}

/// The tooltip of the part that is pointed at, while one is.
private struct MarksTooltip: View {
    let marks: any Marks
    let size: CGSize
    let state: PantrixChartState
    let tooltip: PantrixChartTooltip
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        if let selection = state.selection, let card = marks.card(of: selection) {
            TooltipPlace(corner: { marks.corner(of: $0, by: selection) }) {
                TooltipCard(
                    heading: card.heading,
                    points: card.points,
                    swatches: card.swatches,
                    content: tooltip.content,
                    look: marks.look,
                    room: size,
                    close: state.holds(pin: tooltip.pin) ? { state.selection = nil } : nil
                )
                .environment(\.layoutDirection, theme.locale.layoutDirection)
            }
        }
    }
}
