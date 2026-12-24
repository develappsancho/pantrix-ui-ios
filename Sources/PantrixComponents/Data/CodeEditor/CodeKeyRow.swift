import PantrixFoundation
import SwiftUI
import UIKit

/// The row of keys on the keyboard while an editor has the focus: what code is written with and a phone's keyboard
/// keeps a page or two away. The keys never take the focus from the code. The arrows go on moving the caret while they
/// are held.
struct CodeKeyRow: View {
    let keys: [PantrixCodeKey]
    let look: EditorLook
    let state: PantrixCodeEditorState
    let run: (CodeCommand) -> Void
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let ground = look.paint.code.container ?? theme.colors.surface
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                ForEach(keys.indices, id: \.self) { place in key(keys[place], at: place) }
            }
            .padding(.horizontal, theme.spacing.xs)
        }
        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(ground)
        .overlay(alignment: .top) { look.paint.border.frame(height: look.style.borderWidth ?? 0) }
        // Code is written from left to right in every language, and so is the row of keys for it.
        .environment(\.layoutDirection, .leftToRight)
        .environment(\.pantrixTestScope, look.tag)
    }

    @ViewBuilder
    private func key(_ key: PantrixCodeKey, at place: Int) -> some View {
        let strings = theme.strings
        switch key {
        case .text(let text):
            PantrixButton(
                accessibilityLabel: text,
                variant: .text,
                size: .small,
                tagKey: "text\(place)",
                action: { run(.type(text)) },
                content: { PantrixText(text, style: look.type.style, color: theme.colors.primary.color, maxLines: 1) }
            )
        case .tab: own(.codeTab, strings.indent, "tab", .indent)
        case .undo: own(.codeUndo, strings.undo, "undo", .undo).disabled(!state.canUndo)
        case .redo: own(.codeRedo, strings.redo, "redo", .redo).disabled(!state.canRedo)
        // lint:allow FixedSide: Code is written from left to right in every language.
        case .left: own(.arrowBack, strings.caretLeft, "left", .stepBack, repeats: true)
        // lint:allow FixedSide: Code is written from left to right in every language.
        case .right: own(.arrowForward, strings.caretRight, "right", .stepOn, repeats: true)
        case .up: own(.arrowBack, turned: 90, strings.caretUp, "up", .up, repeats: true)
        case .down: own(.arrowBack, turned: -90, strings.caretDown, "down", .down, repeats: true)
        }
    }

    /// One of the editor's own keys, as its icon. The icons have no arrow up or down: those show the one back, turned.
    private func own(
        _ icon: PantrixVector,
        turned: Double = 0,
        _ name: String,
        _ tagKey: String,
        _ command: CodeCommand,
        repeats: Bool = false
    ) -> some View {
        PantrixIconButton(
            accessibilityLabel: name,
            size: .small,
            tagKey: tagKey,
            action: { run(command) },
            content: { PantrixIcon(icon).turned(by: turned) }
        )
        .buttonRepeatBehavior(repeats ? .enabled : .automatic)
    }
}

/// The row as the keyboard has it: over its top edge, or at the screen's foot where a keyboard is connected.
final class CodeKeyRowView: UIInputView {
    private let host = UIHostingController(rootView: AnyView(EmptyView()))

    init() {
        super.init(frame: CGRect(x: 0, y: 0, width: 320, height: 45), inputViewStyle: .keyboard)
        allowsSelfSizing = true
        host.view.backgroundColor = .clear
        host.sizingOptions = []
        host.safeAreaRegions = []
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        host.view.frame = bounds
        addSubview(host.view)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override var intrinsicContentSize: CGSize { CGSize(width: UIView.noIntrinsicMetric, height: 45) }

    func show(_ row: some View) { host.rootView = AnyView(row) }
}
