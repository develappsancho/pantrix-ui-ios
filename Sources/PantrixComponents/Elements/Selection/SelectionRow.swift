import PantrixFoundation
import SwiftUI

/// Where a checkbox's box, a radio button's ring or a switch's track stands beside its label.
public enum PantrixControlPosition: CaseIterable, Hashable, Sendable {
    /// Before the label, at the row's start.
    case start
    /// After the label, at the end of the width the row is given. The label and its help wrap in what the control
    /// leaves.
    case end
}

/// What a control in a row says beside itself.
struct SelectionWords {
    var label: String?
    var supportingText: String?
    var isInError = false
    var labelStyle: PantrixTextStyle
    var supportingStyle: PantrixTextStyle
    var controlPosition: PantrixControlPosition
    /// The control's name for a screen reader, in place of what is written.
    var accessibilityLabel: String?
}

/// A control and what is written beside it, pressed as one: what a checkbox, a radio button and a switch share.
///
/// The control stands on the first line of the text, as a bullet does: in the middle of a label and its help, or of a
/// label that runs to a second line, it would be the control of neither.
struct SelectionRow<Control: View>: View {
    private var around = Surroundings()
    @Environment(\.dynamicTypeSize) private var typeSize
    private let component: String
    private let words: SelectionWords
    private let value: String
    private let tag: String?
    private let press: (() -> Void)?
    private let control: (PressState) -> Control

    /// - Parameters:
    ///   - component: The component's name without `Pantrix`.
    ///   - words: What is written beside the control.
    ///   - value: The control's state in words, or nothing where its traits say it.
    ///   - tag: The control's automation tag.
    ///   - press: What a press does, or nil for a control that only shows what was chosen.
    ///   - control: The control itself: a box, a ring, a track.
    init(
        component: String,
        words: SelectionWords,
        value: String = "",
        tag: String?,
        press: (() -> Void)?,
        @ViewBuilder control: @escaping (PressState) -> Control
    ) {
        self.component = component
        self.words = words
        self.value = value
        self.tag = tag
        self.press = press
        self.control = control
    }

    var body: some View {
        let theme = around.theme
        // Said, and not only shown: a screen reader does not see the danger role's colour.
        let state = [value, words.isInError ? theme.strings.invalidInput : ""].filter { !$0.isEmpty }
        pressed
            .modifier(AccessibilityName(words.accessibilityLabel))
            .accessibilityValue(state.joined(separator: theme.strings.listSeparator))
            .checkName(component, name: words.accessibilityLabel ?? words.label ?? "")
            .pantrixTestTag(tag)
    }

    @ViewBuilder
    private var pressed: some View {
        let theme = around.theme
        let least = theme.platform.minTouchTarget
        // Room for the focus ring, which stands past the control.
        let edge = theme.spacing.xs
        if let press {
            Button(action: press) { EmptyView() }
                .buttonStyle(
                    PressStyle { _, state in
                        row(state)
                            .padding(edge)
                            .background { PressCover(state: state, ink: theme.colors.onSurface, shape: .rectangle) }
                            .minTouchTarget(least)
                    }
                )
        } else {
            // It has the room of one that is pressed, so that a row does not move as it comes to be only for reading.
            row(PressState()).padding(edge).frame(minWidth: least, minHeight: least)
                .accessibilityElement(children: .combine)
        }
    }

    @ViewBuilder
    private func row(_ state: PressState) -> some View {
        if words.label == nil, words.supportingText == nil {
            control(state)
        } else {
            let gap = around.theme.spacing.sm
            HStack(alignment: .firstTextBaseline, spacing: gap) {
                if words.controlPosition == .start { onTheFirstLine(control(state)) }
                text
                if words.controlPosition == .end {
                    Spacer(minLength: 0)
                    onTheFirstLine(control(state))
                }
            }
        }
    }

    private func onTheFirstLine(_ control: some View) -> some View {
        let style = words.label == nil ? words.supportingStyle : words.labelStyle
        let baseline = style.resolved(for: typeSize).baseline
        return control.alignmentGuide(.firstTextBaseline) { $0.height / 2 + baseline }
    }

    private var text: some View {
        let colors = around.colors
        let isEnabled = around.isEnabled
        return VStack(alignment: .leading, spacing: around.theme.spacing.xs) {
            if let label = words.label {
                PantrixText(
                    label,
                    style: words.labelStyle,
                    color: isEnabled ? nil : colors.textDisabled,
                    textAlign: .leading,
                    role: .label
                )
            }
            if let help = words.supportingText {
                // The colour is the only thing that tells a message from help, so it comes from the state.
                PantrixText(
                    help,
                    style: words.supportingStyle,
                    color: !isEnabled
                        ? colors.textDisabled
                        : words.isInError ? colors.danger.color : words.supportingStyle.color ?? colors.textSecondary,
                    textAlign: .leading
                )
            }
        }
    }
}
