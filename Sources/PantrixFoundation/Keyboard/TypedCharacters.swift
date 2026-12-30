import SwiftUI
import UIKit

/// Whether a key was taken by one of the library's own parts, which walks its rows by what is typed: such a character
/// is nobody else's.
@MainActor
package enum TakenKeys {
    fileprivate private(set) static var count = 0

    /// Says that the key that is pressed now was taken.
    package static func take() { count += 1 }
}

/// Runs something when a character is typed in the window while nothing there writes it.
struct CharacterEar: UIViewRepresentable {
    let character: Character
    /// How many shortcuts are around it. Of two that hear one character the inner one runs.
    let depth: Int
    let onTyped: () -> Void

    func makeUIView(context: Context) -> Ear { Ear() }

    func updateUIView(_ ear: Ear, context: Context) {
        ear.character = character
        ear.depth = depth
        ear.onTyped = onTyped
    }

    /// Stands in the app's views for the window they are in, and for the page or the layer they are on.
    final class Ear: UIView {
        fileprivate var character: Character?
        fileprivate var depth = 0
        fileprivate var onTyped: () -> Void = {}

        init() {
            super.init(frame: .zero)
            isUserInteractionEnabled = false
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("made in code alone") }

        override func willMove(toWindow next: UIWindow?) {
            super.willMove(toWindow: next)
            if next !== window { TypedCharacters.on(window)?.leave(self) }
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if let window { TypedCharacters.on(window, makingOne: true)?.join(self) }
        }
    }
}

/// Hears what a keyboard types in a window. It only listens: every key goes where it went without it.
///
/// Which key a mark stands on, and what is held to write it, is each keyboard's own. A gesture of the window is told
/// what a key types, whoever has the focus.
private final class TypedCharacters: UIGestureRecognizer {
    /// Every key of a keyboard, by the number a press of it has: 2000 and the key's own (`UIKeyboardHIDUsage`). A
    /// gesture is told of no press but those it asks for.
    private static let keys = (0...0xFF).map { NSNumber(value: 2000 + $0) }

    private var ears: [CharacterEar.Ear] = []

    static func on(_ window: UIWindow?, makingOne: Bool = false) -> TypedCharacters? {
        guard let window else { return nil }
        if let found = window.gestureRecognizers?.lazy.compactMap({ $0 as? TypedCharacters }).first { return found }
        guard makingOne else { return nil }
        let made = TypedCharacters(target: nil, action: nil)
        made.allowedPressTypes = keys
        made.cancelsTouchesInView = false
        made.delaysTouchesBegan = false
        made.delaysTouchesEnded = false
        window.addGestureRecognizer(made)
        return made
    }

    func join(_ ear: CharacterEar.Ear) { if !ears.contains(ear) { ears.append(ear) } }

    func leave(_ ear: CharacterEar.Ear) {
        ears.removeAll { $0 === ear }
        if ears.isEmpty { view?.removeGestureRecognizer(self) }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) { state = .failed }

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent) {
        // It never recognizes anything, and so is in no gesture's way.
        defer { state = .failed }
        for key in presses.compactMap(\.key) where key.modifierFlags.isDisjoint(with: [.command, .control]) {
            guard key.characters.count == 1, let character = key.characters.first else { continue }
            let taken = TakenKeys.count
            // The part that has the keys is told of this one after the window's gestures are.
            Task { @MainActor [weak self] in if TakenKeys.count == taken { self?.typed(character) } }
        }
    }

    private func typed(_ character: Character) {
        guard let window = view as? UIWindow, !(window.firstResponderInside is any UIKeyInput) else { return }
        let heard = ears.filter { $0.character == character && isReached($0, in: window) }
        // The first of those as deep as one another.
        let deepest = heard.map(\.depth).max()
        heard.first { $0.depth == deepest }?.onTyped()
    }

    /// Whether the keys go to what a view stands in: a layer that has taken them, or a sheet of the system's over the
    /// app's page, leaves none for what is under it.
    private func isReached(_ ear: UIView, in window: UIWindow) -> Bool {
        if let layer = window.firstResponderInside?.stageAround { return ear.isDescendant(of: layer) }
        var top = window.rootViewController
        while let next = top?.presentedViewController, !next.isBeingDismissed { top = next }
        guard let top, top !== window.rootViewController else { return true }
        return ear.isDescendant(of: top.view) || ear.stageAround != nil
    }
}
