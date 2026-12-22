import Foundation
import Testing

@testable import PantrixTools

struct ParityTests {
    private let mapping = """
        # A comment
        parameter modifier - # SwiftUI's modifiers
        parameter onClick action
        pair selected onSelect selected
        receiver Modifier View
        name */remember* -
        """

    private let kotlin = [
        KotlinDeclaration(
            kind: .function,
            package: "com.pantrixui.button",
            name: "PantrixButton",
            isComposable: true,
            parameters: [
                .init(name: "text", type: "String"),
                .init(name: "onClick", type: "() -> Unit"),
                .init(name: "modifier", type: "Modifier", default: "Modifier"),
                .init(name: "loading", type: "Boolean", default: "false"),
                .init(name: "tagKey", type: "String?", default: "null")
            ]
        ),
        KotlinDeclaration(
            kind: .enumeration,
            package: "com.pantrixui.button",
            name: "ButtonVariant",
            entries: ["Solid", "Soft"]
        ),
        KotlinDeclaration(kind: .function, package: "com.pantrixui.a11y", name: "focusRing", receiver: "Modifier"),
        KotlinDeclaration(kind: .function, package: "com.pantrixui.button", name: "rememberButtonState")
    ]

    private func symbol(_ kind: SwiftSymbol.Kind, _ path: String...) -> SwiftSymbol {
        SwiftSymbol(module: "PantrixComponents", kind: kind, path: path, declaration: "")
    }

    private var swift: [SwiftSymbol] {
        [
            symbol(.type, "PantrixButton"),
            symbol(.initializer, "PantrixButton", "init(_:loading:tagKey:action:)"),
            symbol(.property, "PantrixButton", "body"),
            symbol(.type, "PantrixButtonVariant"),
            symbol(.enumCase, "PantrixButtonVariant", "solid"),
            symbol(.enumCase, "PantrixButtonVariant", "soft"),
            symbol(.function, "View", "focusRing(_:)")
        ]
    }

    private func compare(
        _ symbols: [SwiftSymbol],
        known: String = "",
        complete: String = "",
        mapping: String? = nil
    ) throws -> ParityCheck.Outcome {
        try ParityCheck(mapping: mapping ?? self.mapping, known: known, complete: complete)
            .compare(kotlin, with: symbols)
    }

    @Test func `an empty library has everything still to be written`() throws {
        let outcome = try compare([])
        #expect(outcome.written == 0)
        #expect(outcome.missing["com.pantrixui.button"]?.count == 5)
        #expect(outcome.missing["com.pantrixui.a11y"] == ["com.pantrixui.a11y/Modifier.focusRing"])
        #expect(outcome.findings.isEmpty)
        #expect(outcome.report.hasPrefix("0 written, 0 known differences, 6 to write\n"))
    }

    @Test func `a written component is found, its closure where Swift puts it`() throws {
        let outcome = try compare(swift)
        #expect(outcome.missing.isEmpty)
        #expect(outcome.findings.isEmpty)
        #expect(outcome.written == 6)
    }

    @Test func `a parameter that is missing or out of its place is still to be written`() throws {
        for labels in ["init(_:tagKey:action:)", "init(_:tagKey:loading:action:)", "init(_:loading:tagKey:)"] {
            var changed = swift
            changed[1] = symbol(.initializer, "PantrixButton", labels)
            #expect(
                try compare(changed).missing["com.pantrixui.button"]
                    == ["com.pantrixui.button/PantrixButton(text, action, loading, tagKey)"]
            )
        }
    }

    @Test func `a parameter only Swift has is a finding`() throws {
        var changed = swift
        changed[1] = symbol(.initializer, "PantrixButton", "init(_:loading:glow:tagKey:action:)")
        #expect(try compare(changed).findings.map(\.file) == ["PantrixComponents/PantrixButton(glow)"])
    }

    @Test func `what only Swift has is a finding unless its reason is known`() throws {
        let more = swift + [symbol(.type, "PantrixGlow")]
        #expect(try compare(more).findings.map(\.file) == ["PantrixComponents/PantrixGlow"])
        let known = try compare(more, known: "PantrixComponents/PantrixGlow # iOS's own")
        #expect(known.findings.isEmpty)
        #expect(known.known == 1)
    }

    @Test func `a known difference that matches nothing is a finding`() throws {
        let outcome = try compare(swift, known: "# A comment\ncom.pantrixui.gone/* # It went")
        #expect(outcome.findings.map(\.line) == [2])
    }

    @Test func `a known difference says why`() {
        #expect(throws: ParityMapping.Problem.self) { try compare(swift, known: "com.pantrixui.a11y/*") }
    }

    @Test func `nothing may be missing in a complete package`() throws {
        let outcome = try compare([], complete: "com.pantrixui.a11y")
        #expect(outcome.findings.map(\.file) == ["com.pantrixui.a11y/Modifier.focusRing"])
    }

    @Test func `a value and its callback are one label`() throws {
        let mapping = try ParityMapping(self.mapping)
        func labels(_ names: String...) -> [String] {
            mapping.labels(of: names.map { .init(name: $0, type: "T") }).map(\.name)
        }
        #expect(labels("options", "selected", "onSelect", "modifier") == ["options", "selected"])
        #expect(labels("onSelect") == ["onSelect"])
    }

    @Test func `a type has the prefix once and no companion`() throws {
        let mapping = try ParityMapping(self.mapping)
        #expect(mapping.type("ButtonStyle") == "PantrixButtonStyle")
        #expect(mapping.type("PantrixStrings.Companion") == "PantrixStrings")
        #expect(mapping.type("Modifier") == "View")
    }

    /// The files the repository itself keeps, so that a line of them that cannot be read is found here.
    @Test func `the repository's own lists are read`() throws {
        let repository = try #require(Repository.around(URL(filePath: #filePath)))
        let store = ParityStore(repository: repository)
        let outcome = try store.check().compare(store.declarations(), with: [])
        #expect(outcome.findings.isEmpty)
        #expect(outcome.missing.values.reduce(0) { $0 + $1.count } > 3000)
    }

    @Test func `a mark that shows nothing is written as an escape`() {
        #expect(ParityStore.visible("a\u{00A0}b\u{061C} c") == "a\\u00a0b\\u061c c")
    }

    @Test(arguments: [
        ("a/B", "a/B", true), ("a/B", "a/*", true), ("a/B.c", "*/B*", true), ("a/B", "a/C", false),
        ("ab", "a*b*c", false),
        ("a.a", "a*a", true), ("a", "a*a", false)
    ])
    func `a star stands for any run of characters`(name: String, pattern: String, fits: Bool) {
        #expect(matches(name, pattern: pattern) == fits)
    }
}

struct SwiftSymbolTests {
    private let graph = """
        {"module": {"name": "PantrixComponents"}, "symbols": [
          {"kind": {"identifier": "swift.init"}, "accessLevel": "public", "identifier": {"precise": "s:a"},
           "pathComponents": ["PantrixButton", "init(_:tagKey:)"],
           "declarationFragments": [{"spelling": "init("}, {"spelling": "_ text:\\n    String)"}]},
          {"kind": {"identifier": "swift.method"}, "accessLevel": "public",
           "identifier": {"precise": "s:b::SYNTHESIZED::s:c"}, "pathComponents": ["PantrixButton", "padding(_:)"]},
          {"kind": {"identifier": "swift.struct"}, "accessLevel": "internal", "identifier": {"precise": "s:d"},
           "pathComponents": ["Hidden"]}
        ]}
        """

    @Test func `a graph gives the public symbols with their labels`() throws {
        let symbols = try SymbolGraph.symbols(in: Data(graph.utf8), module: "PantrixComponents")
        #expect(symbols.count == 1)
        #expect(symbols[0].kind == .initializer)
        #expect(symbols[0].owner == "PantrixButton")
        #expect(symbols[0].labels == ["_", "tagKey"])
        #expect(PublicAPI.dump(symbols) == "PantrixButton.init(_:tagKey:) | init(_ text: String)\n")
    }
}
