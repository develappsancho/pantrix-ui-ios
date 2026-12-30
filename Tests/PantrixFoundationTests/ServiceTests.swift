import Foundation
import SwiftUI
import Testing
import UniformTypeIdentifiers

@testable import PantrixFoundation

struct FileTests {
    private func file(_ name: String, _ type: String? = nil) -> PantrixFile {
        PantrixFile(name: name, data: Data(), mimeType: type)
    }

    @Test func `a file made in memory has its name, its size and its type`() async throws {
        let report = PantrixFile(name: "Report.pdf", data: Data([1, 2, 3]))
        #expect(report.size == 3)
        #expect(report.mimeType == "application/pdf")
        #expect(try await report.readBytes() == Data([1, 2, 3]))
        #expect(file("notes").mimeType == "application/octet-stream")
        #expect(file("notes", "text/x-own").mimeType == "text/x-own")
    }

    @Test func `a file on the disk is read where it stands`() async throws {
        let url = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).csv")
        try Data("a,b".utf8).write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }
        let sheet = PantrixFile(url: url, name: "sheet.csv")
        #expect(sheet.name == "sheet.csv")
        #expect(sheet.size == 3)
        #expect(sheet.mimeType == "text/csv")
        #expect(try await sheet.readBytes() == Data("a,b".utf8))
    }

    @Test func `a file fits a kind by its type or by its extension`() {
        #expect(PantrixFileType.pdf.accepts(file("a", "Application/PDF")))
        #expect(PantrixFileType.text.accepts(file("a", "text/plain; charset=utf-8")))
        #expect(PantrixFileType("*/png").accepts(file("a", "image/png")))
        #expect(!PantrixFileType.images.accepts(file("a", "video/png")))
        #expect(!PantrixFileType.pdf.accepts(file("a", "application/pdfx")))
        #expect(PantrixFileType.pdf.accepts(file("report.PDF", "application/octet-stream")))
        #expect(PantrixFileType.images.accepts(file("photo.HEIC", "")))
        #expect(!PantrixFileType.pdf.accepts(file("report.pdf.zip", "application/octet-stream")))
        #expect(PantrixFileType.any.accepts(file("notes", "nonsense")))
    }

    @Test func `the kinds given take their own files alone`() {
        let kinds: [(PantrixFileType, String)] = [
            (.images, "image/webp"), (.videos, "video/mp4"), (.audio, "audio/mpeg"), (.pdf, "application/pdf"),
            (.text, "text/csv")
        ]
        for (kind, _) in kinds {
            for (other, type) in kinds { #expect(kind.accepts(file("file", type)) == (kind == other)) }
            for named in kind.extensions { #expect(kind.accepts(file("x.\(named)")), "\(named)") }
        }
    }

    @Test(
        arguments: [
            "html": "text/html", "json": "application/json", "xml": "application/xml", "zip": "application/zip",
            "jpg": "image/jpeg", "csv": "text/csv", "doc": "application/msword", "xls": "application/vnd.ms-excel",
            "docx": "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
            "unknown": "application/octet-stream"
        ]
    )
    func `a name's extension stands for a type`(_ named: String, _ type: String) {
        #expect(file("a.\(named)").mimeType == type)
    }

    @Test func `a request takes a file of any of its kinds, and pictures alone come from the photos`() {
        #expect(PantrixFilePickRequest().accepts(file("anything")))
        let request = PantrixFilePickRequest(accept: [.pdf, .images])
        #expect(request.accepts(file("a.png")))
        #expect(!request.accepts(file("a.txt")))
        #expect(!request.imagesOnly)
        #expect(PantrixFilePickRequest(accept: [.images, PantrixFileType("IMAGE/JPEG")]).imagesOnly)
        #expect(!PantrixFilePickRequest(accept: [PantrixFileType("*/png")]).imagesOnly)
    }
}

struct TemporaryFileTests {
    @Test func `a file that is lent is copied before it is taken away, under its own name`() async throws {
        let provider = NSItemProvider(
            item: Data("a,b".utf8) as NSData,
            typeIdentifier: UTType.commaSeparatedText.identifier
        )
        provider.suggestedName = "sheet"
        let files = await TemporaryFiles.load([(provider, .commaSeparatedText), (NSItemProvider(), .image)])
        let sheet = try #require(files.first)
        #expect(files.count == 1, "one that cannot be loaded is left out")
        #expect(sheet.name == "sheet.csv")
        #expect(sheet.mimeType == "text/csv")
        #expect(try await sheet.readBytes() == Data("a,b".utf8))
    }

    @Test func `a name leads nowhere but into its own folder`() throws {
        for name in ["../../a.txt", "/etc/a.txt", "..", "a/b.txt"] {
            let place = try TemporaryFiles.place(for: name)
            defer { try? FileManager.default.removeItem(at: place.deletingLastPathComponent()) }
            #expect(place.standardized == place)
            #expect(place.path.contains("com.pantrixui.files/"), "\(name)")
        }
    }

    @Test func `a file is copied under its own name, from memory, from the disk and through a link`() async throws {
        let home = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: home, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: home) }
        let (url, link) = (home.appending(path: "1234.bin"), home.appending(path: "link.bin"))
        try Data([1, 2]).write(to: url)
        try FileManager.default.createSymbolicLink(at: link, withDestinationURL: url)
        let files = [
            PantrixFile(name: "a.bin", data: Data([1, 2])), PantrixFile(url: url, name: "a.bin"),
            PantrixFile(url: link, name: "a.bin")
        ]
        for file in files {
            let copy = try await TemporaryFiles.copy(of: file)
            defer { try? FileManager.default.removeItem(at: copy.deletingLastPathComponent()) }
            #expect(copy.lastPathComponent == "a.bin")
            #expect(try copy.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true)
            #expect(try Data(contentsOf: copy) == Data([1, 2]))
        }
        #expect(FileManager.default.fileExists(atPath: url.path), "the file itself stays")
        await #expect(throws: (any Error).self) {
            try await TemporaryFiles.copy(of: PantrixFile(url: home.appending(path: "gone.bin")))
        }
    }

    @Test func `the copy of a file stands for a day, and goes with the next one that is made after it`() throws {
        let home = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        let copy = home.appending(path: "one/a.txt")
        try FileManager.default.createDirectory(at: home.appending(path: "one"), withIntermediateDirectories: true)
        try Data("a".utf8).write(to: copy)
        defer { try? FileManager.default.removeItem(at: home) }
        TemporaryFiles.clear(in: home, now: .now + 23 * 60 * 60)
        #expect(FileManager.default.fileExists(atPath: copy.path))
        TemporaryFiles.clear(in: home, now: .now + 25 * 60 * 60)
        #expect(!FileManager.default.fileExists(atPath: copy.path))
    }

    @Test func `a lent file is known by the name it was given and the extension it has`() {
        let lent = URL(filePath: "/tmp/1234.jpeg")
        #expect(TemporaryFiles.name("Photo", for: lent) == "Photo.jpeg")
        #expect(TemporaryFiles.name("Photo.JPEG", for: lent) == "Photo.JPEG")
        #expect(TemporaryFiles.name(nil, for: lent) == "1234.jpeg")
        #expect(TemporaryFiles.name(" ", for: lent) == "1234.jpeg")
    }
}

struct FileSaverTests {
    /// Keeps a file with a hosted theme's own saver, has the system's window looked at and answered, and gives how it
    /// ended.
    private func saved(
        _ file: PantrixFile,
        _ answer: @MainActor (UIDocumentPickerViewController) -> Void
    ) async throws -> PantrixFileSaveResult {
        var given: (any PantrixFileSaver)?
        let hosted = try await HostedView { PantrixTheme { FileSaverReader { given = $0 } } }
        let saver = try #require(given)
        let result = Task { await saver.save(file) }
        var opened: UIDocumentPickerViewController?
        // The system's window of files takes seconds to come the first time on a busy machine.
        for _ in 0..<500 where opened == nil {
            try await Task.sleep(for: .milliseconds(20))
            opened = hosted.presented as? UIDocumentPickerViewController
        }
        answer(try #require(opened))
        opened?.dismiss(animated: false)
        return await result.value
    }

    @Test func `a file that is kept is saved, and one whose window is closed is not`() async throws {
        let file = PantrixFile(name: "note.txt", data: Data("a".utf8))
        #expect(try await saved(file) { $0.delegate?.documentPickerWasCancelled?($0) } == .cancelled)
        let place = URL(filePath: "/kept/note.txt")
        #expect(try await saved(file) { $0.delegate?.documentPicker?($0, didPickDocumentsAt: [place]) } == .saved)
    }

    @Test func `a file that is gone is not saved, and opens no window`() async {
        let gone = PantrixFile(url: URL(filePath: "/gone/note.txt"))
        #expect(await SystemFileSaver(root: PantrixWindowRoot()).save(gone) == .failed)
    }
}

/// Hands over the file saver of the theme it stands in.
private struct FileSaverReader: View {
    @Environment(\.pantrixFileSaver) private var saver
    let told: ((any PantrixFileSaver)?) -> Void

    var body: some View { Color.clear.onAppear { told(saver) } }
}

struct ShareSheetTests {
    /// Opens the share sheet over a hosted theme, answers it as iOS does, and gives what the library made of it.
    private func shared(_ answer: @MainActor (UIActivityViewController) -> Void) async throws -> PantrixShareResult {
        try await shared({ sheet, title in await sheet.share("Order 1042", title: title) }, answer: answer)
    }

    private func shared(
        _ share: @escaping @MainActor (any PantrixShareSheet, String?) async -> PantrixShareResult,
        answer: @MainActor (UIActivityViewController) -> Void
    ) async throws -> PantrixShareResult {
        var sheet: (any PantrixShareSheet)?
        let hosted = try await HostedView { PantrixTheme { ShareSheetReader { sheet = $0 } } }
        let shown = try #require(sheet)
        let result = Task { await share(shown, nil) }
        var opened: UIActivityViewController?
        try await hosted.settle {
            opened = hosted.presented as? UIActivityViewController
            return opened != nil
        }
        answer(try #require(opened))
        opened?.dismiss(animated: false)
        return await result.value
    }

    @Test func `what a share came to is told, once however often iOS says it`() async throws {
        let left = try await shared { sheet in
            let handler = sheet.completionWithItemsHandler
            handler?(.mail, false, nil, nil)
            handler?(nil, false, nil, nil)
        }
        #expect(left == .cancelled)
        #expect(try await shared { $0.completionWithItemsHandler?(.mail, true, nil, nil) } == .shared)
    }

    @Test func `files are shared under their names, and a copy nobody took is taken away`() async throws {
        let onDisk = FileManager.default.temporaryDirectory.appending(path: "\(UUID().uuidString).txt")
        try Data("one".utf8).write(to: onDisk)
        defer { try? FileManager.default.removeItem(at: onDisk) }
        for isTaken in [true, false] {
            var urls: [URL] = []
            var isWritten = false
            let result = try await shared { sheet, _ in
                await sheet.share(
                    files: [
                        PantrixFile(url: onDisk), PantrixFile(url: onDisk, name: "order.txt"),
                        PantrixFile(name: "result.png", data: Data("three".utf8))
                    ],
                    text: "Solved"
                )
            } answer: { opened in
                let items = opened.items
                urls = items.compactMap { $0 as? URL }
                isWritten = urls.allSatisfy { FileManager.default.fileExists(atPath: $0.path) }
                #expect(items.last as? String == "Solved" && items.count == 4)
                opened.completionWithItemsHandler?(isTaken ? .airDrop : nil, isTaken, nil, nil)
            }
            #expect(result == (isTaken ? .shared : .cancelled) && isWritten)
            #expect(urls.first == onDisk, "one that has its name already is not copied")
            #expect(urls.map(\.lastPathComponent) == [onDisk.lastPathComponent, "order.txt", "result.png"])
            // The app that took them may read them yet.
            #expect(urls.dropFirst().allSatisfy { FileManager.default.fileExists(atPath: $0.path) == isTaken })
            #expect(FileManager.default.fileExists(atPath: onDisk.path))
            for url in urls.dropFirst() { try? FileManager.default.removeItem(at: url.deletingLastPathComponent()) }
        }
    }

    @Test func `a sheet that says nothing of files takes none`() async {
        struct Texts: PantrixShareSheet {
            func share(_ text: String, title: String?) async -> PantrixShareResult { .shared }
        }
        let file = PantrixFile(name: "a.txt", data: Data())
        #expect(!Texts().takesFiles)
        #expect(await Texts().share(files: [file]) == .failed)
    }
}

extension UIActivityViewController {
    /// What the sheet hands to an app.
    fileprivate var items: [Any] {
        let given = value(forKey: "activityItems") as? [Any] ?? []
        return given.compactMap { item in
            (item as? any UIActivityItemSource)?.activityViewController(self, itemForActivityType: .airDrop) ?? item
        }
    }
}

/// Hands over the share sheet of the theme it stands in.
private struct ShareSheetReader: View {
    @Environment(\.pantrixShareSheet) private var sheet
    let told: ((any PantrixShareSheet)?) -> Void

    var body: some View { Color.clear.onAppear { told(sheet) } }
}

struct TagTests {
    @Test func `a key is written in small letters and digits, one separator between its words`() {
        #expect(pantrixTestTagOf("Button", tagKey: "save") == "Button_save")
        #expect(pantrixTestTagOf("Button", tagKey: "Save Draft") == "Button_save_draft")
        #expect(pantrixTestTagOf("Button", tagKey: "--orders//2026--") == "Button_orders_2026")
        #expect(pantrixTestTagOf("Button", tagKey: "save", scope: "Checkout.Payment") == "Checkout.Payment.Button_save")
        #expect(
            pantrixTestTagOf("Button", tagKey: "İptal") == "Button_i_ptal",
            "in small letters it has a dot of its own"
        )
        #expect(pantrixTestTagOf("Button", tagKey: "Café 2") == "Button_caf_2")
        let long = String(repeating: "a", count: maxTagKeyLength - 1)
        #expect(pantrixTestTagOf("Button", tagKey: long + "aaaa") == "Button_\(long)a")
        #expect(pantrixTestTagOf("Button", tagKey: long + "_more") == "Button_\(long)", "it ends in no separator")
    }

    @Test func `a derived key is the outer key and the part's name, which is kept whole`() {
        #expect(derivedTagKey("orders", part: "page_size") == "orders_page_size")
        #expect(derivedTagKey("Path", part: "more") == "path_more")
        let long = "quarterly_orders_of_the_northern_region"
        #expect(derivedTagKey(long, part: "page_size") == "quarterly_orders_of_th_page_size")
        #expect(derivedTagKey("abcdefghijklmnopqrstu_vwxyz", part: "page_size") == "abcdefghijklmnopqrstu_page_size")
        #expect(derivedTagKey("___", part: "page_size") == "page_size")
        #expect(derivedTagKey("orders", part: "Page Size") == "orders_page_size")
        let whole = String(repeating: "x", count: maxTagKeyLength)
        #expect(derivedTagKey("orders", part: whole + "xxxx") == whole)
    }
}

struct ShortcutTests {
    @Test func `a shortcut is written as a Mac writes it`() {
        let all = PantrixShortcut("k", command: true, shift: true, alt: true)
        #expect(all.keys() == ["⌥", "⇧", "⌘", "K"])
        #expect(all.written() == "⌥⇧⌘K")
        #expect(PantrixShortcut(.return, shift: true).written() == "⇧↩")
    }

    @Test func `the keys have the names their keycaps carry`() {
        let names: [(KeyEquivalent, String)] = [
            ("a", "A"), ("0", "0"), (",", ","), ("\\", "\\"), (.upArrow, "↑"), (.downArrow, "↓"), (.leftArrow, "←"),
            (.rightArrow, "→"), (.return, "↩"), (.escape, "⎋"), (.tab, "⇥"), (.space, "Space"), (.delete, "⌫"),
            (.deleteForward, "⌦"), (.home, "↖"), (.end, "↘"), (.pageUp, "⇞"), (.pageDown, "⇟")
        ]
        for (key, name) in names { #expect(PantrixShortcut(key).written() == name) }
        #expect(PantrixShortcut(.space, command: true).written(strings: .turkish) == "⌘Boşluk")
        #expect(PantrixShortcut(.space).keys(strings: .arabic) == ["مسافة"])
    }

    @Test func `a shortcut that is a character is written as it is typed`() {
        let help = PantrixShortcut(character: "?")
        #expect(help.character == "?" && help.keys() == ["?"] && help.written() == "?")
        #expect(PantrixShortcut(character: "ş").written() == "ş", "a letter is told from its capital")
        #expect(PantrixShortcut("?").character == nil)
        #expect(help != PantrixShortcut("?"))
        #expect(help == PantrixShortcut(character: "?"))
    }

    /// The commands a screen's characters come with, as they are pressed.
    private func commands(in screen: HostedView) -> [String] {
        let given: [UIKeyCommand] = screen.window.rootViewController?.keyCommands ?? []
        return given.filter { !$0.allowsAutomaticLocalization }
            .map { command in (command.modifierFlags == .shift ? "shift " : "") + (command.input ?? "") }
            .sorted()
    }

    /// Types a character as a keyboard does whose key nothing on the screen takes.
    private func type(_ character: String, _ held: UIKeyModifierFlags = [], in screen: HostedView) throws {
        let ear = try #require(TypedCharacters.on(screen.window))
        ear.hear(character, held)
        let given = screen.window.rootViewController?.keyCommands ?? []
        for command in given where command.input == character || command.input == character.lowercased() {
            UIApplication.shared.sendAction(try #require(command.action), to: screen.window, from: command, for: nil)
        }
    }

    @Test func `the inner of two views hears a character, and each while it is there`() async throws {
        let ran = Box([String]())
        let parts = Box((hasInner: true, isEnabled: true))
        let help = PantrixShortcut(character: "?")
        let screen = try await HostedView {
            VStack {
                if parts.value.hasInner {
                    Text("Part").onShortcut(help, enabled: parts.value.isEnabled) { ran.value.append("part") }
                }
            }
            .onShortcut(help) { ran.value.append("page") }
            .onShortcut(PantrixShortcut(character: "K")) { ran.value.append("capital") }
        }
        #expect(commands(in: screen) == ["?", "K", "shift k"])
        try type("?", in: screen)
        #expect(ran.value == ["part"])
        try type("?", .command, in: screen)
        #expect(ran.value == ["part"], "Command and a character is another shortcut")
        try type("k", in: screen)
        #expect(ran.value == ["part"], "a letter is told from its capital")
        try type("K", .shift, in: screen)
        parts.value.isEnabled = false
        await screen.settle()
        try type("?", in: screen)
        parts.value.hasInner = false
        await screen.settle()
        try type("?", in: screen)
        #expect(ran.value == ["part", "capital", "page", "page"])
        #expect(commands(in: screen) == ["?", "K", "shift k"])
    }

    @Test func `a key that is held down runs its character once`() async throws {
        let ran = Box(0)
        let screen = try await HostedView {
            Text("Page").onShortcut(PantrixShortcut(character: "?")) { ran.value += 1 }
        }
        try type("?", in: screen)
        let command = try #require(screen.window.rootViewController?.keyCommands?.first { $0.input == "?" })
        UIApplication.shared.sendAction(try #require(command.action), to: screen.window, from: command, for: nil)
        #expect(ran.value == 1)
    }
}

struct PlatformTests {
    @Test func `iOS's conventions are 44 points and a ring of 2, wider in high contrast`() {
        let platform = PantrixPlatform()
        #expect(platform.minTouchTarget == 44)
        #expect(platform.focusRingWidth == 2)
        #expect(PantrixPlatform.of(highContrast: false) == platform)
        #expect(PantrixPlatform.of(highContrast: true).focusRingWidth > platform.focusRingWidth)
        #expect(platform.scaled(by: .compact).minTouchTarget == 44, "never under the platform's")
        #expect(platform.scaled(by: .spacious).minTouchTarget > 44)
        let grown = platform.scaled(by: .spacious)
        #expect(grown.scaled(by: .spacious) == grown, "read from a theme and given to another, it does not grow again")
        #expect(grown.scaled(by: .compact).minTouchTarget == 44)
    }
}
