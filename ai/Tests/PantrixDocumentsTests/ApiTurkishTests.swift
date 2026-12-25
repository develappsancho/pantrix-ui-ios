import Foundation
import Testing

@testable import PantrixDocuments

/// The Turkish of the library's documentation, which the demo's API tab and the documents show: every text has its own,
/// and none is left from before.
@Suite("Every text of the API has its Turkish")
struct ApiTurkishTests {
    @Test("no text is without its Turkish, and no Turkish is left over")
    func whole() async throws {
        let folder = LibraryFolder.around
        let pages = try folder.files(in: "Demo/PantrixDemo/Samples", endingWith: "Samples.swift")
            .flatMap { LibraryReader.api(in: try folder.text($0)) }
        let names = Set(try PublicNames(folder).all.map(\.name) + pages)
        let source = LibrarySource(folder.root.appending(path: "Sources"), isWhole: true)
        var said: Set<String> = []
        for entry in await source.entries(names.sorted()) {
            _ = entry.saying { text in
                if !text.isEmpty { said.insert(text) }
                return text
            }
        }
        #expect(said.count > 5000)

        var known: [String: String] = [:]
        for file in folder.files(in: "Demo/PantrixDemo/tr.lproj", endingWith: ".md") where file.contains("/api.") {
            let lines = try folder.text(file).components(separatedBy: "\n")
            for (line, next) in zip(lines, lines.dropFirst()) where line.hasPrefix("> ") {
                let english = String(line.dropFirst(2))
                #expect(known[english] == nil, "said twice in \(file): \(english)")
                #expect(!next.isEmpty && !next.hasPrefix("> "), "without Turkish in \(file): \(english)")
                known[english] = next
            }
        }
        let missing = said.subtracting(known.keys).sorted()
        #expect(missing.isEmpty, "\(missing.count) without Turkish:\n\(missing.joined(separator: "\n"))")
        let left = Set(known.keys).subtracting(said).sorted()
        #expect(left.isEmpty, "\(left.count) that nothing says any more:\n\(left.joined(separator: "\n"))")
    }
}
