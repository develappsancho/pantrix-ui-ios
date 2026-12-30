import Foundation
import PantrixFoundation
import SwiftUI
import Testing

import PantrixTesting

/// The helpers an app tests with, by what is public of them alone.
struct TestingTests {
    /// A screen that uses every service it is given.
    private struct Screen: View {
        @Environment(\.pantrixTheme) private var theme
        @Environment(\.pantrixClipboard) private var clipboard
        @Environment(\.pantrixFilePicker) private var picker
        @Environment(\.pantrixFileSaver) private var saver
        @Environment(\.pantrixShareSheet) private var sheet
        @Environment(\.pantrixClock) private var clock

        var body: some View {
            Button(clock.today().description) {
                theme.analytics.track(PantrixUIEvent(component: "Button", action: "click"))
                theme.haptics.perform(.success)
                Task {
                    _ = await clipboard.copyText("copied")
                    let files = await picker?.pick(PantrixFilePickRequest(accept: [.pdf])) ?? []
                    for file in files { _ = await saver?.save(file) }
                    _ = await sheet?.share("shared", title: "Title")
                }
            }
            .pantrixTestTag(pantrixTestTagOf("Button", tagKey: "go"))
        }
    }

    @Test func `a screen in the test theme uses the services the test gives it`() async throws {
        let analytics = PantrixRecordingAnalytics()
        let haptics = PantrixRecordingHaptics()
        let clipboard = PantrixTestClipboard()
        let picker = PantrixTestFilePicker(
            files: [
                PantrixFile(name: "a.txt", data: Data()), PantrixFile(name: "b.pdf", data: Data()),
                PantrixFile(name: "c.pdf", data: Data())
            ]
        )
        let saver = PantrixTestFileSaver()
        let sheet = PantrixTestShareSheet()
        let clock = PantrixTestClock(now: Date(timeIntervalSince1970: 0))
        let view = try await HostedView {
            PantrixTestTheme(
                analytics: analytics,
                haptics: haptics,
                clipboard: clipboard,
                filePicker: picker,
                fileSaver: saver,
                shareSheet: sheet,
                clock: clock
            ) {
                Screen()
            }
        }
        #expect(try view.element(tagged: "Button_go").label == "1970-01-01")
        try await view.activate("Button_go")
        try await view.settle { !sheet.shared.isEmpty }
        #expect(analytics.events(of: "Button").map(\.action) == ["click"])
        #expect(analytics.events(of: "Chip").isEmpty)
        #expect(haptics.played == [.success])
        #expect(clipboard.texts == ["copied"])
        #expect(picker.requests.count == 1)
        #expect(saver.files.map(\.name) == ["b.pdf"], "one file where one is asked for, of the kind it is asked in")
        #expect(sheet.shared == [PantrixSharedText("shared", title: "Title")])
    }

    @Test func `a sheet of the test's own keeps the files it is given, unless it takes none`() async {
        let card = PantrixFile(name: "result.png", data: Data([1]))
        let sheet = PantrixTestShareSheet(result: .cancelled)
        #expect(await sheet.share(files: [card], text: "Solved") == .cancelled)
        #expect(sheet.sharedFiles == [PantrixSharedFiles(files: [card], text: "Solved")] && sheet.shared.isEmpty)
        let texts = PantrixTestShareSheet(takesFiles: false)
        #expect(await texts.share(files: [card]) == .failed && texts.sharedFiles.isEmpty)
        #expect(await texts.share("a link", title: nil) == .shared)
    }

    @Test func `the test theme is the same on every run`() async throws {
        let seen = Heard<PantrixThemeValues>()
        let size = Heard<DynamicTypeSize>()
        _ = try await HostedView {
            PantrixTestTheme(dark: true, locale: .turkish, density: .compact, dynamicTypeSize: .accessibility1) {
                Probe {
                    seen.append($0.pantrixTheme)
                    size.append($0.dynamicTypeSize)
                }
            }
        }
        let theme = try #require(seen.last)
        #expect(theme.isDark)
        #expect(theme.strings == .turkish)
        #expect(theme.density == .compact)
        #expect(theme.motion.reduceMotion)
        #expect(theme.diagnostics is PantrixLoggingDiagnostics)
        #expect(size.last == .accessibility1)
    }

    @Test func `the diagnostics' findings are read once they had their time`() async throws {
        let findings = PantrixFindings()
        let view = try await HostedView {
            PantrixTestTheme(findings: findings) { Color.clear.checkName("Icon", name: "") }
        }
        #expect(findings.all.isEmpty)
        #expect(await findings.settled().map(\.check) == [.missingName])
        withExtendedLifetime(view) {}
    }

    @Test func `a component is found by its kind, its key and its scope`() {
        func found(_ predicate: NSPredicate) -> [String] {
            ["Button_save", "Checkout.Button_pay", "Button_menu.Item_1", "ButtonGroup_sort", "title"].filter {
                predicate.evaluate(with: ["identifier": $0])
            }
        }
        #expect(found(hasPantrixTag("Button")) == ["Button_save"])
        #expect(found(hasPantrixTag("Button", tagKey: "pay", scope: "Checkout")) == ["Checkout.Button_pay"])
        #expect(found(hasPantrixTag("Button", scope: "Checkout")) == ["Checkout.Button_pay"])
        #expect(
            pantrixTags(in: ["Button_save", "title", "Checkout.Button_pay", "a_b"]) == [
                "Button_save", "Checkout.Button_pay"
            ]
        )
    }

    @Test func `a clock moves when it is told to and a clipboard does what its device lets it`() async {
        let clock = PantrixTestClock(now: Date(timeIntervalSince1970: 86_399))
        clock.advance(by: 1)
        #expect(clock.clock.today().description == "1970-01-02")
        let closed = PantrixTestClipboard(traits: PantrixClipboardTraits(writable: false, readable: false))
        #expect(await closed.copyText("a") == false)
        closed.putText("b")
        #expect(await closed.readText() == nil)
        #expect(closed.text == "b")
        closed.clear()
        #expect(closed.texts.isEmpty)
    }
}
