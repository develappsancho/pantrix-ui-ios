import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The choices the arrow keys go through.
struct KeysScene: View {
    @State private var size = 1
    @State private var view = "day"
    @State private var tab = 0
    @State private var isOn = false

    var body: some View {
        SceneFrame("\(size) \(view) \(tab) \(isOn ? "on" : "off")") {
            PantrixRadioGroup(
                options: (1..<4).map { .init(value: $0, label: "Size \($0)", tagKey: "\($0)") },
                selected: $size,
                tagKey: "size"
            )
            PantrixSegmentButton(
                options: ["day", "week", "month"].map { .init(value: $0, label: $0.capitalized, tagKey: $0) },
                selected: $view,
                tagKey: "view"
            )
            PantrixTabs(
                tabs: ["One", "Two", "Three"].map { PantrixTabItem(label: $0, tagKey: $0) },
                selectedIndex: $tab,
                tagKey: "tabs"
            )
            PantrixSwitchButton(checked: $isOn, label: "Wi-Fi", tagKey: "wifi")
        }
    }
}

/// Two panes with a handle between them, and one beside the page that goes into a sheet where the window is narrow.
struct PanesScene: View {
    @State private var size = PantrixPaneSize.fraction(0.5)
    @State private var beside = PantrixSupportingPaneState()

    var body: some View {
        SceneFrame("\(size)") {
            PantrixTwoPane(firstSize: $size, tagKey: "halves") {
                Color.blue.opacity(0.2)
            } second: {
                Color.orange.opacity(0.2)
            }
            .frame(height: 160)
            PantrixSupportingPaneScaffold(state: beside, supportingTitle: "Notes", tagKey: "notes") { _ in
                PantrixButton("Notes", tagKey: "notes") {
                    if beside.isShown { beside.hide() } else { beside.show() }
                }
            } supporting: { _ in
                Note()
            }
        }
    }

    /// Keeps what is written in it to itself.
    private struct Note: View {
        @State private var text = ""

        var body: some View { PantrixTextField(text: $text, label: "Note", tagKey: "note").padding(16) }
    }
}
