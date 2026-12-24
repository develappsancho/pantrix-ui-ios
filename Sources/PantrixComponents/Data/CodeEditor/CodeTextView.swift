import SwiftUI
import UIKit

/// The text view of an editor: UIKit's own, with the keys of an editor's on a keyboard, and the editor's own history.
final class CodeTextView: UITextView {
    weak var owner: CodeEditorView?
    /// How wide what it scrolls is, where its lines do not go on under themselves.
    var wide: CGFloat? { didSet { if wide != oldValue { setNeedsLayout() } } }
    private lazy var history = CodeUndo(owner: self)

    override init(frame: CGRect, textContainer: NSTextContainer?) {
        super.init(frame: frame, textContainer: textContainer)
        backgroundColor = .clear
        autocorrectionType = .no
        autocapitalizationType = .none
        spellCheckingType = .no
        smartQuotesType = .no
        smartDashesType = .no
        smartInsertDeleteType = .no
        inlinePredictionType = .no
        contentInsetAdjustmentBehavior = .never
        keyboardDismissMode = .interactive
        isDirectionalLockEnabled = true
        alwaysBounceVertical = false
        bouncesHorizontally = false
        allowsEditingTextAttributes = false
        // Code is written from left to right in every language.
        semanticContentAttribute = .forceLeftToRight
        // lint:allow FixedSide: Code is written from left to right in every language.
        textAlignment = .left
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override var contentSize: CGSize {
        get { super.contentSize }
        set { super.contentSize = CGSize(width: wide ?? newValue.width, height: newValue.height) }
    }

    override var undoManager: UndoManager? { history }

    /// As tall as the row, whatever the letter beside it.
    override func caretRect(for position: UITextPosition) -> CGRect {
        var caret = super.caretRect(for: position)
        guard let look = owner?.look, caret.minY.isFinite else { return caret }
        let foot = caret.maxY
        caret.size.height = look.type.lineHeight
        caret.origin.y = foot - look.type.lineHeight
        return caret
    }

    // MARK: Typing

    /// What is typed is helped with here as well: UIKit asks its delegate for what a keyboard types and not for what is
    /// put in by code, as an automation tool does.
    override func insertText(_ text: String) {
        if owner?.helped(with: text) != true { super.insertText(text) }
    }

    override func deleteBackward() {
        if owner?.helped(with: "") != true { super.deleteBackward() }
    }

    // MARK: Keys

    private static let commands: [(input: String, flags: UIKeyModifierFlags, command: CodeCommand)] = [
        ("\t", [], .indent), ("\t", .shift, .outdent), (UIKeyCommand.inputEscape, [], .escape),
        ("z", .command, .undo), ("z", [.command, .shift], .redo),
        (UIKeyCommand.inputUpArrow, .alternate, .moveLines(down: false)),
        (UIKeyCommand.inputDownArrow, .alternate, .moveLines(down: true)),
        (UIKeyCommand.inputUpArrow, [.alternate, .shift], .copyLines(down: false)),
        (UIKeyCommand.inputDownArrow, [.alternate, .shift], .copyLines(down: true)),
        ("k", [.command, .shift], .deleteLines), ("/", .command, .comment), ("\\", [.command, .shift], .goToBracket),
        ("f", .command, .find), ("f", [.command, .alternate], .replace), ("g", .command, .findNext),
        ("g", [.command, .shift], .findPrevious), (UIKeyCommand.f3, [], .findNext),
        (UIKeyCommand.f3, .shift, .findPrevious), (".", .command, .act)
    ]

    override var keyCommands: [UIKeyCommand]? {
        Self.commands.enumerated().map { place, key in
            let command = UIKeyCommand(
                action: #selector(pressed),
                input: key.input,
                modifierFlags: key.flags,
                propertyList: place
            )
            command.wantsPriorityOverSystemBehavior = true
            return command
        }
    }

    @objc private func pressed(_ key: UIKeyCommand) {
        guard let place = key.propertyList as? Int else { return }
        owner?.run(Self.commands[place].command)
    }

    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if action == #selector(pressed) { return isFirstResponder }
        return super.canPerformAction(action, withSender: sender)
    }
}

/// The history of an editor's state as the system asks for one: the keyboard's undo, a shake and three fingers.
private final class CodeUndo: UndoManager {
    private weak var owner: CodeTextView?

    init(owner: CodeTextView) {
        self.owner = owner
        super.init()
        // UIKit writes down what is typed for a history of its own, which is not the state's.
        disableUndoRegistration()
    }

    private func asked<Value: Sendable>(_ ask: @MainActor (CodeEditorView) -> Value, _ otherwise: Value) -> Value {
        MainActor.assumeIsolated { owner?.owner.map(ask) ?? otherwise }
    }

    override var canUndo: Bool { asked({ $0.isEditable && $0.state.canUndo }, false) }
    override var canRedo: Bool { asked({ $0.isEditable && $0.state.canRedo }, false) }
    override func undo() { _ = asked({ $0.run(.undo) }, false) }
    override func redo() { _ = asked({ $0.run(.redo) }, false) }
}
