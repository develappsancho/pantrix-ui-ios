import SwiftUI
import Testing

@testable import PantrixFoundation

struct DiagnosticsTests {
    private let grey = PantrixContrastPair(
        "label on container",
        Color(hex: 0x888888),
        on: Color(hex: 0xCCCCCC),
        need: .text
    )

    /// What the diagnostics found once something was found, or once a while passed with nothing.
    private func findings(
        expecting count: Int,
        colors: PantrixColors = .light,
        @ViewBuilder in content: @escaping () -> some View
    ) async throws -> [PantrixFinding] {
        let findings = PantrixFindings()
        let view = try await HostedView { PantrixTheme(colors: colors, diagnostics: findings) { content() } }
        try? await view.settle { count > 0 && findings.all.count >= count }
        await view.settle()
        return findings.all
    }

    @Test func `Pantrix's own colours read in both appearances`() {
        #expect(PantrixColors.light.suspicions(screen: nil).isEmpty)
        #expect(PantrixColors.dark.suspicions(screen: nil).isEmpty)
    }

    @Test func `a brand's pale colour is found where it carries words and where it is written on the page`()
        async throws
    {
        var pale = PantrixColors.light
        pale.primary.color = Color(hex: 0xFFE082)
        pale.primary.onColor = .white
        let found = try await findings(expecting: 3, colors: pale) { Color.clear }
        #expect(found.count == 3)
        #expect(found.allSatisfy { $0.check == .lowContrast && $0.component == nil })
        let first = try #require(found.first { $0.message.contains("primary.onColor on primary.color") })
        #expect(first.values["needed"] == "4.50")
        #expect(first.values["background"] == "#FFE082")
    }

    @Test func `a component's colours are found once, however many of it show them`() async throws {
        let found = try await findings(expecting: 1) { [grey] in
            PantrixTestScope("Pay") {
                VStack {
                    ForEach(["go", "back"], id: \.self) { key in
                        Color.clear.checkContrast("Button") { [grey] }
                            .pantrixTestTag(pantrixTestTagOf("Button", tagKey: key, scope: "Pay"))
                    }
                }
            }
        }
        let finding = try #require(found.first)
        #expect(found.count == 1)
        #expect(finding.component == "Button")
        #expect(finding.screen == "Pay")
        #expect(finding.testTag?.hasPrefix("Pay.Button_") == true)
        #expect(finding.message.contains("label on container of Button"))
    }

    @Test func `a see-through fill is read over the ground its fill tells`() {
        let tile = PantrixContrastPair("icon", .white, on: .white.opacity(1.0 / 6), need: .text)
        func suspicion(on ground: Color?) -> Suspicion? {
            tile.suspicion(of: "Tile", in: .light, ground: ground, isOnAGround: false)
        }
        #expect(suspicion(on: Color(hex: 0x1A3FB0)) == nil)
        #expect(suspicion(on: Color(hex: 0x9EB8FF))?.finding.values["ground"] == "told ground")
        #expect(suspicion(on: nil) == nil, "a fill that tells nothing measures nothing")
        #expect(tile.suspicion(of: "Tile", in: .light, ground: nil, isOnAGround: true) != nil)
        #expect([PantrixContrastNeed.text, .largeText, .mark].map(\.ratio) == [4.5, 3, 3])
    }

    @Test func `nothing is measured while the diagnostics are off`() async throws {
        let asked = Heard<Bool>()
        let view = try await HostedView { [grey] in
            PantrixTheme {
                Color.clear.checkContrast("Button") {
                    asked.append(true)
                    return [grey]
                }
            }
        }
        await view.settle()
        #expect(asked.all.isEmpty)
    }

    @Test func `a tag two views carry, a blank name, a small target and a circle are found`() async throws {
        let found = try await findings(expecting: 4) {
            VStack {
                Color.clear.pantrixTestTag("Pay.Button_go")
                Color.clear.pantrixTestTag("Pay.Button_go")
                Color.clear.checkName("Icon", name: " ")
                Color.clear.checkName("Badge", name: nil)
                Color.clear.checkGraphCycles("Graph", cycles: ["b → a"])
                Color.clear.frame(width: 20, height: 20).checkTouchTarget(min: 44, beyond: CGSize(width: 4, height: 4))
                Color.clear.frame(width: 20, height: 20).checkTouchTarget(
                    min: 44,
                    beyond: CGSize(width: 12, height: 12)
                )
                Color.clear.frame(width: 20, height: 20).minTouchTarget(44)
            }
        }
        #expect(Set(found.map(\.check)) == [.duplicateTestTag, .missingName, .smallTouchTarget, .graphCycle])
        #expect(found.count == 4)
        #expect(
            found.first { $0.check == .smallTouchTarget }?.values == ["width": "28", "height": "28", "needed": "44"]
        )
        #expect(found.first { $0.check == .duplicateTestTag }?.component == "Button")
    }

    @Test func `the same tag on two pages, one after the other, is no finding`() async throws {
        let page = Box(1)
        let findings = PantrixFindings()
        let view = try await HostedView {
            PantrixTheme(diagnostics: findings) { Color.clear.pantrixTestTag("Page_title").id(page.value) }
        }
        for number in 2...6 {
            page.value = number
            try await Task.sleep(for: .milliseconds(350))
        }
        await view.settle()
        #expect(findings.all.isEmpty)
    }

    @Test func `a shortcut a view around has too is found`() async throws {
        let found = try await findings(expecting: 1) {
            VStack { Color.clear.onShortcut(PantrixShortcut("k", command: true)) {} }
                .onShortcut(PantrixShortcut("k", command: true)) {}
        }
        #expect(found.map(\.check) == [.shadowedShortcut])
        #expect(found.first?.values["shortcut"] == "⌘K")
    }

    @Test func `a character two views hear is no finding: the inner one runs`() async throws {
        let help = PantrixShortcut(character: "?")
        let found = try await findings(expecting: 0) {
            VStack { Color.clear.onShortcut(help) {} }.onShortcut(help) {}
        }
        #expect(found.isEmpty)
    }

    @Test func `a language with no words is found, unless the app gives its own`() async throws {
        let findings = PantrixFindings()
        let view = try await HostedView {
            VStack {
                PantrixTheme(locale: PantrixLocale("de"), diagnostics: findings) { Color.clear }
                PantrixTheme(
                    locale: PantrixLocale("fr"),
                    strings: .english.copy { $0.close = "Fermer" },
                    diagnostics: findings
                ) {
                    Color.clear
                }
            }
        }
        try await view.settle { !findings.all.isEmpty }
        #expect(findings.all.map(\.values) == [["language": "de"]])
    }

    @Test func `findings are kept once and every one is handed on`() {
        let handed = PantrixFindings()
        let findings = PantrixFindings(then: handed)
        let one = PantrixFinding(check: .missingName, message: "one")
        let two = PantrixFinding(check: .graphCycle, message: "two")
        [one, two, one].forEach(findings.report)
        #expect(findings.all == [one, two])
        #expect(handed.all == [one, two])
        findings.clear()
        #expect(findings.all.isEmpty)
        #expect(findings.isOn)
        #expect(!PantrixNoDiagnostics().isOn)
    }

    @Test func `a finding knows where its view is`() async throws {
        let findings = PantrixFindings()
        let view = try await HostedView { [grey] in
            PantrixTheme(diagnostics: findings) {
                Color.clear.checkContrast("Button") { [grey] }.frame(width: 100, height: 50)
            }
        }
        try await view.settle { !findings.all.isEmpty }
        let place = findings.all.first.flatMap(findings.boundsOf)
        #expect(place?.size == CGSize(width: 100, height: 50))
    }

    @Test func `an app that lets a finding off hands the others on with their places`() async throws {
        let findings = PantrixFindings()
        let view = try await HostedView { [grey] in
            PantrixTheme(diagnostics: LettingOff("Link", then: findings)) {
                VStack {
                    Color.clear.checkContrast("Button") { [grey] }.frame(width: 100, height: 50)
                    Color.clear.checkContrast("Link") { [grey] }.frame(width: 80, height: 40)
                }
            }
        }
        try await view.settle { !findings.all.isEmpty }
        #expect(findings.all.map(\.component) == ["Button"])
        #expect(findings.all.first.flatMap(findings.boundsOf)?.size == CGSize(width: 100, height: 50))
    }

    @Test func `what is wrong with the theme itself is of no place on the screen`() async throws {
        let findings = PantrixFindings()
        var colors = PantrixColors.light
        colors.textPrimary = colors.background
        let view = try await HostedView { [colors] in
            PantrixTheme(colors: colors, diagnostics: findings) { Color.clear }
        }
        try await view.settle { !findings.all.isEmpty }
        #expect(findings.all.allSatisfy { findings.boundsOf($0) == nil })
    }
}

/// Stands between a theme and its findings, and keeps those of one component back.
private struct LettingOff: PantrixDiagnostics {
    private let component: String
    private let next: PantrixFindings

    init(_ component: String, then next: PantrixFindings) {
        self.component = component
        self.next = next
    }

    func report(_ finding: PantrixFinding) { if finding.component != component { next.report(finding) } }
}
