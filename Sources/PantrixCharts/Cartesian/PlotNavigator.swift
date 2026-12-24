import PantrixComponents
import PantrixFoundation
import SwiftUI
import UIKit

/// The strip all the places of a chart lie on: the first place at its start, which is its right in a language read from
/// the right, and the last at its end. The strip of a chart whose places go down its side goes down too, and is a strip
/// of its frame, from its top.
struct Track: Equatable {
    let left: CGFloat
    let right: CGFloat
    let isRightToLeft: Bool

    var width: CGFloat { right - left }

    init(left: CGFloat, right: CGFloat, isRightToLeft: Bool) {
        (self.left, self.right, self.isRightToLeft) = (left, right, isRightToLeft)
    }

    init(_ geometry: PlotGeometry) {
        if let turn = geometry.turn {
            self.init(left: turn.screen.minY, right: turn.screen.maxY, isRightToLeft: false)
        } else {
            self.init(left: geometry.plot.minX, right: geometry.plot.maxX, isRightToLeft: geometry.isRightToLeft)
        }
    }

    func x(_ share: Double) -> CGFloat { isRightToLeft ? right - share * width : left + share * width }

    /// How far along all the places a point of the strip is.
    func share(_ x: CGFloat) -> Double {
        width <= 0 ? 0 : ((isRightToLeft ? right - x : x - left) / width).clamped(to: 0...1)
    }
}

/// What of the part in view a pointer has hold of on the strip: one of its two ends, or all of it.
enum Grip {
    case start
    case end
    case part

    /// The grip a pointer takes at a share of the strip: an end, where the pointer is no further from it than it
    /// reaches and, inside the part, no further than a third of the part, so that a narrow part can still be taken hold
    /// of by its middle; the part itself anywhere else in it; and nil outside it.
    init?(at share: Double, on part: ClosedRange<Double>, reach: Double) {
        let isInside = part.contains(share)
        let near = isInside ? min(reach, part.share / 3) : reach
        let (toStart, toEnd) = (abs(share - part.lowerBound), abs(share - part.upperBound))
        if toStart <= near, toStart <= toEnd {
            self = .start
        } else if toEnd <= near {
            self = .end
        } else if isInside {
            self = .part
        } else {
            return nil
        }
    }
}

/// A chart's navigator: a strip under the plot, as wide as the plot, that all the chart's places lie on, with each
/// series drawn small along it and the part of the places that is in view marked. The part is dragged along the strip,
/// made wider and narrower by its two ends, and brought to where the strip is pressed. Where the places go down the
/// chart's side, the strip stands beside the plot and goes down with them.
///
/// It is one stop for the keys: the arrows move the part, Home and End take it to the first place and the last. To a
/// screen reader it is the range in view.
struct PlotNavigator: View {
    /// How wide the line of a series is in it.
    private static let hairline: CGFloat = 1
    let chart: ChartParts
    /// The plot as it was laid out.
    let geometry: PlotGeometry
    let pointing: Pointing
    let isRightToLeft: Bool
    @State private var held: Grip?
    @State private var dragged: CGFloat = 0
    @State private var keys = KeysHeld()
    @FocusState private var holdsKeys: Bool
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let state = pointing.state
        let track = Track(geometry)
        let isTurned = geometry.turn != nil
        GeometryReader { proxy in
            SheetView(sheet: sheet(track, proxy.size))
        }
        .contentShape(.rect)
        .onTapGesture { place in
            move(track, from: isTurned ? place.y : place.x, by: 0)
            letGo()
        }
        .gesture(StripPan(isTurned: isTurned, move: { move(track, from: $0, by: $1) }, end: letGo))
        .takesKeys(true, holds: $holdsKeys, keys: $keys) { take(ChartKey($0), isTurned: isTurned) }
        .focusRing(
            keys.isShown,
            shape: theme.shapes.sm,
            color: chart.look.paint.ring,
            width: theme.platform.focusRingWidth
        )
        .accessibilityElement()
        .accessibilityLabel(theme.strings.rangeInView)
        .accessibilityValue(seen)
        .accessibilityAdjustableAction { direction in
            guard direction == .increment || direction == .decrement else { return }
            state.move(steps: direction == .increment ? 1 : -1)
        }
        .pantrixTestTag(chart.look.tag.map { "\($0).Navigator" })
    }

    private var seen: String {
        let (seen, places) = (geometry.seen, chart.reading.places)
        return seen.isEmpty ? "" : theme.strings.range(places[seen.lowerBound], places[seen.upperBound - 1])
    }

    /// What a drag took hold of as it began goes with it: an end, or the part; outside it, the part comes to where the
    /// finger went down first.
    private func move(_ track: Track, from start: CGFloat, by way: CGFloat) {
        let state = pointing.state
        guard track.width > 0, let zoom = pointing.zoom else { return }
        if held == nil {
            let at = track.share(start)
            held = Grip(at: at, on: state.window, reach: 12 / track.width)
            if held == nil {
                state.show(state.window.centered(at: at))
                held = .part
            }
        }
        let along = (track.isRightToLeft ? dragged - way : way - dragged) / track.width
        dragged = way
        guard along != 0 else { return }
        switch held {
        case .start: state.show(state.window.startMoved(by: along, least: zoom.least))
        case .end: state.show(state.window.endMoved(by: along, least: zoom.least))
        case .part, nil: state.show(state.window.moved(by: along))
        }
    }

    private func letGo() {
        held = nil
        dragged = 0
    }

    private func take(_ press: ChartKey, isTurned: Bool) -> Bool {
        let state = pointing.state
        let onwards: Double = isRightToLeft && !isTurned ? -1 : 1
        let step: Double
        switch press.key {
        case isTurned ? .downArrow : .rightArrow: step = onwards * state.window.share / 4
        case isTurned ? .upArrow : .leftArrow: step = -onwards * state.window.share / 4
        case .home: step = -1
        case .end: step = 1
        default: return pointing.zoom(press, at: nil)
        }
        guard state.isZoomed else { return false }
        state.show(state.window.moved(by: step))
        pointing.report.zoomed(step < 0 ? .back : .on)
        return true
    }

    // MARK: What is drawn

    /// Each series as a line through its values over all the places, by the axis the series is read by, from the
    /// strip's foot to its top; and the part in view: a tint over it, a line around it, and a grip on each of its two
    /// ends.
    private func sheet(_ track: Track, _ size: CGSize) -> Sheet {
        let sheet = Sheet(size: size)
        let look = chart.look
        let turn = geometry.turn.map { _ in
            PlotTurn(screen: CGRect(origin: .zero, size: size), isRightToLeft: isRightToLeft)
        }
        let room = turn?.plot.size ?? size
        let hair = look.gridWidth
        let inset: CGFloat = 4
        sheet.framed(turn?.transform ?? .identity) {
            let frame = CGRect(x: track.left, y: 0, width: track.width, height: room.height).insetBy(
                dx: hair / 2,
                dy: hair / 2
            )
            sheet.stroke(
                CGPath(rect: frame, transform: nil),
                look.tint(look.paint.grid),
                width: hair,
                cap: .butt,
                join: .miter
            )
            for run in chart.shown {
                let own = run.series.axis == .second ? geometry.overallSecond ?? geometry.overall : geometry.overall
                let points = run.values.enumerated().map { index, value -> CGPoint? in
                    (value.flatMap { chart.share(of: run.series.key, at: index) ?? $0 }).map { value in
                        CGPoint(
                            x: track.x(geometry.share(at: geometry.xs[index])),
                            y: room.height - inset - own.share(value).clamped(to: 0...1) * (room.height - 2 * inset)
                        )
                    }
                }
                let path = CGMutablePath()
                for stretch in stretches(of: points, connects: false) {
                    let few =
                        stretch.count > Int(track.width * 2)
                        ? PantrixChartDecimation.byColumns(stretch) { $0 } : stretch
                    path.trace(few, .linear)
                }
                sheet.stroke(path, look.tint(look.paint.color(run.place, own: run.series.color)), width: Self.hairline)
            }
            sheet.part(pointing.state.window, track, room.height, look)
        }
        return sheet
    }
}

/// A drag along the strip, by a finger or a pointer. One that goes across it is the page's, which scrolls under it.
struct StripPan: UIGestureRecognizerRepresentable {
    /// Whether the strip goes down the chart's side.
    let isTurned: Bool
    /// Told where on the strip the drag began, and how far along it has come since.
    let move: (_ start: CGFloat, _ way: CGFloat) -> Void
    let end: () -> Void

    @MainActor
    final class Judge: NSObject, UIGestureRecognizerDelegate {
        var isTurned: Bool

        init(isTurned: Bool) { self.isTurned = isTurned }

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return true }
            let speed = pan.velocity(in: pan.view)
            return isTurned ? abs(speed.y) > abs(speed.x) : abs(speed.x) > abs(speed.y)
        }
    }

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Judge { Judge(isTurned: isTurned) }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.maximumNumberOfTouches = 1
        pan.delegate = context.coordinator
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) {
        context.coordinator.isTurned = isTurned
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        guard pan.state == .began || pan.state == .changed else { return end() }
        let (place, way) = (context.converter.localLocation, pan.translation(in: pan.view))
        if isTurned { move(place.y - way.y, way.y) } else { move(place.x - way.x, way.x) }
    }
}

extension Sheet {
    fileprivate func part(_ part: ClosedRange<Double>, _ track: Track, _ height: CGFloat, _ look: ChartLook) {
        let ends = [track.x(part.lowerBound), track.x(part.upperBound)].sorted()
        let ink = look.tint(look.paint.crosshair)
        let hair = look.gridWidth
        let room = CGRect(left: ends[0], top: 0, right: ends[1], bottom: height)
        fill(room, ink.opacity(0.14))
        if room.width > hair {
            stroke(
                CGPath(rect: room.insetBy(dx: hair / 2, dy: hair / 2), transform: nil),
                ink,
                width: hair,
                cap: .butt,
                join: .miter
            )
        }
        for x in ends {
            fill(
                CGRect(about: CGPoint(x: x, y: height / 2), size: CGSize(width: 4, height: min(16, height))),
                radius: 2,
                ink
            )
        }
    }
}
