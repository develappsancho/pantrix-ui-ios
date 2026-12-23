import SwiftUI
import UIKit

/// Knows where a finger came down in a window last, and tells who wants to know as one does.
///
/// It only looks: every press goes where it went without it.
@MainActor
package final class PressWatcher {
    /// Where the last press landed, in the window, or nil before the first.
    package private(set) var last: CGPoint?
    /// How many presses there were, which tells one from another.
    package private(set) var count = 0
    /// When the last one landed.
    package private(set) var lastTime: ContinuousClock.Instant?
    private var listeners: [ObjectIdentifier: (CGPoint, UIView?) -> Void] = [:]
    private weak var watched: UIWindow?
    private lazy var recognizer = Recognizer(watcher: self)

    func watch(_ window: UIWindow?) {
        guard watched !== window else { return }
        recognizer.view?.removeGestureRecognizer(recognizer)
        window?.addGestureRecognizer(recognizer)
        watched = window
    }

    func listen(_ listener: AnyObject, _ hear: @escaping (_ point: CGPoint, _ view: UIView?) -> Void) {
        listeners[ObjectIdentifier(listener)] = hear
    }

    func leave(_ listener: AnyObject) { listeners[ObjectIdentifier(listener)] = nil }

    /// Takes a press, as if a finger had come down.
    package func press(at point: CGPoint, on view: UIView? = nil) {
        last = point
        count += 1
        lastTime = .now
        for hear in listeners.values { hear(point, view) }
    }

    private final class Recognizer: UIGestureRecognizer {
        private weak var watcher: PressWatcher?

        init(watcher: PressWatcher) {
            self.watcher = watcher
            super.init(target: nil, action: nil)
            cancelsTouchesInView = false
            delaysTouchesBegan = false
            delaysTouchesEnded = false
        }

        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
            if let touch = touches.first { watcher?.press(at: touch.location(in: view), on: touch.view) }
            // It never recognizes anything, and so is in no gesture's way.
            state = .failed
        }
    }
}
