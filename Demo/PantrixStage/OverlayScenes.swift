import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What opens over a screen, and is closed by the Esc key, a press beside it or a drag.
struct OverlaysScene: View {
    @State private var hasDialog = false
    @State private var hasMenu = false
    @State private var hasSheet = false
    @State private var hasHalfSheet = false
    @State private var hasPalette = false
    @State private var ran: [String] = []

    var body: some View {
        SceneFrame("ran \(ran.joined(separator: " "))") {
            PantrixButton("Dialog", tagKey: "dialog") { hasDialog = true }
                .pantrixDialog(visible: $hasDialog, title: "Delete the order?", tagKey: "delete") {
                    PantrixButton("Delete", tagKey: "delete") { hasDialog = false }
                }
            PantrixButton("Sheet", tagKey: "sheet") { hasSheet = true }
                .pantrixSheet(visible: $hasSheet, title: "Details", tagKey: "details") {
                    PantrixText("It is on its way.").padding(24)
                }
            PantrixButton("Half sheet", tagKey: "half") { hasHalfSheet = true }
                .pantrixSheet(
                    visible: $hasHalfSheet,
                    title: "Orders",
                    halfOpen: true,
                    overscrollMovesSheet: false,
                    scrollContent: false,
                    tagKey: "half"
                ) {
                    ScrollView {
                        LazyVStack(spacing: 0) {
                            ForEach(1..<41) { PantrixText("Order \($0)").frame(maxWidth: .infinity, minHeight: 44) }
                        }
                    }
                }
            PantrixMenu(visible: $hasMenu, presentation: .popover, tagKey: "file") {
                PantrixButton("Menu", tagKey: "menu") { hasMenu = true }
            } content: {
                PantrixMenuItem("Copy", tagKey: "copy") { ran.append("copy") }
                PantrixMenuItem("Move", tagKey: "move") { ran.append("move") }
            }
            PantrixButton("Commands", tagKey: "palette") { hasPalette = true }
                .onShortcut(PantrixShortcut("k", command: true)) { hasPalette = true }
                .pantrixCommandPalette(
                    visible: $hasPalette,
                    commands: [
                        .init(key: "new", label: "New file"), .init(key: "open", label: "Open"),
                        .init(key: "print", label: "Print")
                    ],
                    tagKey: "commands"
                ) { command in
                    hasPalette = false
                    ran.append(command.key)
                }
        }
    }
}

/// A dialog with a field over a page with a field: which of them the keys go to, and which shortcut is heard.
struct LayerKeysScene: View {
    @State private var hasDialog = false
    @State private var page = ""
    @State private var note = ""
    @State private var ran: [String] = []

    var body: some View {
        SceneFrame("\(page)/\(note)/\(ran.joined(separator: " "))") {
            PantrixTextField(text: $page, label: "Page", tagKey: "page")
            PantrixButton("Open", tagKey: "open") { hasDialog = true }
                .onShortcut(PantrixShortcut("k", command: true)) { hasDialog = true }
                .onShortcut(PantrixShortcut("s", command: true)) { ran.append("page") }
                .onShortcut(PantrixShortcut("e", command: true)) { ran.append("under") }
                .pantrixDialog(visible: $hasDialog, title: "A note", tagKey: "note") {
                    PantrixButton("Save", tagKey: "save") { hasDialog = false }
                } content: {
                    PantrixTextField(text: $note, label: "Note", tagKey: "note")
                        .onShortcut(PantrixShortcut("s", command: true)) { ran.append("note") }
                }
        }
    }
}

/// A shortcut that is a character: on a page with a field, in a part of it with one of its own, in a dialog, and under
/// a sheet of the system's.
struct TypedScene: View {
    @State private var text = ""
    @State private var hasPart = false
    @State private var hasDialog = false
    @State private var hasSheet = false
    @State private var ran: [String] = []
    @FocusState private var isTaking: Bool
    private let help = PantrixShortcut(character: "?")

    var body: some View {
        SceneFrame("\(text)/\(ran.joined(separator: " "))") {
            PantrixTextField(text: $text, label: "Name", tagKey: "name")
            PantrixButton("Part", tagKey: "part") { hasPart = true }
            PantrixButton("Dialog", tagKey: "dialog") { hasDialog = true }
                .pantrixDialog(visible: $hasDialog, title: "A note", tagKey: "note") {
                    PantrixButton("Close", tagKey: "close") { hasDialog = false }
                } content: {
                    Text(verbatim: "Words").onShortcut(help) { ran.append("dialog") }
                }
            PantrixButton("Sheet", tagKey: "sheet") { hasSheet = true }
                .sheet(isPresented: $hasSheet) {
                    PantrixButton("Leave", tagKey: "leave") { hasSheet = false }
                }
            PantrixButton("Take", tagKey: "take") { isTaking = true }
            Text(verbatim: isTaking ? "Has the keys" : "Has them not").focusable().focused($isTaking).onKeyPress(
                phases: .down
            ) { press in
                guard help.isPressed(by: press) else { return .ignored }
                ran.append("taken")
                return .handled
            }
            if hasPart { Text(verbatim: "Part").onShortcut(help) { ran.append("part") } }
        }
        .onShortcut(help) { ran.append("page") }
        .onShortcut(PantrixShortcut(character: "!")) { ran.append("bang") }
    }
}

/// A dialog opened out of a sheet of SwiftUI's own.
struct SystemSheetScene: View {
    @State private var hasSheet = false
    @State private var hasDialog = false
    @State private var count = 0

    var body: some View {
        SceneFrame("deleted \(count)") {
            PantrixButton("Sheet", tagKey: "sheet") { hasSheet = true }
                .sheet(isPresented: $hasSheet) {
                    PantrixButton("Dialog", tagKey: "dialog") { hasDialog = true }
                        .pantrixDialog(visible: $hasDialog, title: "Delete the order?", tagKey: "delete") {
                            PantrixButton("Delete", tagKey: "delete") {
                                count += 1
                                hasDialog = false
                                hasSheet = false
                            }
                        }
                }
        }
    }
}

/// Selects that are gone through by the keys, with a search and without.
struct SelectScene: View {
    @State private var country: String?
    @State private var plan: Int? = 1

    var body: some View {
        SceneFrame("\(country ?? "none") \(plan ?? 0)") {
            PantrixSelect(
                options: ["Brazil", "Canada", "Denmark", "Egypt"].map { .init(value: $0, label: $0, tagKey: $0) },
                selected: $country,
                label: "Country",
                searchable: true,
                tagKey: "country"
            )
            PantrixSelect(
                options: (1..<4).map { .init(value: $0, label: "Plan \($0)", tagKey: "plan_\($0)") },
                selected: $plan,
                label: "Plan",
                tagKey: "plan"
            )
        }
    }
}

/// What answers a pointer that only stands over it.
struct PointerScene: View {
    @State private var page = 0
    @State private var presses = 0

    var body: some View {
        SceneFrame("page \(page), pressed \(presses)") {
            HStack {
                PantrixTooltip("Reads it again", side: .bottom, tagKey: "refresh") {
                    PantrixIconButton(.refresh, accessibilityLabel: "Refresh", tagKey: "refresh") { presses += 1 }
                }
            }
            .padding(.top, 40)
            PantrixCarousel(pageCount: 4, currentPage: $page, tagKey: "slides") { index in
                PantrixText("Slide \(index + 1)").frame(maxWidth: .infinity, minHeight: 160)
            }
        }
    }
}
