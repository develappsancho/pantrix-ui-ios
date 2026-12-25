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

/// A screen that puts the keyboard away when it is tapped beside its controls, with a button that is drawn past its
/// edge, as the bars are that stand beside a folding iPhone's outer screen.
struct BesideScene: View {
    @State private var name = ""
    @State private var count = 0

    var body: some View {
        SceneFrame("pressed \(count)") {
            // Far enough apart: iOS gives a field the touches that land right beside it.
            VStack(alignment: .leading, spacing: 48) {
                PantrixTextField(text: $name, label: "Name", tagKey: "name")
                PantrixText("Words beside the field", tagKey: "words")
                Color.clear.frame(height: 120)
            }
            .overlay(alignment: .bottom) {
                PantrixButton("Past the edge", tagKey: "past") { count += 1 }.offset(y: 80)
            }
            .clearFocusOnTap()
            .padding(.bottom, 120)
        }
    }
}

/// Pages over each other in a stack, each with a way back, and a list whose items are swiped back to it.
struct BackScene: View {
    @State private var path: [Int] = []
    @State private var isKept = false
    @State private var detail = PantrixListDetailState()

    var body: some View {
        // Not in the scenes' frame: a stack is swiped back from the edge of the screen.
        VStack(spacing: 0) {
            PantrixText("\(path) \(detail.selectedKey ?? "no item")").accessibilityIdentifier("said")
            NavigationStack(path: $path) {
                page("First") { PantrixButton("Open", tagKey: "open") { path = [1] } }
                    .navigationDestination(for: Int.self) { number in
                        if number == 1 {
                            page("Second", onBack: { path.removeLast() }) {
                                PantrixSwitchButton(checked: $isKept, label: "Keep the page", tagKey: "keep")
                                PantrixButton("List", tagKey: "list") { path = [1, 2] }
                            }
                            .swipeBackDisabled(isKept)
                        } else {
                            list.toolbar(.hidden, for: .navigationBar)
                        }
                    }
            }
        }
    }

    private var list: some View {
        PantrixListDetailScaffold(state: detail, tagKey: "items") { _ in
            page("List", onBack: { path.removeLast() }) {
                PantrixButton("Item", tagKey: "item") { detail.select("item") }
            }
        } detail: { _, scope in
            page("Item", onBack: scope.isSinglePane ? { detail.back() } : nil) { PantrixText("Its words") }
        }
    }

    private func page(
        _ title: String,
        onBack: (() -> Void)? = nil,
        @ViewBuilder content: () -> some View
    ) -> some View {
        PantrixPageScaffold(title, onBack: onBack, content: content).toolbar(.hidden, for: .navigationBar)
    }
}

/// A field at the end of a page, over the bar of the app's frame.
struct FootScene: View {
    @State private var note = ""

    var body: some View {
        PantrixScaffold {
            ScrollView {
                PantrixText(note.isEmpty ? "–" : note).accessibilityIdentifier("said")
                Color.clear.frame(height: 900)
                PantrixTextField(text: $note, label: "Note", tagKey: "note").padding(16)
            }
            .defaultScrollAnchor(.bottom)
        } bottomBar: {
            PantrixButton("Home", fullWidth: true, tagKey: "home") {}.padding(8)
        }
    }
}
