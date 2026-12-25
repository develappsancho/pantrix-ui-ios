import Foundation
import Testing

/// The Turkish of the demo's API tab: every text the library's documentation says there has its own, and none is left
/// from before.
struct ApiTurkishTests {
    private static let root = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent()
    private static let demo = root.appending(path: "Demo/PantrixDemo")

    /// The names of the declarations that the pages list.
    private func names() throws -> [String] {
        let files = FileManager.default.enumerator(
            at: Self.demo.appending(path: "Samples"),
            includingPropertiesForKeys: nil
        )
        let lists = try (files?.compactMap { $0 as? URL } ?? []).filter { $0.pathExtension == "swift" }.compactMap {
            file in
            try String(contentsOf: file, encoding: .utf8).firstMatch(of: /static let api = \[(?<names>[^\]]*)\]/)?.names
        }
        return Set(lists.flatMap { $0.matches(of: /"([^"]+)"/).map { String($0.1) } }).sorted()
    }

    private func translations() throws -> [URL] {
        try FileManager.default.contentsOfDirectory(
            at: Self.demo.appending(path: "tr.lproj"),
            includingPropertiesForKeys: nil
        )
        .filter { $0.lastPathComponent.hasPrefix("api.") }
    }

    @Test func `every text of the API has its Turkish, and none is left over`() async throws {
        let source = LibrarySource(Self.root.appending(path: "Sources"))
        var said: Set<String> = []
        for entry in await source.entries(try names()) {
            _ = entry.saying { text in
                if !text.isEmpty { said.insert(text) }
                return text
            }
        }
        #expect(said.count > 1000)
        var known: [String: String] = [:]
        for file in try translations() {
            let lines = try String(contentsOf: file, encoding: .utf8).components(separatedBy: "\n")
            for (line, next) in zip(lines, lines.dropFirst()) where line.hasPrefix("> ") {
                let english = String(line.dropFirst(2))
                #expect(known[english] == nil, "said twice in \(file.lastPathComponent): \(english)")
                #expect(
                    !next.isEmpty && !next.hasPrefix("> "),
                    "without Turkish in \(file.lastPathComponent): \(english)"
                )
                known[english] = next
            }
        }
        let missing = said.subtracting(known.keys)
        #expect(missing.isEmpty, "\(missing.count) without Turkish, such as: \(missing.sorted().prefix(3))")
        let left = Set(known.keys).subtracting(said)
        #expect(left.isEmpty, "\(left.count) that nothing says any more, such as: \(left.sorted().prefix(3))")
    }
}
