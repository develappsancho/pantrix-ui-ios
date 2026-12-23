import Testing

@testable import PantrixTools

struct LintTests {
    /// The names of the rules a piece of source breaks, in the components' module unless told.
    private func rules(_ source: String, in path: String = "Sources/PantrixComponents/Elements/Button.swift")
        -> [String]
    {
        Lint.findings(in: source, path: path).map(\.rule)
    }

    @Test func `the tag's key stands last before the closures`() {
        #expect(rules("init(text: String, tagKey: String? = nil, action: @escaping () -> Void) {}").isEmpty)
        #expect(rules("init(tagKey: String?, onSelect: ((Int) -> Void)? = nil) {}").isEmpty)
        #expect(rules("init(tagKey: String? = nil, loading: Bool = false) {}") == ["TagKeyPlace"])
    }

    @Test func `a public type has the prefix`() {
        #expect(rules("/// A style.\npublic struct PantrixButtonStyle {}").isEmpty)
        #expect(rules("struct ButtonStyle {}").isEmpty)
        #expect(rules("/// A style.\npublic struct ButtonStyle {}") == ["TypePrefix"])
    }

    @Test func `a component does not write its identifier itself`() {
        #expect(rules("let a = view.accessibilityIdentifier(\"a\")") == ["RawIdentifier"])
        let home = "Sources/PantrixFoundation/Testing/TestTag.swift"
        #expect(rules("let a = view.accessibilityIdentifier(tag)", in: home).isEmpty)
    }

    @Test func `a tag is not made of what a person reads`() {
        #expect(rules("let a = PantrixButton(text, tagKey: \"save\")").isEmpty)
        #expect(rules("let a = PantrixButton(text, tagKey: label.lowercased())") == ["TagFromVisibleText"])
    }

    @Test func `the strings hold words only`() {
        let strings =
            "struct Words { public var close: String\n public var months: [String]\n public var is24: Bool }"
        #expect(rules(strings, in: "Sources/PantrixFoundation/Languages/Words.swift").contains("SettingInStrings"))
        let words = "struct Words { public var close: String }"
        #expect(!rules(words, in: "Sources/PantrixFoundation/Languages/Words.swift").contains("SettingInStrings"))
    }

    @Test func `the library stands on Apple's frameworks`() {
        #expect(rules("import SwiftUI\nimport PantrixFoundation").isEmpty)
        #expect(rules("import Charts") == ["ForeignImport"])
        #expect(rules("import Testing") == ["ForeignImport"])
        #expect(rules("import Testing", in: "Sources/PantrixTesting/Find.swift").isEmpty)
    }

    @Test func `what Apple keeps to itself is not reached`() {
        #expect(rules("let a = dlsym(library, \"a\")") == ["PrivateAPI"])
        #expect(rules("let a = view.value(forKey: \"_private\")") == ["PrivateAPI"])
        #expect(rules("let a = perform()").isEmpty)
        #expect(rules("let a = view.perform(selector)") == ["PrivateAPI"])
        #expect(rules("let a = theme.haptics.perform(.error)").isEmpty)
        #expect(rules("let a = dlsym(library, \"a\")", in: "Sources/PantrixTesting/Find.swift").isEmpty)
    }

    @Test func `what every style has is described where it is asked for`() {
        let merged = "public func merged(with other: Self?) -> Self { self }"
        #expect(rules("/// A style.\npublic struct PantrixAStyle: PantrixStyleKey { \(merged) }").isEmpty)
        #expect(!rules("/// Some colours.\npublic struct PantrixAColors: Hashable { \(merged) }").isEmpty)
    }

    @Test func `text goes through the wrappers`() {
        #expect(rules("let a = PantrixText(title)").isEmpty)
        #expect(rules("let a = Text(title)") == ["BareText"])
        #expect(rules("let a = Text(title)", in: "Sources/PantrixComponents/Elements/Text.swift").isEmpty)
    }

    @Test func `a word comes from the strings`() {
        #expect(rules("let a = view.accessibilityLabel(strings.close)").isEmpty)
        #expect(rules("let a = PantrixText(\"\\(first) / \\(count)\")").isEmpty)
        #expect(rules("let a = view.accessibilityLabel(\"Close\")") == ["LiteralText"])
    }

    @Test func `a side turns with the language`() {
        #expect(rules("let a = view.padding(.leading, space)").isEmpty)
        #expect(rules("let a = view.textAlignment(.left)") == ["FixedSide"])
        #expect(rules("let a = frame.left").isEmpty)
    }

    @Test func `a size is the style's`() {
        #expect(rules("let a = view.padding(0).frame(width: style.width)").isEmpty)
        #expect(rules("let a = view.padding(.horizontal, 12)") == ["SizeOutsideStyle"])
        #expect(rules("let a = view.offset(x: -4)") == ["SizeOutsideStyle"])
        let style = "Sources/PantrixComponents/Elements/ButtonStyle.swift"
        #expect(rules("let a = view.padding(.horizontal, 12)", in: style).isEmpty)
    }

    @Test func `a colour is the theme's`() {
        #expect(rules("let a = Color.clear").isEmpty)
        #expect(rules("let a = Color.red") == ["ColorOutsideTokens"])
        #expect(rules("let a = Color(red: 1, green: 0, blue: 0)") == ["ColorOutsideTokens"])
    }

    @Test func `what is public says what it is for`() {
        #expect(rules("public func open() {}") == ["DocSentence"])
        #expect(rules("/// opens it\npublic func open() {}") == ["DocSentence"])
        #expect(rules("/// Opens it.\npublic func open() {}").isEmpty)
        #expect(rules("func open() {}").isEmpty)
    }

    @Test func `each parameter is described`() {
        #expect(rules("/// Opens it.\npublic func open(at place: Int) {}") == ["UndocumentedParameter"])
        #expect(rules("/// Opens it at `place`.\npublic func open(at place: Int) {}").isEmpty)
        #expect(rules("/// Opens it.\n///\n/// - Parameter place: Where.\npublic func open(at place: Int) {}").isEmpty)
        #expect(rules("/// - Parameters:\n///   - place: Where.\npublic init(at place: Int) {}").isEmpty)
    }

    @Test func `a rule is let off where the reason is written`() {
        #expect(rules("let a = Color.red // lint:allow ColorOutsideTokens: Red in every theme.").isEmpty)
        #expect(rules("// lint:allow ColorOutsideTokens: Red in every theme.\nlet a = Color.red").isEmpty)
        #expect(
            rules("let a = Color.red // lint:allow ColorOutsideTokens:") == ["Allowance"]
        )
        #expect(rules("let a = Color.clear // lint:allow ColorOutsideTokens: Red.") == ["Allowance"])
    }

    @Test func `the rules are the library's and not the demo's or the tests'`() {
        #expect(rules("import Charts\nlet a = Text(\"a\").padding(4)", in: "Demo/PantrixDemo/Page.swift").isEmpty)
        #expect(rules("let a = Text(\"a\").padding(4)", in: "Sources/PantrixComponents/ButtonPreviews.swift").isEmpty)
    }
}

struct PublicContentTests {
    private func messages(_ text: String) -> [String] {
        PublicContent.findings(in: text, path: "a").map(\.message)
    }

    /// Put together here, so that this file does not hold what the check looks for.
    @Test func `what belongs to one person or one machine is found`() {
        #expect(messages("/" + "Users/someone/project") == ["a path of one machine"])
        #expect(messages("write to someone" + "@mail.com") == ["an address: someone" + "@mail.com"])
        #expect(messages("DEVELOPMENT_TEAM" + " = ABCDE12345").count == 1)
        #expect(messages("ghp" + "_abcdefghijkl") == ["a key"])
    }

    @Test func `an example's address and a variable are let be`() {
        #expect(messages("name@company.com").isEmpty)
        #expect(messages("ada@acme.example").isEmpty)
        #expect(messages("DEVELOPMENT_TEAM = $(TEAM)").isEmpty)
        #expect(messages("@Environment(\\.locale) private var locale").isEmpty)
    }
}
