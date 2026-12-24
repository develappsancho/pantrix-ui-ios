import Foundation
import PantrixComponents
import Testing

/// How the demo reads its own code and the library's: `Demo/PantrixDemo/Reading`, which is compiled into these tests.
struct ReadingTests {
    private func declarations(_ source: String) -> [SwiftDeclaration] { SwiftFile(source).declarations }

    @Test func `a declaration has its documentation, its head and its body`() throws {
        let source = #"""
            import SwiftUI

            /// A button.
            ///
            /// It is pressed.
            @MainActor
            public struct Button<Label: View>: View where Label: Sendable {
                /// What it says.
                public let text: String
                private var count = 0
                // MARK: Making

                /// Makes one.
                public init(
                    _ text: String,
                    size: CGFloat = 4,
                    action: @escaping () -> Void = { print("}") }
                ) { self.text = "\(text.map { "{\($0)" })" }

                public var body: some View {
                    Text(text)
                }

                static func == (one: Self, other: Self) -> Bool { true }
            }

            #if DEBUG
            extension Button where Label == EmptyView { public func small() -> Self { self } }
            #endif
            """#
        let found = declarations(source)
        #expect(found.map(\.name) == ["Button", "Button"])
        let button = try #require(found.first)
        #expect(button.kind == .structure && button.isPublic)
        #expect(button.docs == ["A button.", "", "It is pressed."])
        #expect(button.signature.hasPrefix("@MainActor\npublic struct Button<Label: View>: View where Label"))
        #expect(!button.signature.contains("{"))
        #expect(button.members.map(\.name) == ["text", "count", "init", "body", "=="])
        #expect(button.members.map(\.isPublic) == [true, false, true, true, false])
        #expect(button.members[2].docs == ["Makes one."])
        #expect(button.members[2].signature.hasSuffix("print(\"}\") }\n)"))
        #expect(button.members[3].code == "public var body: some View {\n    Text(text)\n}")
        #expect(found[1].kind == .extended && found[1].members.map(\.name) == ["small"])
    }

    @Test func `what goes on over a line belongs to one declaration`() {
        let source = """
            enum Side: String {
                /// The two at the ends.
                case start = "s", end(Int)
                case middle
            }
            let long =
                first
                ?? second
            func far(_ one: Int)
                -> Int
            { one }
            var after: Int
            """
        let found = declarations(source)
        #expect(found.map(\.name) == ["Side", "long", "far", "after"])
        #expect(found[0].members.map(\.name) == ["start", "end", "middle"])
        #expect(found[0].members[1].docs == ["The two at the ends."])
        #expect(found[2].signature == "func far(_ one: Int)\n    -> Int")
    }

    @Test func `the parameters of a function are told apart`() {
        let signature = """
            public init<Content>(
                _ text: String,
                in window: PantrixWindow? = nil,
                names: [String: Int] = [:],
                @ViewBuilder content: @escaping (_ key: String, Int) -> Content = { _, _ in EmptyView() },
                mark: String = ",:="
            ) where Content: View
            """
        let all = SwiftParameter.all(in: signature)
        #expect(all.map(\.name) == ["text", "window", "names", "content", "mark"])
        #expect(all.map(\.standard) == [nil, "nil", "[:]", "{ _, _ in EmptyView() }", "\",:=\""])
        #expect(all[1].type == "PantrixWindow?")
        #expect(all[3].type == "@ViewBuilder @escaping (_ key: String, Int) -> Content")
        #expect(SwiftParameter.all(in: "public var colors: PantrixColors").isEmpty)
    }

    @Test func `the code of an example has what it is built with`() {
        let file = SwiftFile(
            """
            struct OneSample: View { let a = Row(shades: scale.shades) }
            struct TwoSample: View { let b = String(localized: "Row") }
            struct Row: View { let c = Cell() }
            struct Cell {}
            extension Scale { var shades: [Int] { [] } }
            extension String { var folded: String { self } }
            extension Row { func wide() {} }
            """
        )
        #expect(
            file.code(of: "OneSample").components(separatedBy: "\n\n").map { $0.prefix(15) } == [
                "struct OneSampl", "struct Row: Vie", "struct Cell {}", "extension Scale", "extension Row {"
            ]
        )
        // The name in a text counts too: a scan does not tell it from code, and shows a little too much.
        #expect(!file.code(of: "TwoSample").contains("extension String"))
    }

    @Test func `what stands after a name is told without its value`() {
        let source = """
            struct Colors {
                public static let light = Colors(
                    primary: .blue
                )
                var chart: [Color] = [.red, .green]
                let action: (_ key: String) -> Void
                func color(
                    for index: Int = 0
                ) -> Color { chart[index] }
            }
            enum Shape { case fixed(CGFloat), full }
            """
        let found = declarations(source)
        #expect(
            found[0].members.map(\.type) == ["", "[Color]", "(_ key: String) -> Void", "(for index: Int = 0) -> Color"]
        )
        #expect(found[1].members.map(\.name) == ["fixed", "full"])
    }

    @Test func `a documentation is read part by part`() {
        let text = DocText(
            """
            The first
            paragraph.

            - **One.** An item
              on two lines.
            - Two.

            After the list:

                let a = 1

                let b = 2

            - Parameters:
              - text: What it says,
                in full.
              - size: How large.
            - Returns: The button.
            """
            .components(separatedBy: "\n")
        )
        #expect(
            text.blocks == [
                .text("The first paragraph."), .bullet("**One.** An item on two lines."), .bullet("Two."),
                .text("After the list:"), .code("let a = 1\n\nlet b = 2")
            ]
        )
        #expect(text.parameters == ["text": "What it says, in full.", "size": "How large."])
        #expect(text.returns == "The button.")
        #expect(DocText(["```swift", "a", "", "b", "```"]).blocks == [.code("a\n\nb")])
    }

    @Test func `code is coloured by what its words are`() {
        let code = "@State var a = \"in \\(b(\"x\"))\" // let\nfoo(in: .default, 0.5)"
        let words = SwiftTokens.tokens(of: code).map { token in
            (token.kind, (code as NSString).substring(with: NSRange(token.start..<token.end)))
        }
        #expect(words.map(\.1) == ["@State", "var", "\"in \\(b(\"x\"))\"", "// let", "0.5"])
        #expect(words.map(\.0) == [.annotation, .keyword, .stringLiteral, .comment, .number])
    }

    /// The demo's API pages are read out of the library's source: what the source has, the reader has to find.
    @Test func `every public declaration of the library is found in its source`() throws {
        let root = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../..").standardizedFileURL
        var found: Set<String> = []
        func add(_ declarations: [SwiftDeclaration], in owner: String, isOpen: Bool) {
            for declared in declarations {
                let isExtension = declared.kind == .extended
                guard declared.isPublic || isOpen || isExtension || declared.kind == .enumCase else { continue }
                let name = isExtension || owner.isEmpty ? declared.name : "\(owner).\(declared.name)"
                if !isExtension { found.insert(name) }
                add(
                    declared.members,
                    in: name,
                    isOpen: declared.kind == .protocolType || isExtension && declared.isPublic
                )
            }
        }
        let sources = FileManager.default.enumerator(
            at: root.appending(path: "Sources"),
            includingPropertiesForKeys: nil
        )
        for case let file as URL in try #require(sources) where file.pathExtension == "swift" {
            add(declarations(try String(contentsOf: file, encoding: .utf8)), in: "", isOpen: false)
        }
        for module in ["PantrixFoundation", "PantrixComponents", "PantrixCharts"] {
            let dump = try String(contentsOf: root.appending(path: "API/\(module).txt"), encoding: .utf8)
            let missing = dump.split(separator: "\n").compactMap { line -> String? in
                let name = line.components(separatedBy: " | ")[0].prefix { $0 != "(" }
                return found.contains(String(name)) ? nil : String(name)
            }
            // The compiler writes an initializer of its own for an `enum` that has a raw value.
            #expect(Set(missing).subtracting(["PantrixChartExportFormat.init"]).sorted() == [])
        }
    }
}
