import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What a form is made of but its fields, to be tried until each has a page of its own.
struct ElementsPage: View {
    var body: some View {
        Page("Elements") {
            Part("Choices") { Selections() }
            Part("Form") { SignUp() }
            Part("Files") { Files() }
        }
    }
}

private struct Selections: View {
    @State private var remembers = true
    @State private var isOn = false
    @State private var plan = "pro"
    @State private var span = "week"

    var body: some View {
        PantrixCheckbox(checked: $remembers, label: String(localized: "Remember me"), tagKey: "remember")
        PantrixSwitchButton(
            checked: $isOn,
            label: String(localized: "Notifications"),
            supportingText: String(localized: "Once a day at the most"),
            controlPosition: .end,
            tagKey: "notifications"
        )
        PantrixRadioGroup(
            options: [
                .init(value: "free", label: String(localized: "Free"), tagKey: "free"),
                .init(value: "pro", label: String(localized: "Professional"), tagKey: "pro"),
                .init(value: "team", label: String(localized: "Team"), enabled: false, tagKey: "team")
            ],
            selected: $plan,
            label: String(localized: "Plan"),
            tagKey: "plan"
        )
        PantrixSegmentButton(
            options: [
                .init(value: "day", label: String(localized: "Day"), tagKey: "day"),
                .init(value: "week", label: String(localized: "Week"), tagKey: "week"),
                .init(value: "month", label: String(localized: "Month"), tagKey: "month")
            ],
            selected: $span,
            accessibilityLabel: String(localized: "Span"),
            tagKey: "span"
        )
    }
}

private struct SignUp: View {
    @State private var form = PantrixFormState()
    @State private var isSent = false

    var body: some View {
        PantrixCheckbox(
            field: form.field("terms", false, .mustBeTrue(String(localized: "Accept the terms to go on"))),
            label: String(localized: "I accept the terms")
        )
        PantrixRadioGroup(
            field: form.field("pay", String?.none, .required(String(localized: "Choose how to pay"))),
            options: [
                .init(value: "card", label: String(localized: "Card"), tagKey: "card"),
                .init(value: "transfer", label: String(localized: "Bank transfer"), tagKey: "transfer")
            ],
            orientation: .horizontal
        )
        PantrixButton(String(localized: "Send"), form: form, tagKey: "send") {
            Task { await form.submit { isSent = true } }
        }
        if isSent { PantrixText(String(localized: "It is sent"), tagKey: "sent") }
    }
}

private struct Files: View {
    @State private var files: [PantrixFile] = []
    @State private var problem: String?

    var body: some View {
        PantrixFileDrop(
            accept: [.pdf, .images],
            multiple: true,
            maxSize: 10_000_000,
            supportingText: problem ?? String(localized: "PDF or a picture, up to 10 MB"),
            error: problem != nil,
            tagKey: "files"
        ) {
            files += $0
            problem = nil
        } onRejected: { rejected in
            problem = String(localized: "Not taken: \(rejected.map(\.file.name).formatted())")
        }
        ForEach(files, id: \.name) { file in
            PantrixFileItem(name: file.name, size: file.size, tagKey: file.name) {
                files.removeAll { $0.name == file.name }
            }
        }
    }
}
