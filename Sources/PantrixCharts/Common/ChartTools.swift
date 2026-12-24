import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Reports what a reader does to a chart: a press on a value, and a press on a legend's entry, each by the key of what
/// was pressed and nothing of the values; and a press of a key or of a button that looks closer at the chart, further
/// off, or along it.
@MainActor
struct ChartReport {
    /// Which way a key or a button changed the part in view.
    enum Move: String {
        case closer = "in"
        case further = "out"
        case all
        case back
        case on
    }

    let around: Surroundings
    /// The name the chart is reported under, and what a key is the key of: a series of a chart with axes, a slice of a
    /// pie.
    var component = "Chart"
    var what = "series"
    let tag: String?

    func selected(_ key: String) { around.track(component, "select", tag: tag, props: [what: key]) }

    func toggled(_ key: String, isShown: Bool) {
        around.track(component, "toggle", tag: tag, props: [what: key, "shown": "\(isShown)"])
    }

    /// The chart was taken out as a file of a kind, told by the file's ending.
    func exported(_ format: String) { around.track(component, "export", tag: tag, props: ["format": format]) }

    func zoomed(_ move: Move) { around.track(component, "zoom", tag: tag, props: ["to": move.rawValue]) }
}

/// A button of a chart's own, small beside the plot. One that cannot be used is faint and does nothing, and stays where
/// the keys find it.
///
/// One that stands alone is pressed in all the room a finger needs. In a row it is pressed down to there, and across
/// half the way to the next one: six of them as wide as a finger needs would not fit over a small chart.
struct ToolButton: View {
    let icon: PantrixVector
    let name: String
    let look: ChartLook
    let tag: String?
    var isEnabled = true
    /// How far its picture is turned, in degrees.
    var turn: Double = 0
    var isInARow = true
    let action: () -> Void
    @Environment(\.pantrixTheme) private var theme

    /// How large the button is, its picture, and the room between two of them.
    static let size: CGFloat = 28
    private static let picture: CGFloat = 18
    static let gap: CGFloat = 4

    var body: some View {
        let ink = isEnabled ? look.paint.label : look.paint.disabled
        Button(action: action) {
            PantrixIcon(icon, size: Self.picture, tint: ink)
                .turned(by: turn)
                .frame(width: Self.size, height: Self.size)
        }
        .buttonStyle(
            PressStyle { label, state in
                label
                    .background { PressCover(state: state, ink: ink, shape: theme.shapes.sm) }
                    .pressReach(
                        min: theme.platform.minTouchTarget,
                        beyond: CGSize(width: isInARow ? Self.gap / 2 : Self.size / 2, height: Self.size / 2),
                        isChecked: !isInARow
                    )
                    .focusRing(
                        state.isFocused,
                        shape: theme.shapes.sm,
                        color: look.paint.ring,
                        width: theme.platform.focusRingWidth,
                        inset: true
                    )
            }
        )
        .disabled(!isEnabled)
        .accessibilityLabel(name)
        .pantrixTestTag(tag)
    }
}

/// The buttons that look closer at a chart and move along it, for whoever has no trackpad and no two fingers, or would
/// rather not drag: back and on along the places, a quarter of what is in view a press; further off and closer, by a
/// half; and all the places again. Where the places go down the chart's side, back is up and on is down.
struct ZoomButtons: View {
    let zoom: PantrixChartZoom
    let state: PantrixChartState
    let report: ChartReport
    let look: ChartLook
    var isTurned = false
    /// Whether the values up the chart's side are looked at closer as well, as a scatter chart's are.
    var goesUpToo = false
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let (strings, part) = (theme.strings, state.window)
        HStack(spacing: ToolButton.gap) {
            button(
                isTurned ? .chevronDown : .chevronBack,
                strings.scrollBack,
                .back,
                part.lowerBound > 0,
                turn: isTurned ? 180 : 0
            ) {
                state.move(steps: -1)
            }
            button(isTurned ? .chevronDown : .chevronForward, strings.scrollForward, .on, part.upperBound < 1) {
                state.move(steps: 1)
            }
            button(.zoomOut, strings.zoomOut, .further, state.isZoomed) { look(closer: 1 / PantrixChartState.zoomStep) }
            button(.zoomIn, strings.zoomIn, .closer, part.share > zoom.least + 1e-4) {
                look(closer: PantrixChartState.zoomStep)
            }
            button(.refresh, strings.resetZoom, .all, state.isZoomed) { state.resetZoom() }
        }
        .accessibilityElement(children: .contain)
        .pantrixTestTag(look.tag.map { "\($0).Zoom" })
    }

    private func look(closer: Double) {
        state.zoom(zoom, by: closer)
        if goesUpToo { state.zoomValues(zoom, by: closer) }
    }

    private func button(
        _ icon: PantrixVector,
        _ name: String,
        _ move: ChartReport.Move,
        _ isEnabled: Bool,
        turn: Double = 0,
        _ action: @escaping () -> Void
    ) -> some View {
        ToolButton(
            icon: icon,
            name: name,
            look: look,
            tag: look.tag.map { "\($0).Zoom_\(move.rawValue)" },
            isEnabled: isEnabled,
            turn: turn
        ) {
            action()
            report.zoomed(move)
        }
    }
}
