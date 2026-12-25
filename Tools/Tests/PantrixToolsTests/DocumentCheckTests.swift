import Foundation
import Testing

@testable import PantrixTools

@Suite("The documents are read against the library and against their other language")
struct DocumentCheckTests {
    private static let library = LibraryIndex([
        """
        EnvironmentValues.pantrixTheme | var pantrixTheme: PantrixTheme.Values { get set }
        PantrixButton | @MainActor struct PantrixButton<Leading>
        PantrixButton.init(_:variant:tagKey:action:leadingIcon:) | init(_ text: String, variant: PantrixButtonVariant \
        = .primary, tagKey: String? = nil, action: @escaping () -> Void, leadingIcon: () -> Leading = { EmptyView() })
        PantrixButtonVariant | enum PantrixButtonVariant
        PantrixButtonVariant.primary | case primary
        PantrixButtonVariant.ghost | case ghost
        PantrixTheme | struct PantrixTheme
        PantrixTheme.Values | struct Values
        PantrixTheme.Values.colors | let colors: PantrixColors
        PantrixColors | struct PantrixColors
        PantrixColors.primary | let primary: Color
        View.pantrixMenu(visible:items:) | func pantrixMenu(visible: Binding<Bool>, items: [PantrixButton]) -> some View
        """
    ])

    private func problems(_ code: String) -> [String] {
        SnippetCheck(library: Self.library).problems(in: code).map(\.message)
    }

    @Test("a call the library has is let through, whatever it leaves out")
    func rightCalls() {
        #expect(problems(#"PantrixButton("Save", variant: .ghost, tagKey: "save") { save() }"#).isEmpty)
        #expect(problems(#"PantrixButton("Save", action: save)"#).isEmpty)
        #expect(problems(#"PantrixButton("Save") { save() } leadingIcon: { icon }"#).isEmpty)
        #expect(problems(#"card.pantrixMenu(visible: $isOpen, items: items)"#).isEmpty)
        #expect(problems("theme.colors.primary").isEmpty)
        #expect(problems("struct PantrixOwn {}\nlet own = PantrixOwn(any: 1)").isEmpty)
        #expect(problems("dependencies: [.package(url: address, from: version)]").isEmpty)
    }

    @Test("what the library does not have is named, with its line")
    func wrongCalls() {
        #expect(problems("PantrixKnob()") == ["PantrixKnob is no public name of the library"])
        #expect(problems(#"PantrixButton(label: "Save") {}"#).contains("PantrixButton takes no label:"))
        #expect(problems(#"PantrixButton("Save")"#) == ["PantrixButton is not given action:"])
        #expect(problems(#"PantrixButton("Save", variant: .loud) {}"#) == ["PantrixButtonVariant has no loud"])
        #expect(
            problems(#"PantrixButton("Save", tagKey: "a", variant: .ghost) {}"#)
                == ["PantrixButton takes variant: in another place"]
        )
        #expect(problems("theme.colors.brand") == ["PantrixColors has no brand"])
        #expect(
            problems("card.pantrixMenu(isPresented: $isOpen, items: [])").contains("pantrixMenu takes no isPresented:")
        )
        #expect(
            problems("@Environment(\\.pantrixPalette) var palette") == ["pantrixPalette is no value of the environment"]
        )
        #expect(problems("PantrixButton(") == ["the code does not parse"])
        let second = SnippetCheck(library: Self.library).problems(in: "let one = 1\nPantrixKnob()")
        #expect(second.map(\.line) == [2])
    }

    @Test("a name in a sentence is one of the library's")
    func sentences() {
        let text = MarkdownText(
            path: "a.md",
            text: "`PantrixButton` and `PantrixButtonVariant.loud`, of `PantrixCharts`."
        )
        let found = DocumentCheck.code(of: text, SnippetCheck(library: Self.library))
        #expect(found.map(\.message) == ["PantrixButtonVariant has no loud"])
    }

    // MARK: Two languages

    private static let english = """
        # Dates

        Türkçesi: [dates.tr.md](./dates.tr.md)

        ## 1. What it is

        - one
        - two

        ```swift
        // A comment.
        let word = "Save"
        ```
        """

    private func pair(_ turkish: String) -> [String] {
        let texts = ["dates.md": Self.english, "dates.tr.md": turkish].map {
            ($0.key, MarkdownText(path: $0.key, text: $0.value))
        }
        let all = Dictionary(uniqueKeysWithValues: texts)
        return all.values.flatMap { DocumentCheck.pair($0, all) }.map(\.message)
    }

    @Test("a translation has the same headings, lists and code, whatever its words are")
    func sameShape() {
        let turkish = """
            # Tarihler

            English: [dates.md](./dates.md)

            ## 1. Nedir

            - bir
            - iki

            ```swift
            // Bir yorum.
            let word = "Kaydet"
            ```
            """
        #expect(pair(turkish).isEmpty)
        #expect(pair(turkish.replacing("## 1.", with: "### 1.")).first?.hasPrefix("the heading 2 is not") == true)
        #expect(pair(turkish.replacing("- iki\n", with: "")).first?.contains("(1 here, 2 there)") == true)
        #expect(pair(turkish.replacing("let word", with: "let kelime")).first?.hasPrefix("the block of code 1") == true)
        #expect(pair(turkish.replacing("English: ", with: "")).count == 1)
    }

    @Test("a link leads to a file there is and to a heading in it, and a Turkish text to the Turkish one")
    func links() {
        let texts = [
            "docs/a.md": "[b](./b.md#2-what-it-is) [gone](../gone.md) [lost](b.md#lost) [web](https://example.com)",
            "docs/a.tr.md": "[b](./b.md)",
            "docs/b.md": "## 2. What it is",
            "docs/b.tr.md": "## 2. Nedir"
        ].map { ($0.key, MarkdownText(path: $0.key, text: $0.value)) }
        let all = Dictionary(uniqueKeysWithValues: texts)
        let found = all.keys.sorted().compactMap { all[$0] }.flatMap { text in
            DocumentCheck.links(of: text, all) { all[$0] != nil }
        }
        #expect(
            found.map(\.message) == [
                "leads nowhere: ../gone.md", "docs/b.md has no heading #lost", "./b.md has a Turkish of its own"
            ]
        )
    }

    // MARK: The library as it is

    /// The demo's examples compile: whatever the check says of one is a mistake of its own.
    @Test("nothing is said of code that compiles")
    func compiledCode() throws {
        let folder = URL(filePath: #filePath).deletingLastPathComponent()
        let repository = try #require(Repository.around(folder))
        var check = SnippetCheck(library: try LibraryIndex(repository))
        for file in try repository.swiftFiles(under: "Demo/PantrixDemo") {
            check.added.formUnion(
                SnippetCheck.added(in: LintFile(path: "", source: try String(contentsOf: file, encoding: .utf8)))
            )
        }
        let files = try repository.swiftFiles(under: "Demo/PantrixDemo/Samples")
        #expect(files.count > 100)
        let found = try Lint.read(files) { [check] file in
            check.problems(in: try String(contentsOf: file, encoding: .utf8)).map {
                Finding(file: file.lastPathComponent, line: $0.line, rule: "", message: $0.message)
            }
        }
        #expect(found.isEmpty, "\(found.prefix(40).map(\.description).joined(separator: "\n"))")
    }
}
