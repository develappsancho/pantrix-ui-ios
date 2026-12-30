import SwiftUI
import UIKit

/// What a tap under the finger says.
public enum PantrixHapticType: CaseIterable, Hashable, Sendable {
    /// Another option is chosen: a picker's row, a segment.
    case selection
    /// Something is turned on.
    case toggleOn
    /// Something is turned off.
    case toggleOff
    /// Something went well.
    case success
    /// Something needs attention.
    case warning
    /// Something went wrong.
    case error
    /// Something landed: a sheet at its place.
    case impact
    /// A press was held long enough.
    case longPress
    /// A key of a keyboard the app draws itself goes down under the finger: a game's letters, a code's digits.
    case keyPress
}

/// Plays the components' haptics. A theme plays the device's own unless it is given another.
@MainActor
public protocol PantrixHaptics: Sendable {
    /// Plays one.
    ///
    /// - Parameter type: What it says.
    func perform(_ type: PantrixHapticType)
}

/// Plays nothing.
public struct PantrixNoHaptics: PantrixHaptics {
    /// Makes one.
    nonisolated public init() {}

    /// Leaves the `type` be.
    public func perform(_ type: PantrixHapticType) {}
}

/// Plays the device's own haptics.
public final class PantrixSystemHaptics: PantrixHaptics {
    fileprivate static let shared = PantrixSystemHaptics()

    private let selection = UISelectionFeedbackGenerator()
    private let notification = UINotificationFeedbackGenerator()
    private let light = UIImpactFeedbackGenerator(style: .light)
    // What the system plays as a held press opens a menu is not offered to an app: this is the nearest of the ones that
    // are.
    private let medium = UIImpactFeedbackGenerator(style: .medium)

    private init() {}

    /// Plays the haptic of a `type`.
    public func perform(_ type: PantrixHapticType) {
        switch type {
        case .selection, .toggleOn, .toggleOff, .keyPress: selection.selectionChanged()
        case .success: notification.notificationOccurred(.success)
        case .warning: notification.notificationOccurred(.warning)
        case .error: notification.notificationOccurred(.error)
        case .impact: light.impactOccurred()
        case .longPress: medium.impactOccurred()
        }
    }
}

extension PantrixHaptics where Self == PantrixNoHaptics {
    /// Plays nothing.
    public static var noOp: PantrixNoHaptics { PantrixNoHaptics() }
}

extension PantrixHaptics where Self == PantrixSystemHaptics {
    /// Plays the device's own.
    public static var system: PantrixSystemHaptics { PantrixSystemHaptics.shared }
}
