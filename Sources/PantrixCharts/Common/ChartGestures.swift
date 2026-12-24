import PantrixComponents
import PantrixFoundation
import SwiftUI
import UIKit

/// What takes the fingers and the pointer of a chart.
@MainActor
protocol ZoomTaking: AnyObject {
    /// Whether the chart can be looked at closer, and whether it is.
    var canZoom: Bool { get }
    var isZoomed: Bool { get }
    /// Whether one finger drawn sideways points at what is under it. If not, it is the page's.
    var pointsAlong: Bool { get }

    /// Two fingers were moved so many times as far apart as they were, about a point between them.
    func pinch(by apart: CGFloat, about place: CGPoint)
    /// What is in view is moved with what drags it.
    func carry(by way: CGSize)
    /// Whether it would move this way.
    func carries(_ way: CGSize) -> Bool
    /// A finger is on a point.
    func point(at place: CGPoint)
}

/// A key that goes down on a chart, with what it writes.
struct ChartKey {
    let key: KeyEquivalent
    var characters = ""

    init(_ key: KeyEquivalent) { self.key = key }

    init(_ characters: String) {
        key = characters.first.map { KeyEquivalent($0) } ?? .space
        self.characters = characters
    }

    init(_ press: KeyPress) {
        key = press.key
        characters = press.characters
    }
}

/// What a pointer, a finger and the keys do to a chart.
@MainActor
protocol ChartHand: ZoomTaking {
    /// A pointer is over a point.
    func hover(at place: CGPoint)
    /// The pointer has left the chart: what it pointed at is let go of, and what the keys went to is kept.
    func leave()
    /// The keys have left the chart: what they went to is let go of, and what a pointer points at is kept.
    func leaveKeys()
    func press(_ place: CGPoint, isPointer: Bool)
    /// A key. True where it was the chart's.
    func take(_ press: ChartKey, isRightToLeft: Bool) -> Bool
}

/// Gives what a chart draws to the fingers, to a pointer, to the keys, whose one stop it is, and to a screen reader, to
/// which it is the chart's description.
struct ChartTouch: ViewModifier {
    let hand: any ChartHand
    let look: ChartLook
    /// What it is tagged by, after the chart's own tag.
    var part = "Plot"
    /// Whether the keys have anything to go to.
    let hasKeys: Bool
    let label: String
    /// The part of the chart in view as it is said, where all of it is not.
    let seen: String?
    let isRightToLeft: Bool
    @State private var keys = KeysHeld()
    @FocusState private var holdsKeys: Bool
    @Environment(\.pantrixTheme) private var theme

    func body(content: Content) -> some View {
        content
            .contentShape(.rect)
            .gesture(
                ChartTap { place, isPointer in
                    if isPointer || holdsKeys {
                        keys.isByPress = true
                        holdsKeys = true
                    }
                    hand.press(place, isPointer: isPointer)
                }
            )
            .gesture(ChartPan(hand: hand))
            .gesture(ChartPinch(hand: hand))
            .onContinuousHover(coordinateSpace: .local) { phase in
                switch phase {
                case .active(let place): hand.hover(at: place)
                case .ended: hand.leave()
                }
            }
            .takesKeys(hasKeys, holds: $holdsKeys, keys: $keys) {
                hand.take(ChartKey($0), isRightToLeft: isRightToLeft)
            }
            .onChange(of: holdsKeys) { if !holdsKeys { hand.leaveKeys() } }
            .focusRing(
                keys.isShown,
                shape: theme.shapes.sm,
                color: look.paint.ring,
                width: theme.platform.focusRingWidth
            )
            .accessibilityElement()
            .accessibilityLabel(label)
            .accessibilityValue(seen.map { theme.strings.named(theme.strings.rangeInView, $0) } ?? "")
            .accessibilityAddTraits(.isImage)
            // What the chart is comes before its places, which lie on it.
            .accessibilitySortPriority(1)
            .pantrixTestTag(look.tag.map { "\($0).\(part)" })
    }
}

/// A finger that is drawn along a chart and points, two fingers and a pointer that take what is in view with them, and
/// a wheel that moves it or looks closer.
///
/// A drag the chart has no use for is left to the page it stands in.
struct ChartPan: UIGestureRecognizerRepresentable {
    let hand: any ZoomTaking

    @MainActor
    final class Judge: NSObject, UIGestureRecognizerDelegate {
        var hand: any ZoomTaking
        /// Whether a pointer holds the chart, and not a finger.
        var isPointer = false

        init(_ hand: any ZoomTaking) { self.hand = hand }

        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            isPointer = touch.type == .indirectPointer
            return true
        }

        func gestureRecognizerShouldBegin(_ recognizer: UIGestureRecognizer) -> Bool {
            guard let pan = recognizer as? UIPanGestureRecognizer else { return hand.canZoom }
            let speed = pan.velocity(in: pan.view)
            let way = CGSize(width: speed.x, height: speed.y)
            switch pan.numberOfTouches {
            case 0: return isZooming(pan) ? hand.canZoom : hand.carries(way)
            case 1 where isPointer && hand.isZoomed: return hand.carries(way)
            case 1: return hand.pointsAlong && abs(speed.x) > abs(speed.y)
            default: return hand.canZoom
            }
        }

        /// Whether the key is held that a wheel looks closer with.
        func isZooming(_ recognizer: UIGestureRecognizer) -> Bool {
            !recognizer.modifierFlags.isDisjoint(with: [.command, .control])
        }

        func gestureRecognizer(
            _ recognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
        ) -> Bool {
            recognizer.view === other.view
                && (recognizer is UIPinchGestureRecognizer || other is UIPinchGestureRecognizer)
        }
    }

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Judge { Judge(hand) }

    func makeUIGestureRecognizer(context: Context) -> UIPanGestureRecognizer {
        let pan = UIPanGestureRecognizer()
        pan.allowedScrollTypesMask = .all
        pan.maximumNumberOfTouches = 2
        pan.delegate = context.coordinator
        return pan
    }

    func updateUIGestureRecognizer(_ pan: UIPanGestureRecognizer, context: Context) { context.coordinator.hand = hand }

    func handleUIGestureRecognizerAction(_ pan: UIPanGestureRecognizer, context: Context) {
        guard pan.state == .began || pan.state == .changed else { return }
        let judge = context.coordinator
        let moved = pan.translation(in: pan.view)
        pan.setTranslation(.zero, in: pan.view)
        let place = context.converter.localLocation
        if pan.numberOfTouches == 0, judge.isZooming(pan) {
            // A wheel's notch is some ten points: turned away from the reader it looks closer. A flick of a trackpad is
            // not a leap: one event counts for three notches at the most.
            hand.pinch(by: pow(1.2, (moved.y / 10).clamped(to: -3...3)), about: place)
        } else if pan.numberOfTouches == 1, !(judge.isPointer && hand.isZoomed) {
            hand.point(at: place)
        } else {
            hand.carry(by: CGSize(width: moved.x, height: moved.y))
        }
    }
}

/// Two fingers, or a trackpad's pinch, that look closer about where they are.
struct ChartPinch: UIGestureRecognizerRepresentable {
    let hand: any ZoomTaking

    func makeCoordinator(converter: CoordinateSpaceConverter) -> ChartPan.Judge { ChartPan.Judge(hand) }

    func makeUIGestureRecognizer(context: Context) -> UIPinchGestureRecognizer {
        let pinch = UIPinchGestureRecognizer()
        pinch.delegate = context.coordinator
        return pinch
    }

    func updateUIGestureRecognizer(_ pinch: UIPinchGestureRecognizer, context: Context) {
        context.coordinator.hand = hand
    }

    func handleUIGestureRecognizerAction(_ pinch: UIPinchGestureRecognizer, context: Context) {
        guard pinch.state == .began || pinch.state == .changed else { return }
        hand.pinch(by: pinch.scale, about: context.converter.localLocation)
        pinch.scale = 1
    }
}

/// A press on a chart, told whether a finger or a pointer made it.
struct ChartTap: UIGestureRecognizerRepresentable {
    let action: (_ place: CGPoint, _ isPointer: Bool) -> Void

    @MainActor
    final class Witness: NSObject, UIGestureRecognizerDelegate {
        var isPointer = false

        func gestureRecognizer(_ recognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            isPointer = touch.type == .indirectPointer
            return true
        }
    }

    func makeCoordinator(converter: CoordinateSpaceConverter) -> Witness { Witness() }

    func makeUIGestureRecognizer(context: Context) -> UITapGestureRecognizer {
        let tap = UITapGestureRecognizer()
        tap.delegate = context.coordinator
        return tap
    }

    func handleUIGestureRecognizerAction(_ tap: UITapGestureRecognizer, context: Context) {
        if tap.state == .ended { action(context.converter.localLocation, context.coordinator.isPointer) }
    }
}
