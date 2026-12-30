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

    @Test func `what is said of one declaration stands before what is said of all`() throws {
        let chip = """
            pair selected onSelect selected
            label com.pantrixui.chip/ChoiceChip selected selected
            label com.pantrixui.*/Choice* onSelect action
            """
        let parameters: [KotlinDeclaration.Parameter] = [
            .init(name: "selected", type: "Boolean"), .init(name: "onSelect", type: "() -> Unit")
        ]
        let read = try ParityMapping(chip)
        #expect(read.labels(of: parameters, in: "com.pantrixui.chip/ChoiceChip").map(\.name) == ["selected", "action"])
        #expect(read.labels(of: parameters, in: "com.pantrixui.chip/ChipGroup").map(\.name) == ["selected"])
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
            mapping.labels(of: names.map { .init(name: $0, type: "T") }, in: "").map(\.name)
        }
        #expect(labels("options", "selected", "onSelect", "modifier") == ["options", "selected"])
        #expect(labels("onSelect") == ["onSelect"])
    }

    @Test func `a label can be one declaration's alone`() throws {
        let mapping = try ParityMapping("label a.b/Clock clock now\nlabel a.b/Clock zone -\nparameter clock time")
        let parameters = ["clock", "zone"].map { KotlinDeclaration.Parameter(name: $0, type: "T") }
        #expect(mapping.labels(of: parameters, in: "a.b/Clock").map(\.name) == ["now"])
        #expect(mapping.labels(of: parameters, in: "a.b/Other").map(\.name) == ["time", "zone"])
    }

    @Test func `a star in both sides of a name stands for the same thing`() throws {
        let mapping = try ParityMapping("name a.b/Theme.* ThemeValues.*\nname a.b/Theme.old -\nmember Default standard")
        #expect(mapping.name(for: "a.b/Theme.Colors") == .some("ThemeValues.colors"))
        #expect(mapping.name(for: "a.b/Theme.old") == .some(nil))
        #expect(mapping.name(for: "a.b/Other") == nil)
        #expect(mapping.member("Default") == "standard")
        #expect(mapping.member("MAX_TAG_KEY_LENGTH") == "maxTagKeyLength")
        #expect(throws: ParityMapping.Problem.self) { try ParityMapping("name a*/b* C.*") }
    }

    @Test
    func `a sealed type's kinds are an enum's cases or a type's functions, and members may stand in another type`()
        throws
    {
        func declared(_ kind: KotlinDeclaration.Kind, _ name: String, _ parameters: [String]? = nil)
            -> KotlinDeclaration
        {
            let parameters = parameters?.map { KotlinDeclaration.Parameter(name: $0, type: "T") }
            return KotlinDeclaration(kind: kind, package: "a", name: name, parameters: parameters)
        }
        let kotlin = [
            declared(.interface, "Point"), declared(.object, "Point.Now"),
            declared(.type, "Point.Relative", ["amount"]),
            declared(.property, "Point.Relative.amount"), declared(.type, "Words"), declared(.property, "Words.close"),
            declared(.type, "Item"), declared(.type, "Item.Button", ["key"]), declared(.property, "Item.Button.key"),
            declared(.function, "Window", ["size"]), declared(.type, "Window")
        ]
        let swift = [
            symbol(.type, "PantrixPoint"), symbol(.enumCase, "PantrixPoint", "now"),
            symbol(.enumCase, "PantrixPoint", "relative(_:)"), symbol(.type, "PantrixWords"),
            symbol(.type, "PantrixWords", "Pack"), symbol(.property, "PantrixWords", "Pack", "close"),
            symbol(.type, "PantrixWindow"), symbol(.initializer, "PantrixWindow", "init(size:)"),
            symbol(.type, "PantrixItem"), symbol(.function, "PantrixItem", "button(key:)")
        ]
        let check = try ParityCheck(mapping: "lookup PantrixWords PantrixWords.Pack", known: "", complete: "")
        let outcome = check.compare(kotlin, with: swift)
        #expect(outcome.missing.isEmpty, "\(outcome.missing)")
        #expect(outcome.findings.isEmpty, "\(outcome.findings)")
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
        // Compared with nothing, the lines about what Swift alone has fit nothing.
        #expect(!outcome.findings.contains { $0.message.contains(": com.") }, "\(outcome.findings)")
        #expect(outcome.missing.values.reduce(0) { $0 + $1.count } > 3000)
    }

    @Test func `the followed library's pictures are taken once for a commit, and only where it is`() throws {
        let files = FileManager.default
        let root = files.temporaryDirectory.appending(path: "pictures-\(UUID().uuidString)")
        defer { try? files.removeItem(at: root) }
        let (taken, checkout) = (root.appending(path: "build/compose"), root.appending(path: "checkout"))
        for folder in [root.appending(path: "Parity"), taken, checkout] {
            try files.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        let kept = try #require(Repository.around(URL(filePath: #filePath))).root.appending(path: "Parity/pin.json")
        try files.copyItem(at: kept, to: root.appending(path: "Parity/pin.json"))
        let store = ParityStore(repository: Repository(root: root))
        try store.pin().commit.write(to: taken.appending(path: "commit"), atomically: true, encoding: .utf8)
        // The folder is no checkout: git would stop here, were it asked for them again.
        try store.takePictures(from: checkout)
        try files.removeItem(at: taken.appending(path: "commit"))
        try store.takePictures(from: root.appending(path: "nowhere"))
        #expect(!files.fileExists(atPath: taken.path), "another commit's pictures are no measure")
        #expect(throws: (any Error).self) { try store.takePictures(from: checkout) }
    }

    @Test(arguments: ["/work/pantrix-ui-ios", "/work/pantrix-ui-ios/"])
    func `the followed library stands beside this one, however its folder's address ends`(_ root: String) {
        let repository = Repository(root: URL(filePath: root))
        #expect(repository.checkout(at: nil).path == "/work/pantrix-ui-cmp")
        #expect(repository.checkout(at: "/elsewhere/cmp").path == "/elsewhere/cmp")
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

struct PublicAPITests {
    private func symbol(_ name: String, _ declaration: String) -> SwiftSymbol {
        SwiftSymbol(
            module: "M",
            kind: .function,
            path: name.split(separator: ".").map(String.init),
            declaration: declaration
        )
    }

    @Test func `a call that would no longer compile is named`() {
        let dump = """
            Button.init(_:size:) | init(_ text: String, size: Size = .medium)
            Button.press() | func press()
            Button.size | var size: Size
            """
        func broken(_ symbols: SwiftSymbol...) -> [String] { PublicAPI.broken(from: dump, to: symbols) }
        let press = symbol("Button.press()", "func press()")
        let size = symbol("Button.size", "var size: Size")
        let more = symbol("Button.init(_:tone:size:)", "init(_ text: String, tone: Tone = .calm, size: Size = .medium)")
        #expect(broken(more, press, size).isEmpty, "one more that need not be given")
        let asked = symbol("Button.init(_:tone:size:)", "init(_ text: String, tone: Tone, size: Size = .medium)")
        #expect(broken(asked, press, size) == ["Button.init(_:size:)"])
        let less = symbol("Button.init(_:)", "init(_ text: String)")
        #expect(broken(less, press) == ["Button.init(_:size:)", "Button.size"])
    }

    @Test func `a module that is new has no dump yet, and gets one`() throws {
        let files = FileManager.default
        let root = files.temporaryDirectory.appending(path: "dumps-\(UUID().uuidString)")
        defer { try? files.removeItem(at: root) }
        try files.createDirectory(at: root.appending(path: "API"), withIntermediateDirectories: true)
        let api = PublicAPI(repository: Repository(root: root))
        let symbols = ["PantrixCharts": [symbol("Chart.draw()", "func draw()")]]
        #expect(try api.findings(for: symbols).map(\.message) == ["not in the dump: Chart.draw() | func draw()"])
        #expect(try api.update(with: symbols).isEmpty)
        #expect(try api.findings(for: symbols).isEmpty)
    }
}

struct MeasureTests {
    @Test func `the lines of each module are counted by the folder their file stands in`() throws {
        let report = """
            {"data": [{"files": [
              {"filename": "/r/Sources/PantrixFoundation/A.swift", "summary": {"lines": {"count": 10, "covered": 9}}},
              {"filename": "/r/Sources/PantrixFoundation/B/C.swift", "summary": {"lines": {"count": 10, "covered": 6}}},
              {"filename": "/Sources/PantrixTesting/Previews.swift", "summary": {"lines": {"count": 9, "covered": 0}}},
              {"filename": "/r/Tests/D.swift", "summary": {"lines": {"count": 10, "covered": 0}}}
            ]}]}
            """
        let modules = try Measure.coverage(in: Data(report.utf8))
        #expect(modules.count == 1)
        #expect(modules["PantrixFoundation"]?.coverage == 75)
    }

    @Test func `a module the tests run through too little of is a finding`() {
        var module = Measure.Module(name: "PantrixFoundation", coveredLines: 88, lines: 100)
        #expect(Measure.findings(for: [module, Measure.Module(name: "PantrixComponents")]).isEmpty)
        module.coveredLines = 87
        #expect(Measure.findings(for: [module]).map(\.file) == ["Sources/PantrixFoundation"])
    }

    @Test func `a module larger than its budget is a finding`() {
        var module = Measure.Module(name: "PantrixFoundation", codeBytes: 1_200_000)
        #expect(Measure.findings(for: [module]).isEmpty)
        module.codeBytes += 1
        #expect(Measure.findings(for: [module]).map(\.rule) == ["Size"])
    }

    @Test func `code and data are read from the table size writes`() {
        #expect(Measure.codeBytes(in: "__TEXT\t__DATA\t__OBJC\tothers\tdec\thex\n900\t50\t0\t7\t957\t3bd\tA.o") == 950)
    }
}
