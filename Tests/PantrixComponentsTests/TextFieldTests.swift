import PantrixTesting
import SwiftUI
import Testing
import UIKit

@testable import PantrixComponents
@testable import PantrixFoundation

struct TextFieldTests {
    /// Types into the only field there is, letter by letter.
    private func type(_ text: String, in stage: Stage) async throws {
        let input = try #require(stage.view.inputs.first)
        _ = input.becomeFirstResponder()
        await stage.view.settle()
        for letter in text {
            input.insertText(String(letter))
            await stage.view.settle()
        }
    }

    @Test func `what is typed is the caller's text`() async throws {
        let text = Box("")
        let stage = try await Stage {
            PantrixTextField(text: Bindable(text).value, label: "Name", placeholder: "Ada", tagKey: "name")
        }
        #expect(try stage.element("TextField_name").label == "Name")
        try await type("Grace", in: stage)
        #expect(text.value == "Grace")
        #expect(stage.told == ["TextField.focus(TextField_name)"])
        text.value = "Ada"
        await stage.view.settle()
        #expect(stage.view.inputs.first?.typedText == "Ada")
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `how a text is corrected and written large is the caller's to say`() async throws {
        let stage = try await Stage {
            PantrixTextField(text: .constant(""), label: "Name")
            PantrixTextField(text: .constant(""), label: "Code")
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
        let fields = stage.view.fields
        #expect(fields.map(\.autocorrectionType) == [.default, .no])
        #expect(fields.map(\.autocapitalizationType) == [.sentences, .none])
    }

    @Test func `a limit and a transformation hold while typing`() async throws {
        let code = Box("")
        let stage = try await Stage {
            PantrixTextField(
                text: Bindable(code).value,
                label: "Code",
                maxLength: 5,
                inputTransformation: PantrixInputTransformation { $0.filter(\.isNumber) },
                outputTransformation: PantrixOutputTransformation { $0.map(String.init).joined(separator: "-") },
                tagKey: "code"
            )
        }
        try await type("1a23456", in: stage)
        #expect(code.value == "12345")
        #expect(stage.view.inputs.first?.typedText == "1-2-3-4-5")
        stage.view.inputs.first?.deleteBackward()
        await stage.view.settle()
        #expect(code.value == "1234")
        #expect(stage.view.elements.contains { $0.label == "Characters entered: 4 of 5" })
    }

    @Test func `no letter is lost where they come faster than the screen is drawn`() async throws {
        let card = Box("")
        let stage = try await Stage {
            PantrixTextField(
                text: Bindable(card).value,
                label: "Card",
                maxLength: 16,
                inputTransformation: PantrixInputTransformation { $0.filter(\.isNumber) },
                outputTransformation: PantrixOutputTransformation { text in
                    text.enumerated().map { ($0 > 0 && $0 % 4 == 0 ? " " : "") + String($1) }.joined()
                }
            )
        }
        let input = try #require(stage.view.inputs.first)
        _ = input.becomeFirstResponder()
        await stage.view.settle()
        for letter in "4212345678901234" { input.insertText(String(letter)) }
        #expect(input.typedText == "4212 3456 7890 1234", "at once, and not when the screen is drawn again")
        #expect(card.value == "4212345678901234")
        await stage.view.settle()
        #expect(input.typedText == "4212 3456 7890 1234")
        input.insertText("9")
        #expect(input.typedText == "4212 3456 7890 1234")
    }

    @Test(arguments: [PantrixLocale.english, .arabic])
    func `a text starts on its form's side, whatever it is written in`(_ locale: PantrixLocale) async throws {
        guard #available(iOS 26, *) else { return }
        for text in ["12:30", "ada@example.com", "\u{0645}\u{0631}\u{062D}\u{0628}\u{0627}"] {
            let stage = try await Stage(locale: locale) {
                PantrixTextField(text: .constant(text), label: "A")
                PantrixSecureTextField(text: .constant(text), label: "B")
                PantrixTextArea(text: .constant(text), label: "C")
            }
            let inputs = stage.view.inputs
            #expect(inputs.count == 3)
            for input in inputs {
                let side = (input as? UITextField)?.textAlignment ?? (input as? UITextView)?.textAlignment
                #expect(side == (locale == .arabic ? .right : .left), "\(text)")
            }
        }
    }

    @Test(arguments: [true, false])
    func `a text that the caller's view was drawn with takes every letter`(_ waits: Bool) async throws {
        for transform in [nil, PantrixInputTransformation { $0.uppercased() }] {
            let name = Box("ad")
            let stage = try await Stage {
                // The value of this drawing, and not the one the binding is asked at.
                let shown = name.value
                PantrixTextField(
                    text: Binding {
                        shown
                    } set: {
                        name.value = $0
                    },
                    label: "Name",
                    inputTransformation: transform
                )
            }
            let input = try #require(stage.view.fields.first)
            _ = input.becomeFirstResponder()
            await stage.view.settle()
            input.selectedTextRange = input.position(from: input.beginningOfDocument, offset: 1).flatMap {
                input.textRange(from: $0, to: $0)
            }
            for letter in "bcde" {
                input.insertText(String(letter))
                if waits { await stage.view.settle() }
            }
            await stage.view.settle()
            let wanted = transform == nil ? "abcded" : "ABCDED"
            #expect(name.value == wanted && input.text == wanted, "\(name.value) \(input.text ?? "")")
            for _ in 0..<3 { input.deleteBackward() }
            await stage.view.settle()
            #expect(name.value == wanted.prefix(2) + wanted.suffix(1) && input.text == name.value, "\(name.value)")
        }
    }

    @Test func `a caller that keeps its text keeps what is shown`() async throws {
        let stage = try await Stage {
            PantrixTextField(text: Binding(get: { "kept" }, set: { _ in }), label: "A", maxLength: 9, tagKey: "a")
        }
        try await type("x", in: stage)
        #expect(stage.view.inputs.first?.typedText == "kept")
    }

    @Test func `the cross empties the field, and goes with the text`() async throws {
        let text = Box("Ada")
        let stage = try await Stage {
            PantrixTextField(text: Bindable(text).value, label: "Name", showClearButton: true, tagKey: "name")
        }
        #expect(try stage.element("TextFieldClear_name").label == "Clear")
        try await stage.activate("TextFieldClear_name")
        #expect(text.value.isEmpty)
        #expect(stage.told.contains("TextField.clear(TextField_name)"))
        try await stage.view.settle { stage.view.inputs.first?.isFirstResponder == true }
        #expect(throws: HostedView.Missing.self) { try stage.element("TextFieldClear_name") }
    }

    @Test func `a screen reader hears what the field needs and what is wrong`() async throws {
        let stage = try await Stage {
            PantrixTextField(text: .constant("ada@"), label: "Email", required: true, tagKey: "need")
            PantrixTextField(
                text: .constant("ada@"),
                label: "Email",
                supportingText: "Enter a valid email",
                error: true,
                tagKey: "wrong"
            )
            PantrixTextField(text: .constant(""), error: true, accessibilityLabel: "Search", tagKey: "bare")
            PantrixTextField(text: .constant(""), label: "Nickname", optional: true, tagKey: "free")
        }
        #expect(try stage.element("TextField_need").label == "Email, Required")
        #expect(try stage.element("TextField_wrong").label == "Email, Enter a valid email")
        #expect(try stage.element("TextField_bare").label == "Search, Invalid input")
        #expect(try stage.element("TextField_free").label == "Nickname, Optional")
        #expect(try stage.element("TextField_wrong").value == "ada@")
    }

    @Test func `what stands before and after the text is heard with the name`() async throws {
        let stage = try await Stage {
            PantrixTextField(text: .constant("ada"), label: "Address", prefix: "https://", suffix: ".dev", tagKey: "a")
        }
        #expect(try stage.element("TextField_a").label == "Address, https://, .dev")
        #expect(try stage.element("TextField_a").value == "ada")
    }

    @Test func `an area of any number of lines stays in the height it is given`() async throws {
        let heights = Box<[String: CGFloat]>([:])
        let long = String(repeating: "word ", count: 200)
        let stage = try await Stage {
            PantrixTextArea(text: .constant(long), minLines: 2, maxLines: .max, tagKey: "a")
                .sized { heights.value["given"] = $0.height }
                .frame(height: 160)
            PantrixTextArea(text: .constant("a"), minLines: 2, maxLines: .max, tagKey: "b")
                .sized { heights.value["short"] = $0.height }
                .frame(height: 160)
        }
        #expect(heights.value["given"] == 160)
        #expect((heights.value["short"] ?? 160) < 100)
        _ = stage
    }

    @Test func `a field without a name is found`() async throws {
        let stage = try await Stage { PantrixTextField(text: .constant(""), tagKey: "a") }
        #expect(await stage.findings.settled().contains { $0.component == "TextField" })
    }

    @Test func `a read-only field is read, and a disabled one is not typed into`() async throws {
        let stage = try await Stage {
            PantrixTextField(text: .constant("ORD-1"), readOnly: true, label: "Order", tagKey: "order")
            PantrixTextField(text: .constant("A"), label: "Off", showClearButton: true, tagKey: "off").disabled(true)
        }
        #expect(try stage.element("TextField_order").value == "ORD-1")
        #expect(try !stage.element("TextField_off").isEnabled)
        #expect(stage.view.inputs.count == 1)
        #expect(throws: HostedView.Missing.self) { try stage.element("TextFieldClear_off") }
    }

    @Test func `a password is hidden until it is asked for, and hides again`() async throws {
        let text = Box("horse")
        let stage = try await Stage {
            PantrixSecureTextField(text: Bindable(text).value, label: "Password", tagKey: "password")
        }
        #expect(stage.view.fields.first?.isSecureTextEntry == true)
        #expect(try stage.element("SecureTextFieldReveal_password").label == "Show password")
        _ = stage.view.fields.first?.becomeFirstResponder()
        await stage.view.settle()
        try await stage.activate("SecureTextFieldReveal_password")
        #expect(stage.view.fields.first?.isSecureTextEntry == false)
        #expect(stage.view.fields.first?.text == "horse")
        try await stage.view.settle { stage.view.fields.first?.isFirstResponder == true }
        #expect(try stage.element("SecureTextFieldReveal_password").label == "Hide password")
        try await stage.activate("SecureTextFieldReveal_password")
        #expect(stage.view.fields.first?.isSecureTextEntry == true)
        #expect(
            stage.told.filter { $0.hasPrefix("SecureTextField.toggle") }.count == 2
                && stage.told.filter { $0.hasPrefix("SecureTextField.focus") }.count == 1,
            "the focus stays in the field"
        )
    }

    @Test func `what is typed is told to nobody`() async throws {
        let typed = Box("")
        let limit = Box(PantrixDate?.none)
        let stage = try await Stage {
            PantrixTextField(text: Bindable(typed).value, label: "A", showClearButton: true, tagKey: "a")
            PantrixFilledTextField(text: Bindable(typed).value, label: "B", tagKey: "b")
            PantrixSecureTextField(text: Bindable(typed).value, label: "C", tagKey: "c")
            PantrixFilledSecureTextField(text: Bindable(typed).value, label: "D", tagKey: "d")
            PantrixAutoResizeTextField(text: Bindable(typed).value, label: "E", tagKey: "e")
            PantrixTextArea(text: Bindable(typed).value, label: "F", minLines: 1, tagKey: "f")
            PantrixDateTextField(value: Bindable(limit).value, label: "G", tagKey: "g")
        }
        let inputs = stage.view.inputs
        #expect(inputs.count == 7)
        for input in inputs {
            _ = input.becomeFirstResponder()
            await stage.view.settle()
            input.insertText("7041")
            await stage.view.settle()
        }
        try await stage.activate("TextFieldClear_a")
        let events = stage.analytics.events
        #expect(Set(events.map(\.component)).count >= 7, "each has told that it was entered")
        let told = events.flatMap { [$0.action, $0.testTag ?? "", $0.screen ?? ""] + $0.props.flatMap { [$0, $1] } }
        #expect(told.filter { $0.contains("7041") || $0.contains("70") } == [])
    }

    @Test func `an identifier of the app's own stands in the place of a component's`() async throws {
        let stage = try await Stage {
            PantrixButton("Save", tagKey: "save") {}.accessibilityIdentifier("checkout.save")
        }
        #expect(stage.has("checkout.save"))
        #expect(!stage.has("Button_save"))
    }

    @Test func `a password has its limit, and none of its letters is said`() async throws {
        let pin = Box("")
        let stage = try await Stage {
            PantrixFilledSecureTextField(
                text: Bindable(pin).value,
                label: "PIN",
                showRevealButton: false,
                maxLength: 4,
                tagKey: "pin"
            )
            PantrixSecureTextField(text: .constant("horse"), readOnly: true, label: "Kept", tagKey: "kept")
        }
        try await type("123456", in: stage)
        #expect(pin.value == "1234")
        #expect(throws: HostedView.Missing.self) { try stage.element("FilledSecureTextFieldReveal_pin") }
        #expect(try stage.element("SecureTextField_kept").value.isEmpty)
        #expect(!stage.view.elements.contains { $0.value.contains("horse") || $0.label.contains("horse") })
    }

    @Test func `an area takes new lines, grows to its most and says how far past its limit it is`() async throws {
        let text = Box("")
        let height = Box(CGFloat.zero)
        let stage = try await Stage {
            PantrixTextArea(
                text: Bindable(text).value,
                label: "Note",
                minLines: 2,
                maxLines: 4,
                maxLength: 6,
                tagKey: "note"
            )
            .sized { height.value = $0.height }
        }
        let empty = height.value
        try await type("ab\ncd", in: stage)
        #expect(text.value == "ab\ncd")
        #expect(abs(height.value - empty) < 1, "two lines are its least")
        text.value = "a\nb\nc"
        await stage.view.settle()
        #expect(abs(height.value - empty - 24) < 1)
        text.value = "a\nb\nc\nd\ne\nf\ng"
        await stage.view.settle()
        #expect(abs(height.value - empty - 48) < 1)
        #expect(stage.view.elements.contains { $0.label == "7 over the limit" })
        #expect(try stage.element("TextArea_note").label == "Note, Too long")
    }

    @Test func `an area whose limit stops the typing`() async throws {
        let text = Box("")
        let stage = try await Stage {
            PantrixFilledTextArea(
                text: Bindable(text).value,
                label: "Note",
                maxLength: 3,
                overLimit: .block,
                tagKey: "n"
            )
        }
        try await type("abcdef", in: stage)
        #expect(text.value == "abc")
    }

    @Test func `a form's fields show its messages once they are left, and the return key sends it`() async throws {
        let form = PantrixFormState()
        let sent = Box(0)
        let stage = try await Stage {
            PantrixTextField(
                field: form.field("email", "", .notBlank("Enter your email")),
                form: form,
                label: "Email",
                supportingText: "We write rarely"
            )
            PantrixButton("Send", form: form, tagKey: "send") { sent.value += 1 }
        }
        #expect(try stage.element("TextField_email").label == "Email")
        try await stage.activate("Button_send")
        #expect(sent.value == 0)
        try await stage.view.settle { stage.view.inputs.first?.isFirstResponder == true }
        #expect(try stage.element("TextField_email").label == "Email, Enter your email")
        try await type("a", in: stage)
        #expect(try stage.element("TextField_email").label == "Email")
        #expect(form.field("email", "").value == "a")
    }

    @Test func `an area past its limit keeps its form from being sent`() async throws {
        let form = PantrixFormState()
        let stage = try await Stage {
            PantrixTextArea(field: form.field("note", "abcdef"), label: "Note", maxLength: 3)
        }
        #expect(!form.isValid)
        form.field("note", "").value = "ab"
        await stage.view.settle()
        #expect(form.isValid)
    }

    @Test func `a disabled area past its limit holds no form, which nobody could put right`() async throws {
        let form = PantrixFormState()
        let isOff = Box(false)
        let stage = try await Stage {
            PantrixTextArea(field: form.field("note", "abcdef"), label: "Note", maxLength: 3).disabled(isOff.value)
            PantrixFilledTextArea(field: form.field("more", "abcdef"), label: "More", maxLength: 3).disabled(true)
        }
        let (note, more) = (form.field("note", ""), form.field("more", ""))
        #expect(!form.validateAll() && note.error != nil && more.error == nil)
        isOff.value = true
        await stage.view.settle()
        #expect(form.isValid && note.error == nil)
        isOff.value = false
        await stage.view.settle()
        #expect(!form.isValid)
    }

    @Test func `what a screen reader calls a field is parted by the language's own mark`() async throws {
        let stage = try await Stage(locale: .arabic) {
            PantrixTextField(text: .constant(""), label: "الاسم", prefix: "@", required: true, tagKey: "name")
        }
        let label = try stage.element("TextField_name").label
        #expect(label == "الاسم، @، \(PantrixStrings.arabic.required)", "\(label)")
    }

    @Test func `a field is as wide as its place, and as its style where it has none`() async throws {
        let sizes = Box<[String: CGSize]>([:])
        let stage = try await Stage {
            PantrixTextField(text: .constant(""), label: "A").sized { sizes.value["wide"] = $0 }
            PantrixTextField(text: .constant(""), accessibilityLabel: "A").fixedSize().sized { sizes.value["own"] = $0 }
            PantrixFilledTextField(text: .constant(""), label: "A").sized { sizes.value["filled"] = $0 }
            PantrixTextField(
                text: .constant(""),
                label: "Name",
                style: PantrixTextFieldStyle(labelPlacement: .start, labelWidth: 100)
            )
            .sized { sizes.value["beside"] = $0 }
        }
        #expect(sizes.value["wide"]?.width == 402)
        #expect(sizes.value["own"] == CGSize(width: 280, height: 44))
        #expect(sizes.value["filled"] == CGSize(width: 402, height: 56))
        #expect(sizes.value["beside"] == CGSize(width: 402, height: 44))
        _ = stage
    }

    @Test func `the fields read in both themes, in the colours a screen gives them too`() async throws {
        for dark in [false, true] {
            let stage = try await Stage(dark: dark) {
                ForEach([false, true], id: \.self) { isWrong in
                    PantrixTextField(
                        text: .constant("a"),
                        label: "A",
                        placeholder: "b",
                        supportingText: "c",
                        error: isWrong,
                        prefix: "x",
                        suffix: "y"
                    ) {
                        PantrixIcon(.search)
                    }
                    PantrixFilledTextField(text: .constant("a"), label: "A", supportingText: "c", error: isWrong)
                    PantrixTextField(text: .constant("a"), label: "A").disabled(true)
                    PantrixFilledTextField(text: .constant("a"), label: "A").disabled(true)
                }
                PantrixTextField(text: .constant("a"), label: "A", style: .init(countPlacement: .label))
                    .pantrixTextFieldColors(PantrixTextFieldColors(border: .red))
            }
            #expect(await stage.findings.settled().isEmpty, "\(dark ? "dark" : "light")")
        }
    }

    @Test func `the colours of a field stand before the screen's, and those before the theme's`() {
        func look(_ own: PantrixTextFieldColors?, around: PantrixTextFieldColors, _ state: FieldState) -> FieldLook {
            FieldSkin.outlined(nil, own).look(in: PantrixThemeValues(), around: around, state: state, isOneLine: true)
        }
        let screen = PantrixTextFieldColors(border: .red, placeholder: .green)
        #expect(look(nil, around: screen, FieldState()).edge == .red)
        #expect(look(.init(border: .blue), around: screen, FieldState()).edge == .blue)
        #expect(look(.init(border: .blue), around: screen, FieldState()).placeholder == .green)
        #expect(look(nil, around: screen, FieldState(isFocused: true)).edge == PantrixColors.light.primary.color)
        #expect(look(nil, around: screen, FieldState(isFocused: true)).edgeWidth == 2)
        #expect(look(nil, around: screen, FieldState(isInError: true)).cursor == PantrixColors.light.danger.color)
        #expect(look(.init(container: .black, text: .white), around: screen, FieldState()).inkOnTheFill == .white)
    }

    @Test func `the box keeps the room of a line at any density`() {
        let preset = PantrixTextFieldStyle.preset
        for scale in [0.8, 1.0, 1.25] {
            let style = preset.scaled(by: scale)
            #expect(abs((style.height ?? 0) - (style.verticalPadding ?? 0) * 2 - 24) < 0.001)
        }
    }

    @Test func `a filled field has an outline at rest and a weight of its own where it is given them`() {
        func look(
            _ style: PantrixFilledTextFieldStyle?,
            _ colors: PantrixFilledTextFieldColors?,
            _ state: FieldState = FieldState()
        ) -> FieldLook {
            FieldSkin.filled(style, colors)
                .look(in: PantrixThemeValues(), around: PantrixTextFieldColors(), state: state, isOneLine: true)
        }
        let theme = PantrixColors.light
        let outlined = PantrixFilledTextFieldColors(outline: .red)
        #expect(look(nil, nil).edge == theme.borderHover.opacity(0))
        #expect(look(nil, outlined).edge == .red)
        #expect(look(nil, outlined, FieldState(isHovered: true)).edge == theme.borderHover)
        #expect(look(nil, outlined, FieldState(isFocused: true)).edge == theme.primary.color)
        #expect(look(nil, outlined, FieldState(isInError: true)).edge == theme.danger.color)
        #expect(look(nil, outlined, FieldState(isEnabled: false)).edge == Color.red.opacity(0))
        #expect(look(nil, nil).typed.weight == .medium)
        #expect(look(PantrixFilledTextFieldStyle(textWeight: .semibold), nil).typed.weight == .semibold)
        #expect(look(PantrixFilledTextFieldStyle(textWeight: .semibold), nil).labelStyle.weight != .semibold)
        let light = look(PantrixFilledTextFieldStyle(textRole: .callout, placeholderWeight: .light), nil)
        #expect(light.placeholderStyle.weight == .light)
        #expect(light.typed.weight == .medium)
        #expect(light.labelStyle == PantrixThemeValues().typography.callout)
    }

    @Test func `a label that stays small leaves an empty field to its placeholder`() async throws {
        let sizes = Box<[String: CGSize]>([:])
        let stage = try await Stage {
            ForEach([false, true], id: \.self) { keeps in
                PantrixFilledTextField(
                    text: .constant(""),
                    label: "E-mail",
                    placeholder: "ada@example.com",
                    style: PantrixFilledTextFieldStyle(keepsLabelRaised: keeps),
                    tagKey: "\(keeps)"
                )
                .sized { sizes.value["\(keeps)"] = $0 }
            }
        }
        #expect(try stage.element("FilledTextField_false").value.isEmpty)
        #expect(try stage.element("FilledTextField_true").value == "ada@example.com")
        #expect(sizes.value["true"] == sizes.value["false"])
        #expect(await stage.findings.settled().isEmpty)
    }
}
