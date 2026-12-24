import PantrixFoundation
import SwiftUI

/// What the components stand on: the window, shortcuts, the words and the services.
struct FoundationPage: View {
    var body: some View {
        Page("Foundation") {
            Part("Window") { WindowFacts() }
            Part("Shortcuts") { PressableRow() }
            Part("Words") { Words() }
            Part("Services") { Services() }
        }
    }
}

/// A row of an app's own, pressed and focused as the library's are.
private struct PressableRow: View {
    @Environment(\.pantrixTheme) private var theme
    @FocusState private var isFocused: Bool
    @State private var presses = 0

    var body: some View {
        Button {
            presses += 1
        } label: {
            Text("Presses: \(presses) (⌘J)")
                .frame(maxWidth: .infinity)
                .minTouchTarget(theme.platform.minTouchTarget)
                .background(theme.colors.surface, in: theme.shapes.lg)
        }
        .buttonStyle(PantrixPressIndication(shape: theme.shapes.lg))
        .focused($isFocused)
        .focusRing(
            isFocused,
            shape: theme.shapes.lg,
            color: theme.colors.focusRing,
            width: theme.platform.focusRingWidth
        )
        .onShortcut(PantrixShortcut("j", command: true), title: String(localized: "Press the row")) { presses += 1 }
        .pantrixTestTag("Row_press")
    }
}

private struct WindowFacts: View {
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        let size = window.size
        let facts = [
            "\(Int(size.width)) × \(Int(size.height))", "\(window.widthClass) / \(window.heightClass)",
            "folds: \(window.posture.folds.count), book: \(window.posture.isBook), "
                + "tabletop: \(window.posture.isTabletop)",
            "panes: \(window.paneCount(maxPanes: 3)), vertical bar: \(window.verticalBar != nil)"
        ]
        Text(verbatim: facts.joined(separator: "\n")).pantrixTestTag("Text_window")
    }
}

private struct Words: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        PantrixToday { today in
            let lines = [
                strings.longDate(day: today.day, month: today.month, year: today.year),
                "\(strings.decimal(1_234_567.891))   \(strings.compact(1_250_000))   \(strings.percent(0.256))",
                strings.timeWords.ago(2, .hours, approximate: true),
                strings.list([strings.search, strings.close, strings.back])
            ]
            Text(verbatim: lines.joined(separator: "\n"))
        }
    }
}

private struct Services: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixClipboard) private var clipboard
    @Environment(\.pantrixShareSheet) private var shareSheet
    @Environment(\.pantrixFilePicker) private var picker
    @Environment(\.pantrixFileSaver) private var saver
    @State private var answer = ""

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            Button("Play a haptic") { theme.haptics.perform(.success) }.pantrixTestTag("Button_haptic")
            Button("Copy") { run { "\(await clipboard.copyText("Pantrix UI"))" } }.pantrixTestTag("Button_copy")
            Button("Share") { run { "\(await shareSheet?.share("Pantrix UI", title: nil) ?? .failed)" } }
                .pantrixTestTag("Button_share")
            Button("Choose files") { run { names(await picker?.pick(.init(multiple: true))) } }
                .pantrixTestTag("Button_files")
            Button("Choose photos") { run { names(await picker?.pick(.init(accept: [.images]))) } }
                .pantrixTestTag("Button_photos")
            Button("Save a file") {
                let file = PantrixFile(name: "Pantrix.txt", data: Data("Pantrix UI".utf8))
                run { "\(await saver?.save(file) ?? .failed)" }
            }
            .pantrixTestTag("Button_save")
            Text(verbatim: answer).pantrixTestTag("Text_answer")
        }
    }

    private func run(_ service: @escaping () async -> String) { Task { answer = await service() } }

    private func names(_ files: [PantrixFile]?) -> String {
        (files ?? []).map { "\($0.name) \($0.size.map(theme.strings.fileSize) ?? "")" }.joined(separator: ", ")
    }
}

#Preview { FoundationPage() }
