import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing

@testable import PantrixComponents

struct FormTests {
    @Test func `each rule says its message where a value breaks it`() {
        #expect(PantrixRule<String>.notBlank("blank").check(" \n") == "blank")
        #expect(PantrixRule<String>.notBlank("blank").check("a") == nil)
        #expect(PantrixRule<String>.minLength(3, "short").check("ab") == "short")
        #expect(PantrixRule<String>.minLength(3, "short").check("abc") == nil)
        #expect(PantrixRule<String>.maxLength(3, "long").check("abcd") == "long")
        #expect(PantrixRule<String>.matches("[a-z]+", "letters").check("ab1") == "letters")
        #expect(PantrixRule<String>.matches("[a-z]+", "letters").check("ab") == nil)
        #expect(PantrixRule<Bool>.mustBeTrue("agree").check(false) == "agree")
        #expect(PantrixRule<Int?>.required("choose").check(nil) == "choose")
        #expect(PantrixRule<Int?>.required("choose").check(1) == nil)
        #expect(PantrixRule<Int>.satisfies("even") { $0 % 2 == 0 }.check(3) == "even")
    }

    @Test func `a field complains once it was left, and as it is corrected`() {
        let form = PantrixFormState()
        let name = form.field("name", "", .notBlank("needed"), .minLength(2, "short"))
        name.value = "a"
        #expect(name.error == nil, "nobody has left it yet")
        name.onFocusLost()
        #expect(name.error == "short")
        name.value = ""
        #expect(name.error == "needed")
        name.value = "ab"
        #expect(name.error == nil)
        #expect(form.isValid)
        #expect(form.field("name", "") === name, "a form has one field of a name")
        #expect(form.fieldIDs == ["name"])
    }

    @Test func `a form is sent once it is right, and once at a time`() async {
        let form = PantrixFormState()
        let agreed = form.field("agreed", false, .mustBeTrue("agree"))
        var sent = 0
        await form.submit { sent += 1 }
        #expect(sent == 0)
        #expect(agreed.error == "agree")
        agreed.value = true
        await form.submit {
            sent += 1
            #expect(form.isSubmitting)
            await form.submit { sent += 10 }
        }
        #expect(sent == 1)
        #expect(!form.isSubmitting)
        form.reset()
        #expect(!agreed.value)
        #expect(agreed.error == nil)
        #expect(!agreed.touched)
    }

    @Test func `a form that is not sent lets go`() async {
        struct Offline: Error {}
        let form = PantrixFormState()
        await #expect(throws: Offline.self) { try await form.submit { throw Offline() } }
        #expect(!form.isSubmitting)
    }

    @Test func `the controls of a form show its errors, and its button sends it`() async throws {
        let form = PantrixFormState()
        let sent = Box(0)
        let stage = try await Stage {
            PantrixCheckbox(field: form.field("terms", false, .mustBeTrue("Agree first")), label: "I agree")
            PantrixSwitchButton(field: form.field("news", true), label: "News")
            PantrixRadioGroup(
                field: form.field("plan", String?.none, .required("Choose one")),
                options: [.init(value: "free", label: "Free", tagKey: "free")]
            )
            PantrixRadioGroup(
                field: form.field("size", 1),
                options: [.init(value: 1, label: "One"), .init(value: 2, label: "Two", tagKey: "two")]
            )
            PantrixButton("Send", form: form, tagKey: "send") { sent.value += 1 }
        }
        #expect(try stage.element("Button_send").isEnabled)
        try await stage.activate("Button_send")
        #expect(sent.value == 0)
        #expect(stage.haptics.played == [.error])
        #expect(try stage.element("Checkbox_terms").value.contains("Invalid input"))
        #expect(stage.view.elements.contains { $0.label.contains("Choose one") })

        try await stage.activate("Checkbox_terms")
        try await stage.activate("RadioGroup_plan.RadioButton_free")
        try await stage.activate("RadioGroup_size.RadioButton_two")
        #expect(!stage.view.elements.contains { $0.label.contains("Choose one") })
        form.requestSubmit()
        #expect(sent.value == 1)
        #expect(form.field("size", 1).value == 2)
    }

    @Test func `a field that is no longer drawn is forgotten with the form's values`() async throws {
        let form = PantrixFormState()
        let isLong = Box(true)
        let stage = try await Stage {
            PantrixSwitchButton(field: form.field("a", false), label: "A")
            if isLong.value { PantrixSwitchButton(field: form.field("b", false), label: "B") }
        }
        isLong.value = false
        await stage.view.settle()
        form.reset()
        #expect(form.fieldIDs == ["a"])
    }

    @Test func `the first error is scrolled to`() async throws {
        let form = PantrixFormState()
        let place = Box(CGRect.zero)
        let stage = try await Stage {
            ScrollView {
                Color.clear.frame(height: 2000)
                PantrixCheckbox(field: form.field("far", false, .mustBeTrue("needed")), label: "Far")
                    .placed { place.value = $0 }
            }
        }
        #expect(place.value.minY > 1000)
        form.validateAll()
        #expect(form.focusFirstError())
        try await stage.view.settle { place.value.maxY < 880 }
    }

    @Test func `a field of an app's own takes the focus of its error`() async throws {
        let form = PantrixFormState()
        let stage = try await Stage {
            let code = form.field("code", "", .notBlank("needed"))
            TextField("Code", text: Bindable(code).value).pantrixFormField(code)
        }
        form.validateAll()
        #expect(form.focusFirstError())
        try await stage.view.settle { stage.view.fields.first?.isFirstResponder == true }
        form.reset()
        #expect(!form.focusFirstError())
    }
}
