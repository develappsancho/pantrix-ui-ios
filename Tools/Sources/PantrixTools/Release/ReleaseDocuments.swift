import Foundation

extension Release {
    /// The name of the documents' file, by which what reads a release finds it.
    public var documentsName: String { "pantrix-ui-ios-documents-\(version).zip" }

    /// Writes the release's documents for coding assistants, the whole of what `pantrix-documents` writes, into one
    /// file beside its notes.
    ///
    /// They are written out of the tag and not of the files at hand, which may be on their way to the next version.
    ///
    /// - Returns: The file, from the root of the repository.
    /// - Throws: Where the version has no tag yet, or its documents cannot be written.
    public func assistantDocuments() throws -> String {
        guard try Shell.run(["git", "tag", "--list", "\(version)"], in: repository.root).contains("\(version)") else {
            throw Problem(description: "\(version) has no tag: its documents are written out of what is tagged")
        }
        let folder = repository.build.appending(path: "release")
        let source = folder.appending(path: "source-\(version)")
        let written = folder.appending(path: "documents-\(version)")
        for old in [source, written] { try? FileManager.default.removeItem(at: old) }
        try FileManager.default.createDirectory(at: source, withIntermediateDirectories: true)
        defer { for made in [source, written] { try? FileManager.default.removeItem(at: made) } }
        let archive = source.appending(path: "source.tar").path
        _ = try Shell.run(["git", "archive", "--output", archive, "\(version)"], in: repository.root)
        _ = try Shell.run(["tar", "-xf", archive], in: source)
        _ = try Shell.run(
            ["swift", "run", "pantrix-documents", "write", written.path],
            in: source.appending(path: "ai")
        )
        let file = folder.appending(path: documentsName)
        try Self.zip(written, into: file)
        return repository.relative(file)
    }

    /// Puts what a folder holds into a file, from the file's root on.
    static func zip(_ folder: URL, into file: URL) throws {
        try? FileManager.default.removeItem(at: file)
        _ = try Shell.run(["zip", "-q", "-r", "-X", "-D", file.path, "."], in: folder)
    }
}
