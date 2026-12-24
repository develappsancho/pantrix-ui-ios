import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The values a chart draws while they are on their way: a chart comes in from where its places start, and when its
/// values change each goes from what it was to what it is.
///
/// What moves is the value and not where it is drawn: a chart that is given another size is drawn in it at once. The
/// values are kept by a key, a run of them for each: a series of a chart with axes, the slices of a pie.
///
/// SwiftUI moves one number, `turn`, which goes up by one with each change; how far a change has come is how far that
/// number is between two of its stops.
final class ValuesInMotion {
    typealias Runs = [String: [Double?]]

    private(set) var places: [AnyHashable] = []
    private var from: Runs = [:]
    private var to: Runs = [:]
    /// Where the number stood as the last change set out, and where it goes to.
    private var start = 0.0
    private(set) var target = 0.0
    /// Where it was last drawn.
    private var now = 0.0

    /// Takes the values for what the chart shows from now on, and tells whether they are to be gone to: where the
    /// places are those it had, each value goes there from what is drawn at the moment; a chart of other places is
    /// drawn as it is, since a value has no place to come from.
    func move(to next: Runs, at places: [AnyHashable]) -> Bool {
        guard next != to || places != self.places else { return false }
        let isKnown = !to.isEmpty && places == self.places
        let drawn = next.keys.reduce(into: Runs()) { drawn, key in drawn[key] = to[key].map { values(key, $0) } }
        (from, to, self.places) = (drawn, next, places)
        start = isKnown ? now : target
        if isKnown { target += 1 }
        return isKnown
    }

    /// Takes where the number is drawn now.
    func draw(at turn: Double) { now = turn }

    /// How far the last change has come: nought to one.
    var share: Double { target > start ? ((now - start) / (target - start)).clamped(to: 0...1) : 1 }

    /// Where the words that go with the values stand, for a pie that writes outside itself.
    var words = GlidingWords()

    /// The values kept under a key as they are drawn now. A value that was not there comes up from nought.
    func values(_ key: String, _ values: [Double?]) -> [Double?] {
        let share = share
        guard share < 1, to[key] == values else { return values }
        let before = from[key]
        return values.enumerated().map { index, value in
            value.map { value in
                let was = before.flatMap { index < $0.count ? $0[index] : nil } ?? 0
                return was + (value - was) * share
            }
        }
    }
}

/// Where words stand while the values they are about change: each goes from where it was to where it will be, as what
/// it is about does, and does not jump there. Words that were not there stand in their place at once.
struct GlidingWords {
    private var from: [Int: CGPoint] = [:]
    private var to: [Int: CGPoint] = [:]
    private var last: [Int: CGPoint] = [:]

    /// Where the words stand now, by what they are about.
    ///
    /// - Parameters:
    ///   - next: Where they will stand.
    ///   - share: How much of the way there they have come.
    mutating func places(_ next: [Int: CGPoint], at share: Double) -> [Int: CGPoint] {
        if next != to { (from, to) = (last, next) }
        last = next.reduce(into: [:]) { places, place in
            let was = from[place.key] ?? place.value
            places[place.key] = CGPoint(
                x: was.x + (place.value.x - was.x) * share,
                y: was.y + (place.value.y - was.y) * share
            )
        }
        return last
    }
}

/// Draws a chart by the moment its values are at: whole at once where the system asks for less motion.
struct InMotion<Content: View>: View {
    let motion: ValuesInMotion
    /// The values the chart shows, and the places they stand at.
    let runs: ValuesInMotion.Runs
    let places: [AnyHashable]
    @ViewBuilder let content: (_ shown: Double) -> Content
    @Environment(\.pantrixTheme) private var theme
    @State private var shown = 0.0
    @State private var turn = 0.0

    var body: some View {
        let motion = theme.motion
        Drawn(motion: self.motion, shown: motion.reduceMotion ? 1 : shown, turn: turn, content: content)
            .onAppear {
                _ = self.motion.move(to: runs, at: places)
                // A chart comes in over twice the theme's long transition: it is the largest thing that moves.
                withAnimation(motion.animation(motion.slow * 2, motion.emphasizedEasing)) { shown = 1 }
            }
            .onChange(of: Signature(runs: runs, places: places)) {
                guard self.motion.move(to: runs, at: places) else { return }
                withAnimation(motion.animation(motion.slow)) { turn = self.motion.target }
            }
    }

    private struct Signature: Equatable {
        let runs: ValuesInMotion.Runs
        let places: [AnyHashable]
    }
}

private struct Drawn<Content: View>: View, Animatable {
    let motion: ValuesInMotion
    var shown: Double
    var turn: Double
    let content: (Double) -> Content

    nonisolated var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(shown, turn) }
        set { (shown, turn) = (newValue.first, newValue.second) }
    }

    var body: some View {
        let _ = motion.draw(at: turn)
        content(shown)
    }
}
