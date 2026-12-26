import PantrixFoundation
import SwiftUI
import UIKit

/// How far the parts of a view that stand side by side are scrolled sideways: one number for everything that moves
/// together, the lines of a code block, the header and the rows of a table.
///
/// Such a view does not stand in a `ScrollView` of its own, because not all of it moves: a table's pinned columns and a
/// code block's line numbers stay, and the rest passes under them. The number is read where a part is placed and
/// nowhere else, so that a drag moves the parts and builds none of them again.
@MainActor
@Observable
final class SidewaysScroll {
    /// How far the parts are from their start: nought at rest, `range` at their end.
    private(set) var offset: CGFloat = 0
    /// How far they can go.
    private(set) var range: CGFloat = 0
    /// How wide the window is that they scroll in.
    private(set) var window: CGFloat = 0
    /// Whether they are on the move.
    var isMoving = false

    @ObservationIgnored private var glide: Glide?

    /// Moves the parts, no further than their two ends, and gives how far they went.
    @discardableResult
    func move(by delta: CGFloat) -> CGFloat {
        let to = min(max(0, offset + delta), range)
        let moved = to - offset
        if moved != 0 { offset = to }
        return moved
    }

    /// Takes the range and the window of parts that were laid out anew, and brings them back inside.
    func limit(to range: CGFloat, window: CGFloat) {
        if self.range != range { self.range = max(0, range) }
        if self.window != window { self.window = window }
        if offset > self.range { offset = self.range }
    }

    /// Brings what lies between two places of the parts into the window, no further than it has to go.
    ///
    /// - Parameters:
    ///   - span: The two places, from the parts' start.
    ///   - animated: Whether the parts glide there.
    func reveal(_ span: ClosedRange<CGFloat>, animated: Bool = false) {
        halt()
        let way = Self.way(to: span, from: offset, window: window)
        if animated { _ = step(by: way) } else { move(by: way) }
    }

    /// How far the parts have to go for a span of them to be in the window: nothing where it is, else the shorter way,
    /// and of a span wider than the window as far as its start.
    nonisolated static func way(to span: ClosedRange<CGFloat>, from offset: CGFloat, window: CGFloat) -> CGFloat {
        if span.lowerBound < offset { return span.lowerBound - offset }
        guard span.upperBound > offset + window else { return 0 }
        return min(span.upperBound - window, span.lowerBound) - offset
    }

    /// Stops the parts where they are.
    func halt() {
        glide?.stop()
        glide = nil
        left = 0
        if isMoving { isMoving = false }
    }

    /// Lets the parts run on after a finger that threw them, as fast as it left them and slowing as iOS's own lists do.
    func fling(at speed: CGFloat) {
        halt()
        guard abs(speed) > 20 else { return }
        isMoving = true
        // How much of its speed what was thrown has left after a thousandth of a second.
        let kept = UIScrollView.DecelerationRate.normal.rawValue
        glide = Glide { [weak self] time, step in
            let now = speed * pow(kept, time * 1000)
            guard let self, abs(now) > 10, self.move(by: now * step) != 0 else { return false }
            return true
        } done: { [weak self] in
            self?.halt()
        }
    }

    /// Glides the parts by a step. One that comes while another is on its way adds to what that has left to go, so that
    /// a key that is held or pressed fast goes as far as it was pressed for.
    func step(by delta: CGFloat) -> Bool {
        guard delta > 0 ? offset < range : offset > 0 else { return false }
        let whole = delta + (left * delta > 0 ? left : 0)
        halt()
        left = whole
        isMoving = true
        glide = Glide { [weak self] _, step in
            guard let self else { return false }
            let share = abs(self.left) < 0.5 ? self.left : self.left * min(1, step * 14)
            self.left -= share
            return self.move(by: share) != 0 && self.left != 0
        } done: { [weak self] in
            self?.halt()
        }
        return true
    }

    /// How much of a step is still to go.
    @ObservationIgnored private var left: CGFloat = 0
}

/// Calls something at every frame the screen draws, until it says that it is done.
///
/// The screen holds on to it for as long as it is called, whoever started it: it stops itself once it is done, since a
/// page that was left meanwhile has nobody to stop it.
@MainActor
final class Glide: NSObject {
    private var link: CADisplayLink?
    private var start: CFTimeInterval?
    private var last: CFTimeInterval = 0
    private let frame: (_ time: CFTimeInterval, _ step: CFTimeInterval) -> Bool
    private let done: () -> Void

    init(_ frame: @escaping (CFTimeInterval, CFTimeInterval) -> Bool, done: @escaping () -> Void) {
        self.frame = frame
        self.done = done
        super.init()
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.add(to: .main, forMode: .common)
        self.link = link
    }

    func stop() {
        link?.invalidate()
        link = nil
    }

    @objc private func tick(_ link: CADisplayLink) {
        guard let start else {
            start = link.timestamp
            last = link.timestamp
            return
        }
        let step = link.timestamp - last
        last = link.timestamp
        guard !frame(link.timestamp - start, step) else { return }
        stop()
        done()
    }
}

/// A finger that drags the parts of a view sideways, and a trackpad or a wheel that scrolls them.
private struct SidewaysPan: UIGestureRecognizerRepresentable {
    let scroll: SidewaysScroll
    /// Whether the parts start at the right.
    let isFromTheRight: Bool

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Judge { Judge(scroll: scroll) }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.maximumNumberOfTouches = 1
        pan.allowedScrollTypesMask = .all
        pan.delegate = context.coordinator
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) {
        context.coordinator.scroll = scroll
    }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        let way: CGFloat = isFromTheRight ? 1 : -1
        switch pan.state {
        case .began, .changed:
            if pan.state == .began { scroll.halt() }
            scroll.isMoving = true
            scroll.move(by: pan.translation(in: pan.view).x * way)
            pan.setTranslation(.zero, in: pan.view)
        case .ended: scroll.fling(at: pan.velocity(in: pan.view).x * way)
        default: scroll.halt()
        }
    }

    /// Takes a drag that goes sideways where there is something to scroll, and leaves any other to the page.
    @MainActor
    final class Judge: NSObject, UIGestureRecognizerDelegate {
        var scroll: SidewaysScroll

        init(scroll: SidewaysScroll) { self.scroll = scroll }

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard scroll.range > 0, let pan = recognizer as? UIPanGestureRecognizer else { return false }
            let speed = pan.velocity(in: pan.view)
            return abs(speed.x) > abs(speed.y)
        }

        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            // A finger put down stops what is running on, as it does a list.
            scroll.halt()
            return true
        }
    }
}

/// Where the parts that scroll sideways stand, in the window they pass under: as wide as they are, and cut at it.
struct SidewaysWindow: ViewModifier {
    let scroll: SidewaysScroll

    func body(content: Content) -> some View {
        // Asked for nothing by itself: the window is as wide as it is given room.
        Color.clear
            .overlay(alignment: .topLeading) {
                content.fixedSize(horizontal: true, vertical: false).offset(x: -scroll.offset)
            }
            .clipped()
    }
}

/// How much of what scrolls sideways is in view, while it is on the move: iOS's own thin bar.
private struct SidewaysBar: View {
    let scroll: SidewaysScroll
    let ink: Color
    /// How tall the bar is, and how far from the view's sides and its foot.
    private let size: CGFloat = 3

    var body: some View {
        GeometryReader { room in
            let whole = scroll.window + scroll.range
            let long = room.size.width - size * 2
            let thumb = whole > 0 ? max(36, long * scroll.window / whole) : 0
            let gone = scroll.range > 0 ? scroll.offset / scroll.range : 0
            Capsule()
                .fill(ink.opacity(0.5))
                .frame(width: thumb, height: size)
                .offset(x: size + (long - thumb) * gone, y: room.size.height - size * 2)
        }
        .opacity(scroll.isMoving && scroll.range > 0 ? 1 : 0)
        .animation(.easeOut(duration: scroll.isMoving ? 0.1 : 0.4), value: scroll.isMoving)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

extension View {
    /// Lets a drag, a trackpad and a wheel scroll the parts of the view that move together, and shows how far they are.
    ///
    /// - Parameters:
    ///   - scroll: How far the parts are.
    ///   - bar: What the bar at the foot is drawn in.
    ///   - direction: Which side the parts start at.
    func scrollsSideways(_ scroll: SidewaysScroll, bar: Color, direction: LayoutDirection = .leftToRight) -> some View {
        modifier(ScrollsSideways(scroll: scroll, bar: bar, direction: direction))
    }
}

private struct ScrollsSideways: ViewModifier {
    let scroll: SidewaysScroll
    let bar: Color
    let direction: LayoutDirection
    @Environment(\.accessibilityReduceMotion) private var reducesMotion

    func body(content: Content) -> some View {
        content
            .gesture(SidewaysPan(scroll: scroll, isFromTheRight: direction == .rightToLeft))
            .overlay { SidewaysBar(scroll: scroll, ink: bar) }
            .accessibilityScrollAction { edge in
                switch edge {
                case .leading: scroll.move(by: -scroll.window * 0.8)
                case .trailing: scroll.move(by: scroll.window * 0.8)
                default: break
                }
            }
    }
}

/// Lets a view scroll sideways where its lines do not go on under themselves.
struct SidewaysWhere: ViewModifier {
    let isOn: Bool
    let scroll: SidewaysScroll
    let bar: Color

    func body(content: Content) -> some View {
        if isOn { content.scrollsSideways(scroll, bar: bar) } else { content }
    }
}
