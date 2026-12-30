import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The clipboard, for plain text. `PantrixClipboard` puts a text there, says whether it got there, and reads the text
/// on the clipboard. Beside it stands the system's share sheet, which hands a text to another app.
///
/// - **Copying.** `@Environment(\.pantrixClipboard)` gives the clipboard; `copyText(_:)` puts the text there and
///   returns `true` if it got there.
/// - **Reading.** `readText()` gives the plain text on the clipboard, or `nil` where there is none. iOS asks before an
///   app reads what another app copied.
/// - **Hearing a paste.** `View.onPaste` hears `⌘V` while the focus is on the view or inside it. A text field that has
///   the focus takes the paste itself.
/// - **The clipboard's traits.** `PantrixClipboardTraits` says what the clipboard is like: whether it can be written
///   (`writable`), whether it can be read (`readable`), whether the system shows what was copied itself
///   (`announcedBySystem`). The device's own can be written and read, and iOS does not show what was copied.
/// - **In a test.** `.environment(\.pantrixClipboard, …)` gives a screen and its components another clipboard: a test
///   or a preview gives one of its own.
/// - **Sending to another app.** `@Environment(\.pantrixShareSheet)` gives the system's share sheet inside a theme.
///   Where it is `nil` the screen offers to copy instead. `share(_:title:)` says what came of it as a
///   `PantrixShareResult`; the title is what the sheet shows over the apps, and a mail's subject.
///   `.environment(\.pantrixShareSheet, …)` gives a test or a preview another sheet, or none.
/// - **Sending a file.** `share(files:text:title:)` hands pictures and files (`PantrixFile`) over with a text beside
///   them. `takesFiles` says whether the sheet does: the system's does.
enum ClipboardSamples: DemoSamples {
    static let api = [
        "PantrixClipboard", "EnvironmentValues.pantrixClipboard", "PantrixSystemClipboard", "PantrixClipboardTraits",
        "View.onPaste", "PantrixShareSheet", "EnvironmentValues.pantrixShareSheet", "PantrixShareResult"
    ]

    static let examples = [
        DemoExample("Copying a text") { ClipboardCopyTextSample() },
        DemoExample("Pasting from the clipboard") { ClipboardPasteSample() },
        DemoExample("A clipboard that cannot be written") { ClipboardNotWritableSample() },
        DemoExample("Sending to another app") { ClipboardShareSample() },
        DemoExample("Sending a file") { ClipboardShareFileSample() }
    ]
}

/// Copying a text. The button puts the IBAN on the clipboard and writes the outcome on the card's "Last event" line.
/// Where the system shows what was copied itself the app says nothing: announcing a success twice is noise. iOS does
/// not show it, and so the app says it. The line above describes this device's clipboard (`traits`).
private struct ClipboardCopyTextSample: View {
    private static let iban = "TR33 0006 1005 1978 6457 8413 26"

    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixClipboard) private var clipboard
    @Environment(\.exampleLog) private var log

    var body: some View {
        let isWritable = clipboard.traits.writable.yesOrNo
        let isAnnounced = clipboard.traits.announcedBySystem.yesOrNo
        PantrixText(
            String(localized: "Writable: \(isWritable) · announced by the system: \(isAnnounced)"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
        PantrixButton(String(localized: "Copy the IBAN"), variant: .outline, tagKey: "copy_iban") {
            Task {
                let isCopied = await clipboard.copyText(Self.iban)
                if isCopied, clipboard.traits.announcedBySystem { return }
                log(isCopied ? String(localized: "IBAN copied") : String(localized: "The IBAN could not be copied"))
            }
        }
    }
}

/// Pasting from the clipboard. The button reads the text on the clipboard (`readText()`): it finds the IBAN copied in
/// the example above. What another app copied iOS hands over only once it is allowed.
///
/// The card below hears a paste (`View.onPaste`): with a keyboard attached press the card, then `⌘V`. Both write what
/// they read on the card's "Last event" line.
private struct ClipboardPasteSample: View {
    /// How much of a text is shown.
    private static let shown = 40

    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixClipboard) private var clipboard
    @Environment(\.exampleLog) private var log
    @FocusState private var isFocused: Bool
    @State private var pasted: String?

    private var words: String {
        if let pasted { return String(localized: "Pasted here: \(pasted)") }
        return isFocused ? String(localized: "Now ⌘V") : String(localized: "Press, then ⌘V")
    }

    var body: some View {
        PantrixText(
            String(localized: "Readable: \(clipboard.traits.readable.yesOrNo)"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
        PantrixButton(String(localized: "Read the clipboard"), variant: .outline, tagKey: "read_clipboard") {
            Task {
                let text = await clipboard.readText().map { String($0.prefix(Self.shown)) }
                log(
                    text.map { String(localized: "On the clipboard: \($0)") }
                        ?? String(localized: "No text on the clipboard")
                )
            }
        }
        .disabled(!clipboard.traits.readable)
        PantrixCard(variant: .outlined, tagKey: "paste_zone") { PantrixText(words) }
            .focusable()
            .focused($isFocused)
            .onPaste { text in
                let start = String(text.prefix(Self.shown))
                pasted = start
                log(String(localized: "Pasted: \(start)"))
            }
            .onTapGesture { isFocused = true }
    }
}

/// A clipboard that cannot be written: the code block was given one that takes nothing, with
/// `.environment(\.pantrixClipboard, …)`. Press the block's copy button: it shows no tick, for nothing was copied, and
/// `onCopy` tells the app so, which says it on the card's "Last event" line.
private struct ClipboardNotWritableSample: View {
    @Environment(\.exampleLog) private var log

    var body: some View {
        PantrixCodeBlock(
            "swift package resolve",
            language: "Shell",
            tagKey: "no_board",
            onCopy: { isCopied in log(isCopied ? String(localized: "Copied") : String(localized: "Not copied")) }
        )
        .environment(\.pantrixClipboard, ClosedClipboard())
    }
}

/// A clipboard that takes no text and has none.
private struct ClosedClipboard: PantrixClipboard {
    let traits = PantrixClipboardTraits(writable: false, readable: false)

    func copyText(_ text: String) async -> Bool { false }

    func readText() async -> String? { nil }
}

/// Sending to another app: the button hands the link to the system's share sheet, and writes what came of it on the
/// card's "Last event" line: it was sent, or the sheet was closed. Turn the switch on: the part inside is given no
/// share sheet, with `.environment(\.pantrixShareSheet, nil)`, and there the button copies the link.
private struct ClipboardShareSample: View {
    @Environment(\.pantrixShareSheet) private var sheet
    @State private var hasNoSheet = false

    var body: some View {
        PantrixSwitchButton(
            checked: $hasNoSheet,
            label: String(localized: "As where there is no share sheet"),
            tagKey: "no_sheet"
        )
        ShareOrCopy().environment(\.pantrixShareSheet, hasNoSheet ? nil : sheet)
    }
}

/// Sending a file with a text beside it: a small table the app makes itself, as a `PantrixFile`. Where there is no
/// share sheet, or it takes no files (`takesFiles`), the button keeps the file (`pantrixFileSaver`).
private struct ClipboardShareFileSample: View {
    private static let file = PantrixFile(
        name: "order-4821.csv",
        data: Data("Product,Count\nNotebook,3\nPen,12\n".utf8)
    )

    @Environment(\.pantrixShareSheet) private var sheet
    @Environment(\.pantrixFileSaver) private var saver
    @Environment(\.exampleLog) private var log

    var body: some View {
        if let sheet, sheet.takesFiles {
            PantrixButton(String(localized: "Send the order"), tagKey: "send_file") {
                Task {
                    let result = await sheet.share(
                        files: [Self.file],
                        text: String(localized: "Order 4821 is attached."),
                        title: String(localized: "Order 4821")
                    )
                    log(String(localized: "File: \("\(result)")"))
                }
            }
        } else {
            PantrixButton(String(localized: "Keep the order"), variant: .outline, tagKey: "save_file") {
                Task { if let result = await saver?.save(Self.file) { log(String(localized: "File: \("\(result)")")) } }
            }
        }
    }
}

/// A button that hands a link to the share sheet, or copies it where there is none.
private struct ShareOrCopy: View {
    private static let link = "https://example.com/s/2f9"

    @Environment(\.pantrixShareSheet) private var sheet
    @Environment(\.pantrixClipboard) private var clipboard
    @Environment(\.exampleLog) private var log

    var body: some View {
        if let sheet {
            PantrixButton(String(localized: "Send with another app"), tagKey: "send_link") {
                Task {
                    switch await sheet.share(Self.link, title: String(localized: "Order 4821")) {
                    case .shared: log(String(localized: "Sent"))
                    case .cancelled: log(String(localized: "The sheet was closed"))
                    case .failed: log(String(localized: "The sheet could not be shown"))
                    }
                }
            }
        } else {
            PantrixButton(String(localized: "Copy the link"), variant: .outline, tagKey: "copy_link") {
                Task {
                    let isCopied = await clipboard.copyText(Self.link)
                    log(isCopied ? String(localized: "Copied") : String(localized: "Not copied"))
                }
            }
        }
    }
}

extension Bool {
    /// "yes" or "no".
    fileprivate var yesOrNo: String { self ? String(localized: "yes") : String(localized: "no") }
}
