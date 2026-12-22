import SwiftUI

/// The curve a transition follows.
public enum PantrixEasing: CaseIterable, Hashable, Sendable {
    /// The curve most transitions follow: quick to start, gentle to stop.
    case standard
    /// The curve of a transition meant to be noticed.
    case emphasized
    /// An even pace from start to end: for what moves along with something else, such as a progress bar.
    case linear

    /// SwiftUI's curve.
    public var curve: UnitCurve {
        switch self {
        case .standard: .bezier(startControlPoint: UnitPoint(x: 0.4, y: 0), endControlPoint: UnitPoint(x: 0.2, y: 1))
        case .emphasized: .bezier(startControlPoint: UnitPoint(x: 0.2, y: 0), endControlPoint: UnitPoint(x: 0, y: 1))
        case .linear: .linear
        }
    }
}

/// The durations and the curves everything in the library moves with.
///
/// Each animation takes its duration from here, so honouring Reduce Motion is one place and not a rule each component
/// has to remember.
public struct PantrixMotion: Hashable, Sendable {
    /// A quick transition, in seconds: a button's press.
    public var fast: TimeInterval
    /// The usual transition, in seconds.
    public var normal: TimeInterval
    /// A long transition, in seconds.
    public var slow: TimeInterval
    /// The curve most transitions follow.
    public var standardEasing: PantrixEasing
    /// The curve for a transition meant to be noticed.
    public var emphasizedEasing: PantrixEasing
    /// Whether the system asks for less motion. A `duration(_:)` is then 0, and a spinner or a skeleton stops moving.
    public var reduceMotion: Bool

    /// - Parameters:
    ///   - fast: A quick transition, in seconds.
    ///   - normal: The usual transition, in seconds.
    ///   - slow: A long transition, in seconds.
    ///   - standardEasing: The curve most transitions follow.
    ///   - emphasizedEasing: The curve for a transition meant to be noticed.
    ///   - reduceMotion: Whether nothing is to move.
    public init(
        fast: TimeInterval = 0.1,
        normal: TimeInterval = 0.2,
        slow: TimeInterval = 0.35,
        standardEasing: PantrixEasing = .standard,
        emphasizedEasing: PantrixEasing = .emphasized,
        reduceMotion: Bool = false
    ) {
        self.fast = fast
        self.normal = normal
        self.slow = slow
        self.standardEasing = standardEasing
        self.emphasizedEasing = emphasizedEasing
        self.reduceMotion = reduceMotion
    }

    /// How long a transition takes: as long as it is written with, or no time at all while the system asks for less
    /// motion.
    ///
    /// - Parameter seconds: The duration the transition is written with.
    public func duration(_ seconds: TimeInterval) -> TimeInterval { reduceMotion ? 0 : seconds }

    /// The animation of a transition, or nil while the system asks for less motion.
    package func animation(_ seconds: TimeInterval, _ easing: PantrixEasing? = nil) -> Animation? {
        reduceMotion ? nil : .timingCurve((easing ?? standardEasing).curve, duration: seconds)
    }
}
