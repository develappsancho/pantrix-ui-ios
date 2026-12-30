import SwiftUI
import Synchronization
import UIKit

/// Runs something when a character is typed in the window and nothing there takes it.
struct CharacterEar: UIViewRepresentable {
    let character: Character
    /// How many shortcuts are around it. Of two that hear one character the inner one runs.
    let depth: Int
    let onTyped: () -> Void

    func makeUIView(context: Context) -> Ear { Ear() }

    func updateUIView(_ ear: Ear, context: Context) {
        ear.depth = depth
        ear.onTyped = onTyped
        guard ear.character != character else { return }
        ear.character = character
        TypedCharacters.on(ear.window)?.tellControllers()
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
            if let window { TypedCharacters.watch(window).join(self) }
        }

        /// What draws everything the ear stands in: every key that nothing takes comes to it.
        fileprivate var controller: UIViewController? {
            sequence(first: self as UIResponder, next: \.next).reduce(nil) { $1 as? UIViewController ?? $0 }
        }
    }
}

/// What the keyboard types in a window, and the shortcuts there that are a character.
///
/// Which key a mark stands on, and what is held to write it, is each keyboard's own, and SwiftUI tells of a press the
/// key alone. A gesture of the window is told what the key types. It only listens: whether something takes the key, a
/// field or a view with an `onKeyPress` of its own, is known once UIKit comes to the commands of the controllers, which
/// it asks last.
final class TypedCharacters: UIGestureRecognizer {
    private nonisolated static let last = Mutex<Character?>(nil)

    /// What the key that was pressed last types, or nil for one that writes nothing.
    nonisolated static var typed: Character? { last.withLock { $0 } }

    /// Every key of a keyboard, by the number a press of it has: 2000 and the key's own (`UIKeyboardHIDUsage`). A
    /// gesture is told of no press but those it asks for.
    private static let keys = (0...0xFF).map { NSNumber(value: 2000 + $0) }

    /// A character that a controller has commands for.
    private struct Place: Hashable {
        let controller: ObjectIdentifier
        let character: Character
    }

    private struct Told {
        weak var controller: UIViewController?
        let commands: [UIKeyCommand]
    }

    private var ears: [CharacterEar.Ear] = []
    private var told: [Place: Told] = [:]
    /// Whether the key was pressed anew, and nothing ran for it: a key that is held down runs its shortcut once.
    private var isNew = false

    static func on(_ window: UIWindow?) -> TypedCharacters? {
        window?.gestureRecognizers?.lazy.compactMap { $0 as? TypedCharacters }.first
    }

    /// Hears what is typed in a window from now on.
    @discardableResult
    static func watch(_ window: UIWindow) -> TypedCharacters {
        if let found = on(window) { return found }
        let made = TypedCharacters(target: nil, action: nil)
        made.allowedPressTypes = keys
        made.cancelsTouchesInView = false
        made.delaysTouchesBegan = false
        made.delaysTouchesEnded = false
        window.addGestureRecognizer(made)
        return made
    }

    fileprivate func join(_ ear: CharacterEar.Ear) {
        if !ears.contains(ear) { ears.append(ear) }
        tellControllers()
    }

    fileprivate func leave(_ ear: CharacterEar.Ear) {
        ears.removeAll { $0 === ear }
        tellControllers()
    }

    /// Gives each controller the commands of the characters that are heard in it, and takes back the others.
    fileprivate func tellControllers() {
        var wanted: [Place: UIViewController] = [:]
        for ear in ears {
            guard let character = ear.character, let controller = ear.controller else { continue }
            wanted[Place(controller: ObjectIdentifier(controller), character: character)] = controller
        }
        for (place, given) in told where wanted[place] == nil {
            for command in given.commands { given.controller?.removeKeyCommand(command) }
            told[place] = nil
        }
        for (place, controller) in wanted where told[place] == nil {
            let commands = Self.commands(for: place.character)
            for command in commands { controller.addKeyCommand(command) }
            told[place] = Told(controller: controller, commands: commands)
        }
    }

    /// The commands a character comes with. UIKit knows a mark by what is typed, once it is told not to look for the
    /// key an English keyboard has it on, and a capital by its letter with Shift: which letter that is, a language
    /// says.
    private static func commands(for character: Character) -> [UIKeyCommand] {
        let written = String(character)
        let letters = Set(["en", "tr"].map { written.lowercased(with: Locale(identifier: $0)) }).subtracting([written])
        func command(_ input: String, _ held: UIKeyModifierFlags) -> UIKeyCommand {
            let command = UIKeyCommand(input: input, modifierFlags: held, action: #selector(UIWindow.runTypedShortcut))
            command.allowsAutomaticLocalization = false
            command.allowsAutomaticMirroring = false
            return command
        }
        return [command(written, [])] + letters.map { command($0, .shift) }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) { state = .failed }

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent) {
        for key in presses.compactMap(\.key) where !key.characters.isEmpty { hear(key.characters, key.modifierFlags) }
        // It never recognizes anything, and so is in no gesture's way.
        state = .failed
    }

    /// Hears what a key types with what is held.
    func hear(_ characters: String, _ held: UIKeyModifierFlags = []) {
        let isWritten = characters.count == 1 && held.isDisjoint(with: [.command, .control])
        Self.last.withLock { $0 = isWritten ? characters.first : nil }
        isNew = true
    }

    /// Runs the shortcut that is what was typed: nothing has taken the key.
    fileprivate func run() {
        guard isNew, let window = view as? UIWindow, let character = Self.typed else { return }
        isNew = false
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

extension UIWindow {
    /// What a command of a character asks for. UIKit looks for it along what the keys go to, and comes to the window.
    @objc(pantrixui_runTypedShortcut:)
    fileprivate func runTypedShortcut(_ command: UIKeyCommand) { TypedCharacters.on(self)?.run() }
}
