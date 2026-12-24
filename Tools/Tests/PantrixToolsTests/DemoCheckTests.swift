import Testing

@testable import PantrixTools

struct DemoCheckTests {
    private func rules(_ findings: [Finding]) -> [String] { findings.map(\.rule) }

    private func texts(_ source: String, _ turkish: String?) -> [Finding] {
        DemoCheck.translation(
            of: LintFile(path: "Demo/PantrixDemo/Samples/A.swift", source: source),
            turkish.map { DemoCheck.Text(path: "Demo/PantrixDemo/tr.lproj/A.strings", text: $0) }
        )
    }

    @Test func `a text has its Turkish, whatever it says a value of`() {
        let source = #"""
            let a = String(localized: "Save")
            let b = String(localized: "\(name): \(count)% of \"it\"")
            let c = String(localized: """
                A long text \
                on two lines, \(count) of them.
                """)
            """#
        let turkish = #"""
            /* A remark. */
            "Save" = "Kaydet";
            "%@: %lld%% of \"it\"" = "%1$@";
            "A long text on two lines, %lld of them." = "Uzun";
            """#
        #expect(texts(source, turkish).isEmpty)
        #expect(rules(texts(source, nil)) == ["Untranslated", "Untranslated", "Untranslated"])
        // A sign written once beside a value is another key.
        #expect(texts(source, turkish.replacing("%lld%%", with: "%lld%")).count == 2)
        let left = texts(#"let a = String(localized: "Save")"#, turkish)
        #expect(rules(left) == ["Unsaid", "Unsaid"])
        #expect(left.map(\.line) == [3, 4])
    }

    private let page = """
        /// The page.
        ///
        /// - **One.** A feature
        ///   on two lines.
        enum ButtonSamples: DemoSamples {
            static let api = ["PantrixButton", "View.pantrixMenu"]
            static let examples = [DemoExample("Variants") { ButtonVariantsSample() }]
        }

        /// Says what it is.
        ///
        /// And more.
        private struct ButtonVariantsSample: View {}
        """
    private let text = """
        Sayfa.

        - **Bir.** Özellik.

        ## ButtonVariants: Çeşitler
        Ne olduğu.

        Devamı.
        """
    private let flow = #"KEY: "buttonvariants""#

    private func findings(_ page: String, _ text: String?, api: Set<String>? = nil, flow: String? = nil) -> [Finding] {
        DemoCheck.page(
            in: LintFile(path: "Demo/PantrixDemo/Samples/ButtonSamples.swift", source: page),
            text.map { DemoCheck.Text(path: "ButtonSamples.md", text: $0) },
            api: api ?? ["PantrixButton", "View.pantrixMenu"],
            flows: flow ?? self.flow
        )
    }

    @Test func `a page that has all of its parts is let through`() {
        #expect(findings(page, text).isEmpty)
    }

    @Test func `what a page lacks is found`() {
        #expect(rules(findings(page, nil)) == ["PageText"])
        #expect(rules(findings(page, text, api: ["PantrixButton"])) == ["UnknownAPI"])
        #expect(rules(findings(page, text, flow: "")) == ["Untried"])
        // A longer name does not stand for a shorter one.
        #expect(rules(findings(page, text, flow: flow.replacing("variants", with: "variantsmore"))) == ["Untried"])
        // A tag keeps 32 letters, `view_` among them.
        let long = (
            page: page.replacing("ButtonVariants", with: "ButtonWithAVeryLongNameOfItsOwn"),
            key: "buttonwithaverylongnameofit"
        )
        let turkish = text.replacing("ButtonVariants", with: "ButtonWithAVeryLongNameOfItsOwn")
        #expect(findings(long.page, turkish, flow: "KEY: \"\(long.key)\"").isEmpty)
        #expect(rules(findings(page, text + "\n## Other: Başka\nMetin.")) == ["PageText"])
        #expect(rules(findings(page, text.replacing("\nDevamı.", with: ""))) == ["PageText"])
        #expect(rules(findings(page, text.replacing("- **Bir.** Özellik.", with: ""))) == ["PageText"])
        #expect(
            rules(findings(page.replacing("/// Says", with: "// Says").replacing("/// And", with: "// And"), text))
                .contains("Example")
        )
    }

    @Test func `a dump gives the names of the public API`() {
        let dump = """
            PantrixButton | struct PantrixButton
            View.pantrixMenu(visible:) | func pantrixMenu(visible: Bool)
            """
        #expect(DemoCheck.publicNames(in: dump) == ["PantrixButton", "View.pantrixMenu"])
    }
}
