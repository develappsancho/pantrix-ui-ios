import PantrixFoundation
import SwiftUI

/// A field a value is typed into in digits or chosen from a picker, however it is drawn and whatever kind of value it
/// takes: a text field with a button at the box's end that opens the picker.
///
/// What is typed makes the field's value: the one the digits name where the field takes it, and nil for anything else.
/// The digits are the field's own while they make its value. One that is set from outside, or chosen in the picker, is
/// written in in their place.
struct PickerField<Kind: PickerKind, Leading: View>: View {
    private let component: String
    private let asked: Kind
    @Binding private var value: Kind.Value?
    private let given: PickerTyping?
    private let field: (any AnyFormField)?
    private let form: PantrixFormState?
    private let isReadOnly: Bool
    private let words: PickerWords
    private let skin: FieldSkin
    private let leading: Leading
    private let tagKey: String?
    private var around = Surroundings()
    @State private var own = PickerTyping()
    @State private var isOpen = false
    /// Whether the keys opened the picker. Whoever types goes on typing once it is closed, and whoever pressed does
    /// not: the keyboard on the screen would cover what they look at.
    @State private var isOpenByKeys = false
    @State private var returns = 0
    @State private var isFocused = false
    @State private var place = AnchorPlace()
    @Environment(\.pantrixClock) private var clock

    /// - Parameters:
    ///   - component: The component's name without `Pantrix`.
    ///   - kind: What is typed and chosen.
    ///   - value: The field's value, or nil for none.
    ///   - typing: What is typed, where the caller keeps it, or nil for a field that keeps it itself.
    ///   - field: The form's field the value is, or nil.
    init(
        _ component: String,
        kind: Kind,
        value: Binding<Kind.Value?>,
        typing: PickerTyping? = nil,
        field: (any AnyFormField)? = nil,
        form: PantrixFormState? = nil,
        isReadOnly: Bool,
        words: PickerWords,
        skin: FieldSkin,
        leading: Leading,
        tagKey: String?
    ) {
        self.component = component
        asked = kind
        _value = value
        given = typing
        self.field = field
        self.form = form
        self.isReadOnly = isReadOnly
        self.words = words
        self.skin = skin
        self.leading = leading
        self.tagKey = tagKey
    }

    private var kind: Kind { asked.resolved(around.theme.locale, clock) }

    private var typing: PickerTyping { given ?? own }

    /// Whether the person is at the field: in its text or in its picker.
    private var isEngaged: Bool { isFocused || isOpen }

    /// What the digits make that the field takes.
    private var taken: Kind.Value? {
        let typed = kind.read(typing.digits, isAfterNoon: typing.isAfterNoon, beside: value)
        return typed.value.flatMap { kind.takes($0) ? $0 : nil }
    }

    /// Whether what was typed is what the field shows: it makes the field's value.
    private var isTyped: Bool { taken == value }

    /// The digits the field shows.
    private var digits: String { isTyped ? typing.digits : value.map(kind.digits) ?? "" }

    /// The half of the day they are of.
    private var isAfterNoon: Bool {
        (isTyped ? nil : value.flatMap(kind.isAfterNoon)) ?? typing.isAfterNoon
    }

    var body: some View {
        let strings = around.theme.strings
        let kind = kind
        FieldCore(
            component,
            text: Binding {
                digits
            } set: {
                type($0)
            },
            field: field,
            form: form,
            error: words.error || problem != nil,
            parts: parts(strings),
            input: input(strings),
            skin: skin,
            leading: leading,
            trailing: PickerButtons(
                button: kind.buttonIcon,
                name: kind.buttonName(in: strings),
                tag: around.tag(component + kind.buttonPart, tagKey),
                beside: kind.beside(
                    isAfterNoon: isAfterNoon,
                    isReadOnly: isReadOnly,
                    tag: around.tag("\(component)Period", tagKey),
                    turn: { turn(toAfterNoon: !isAfterNoon) }
                ),
                open: { open() }
            ),
            tagKey: tagKey
        )
        .numberKeyboard(withReturnKey: true)
        .submitLabel(.done)
        .modifier(
            PickerHost(
                isOpen: Binding {
                    isOpen && around.isEnabled
                } set: {
                    isOpen = $0
                },
                presentation: kind.presentation,
                name: words.label ?? words.accessibilityLabel ?? kind.buttonName(in: strings),
                place: place,
                tagKey: tagKey
            ) { fills in
                kind.picker(value: value, fills: fills, tagKey: tagKey, choose: chosen)
                    // Not as it closes: until it is off the window it holds the keys itself.
                    .onDisappear { if !isOpen, isOpenByKeys { returns += 1 } }
            }
        )
        .onChange(of: around.isEnabled) { isOpen = false }
        .onChange(of: told, initial: true) { field?.typedProblem = told.problem }
        .onChange(of: isEngaged) { if !isEngaged { field?.onFocusLost() } }
        .onDisappear { field?.typedProblem = nil }
        .onChange(of: digits, initial: true) { writeIn() }
        .onChange(of: value) { writeIn() }
        .onChange(of: field?.resets) { [value] in
            // What was typed and made no value goes. A value it was put back to is written in as any other is.
            if value == nil { write("", isAfterNoon: isAfterNoon) }
        }
        .onChange(of: typing.namedHalf) { _, half in if let half { turn(toAfterNoon: half) } }
    }

    // MARK: What it says

    /// What the field itself finds wrong with what is typed.
    private var problem: String? { problem(isEngaged: isEngaged) }

    /// What is wrong with it for whoever is not typing any more, which a form asks for: half a date is no date.
    private var problemOnceLeft: String? { problem(isEngaged: false) }

    /// What the form is told of what is typed: nothing while the field is disabled, where nobody can put it right.
    private var told: ToldProblem {
        ToldProblem(problem: around.isEnabled ? problemOnceLeft : nil, resets: field?.resets)
    }

    private func problem(isEngaged: Bool) -> String? {
        let typed = kind.read(digits, isAfterNoon: isAfterNoon, beside: value)
        return kind.problem(typed, isEngaged: isEngaged, in: around.theme.strings)
    }

    private func parts(_ strings: PantrixStrings) -> FieldParts {
        let pattern = kind.pattern(in: strings)
        return FieldParts(
            label: words.label,
            placeholder: words.placeholder ?? pattern,
            supportingText: words.error ? words.supportingText ?? problem : problem ?? words.supportingText,
            accessibilityLabel: words.accessibilityLabel,
            showsClearButton: words.showsClearButton,
            placeholderSaid: words.placeholder ?? pattern == pattern ? kind.partsSaid(in: strings) : nil
        )
    }

    private func input(_ strings: PantrixStrings) -> FieldInput {
        FieldInput(
            rules: kind.rules(typing, strings),
            isReadOnly: isReadOnly,
            picker: .init(place: place, returns: returns, open: open) { isFocused = $0 }
        )
    }

    // MARK: What happens

    /// Takes the digits after an edit: the value they make is the field's now.
    private func type(_ digits: String) {
        write(digits, isAfterNoon: typing.namedHalf ?? isAfterNoon)
    }

    /// Makes the digits those of the other half of the day.
    private func turn(toAfterNoon isAfterNoon: Bool) {
        write(digits, isAfterNoon: isAfterNoon)
    }

    /// Writes a value that was set from outside in as typed. One the field does not take leaves it with no value, and
    /// with what is wrong with it.
    private func writeIn() {
        if !isTyped { write(digits, isAfterNoon: isAfterNoon) }
    }

    private func write(_ digits: String, isAfterNoon: Bool) {
        typing.digits = digits
        typing.isAfterNoon = isAfterNoon
        typing.namedHalf = nil
        if value != taken { value = taken }
    }

    private func open(byKeys: Bool = false) {
        guard around.isEnabled, !isOpen else { return }
        isOpen = true
        isOpenByKeys = byKeys
        around.track(component, "open", tag: around.tag(component, tagKey))
    }

    private func chosen(_ chosen: Kind.Value) {
        write(kind.digits(of: chosen), isAfterNoon: kind.isAfterNoon(chosen) ?? false)
        if value != chosen { value = chosen }
        if kind.closesOnChoice { isOpen = false }
        around.track(component, "select", tag: around.tag(component, tagKey))
    }
}

/// What is wrong with what is typed, as a form is told it. A form's field that is put back forgets it, and is told
/// anew.
private struct ToldProblem: Equatable {
    let problem: String?
    let resets: Int?
}

/// What stands at the end of a field's box: the button that opens its picker, and what the kind of field has beside
/// it.
private struct PickerButtons<Beside: View>: View {
    let button: PantrixVector
    let name: String
    let tag: String?
    let beside: Beside
    let open: () -> Void
    @Environment(\.fieldLook) private var look

    var body: some View {
        HStack(spacing: 0) {
            beside
            FieldButton(icon: button, name: name, look: look.wrappedValue, tag: tag, action: open)
        }
    }
}
