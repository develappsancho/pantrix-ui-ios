import SwiftUI
import UIKit

/// What a press does while a layer stands over a window.
@MainActor
package struct LayerPresses {
    /// Whether the layer takes every press in the window, wherever its content stands: one that has a scrim.
    package var takesAll: Bool
    /// Whether a press beside the content reaches what is under the layer.
    package var passesOutside: Bool
    /// Runs as a finger comes down beside the content of a layer that does not take every press.
    package var onOutside: (() -> Void)?

    /// Every press is the layer's.
    package static let all = LayerPresses(takesAll: true, passesOutside: false)

    /// The presses on the content are the layer's.
    ///
    /// - Parameters:
    ///   - passesOutside: Whether one beside it reaches what is under the layer.
    ///   - onOutside: Runs as a finger comes down beside it.
    package static func onContent(passesOutside: Bool, onOutside: (() -> Void)? = nil) -> LayerPresses {
        LayerPresses(takesAll: false, passesOutside: passesOutside, onOutside: onOutside)
    }
}

extension View {
    /// Draws a layer over everything in the window while it is present: over the app's pages and bars, and over a
    /// sheet of the system's that is open.
    ///
    /// It stands on the window itself, above what is there as it opens. What opens after it, a layer or a sheet of the
    /// system's, stands over it. Its content fills the window, takes the environment of this view, and can be used
    /// where this view cannot.
    ///
    /// - Parameters:
    ///   - isPresent: Whether the layer is there. One that leaves with a movement is, until that has ended.
    ///   - presses: What a press does while it is there.
    ///   - isModal: Whether a screen reader is kept in it.
    ///   - takesKeyboard: Whether the keyboard is its own: a text field under it puts the keyboard away.
    ///   - givesKeyboardBack: Whether that field is typed into again once the layer goes. Whatever else had the keys
    ///     before, a layer under this one among it, has them again either way.
    ///   - onEscape: What the Escape key does, and a screen reader's own way out, or nil for nothing.
    ///   - layer: What stands over the window. Its parts that take a press say so with `takingPresses()`.
    package func windowLayer(
        isPresent: Bool,
        presses: LayerPresses,
        isModal: Bool,
        takesKeyboard: Bool,
        givesKeyboardBack: Bool = false,
        onEscape: (() -> Void)? = nil,
        @ViewBuilder layer: @escaping () -> some View
    ) -> some View {
        background {
            if isPresent {
                LayerOpening(
                    presses: presses,
                    isModal: isModal,
                    takesKeyboard: takesKeyboard,
                    givesKeyboardBack: givesKeyboardBack,
                    onEscape: onEscape,
                    content: { AnyView(layer()) }
                )
                .frame(width: 0, height: 0)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        }
    }

    /// Has the Escape key and a screen reader's own way out do something else first while this view is there, in a
    /// layer that they close: a list in it goes away before the layer does.
    package func onLayerEscape(perform: @escaping () -> Void) -> some View { modifier(LayerEscape(perform: perform)) }

    /// Tells the layer around that this part of it takes the presses that land on it.
    package func takingPresses() -> some View { modifier(TakingPresses()) }
}

/// Where the parts of a layer that take a press stand in the window.
@MainActor
final class LayerSurfaces {
    fileprivate var frames: [ObjectIdentifier: CGRect] = [:]

    func holds(_ point: CGPoint) -> Bool { frames.values.contains { $0.contains(point) } }
}

/// What the Escape key does in a layer before it closes it: the last one that came is the first.
@MainActor
final class LayerEscapes {
    fileprivate var actions: [(name: ObjectIdentifier, perform: () -> Void)] = []
}

extension EnvironmentValues {
    @Entry fileprivate var layerSurfaces: LayerSurfaces?
    @Entry fileprivate var layerEscapes: LayerEscapes?
}

private struct LayerEscape: ViewModifier {
    private final class Name {}

    let perform: () -> Void
    @Environment(\.layerEscapes) private var escapes
    @State private var name = Name()

    func body(content: Content) -> some View {
        content
            .onAppear { escapes?.actions.append((ObjectIdentifier(name), perform)) }
            .onDisappear { escapes?.actions.removeAll { $0.name == ObjectIdentifier(name) } }
    }
}

private struct TakingPresses: ViewModifier {
    private final class Name {}

    @Environment(\.layerSurfaces) private var surfaces
    @State private var name = Name()

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGRect.self) {
                $0.frame(in: .global)
            } action: {
                surfaces?.frames[ObjectIdentifier(name)] = $0
            }
            .onDisappear { surfaces?.frames[ObjectIdentifier(name)] = nil }
    }
}

/// Where in the app's views a layer is opened from: it is found, and drawn again, with them.
private struct LayerOpening: UIViewRepresentable {
    let presses: LayerPresses
    let isModal: Bool
    let takesKeyboard: Bool
    let givesKeyboardBack: Bool
    let onEscape: (() -> Void)?
    let content: () -> AnyView

    func makeCoordinator() -> LayerController { LayerController() }

    func makeUIView(context: Context) -> Mark { Mark(layer: context.coordinator) }

    func updateUIView(_ mark: Mark, context: Context) {
        let layer = context.coordinator
        layer.watcher = context.environment.pantrixWindowRoot?.presses
        layer.stage.presses = presses
        layer.isModal = isModal
        layer.stage.onEscape = onEscape
        layer.givesKeyboardBack = givesKeyboardBack
        layer.takesKeyboard = takesKeyboard
        let content = content()
            // What is under a layer may be turned off. The layer is another place.
            .environment(\.isEnabled, true)
            .environment(\.layerSurfaces, layer.stage.surfaces)
            .environment(\.layerEscapes, layer.stage.escapes)
            .withoutShortcutsAround(takesKeyboard)
            .environment(\.self, context.environment)
        withTransaction(context.transaction) { layer.host.rootView = AnyView(content) }
    }

    static func dismantleUIView(_ mark: Mark, coordinator: LayerController) { coordinator.close() }

    /// Stands in the app's views for the window they are in.
    fileprivate final class Mark: UIView {
        private let opened: LayerController

        init(layer: LayerController) {
            opened = layer
            super.init(frame: .zero)
            isUserInteractionEnabled = false
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("made in code alone") }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            if let window { opened.open(over: window) }
        }
    }
}

/// Shows a layer's content on a window.
@MainActor
private final class LayerController {
    let stage = LayerStage()
    let host = UIHostingController(rootView: AnyView(EmptyView()))
    var givesKeyboardBack = false
    /// What had the keys before the layer took them.
    private weak var before: UIView?
    /// What a screen reader stood on before the layer took it.
    private var readBefore: Any?
    /// Whether a screen reader is kept in the layer.
    var isModal = false {
        didSet {
            stage.accessibilityViewIsModal = isModal
            guard isModal != oldValue, stage.window != nil else { return }
            isModal ? takeReader() : leaveReader()
        }
    }
    var takesKeyboard = false {
        didSet {
            if takesKeyboard, !oldValue { takeKeyboard() }
            if !takesKeyboard, oldValue { leaveKeyboard() }
        }
    }
    var watcher: PressWatcher? {
        didSet {
            guard oldValue !== watcher else { return }
            oldValue?.leave(stage)
            watcher?.listen(stage) { [weak stage] in stage?.heard(pressAt: $0, on: $1) }
        }
    }

    func open(over window: UIWindow) {
        guard stage.window !== window else { return }
        host.view.backgroundColor = .clear
        host.view.frame = window.bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        stage.frame = window.bounds
        stage.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        stage.addSubview(host.view)
        stage.content = host
        stage.onSafeArea = { [weak self] in self?.tellSafeArea() }
        window.addSubview(stage)
        tellSafeArea()
        takeKeyboard()
        if isModal { takeReader() }
    }

    func close() {
        watcher = nil
        guard stage.window != nil else { return }
        leaveKeyboard()
        stage.removeFromSuperview()
        // Once more: the reader may have been on something in the layer until now, and look for a place by itself.
        leaveReader()
        readBefore = nil
    }

    private func takeReader() {
        readBefore = UIAccessibility.focusedElement(using: .notificationVoiceOver)
        UIAccessibility.post(notification: .screenChanged, argument: stage)
    }

    /// The reader goes back to what it stood on, which is what opened the layer: from the start of the screen a person
    /// would have to find the way there again.
    private func leaveReader() {
        guard let readBefore else { return }
        UIAccessibility.post(notification: .screenChanged, argument: readBefore)
    }

    /// A controller that no other one holds is told nothing of the bars its view reaches under: this one is told what
    /// the window says of them.
    private func tellSafeArea() {
        let (window, own, added) = (stage.safeAreaInsets, host.view.safeAreaInsets, host.additionalSafeAreaInsets)
        let missing = UIEdgeInsets(
            top: window.top - own.top + added.top,
            left: window.left - own.left + added.left,
            bottom: window.bottom - own.bottom + added.bottom,
            right: window.right - own.right + added.right
        )
        if missing != added { host.additionalSafeAreaInsets = missing }
    }

    private func takeKeyboard() {
        guard takesKeyboard, let window = stage.window, !stage.holdsFirstResponder else { return }
        before = window.firstResponderInside
        window.endEditing(true)
        stage.becomeFirstResponder()
    }

    /// A field that is taken off the window while a person types into it leaves its keyboard behind.
    private func leaveKeyboard() {
        guard stage.holdsFirstResponder else { return }
        stage.endEditing(true)
        stage.resignFirstResponder()
        guard let before, let window = before.window, window.firstResponderInside == nil else { return }
        if givesKeyboardBack || !(before is any UITextInput) { before.becomeFirstResponder() }
    }
}

/// The view a layer's content stands in, as large as the window.
final class LayerStage: UIView {
    let surfaces = LayerSurfaces()
    let escapes = LayerEscapes()
    var presses = LayerPresses.all
    var onSafeArea: () -> Void = {}
    var onEscape: (() -> Void)?
    /// What draws the content, and hears the shortcuts in it.
    weak var content: UIViewController?

    /// Whether what is typed goes to something in the layer.
    var holdsFirstResponder: Bool { firstResponderInside != nil }

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        onSafeArea()
    }

    override var canBecomeFirstResponder: Bool { true }

    /// What Escape does now.
    private var escaping: (() -> Void)? { escapes.actions.last?.perform ?? onEscape }

    /// The shortcuts of the content are among them: its controller has them, and while nothing in the content has the
    /// keys these come to the stage and pass that by.
    override var keyCommands: [UIKeyCommand]? {
        let shortcuts = (content?.keyCommands ?? []).map { shortcut in
            let command = UIKeyCommand(
                title: shortcut.title,
                action: #selector(runShortcut),
                input: shortcut.input ?? "",
                modifierFlags: shortcut.modifierFlags,
                discoverabilityTitle: shortcut.discoverabilityTitle
            )
            command.wantsPriorityOverSystemBehavior = shortcut.wantsPriorityOverSystemBehavior
            command.allowsAutomaticLocalization = shortcut.allowsAutomaticLocalization
            command.allowsAutomaticMirroring = shortcut.allowsAutomaticMirroring
            return command
        }
        guard escaping != nil else { return shortcuts }
        let command = UIKeyCommand(input: UIKeyCommand.inputEscape, modifierFlags: [], action: #selector(escape))
        command.wantsPriorityOverSystemBehavior = true
        return [command] + shortcuts
    }

    @objc private func runShortcut(_ command: UIKeyCommand) {
        let shortcut = content?.keyCommands?.first {
            $0.input == command.input && $0.modifierFlags == command.modifierFlags
        }
        // SwiftUI runs it in one of its own responders between the content's view and its controller.
        guard let shortcut, let action = shortcut.action,
            let target = content?.view.target(forAction: action, withSender: shortcut)
        else { return }
        UIApplication.shared.sendAction(action, to: target, from: shortcut, for: nil)
    }

    @objc func escape() { escaping?() }

    override func accessibilityPerformEscape() -> Bool {
        guard let escaping else { return false }
        escaping()
        return true
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if presses.takesAll || surfaces.holds(convert(point, to: nil)) { return super.hitTest(point, with: event) }
        return presses.passesOutside ? nil : self
    }

    /// A press somewhere in the window. One on a layer that stands over this one is not beside this one.
    func heard(pressAt point: CGPoint, on view: UIView?) {
        guard !presses.takesAll, !surfaces.holds(point), let onOutside = presses.onOutside else { return }
        if let over = view?.stageAround, over !== self, isUnder(over) { return }
        onOutside()
    }

    private func isUnder(_ other: LayerStage) -> Bool {
        guard let stages = superview?.subviews, let own = stages.firstIndex(of: self),
            let others = stages.firstIndex(of: other)
        else { return false }
        return own < others
    }
}

extension UIView {
    /// What the keys go to, where that is this view or one in it.
    var firstResponderInside: UIView? {
        if isFirstResponder { return self }
        for view in subviews { if let found = view.firstResponderInside { return found } }
        return nil
    }

    /// The layer a view stands in, or nil for one of the window's own.
    var stageAround: LayerStage? {
        var view: UIView? = self
        while let current = view {
            if let stage = current as? LayerStage { return stage }
            view = current.superview
        }
        return nil
    }
}
