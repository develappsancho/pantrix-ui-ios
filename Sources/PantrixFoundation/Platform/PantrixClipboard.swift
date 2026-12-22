import SwiftUI
import UIKit

/// What a clipboard can do.
public struct PantrixClipboardTraits: Hashable, Sendable {
    /// Whether a text can be put on it.
    public var writable: Bool
    /// Whether the system itself tells the person that something was copied.
    public var announcedBySystem: Bool
    /// Whether a text can be read from it.
    public var readable: Bool

    /// - Parameters:
    ///   - writable: Whether a text can be put on it.
    ///   - announcedBySystem: Whether the system itself tells that something was copied. iOS does not.
    ///   - readable: Whether a text can be read from it.
    public init(writable: Bool = true, announcedBySystem: Bool = false, readable: Bool = true) {
        self.writable = writable
        self.announcedBySystem = announcedBySystem
        self.readable = readable
    }
}

/// The clipboard the components copy to and read from.
@MainActor
public protocol PantrixClipboard: Sendable {
    /// What the clipboard can do.
    var traits: PantrixClipboardTraits { get }

    /// Puts a text on it, and gives whether it was put there.
    ///
    /// - Parameter text: The text.
    func copyText(_ text: String) async -> Bool

    /// The text on it, or nil where there is none.
    ///
    /// iOS asks the person whether the app may paste, unless they pressed the system's own Paste.
    func readText() async -> String?
}

/// The device's own clipboard.
public struct PantrixSystemClipboard: PantrixClipboard {
    /// What iOS's clipboard can do.
    public let traits = PantrixClipboardTraits()

    /// Makes one.
    nonisolated public init() {}

    /// Puts a `text` on the device's clipboard.
    public func copyText(_ text: String) async -> Bool {
        UIPasteboard.general.string = text
        return true
    }

    /// The text on the device's clipboard.
    public func readText() async -> String? { UIPasteboard.general.string }
}

extension EnvironmentValues {
    /// The clipboard the components use: the device's own, unless a test or an app gives another.
    @Entry public var pantrixClipboard: any PantrixClipboard = PantrixSystemClipboard()
}
