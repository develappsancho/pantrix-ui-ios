import PantrixFoundation
import SwiftUI
import UIKit

/// What a screen reader hears a field to be that is not typed into: a text, or the button that opens its picker.
private struct OpenedByItsWords: ViewModifier {
    let picker: FieldInput.Picker?

    func body(content: Content) -> some View {
        if let picker {
            content.accessibilityAddTraits(.isButton).accessibilityAction { picker.open(false) }
        } else {
            content.accessibilityAddTraits(.isStaticText)
        }
    }
}

/// Which of a field's two ways to be typed into has the focus.
enum FieldPart: Hashable {
    /// The one that shows what is typed.
    case shown
    /// The one that shows dots.
    case hidden
}

/// What a person types in: the system's own field, with what a field does to a text as it is typed.
struct FieldText: View {
    @Binding var text: String
    let input: FieldInput
    /// Whether the text is drawn as dots.
    let isHidden: Bool
    /// What a screen reader calls the field.
    let name: String
    let hint: String
    let placeholder: String?
    let cursor: Color
    let tag: String?
    let focus: FocusState<FieldPart?>.Binding
    let submit: () -> Void

    /// What the field shows: the text as `outputTransformation` shows it.
    @State private var shown: String
    /// Whether the text the system's field tells of is the one that was just put in it.
    @State private var isCorrecting = false
    /// The text that was handed over and is not seen back yet.
    @State private var handed = Handed()
    /// How many times a text was, for the view to be drawn anew and look at what the caller kept of the last.
    @State private var handovers = 0

    /// A text on its way to the caller. One whose binding holds a value its view was drawn with gives the old text
    /// until it is drawn anew, as one that keeps its text does for good: until then what was typed stands.
    private final class Handed {
        var text: String?
    }

    init(
        text: Binding<String>,
        input: FieldInput,
        isHidden: Bool,
        name: String,
        hint: String,
        placeholder: String?,
        cursor: Color,
        tag: String?,
        focus: FocusState<FieldPart?>.Binding,
        submit: @escaping () -> Void
    ) {
        _text = text
        self.input = input
        self.isHidden = isHidden
        self.name = name
        self.hint = hint
        self.placeholder = placeholder
        self.cursor = cursor
        self.tag = tag
        self.focus = focus
        self.submit = submit
        _shown = State(initialValue: input.rules.shown(text.wrappedValue))
    }

    var body: some View {
        field
            .textFieldStyle(.plain)
            .modifier(StartOfTheLayout())
            .tint(cursor)
            .accessibilityLabel(name)
            .accessibilityHint(hint)
            .pantrixTestTag(tag)
            .onReceive(Self.edits(UITextField.textDidChangeNotification)) { correct($0.object as? UITextField) }
            .onReceive(Self.edits(UITextView.textDidChangeNotification)) { correct($0.object as? UITextView) }
            .onChange(of: shown) { typed() }
            .onChange(of: input.rules.shown(text)) { _, next in if handed.text == nil, next != shown { show(next) } }
            .onChange(of: handovers) {
                handed.text = nil
                let kept = input.rules.shown(text)
                if kept != shown { show(kept) }
            }
            .onSubmit(submit)
    }

    @ViewBuilder
    private var field: some View {
        // Drawn by the box, in its own place: this one is what a screen reader hears of an empty field.
        // Without one SwiftUI would show the field's name there.
        let prompt = Text(placeholder ?? "").foregroundStyle(.clear)
        if input.isReadOnly {
            ReadOnlyText(
                text: isHidden ? String(repeating: "\u{2022}", count: text.count) : shown,
                isOneLine: input.isOneLine
            )
            .accessibilityElement(children: .ignore)
            .accessibilityValue(isHidden ? "" : shown.isEmpty ? placeholder ?? "" : shown)
            .modifier(OpenedByItsWords(picker: input.picker))
        } else if isHidden {
            SecureField(name, text: $shown, prompt: prompt).focused(focus, equals: .hidden)
        } else if input.kind == .plain {
            // How it is corrected and what is written large in it is for the caller's own modifiers to say.
            typedInto(prompt).focused(focus, equals: .shown)
        } else {
            typedInto(prompt)
                // A password that is shown is still no word to correct or to learn.
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .focused(focus, equals: .shown)
        }
    }

    @ViewBuilder
    private func typedInto(_ prompt: Text) -> some View {
        if input.isOneLine {
            if let selection = input.selection {
                TextField(name, text: $shown, selection: selection, prompt: prompt)
            } else {
                TextField(name, text: $shown, prompt: prompt)
            }
        } else {
            // Not SwiftUI's text field with an axis: an attached keyboard's return key would leave it, and here it is a
            // new line.
            Group {
                if let selection = input.selection {
                    TextEditor(text: $shown, selection: selection)
                } else {
                    TextEditor(text: $shown)
                }
            }
            .textEditorStyle(.plain)
            .scrollContentBackground(.hidden)
            .scrollBounceBehavior(.basedOnSize)
            // The room UIKit leaves round a text of its own, which the box has already.
            .padding(.horizontal, -Self.inset.width)
            .padding(.vertical, -Self.inset.height)
            .mask { Rectangle().padding(.horizontal, -Self.inset.width) }
        }
    }

    private static let inset = CGSize(width: 5, height: 8)

    /// The edits of the system's fields, told as they are made.
    private static func edits(_ name: Notification.Name) -> NotificationCenter.Publisher {
        NotificationCenter.default.publisher(for: name)
    }

    /// Puts what an edit comes to in the system's own field at once, before the next letter is typed. SwiftUI would do
    /// it once it draws again, and a letter that came in between, from a scanner or an attached keyboard, would be
    /// lost.
    private func correct(_ field: (some CorrectedField)?) {
        guard let field, !input.rules.isPlain, !isCorrecting, focus.wrappedValue != nil, field.isFirstResponder,
            // A word that is still put together, as in Japanese, is left alone until it is done.
            field.markedTextRange == nil
        else { return }
        let typed = field.content
        let edit = FieldEdit(of: latest, typed: typed, typedCaret: field.caret, rules: input.rules)
        let next = input.rules.shown(handOver(edit.text))
        guard next != typed else { return }
        isCorrecting = true
        field.take(next, caret: next.utf16.distance(from: next.startIndex, to: edit.place(in: next)))
        isCorrecting = false
    }

    /// Takes what was typed into the text, and shows what came of it where that is something else.
    private func typed() {
        guard shown != input.rules.shown(latest) else { return }
        let after = input.rules.shown(handOver(FieldEdit(of: latest, typed: shown, rules: input.rules).text))
        if after != shown { show(after) }
    }

    /// The text as the last edit left it.
    private var latest: String { handed.text ?? text }

    /// Gives the caller a text, and tells what is to be shown: what the caller made of it, where it says so at once.
    private func handOver(_ next: String) -> String {
        guard next != latest else { return next }
        let before = text
        text = next
        let kept = text
        handed.text = kept == before && kept != next ? next : nil
        handovers += 1
        return handed.text ?? kept
    }

    /// Shows a text that was not typed. The caret goes to its end: where it stood may be no place in it.
    private func show(_ next: String) {
        shown = next
        input.selection?.wrappedValue = TextSelection(insertionPoint: next.endIndex)
    }
}

/// One of UIKit's own fields, whose text is put right as it is typed.
private protocol CorrectedField: UIView, UITextInput {
    var content: String { get }

    /// Puts a text in the field.
    ///
    /// - Parameters:
    ///   - text: The text.
    ///   - caret: Where the caret stands in it, as UIKit counts letters.
    func take(_ text: String, caret: Int)
}

extension CorrectedField {
    /// How many characters stand before the caret, or nil while there is none.
    fileprivate var caret: Int? {
        guard let selected = selectedTextRange else { return nil }
        return text(in: textRange(from: beginningOfDocument, to: selected.end) ?? selected)?.count
    }

    fileprivate func putCaret(at offset: Int) {
        guard let place = position(from: beginningOfDocument, offset: offset) else { return }
        selectedTextRange = textRange(from: place, to: place)
    }
}

extension UITextField: CorrectedField {
    fileprivate var content: String { text ?? "" }

    fileprivate func take(_ text: String, caret: Int) {
        self.text = text
        putCaret(at: caret)
        sendActions(for: .editingChanged)
    }
}

extension UITextView: CorrectedField {
    fileprivate var content: String { text }

    fileprivate func take(_ text: String, caret: Int) {
        // In the type of what stands there, which setting the text by itself would lose.
        textStorage.replaceCharacters(in: NSRange(location: 0, length: textStorage.length), with: text)
        putCaret(at: caret)
        delegate?.textViewDidChange?(self)
    }
}

/// Has a field start where the screen's lines do, in whichever direction its own text is written: an e-mail address in
/// an Arabic form stands at the right, under its label. The system's field would follow the text, and does before iOS
/// 26.
private struct StartOfTheLayout: ViewModifier {
    func body(content: Content) -> some View {
        let atTheStart = content.multilineTextAlignment(.leading)
        if #available(iOS 26, *) { atTheStart.multilineTextAlignment(strategy: .layoutBased) } else { atTheStart }
    }
}

/// A text that is read and copied, and not typed into.
private struct ReadOnlyText: View {
    let text: String
    let isOneLine: Bool

    var body: some View {
        ScrollView(isOneLine ? .horizontal : .vertical) {
            Text(text)
                .lineLimit(isOneLine ? 1 : nil)
                .textSelection(.enabled)
                .frame(maxWidth: isOneLine ? nil : .infinity, alignment: .leading)
        }
        .scrollIndicators(isOneLine ? .hidden : .automatic)
        .scrollBounceBehavior(.basedOnSize, axes: [.horizontal, .vertical])
    }
}

/// Puts a field's text and its placeholder in one place, as tall as its lines ask for.
struct FieldLines: Layout {
    /// The least and the most the lines are tall.
    let height: ClosedRange<CGFloat>
    /// How tall the text is in a width, for a field of several lines, which takes all the height it is given.
    let textHeight: (@Sendable (CGFloat) -> CGFloat)?
    /// Whether the place is as tall as it may be, whatever is in it: a text that was set smaller to fit fills it.
    var fills = false

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        if fills, height.upperBound < .infinity { return CGSize(width: width, height: height.upperBound) }
        let tallest = subviews.indices.map { tall(subviews[$0], isText: $0 == 0, in: width) }.max() ?? 0
        // A text that may be as tall as it likes stays in the height it is given, and scrolls in it.
        let given = height.upperBound < .infinity ? nil : proposal.height.map { max($0, height.lowerBound) }
        return CGSize(width: width, height: min(max(tallest, height.lowerBound), given ?? height.upperBound))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (index, subview) in subviews.enumerated() {
            let own = tall(subview, isText: index == 0, in: bounds.width)
            let isOneLine = textHeight == nil
            // A text of several lines has the whole place, so that a press under its last line goes to it.
            let given = isOneLine ? own : index == 0 ? bounds.height : min(own, bounds.height)
            subview.place(
                at: CGPoint(x: bounds.minX, y: isOneLine ? bounds.midY - given / 2 : bounds.minY),
                proposal: ProposedViewSize(width: bounds.width, height: given)
            )
        }
    }

    private func tall(_ subview: Subviews.Element, isText: Bool, in width: CGFloat) -> CGFloat {
        if isText, let textHeight { return textHeight(width) }
        return subview.sizeThatFits(ProposedViewSize(width: width, height: nil)).height
    }
}
