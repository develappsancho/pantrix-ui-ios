import Accessibility
import PantrixFoundation
import SwiftUI

/// What stands round a field's box: its label over it or beside it, and its help, its message and its count under it.
struct FieldShell<Box: View>: View {
    let look: FieldLook
    let parts: FieldParts
    /// The help under the box, or the message of the form's field.
    let supportingText: String?
    /// How many characters the field's text has.
    var count = 0
    /// How wide the field is where its place asks for no width, or nil for the style's.
    var idealWidth: CGFloat?
    /// What a press on the label over the box or beside it does, or nil for nothing.
    var pressLabel: (() -> Void)?
    @ViewBuilder let box: Box
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let gap = theme.spacing.xs
        if look.isFilled {
            VStack(alignment: .leading, spacing: gap) {
                box
                underTheBox(hasCount: true)
            }
            .fieldWidth(idealWidth ?? look.width)
        } else if let column = look.labelColumn, let label = parts.label {
            HStack(alignment: .top, spacing: look.labelGap) {
                VStack(alignment: .leading, spacing: gap) {
                    name(label)
                    word
                    if look.isCountAtLabel { characterCount }
                }
                // In the middle of the box's first line, and no higher than its top where it is taller.
                .frame(width: column, alignment: .leading)
                .frame(minHeight: look.height)
                VStack(alignment: .leading, spacing: gap) {
                    box
                    underTheBox(hasCount: !look.isCountAtLabel)
                }
                .fieldWidth(idealWidth ?? look.width)
            }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                if let label = parts.label {
                    HStack(alignment: .bottom, spacing: theme.spacing.sm) {
                        name(label).frame(maxWidth: .infinity, alignment: .leading)
                        word
                        if look.isCountAtLabel { characterCount }
                    }
                    .padding(.bottom, look.labelGap)
                }
                box
                underTheBox(hasCount: !look.isCountAtLabel || parts.label == nil).padding(.top, gap)
            }
            .fieldWidth(idealWidth ?? look.width)
        }
    }

    /// The label for the eye: a screen reader hears it as the field's own name.
    private func name(_ label: String) -> some View {
        PantrixText(label, style: look.labelStyle, color: look.label, textAlign: .leading, role: .decorative)
            .contentShape(.rect)
            .gesture(TapGesture().onEnded { pressLabel?() }, isEnabled: pressLabel != nil)
    }

    @ViewBuilder
    private var word: some View {
        if let word = parts.needed(in: theme.strings) {
            PantrixText(word, style: theme.typography.caption, color: look.count, role: .decorative)
        }
    }

    @ViewBuilder
    private func underTheBox(hasCount: Bool) -> some View {
        let countIsHere = hasCount && parts.countLimit != nil
        if supportingText != nil || countIsHere {
            HStack(alignment: .top, spacing: theme.spacing.sm) {
                PantrixText(
                    supportingText ?? "",
                    style: look.supportingStyle,
                    color: look.supporting,
                    textAlign: .leading,
                    role: .decorative
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                if countIsHere { characterCount }
            }
        }
    }

    @ViewBuilder
    private var characterCount: some View {
        if let limit = parts.countLimit {
            CharacterCount(
                count: count,
                limit: limit,
                isInWords: parts.countsInWords,
                color: isEnabled && count > limit ? look.error : look.count
            )
        }
    }
}

extension FieldParts {
    /// Whether the field has to be filled in, in a word, or nil where nothing is said of it.
    func needed(in strings: PantrixStrings) -> String? {
        isRequired ? strings.required : isOptional ? strings.optional : nil
    }
}

extension View {
    /// Gives a field the width of its place, and its own where its place asks for none.
    fileprivate func fieldWidth(_ width: CGFloat) -> some View {
        frame(minWidth: 0, idealWidth: width, maxWidth: .infinity, alignment: .leading)
    }
}

/// How many of its characters a text has, and how far past its limit it is.
private struct CharacterCount: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isTypedInto = false
    let count: Int
    let limit: Int
    let isInWords: Bool
    let color: Color

    var body: some View {
        let strings = theme.strings
        let over = count - limit
        PantrixText(
            isInWords && over > 0
                ? strings.overLimit(over) : "\(strings.number(count))/\(strings.number(limit))",
            style: theme.typography.footnote,
            color: color,
            maxLines: 1
        )
        .fixedSize()
        .accessibilityLabel(said)
        // Told at the limit alone, and once the typing pauses: a person who types hears each letter as well. A field
        // that comes up with a long text says nothing by itself.
        .onChange(of: count) { isTypedInto = true }
        .task(id: isTypedInto ? count : nil) {
            guard isTypedInto, count >= limit, (try? await Task.sleep(for: .seconds(1))) != nil else { return }
            AccessibilityNotification.Announcement(said).post()
        }
    }

    private var said: String {
        isInWords && count > limit
            ? theme.strings.overLimit(count - limit) : theme.strings.characterCount(count, max: limit)
    }
}
