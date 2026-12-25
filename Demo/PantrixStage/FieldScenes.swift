import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Fields that are gone through by the keys, and one that opens a calendar.
struct FieldsScene: View {
    @State private var name = ""
    @State private var secret = ""
    @State private var day: PantrixDate?
    @State private var note = ""
    @State private var sent = 0

    var body: some View {
        SceneFrame("\(name)|\(secret)|\(day?.description ?? "none")|\(note)|\(sent)") {
            PantrixTextField(text: $name, label: "Name", showClearButton: true, tagKey: "name")
            PantrixSecureTextField(text: $secret, label: "Secret", tagKey: "secret")
            PantrixDateTextField(value: $day, label: "Day", tagKey: "day")
            PantrixTextArea(text: $note, label: "Note", tagKey: "note").onSubmit { sent += 1 }
        }
    }
}

/// An editor of code, whose shortcuts are its own.
struct EditorScene: View {
    @State private var code = PantrixCodeEditorState("one\ntwo\nthree")

    var body: some View {
        SceneFrame(code.text.replacing("\n", with: "/")) {
            PantrixCodeEditor(code, syntax: PantrixCodeSyntax(lineComment: "//"), tagKey: "code").frame(height: 240)
        }
    }
}

/// Code with marks: one whose message has an action, and two that are only told to a screen reader.
struct MarksScene: View {
    @State private var code = PantrixCodeEditorState("let name = 1\nlet old = 2\nlet last = 3")
    @State private var fixed = 0

    var body: some View {
        SceneFrame("fixed \(fixed)") {
            PantrixCodeEditor(
                code,
                lineMarks: [0: PantrixCodeMark(.info, gutter: "~", description: "Changed")],
                rangeMarks: [
                    PantrixCodeRangeMark(
                        4..<8,
                        PantrixCodeMark(
                            .danger,
                            message: "Too short a name.",
                            actions: [PantrixCodeMarkAction("Rename") { fixed += 1 }]
                        )
                    ),
                    PantrixCodeRangeMark(29..<33, PantrixCodeMark(.neutral, description: "Unused"), style: .highlight)
                ],
                tagKey: "code"
            )
            .frame(height: 240)
        }
    }
}
