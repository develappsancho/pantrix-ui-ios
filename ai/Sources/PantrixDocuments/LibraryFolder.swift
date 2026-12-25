import Foundation

/// The library's repository, or the checkout of it an app has: where the documents are read from.
public struct LibraryFolder: Sendable {
    public let root: URL

    public init(root: URL) { self.root = root }

    /// The checkout this package stands in.
    public static let around = LibraryFolder(
        root: URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    )

    /// The address the package is taken from.
    static let address = "https://github.com/develappsancho/pantrix-ui-ios"

    /// The version the changelog is at: the first one it names, or the one being written.
    public func version() throws -> String {
        let released = try text("CHANGELOG.md").firstMatch(of: #/(?m)^## \[?(\d+\.\d+\.\d+\S*?)\]?(?:\s|$)/#)
        return released.map { String($0.output.1) } ?? "unreleased"
    }

    func text(_ path: String) throws -> String {
        try String(contentsOf: root.appending(path: path), encoding: .utf8)
    }

    /// The files of a folder and of those in it, by their paths from the root.
    func files(in folder: String, endingWith ending: String) -> [String] {
        let base = root.appending(path: folder).standardizedFileURL.path + "/"
        let found = FileManager.default.enumerator(atPath: base)?.compactMap { $0 as? String } ?? []
        return found.filter { $0.hasSuffix(ending) }.sorted().map { "\(folder)/\($0)" }
    }

    /// A table of the demo's texts in Turkish: the English and its Turkish.
    func strings(_ name: String) -> [String: String] {
        let file = root.appending(path: "Demo/PantrixDemo/tr.lproj/\(name).strings")
        return NSDictionary(contentsOf: file) as? [String: String] ?? [:]
    }
}
