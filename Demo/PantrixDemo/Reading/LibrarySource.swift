import Foundation

/// A declaration of the library as the API of a page tells it.
nonisolated struct ApiEntry: Identifiable, Sendable {
    /// A way to make it or to call it: how it is written, and what is said of it.
    struct Call: Identifiable, Sendable {
        let id: Int
        let signature: String
        let text: DocText
        let parameters: [SwiftParameter]
    }

    /// A value of an `enum`, or something a type has.
    struct Member: Identifiable, Sendable {
        let id: Int
        let name: String
        let type: String
        let text: DocText
    }

    let name: String
    let kind: SwiftDeclaration.Kind
    /// Whether it is a view.
    let isView: Bool
    /// How the type itself is written, or empty where the calls say all of it.
    let signature: String
    let text: DocText
    let calls: [Call]
    let members: [Member]
    /// The file it is written in, from the folder of the source: `PantrixComponents/Elements/Button/Button.swift`.
    var file = ""

    var id: String { name }

    /// The same declaration, with other words for each text of its documentation.
    func saying(_ words: (String) -> String) -> ApiEntry {
        ApiEntry(
            name: name,
            kind: kind,
            isView: isView,
            signature: signature,
            text: text.saying(words),
            calls: calls.map {
                Call(id: $0.id, signature: $0.signature, text: $0.text.saying(words), parameters: $0.parameters)
            },
            members: members.map { Member(id: $0.id, name: $0.name, type: $0.type, text: $0.text.saying(words)) },
            file: file
        )
    }
}

/// The library's own source, which the app carries: the API of a page is read from what the page is built with, and so
/// says what is true of it.
actor LibrarySource {
    /// The source the app carries, and the Turkish of what it says.
    static let shared = LibrarySource(
        Bundle.main.url(forResource: "Sources", withExtension: nil),
        turkish: (Bundle.main.urls(forResourcesWithExtension: "md", subdirectory: nil, localization: "tr") ?? [])
            .filter { $0.lastPathComponent.hasPrefix("api.") }
    )

    private let folder: URL?
    private let translations: [URL]
    private let isWhole: Bool
    private var entries: [String: ApiEntry] = [:]
    private var parsed: [String: [SwiftDeclaration]] = [:]

    /// - Parameters:
    ///   - folder: The folder the source is in.
    ///   - turkish: The files that say in Turkish what the documentation in it says: see `turkish`.
    ///   - isWhole: Whether all of it is asked for, and each file is kept once it is read, and not a page's part.
    init(_ folder: URL?, turkish: [URL] = [], isWhole: Bool = false) {
        self.folder = folder
        self.isWhole = isWhole
        translations = turkish
    }

    private lazy var files: [(path: String, text: Data)] = {
        guard let folder, let found = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil) else {
            return []
        }
        return found.compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
            .sorted { $0.path < $1.path }
            .compactMap { file in
                let path = file.standardizedFileURL.path.dropFirst(folder.standardizedFileURL.path.count + 1)
                return (try? Data(contentsOf: file, options: .mappedIfSafe)).map { (String(path), $0) }
            }
    }()

    /// The Turkish of each text of the documentation, by the English: a paragraph, an item of a list, or what is said
    /// of a parameter. In its file the English stands on a line after `> `, and the Turkish on the line under it.
    private lazy var turkish: [String: String] = translations.reduce(into: [:]) { known, file in
        let lines = (try? String(contentsOf: file, encoding: .utf8))?.components(separatedBy: "\n") ?? []
        for (line, next) in zip(lines, lines.dropFirst()) where line.hasPrefix("> ") {
            known[String(line.dropFirst(2))] = next
        }
    }

    /// The declarations of these names, in their order, without one that is not there.
    ///
    /// - Parameter isTurkish: Whether what is said of them is in Turkish. A text without its Turkish stays in English.
    func entries(_ names: [String], inTurkish isTurkish: Bool = false) -> [ApiEntry] {
        let found = names.compactMap(entry)
        guard isTurkish else { return found }
        let words = turkish
        return found.map { entry in entry.saying { words[$0] ?? $0 } }
    }

    private func entry(_ name: String) -> ApiEntry? {
        if let known = entries[name] { return known }
        let parts = name.split(separator: ".").map(String.init)
        guard let last = parts.last else { return nil }
        let owner = parts.count > 1 ? parts.dropLast().joined(separator: ".") : nil
        let wanted = Data(last.utf8)
        var found: [SwiftDeclaration] = []
        var path = ""
        for file in files where file.text.range(of: wanted) != nil {
            let before = found.count { $0.kind != .extended }
            defer { if path.isEmpty, found.count(where: { $0.kind != .extended }) > before { path = file.path } }
            let declared = parsed[file.path] ?? SwiftFile(String(decoding: file.text, as: UTF8.self)).declarations
            if isWhole { parsed[file.path] = declared }
            if let owner {
                for type in declared where type.name == owner && (type.isPublic || type.kind == .extended) {
                    found += type.members.filter { $0.name == last && ($0.isPublic || type.isPublic) }
                }
            } else {
                found += declared.filter { $0.name == last && ($0.isPublic || $0.kind == .extended) }
            }
        }
        var entry = Self.entry(name, found)
        entry?.file = path
        entries[name] = entry
        return entry
    }

    private static func entry(_ name: String, _ found: [SwiftDeclaration]) -> ApiEntry? {
        guard let main = found.first(where: { $0.kind != .extended }) else { return nil }
        guard main.kind.isType else {
            return ApiEntry(
                name: name,
                kind: main.kind,
                isView: false,
                signature: "",
                text: DocText([]),
                calls: found.enumerated().map { call($0.offset, $0.element) },
                members: []
            )
        }
        let own = found.flatMap { declared in
            declared.members.filter { $0.isPublic || declared.isPublic && declared.kind == .extended }
        }
        let isProtocol = main.kind == .protocolType
        let inside = isProtocol ? main.members : own
        let values = main.members.filter { $0.kind == .enumCase }
        let calls = inside.filter { $0.kind == .initializer }
        let others = inside.filter { member in
            guard member.kind != .initializer, member.kind != .enumCase, !member.docs.isEmpty else { return false }
            // What a view draws, and the name a style goes by among a theme's own, are not a caller's to know. The type
            // of a body text is, and so is the name of a slice.
            if member.name == "body", member.type.contains("View") || member.signature.contains("some ") {
                return false
            }
            if member.name == "name", member.signature.contains("static ") { return false }
            return !["id", "hash", "==", "preset"].contains(member.name)
        }
        return ApiEntry(
            name: name,
            kind: main.kind,
            isView: main.signature.contains(": View"),
            signature: calls.isEmpty ? withoutPublic(main.signature) : "",
            text: DocText(main.docs),
            calls: calls.enumerated().map { call($0.offset, $0.element) },
            members: (values + others).enumerated().map { member($0.offset, $0.element) }
        )
    }

    private static func call(_ id: Int, _ declared: SwiftDeclaration) -> ApiEntry.Call {
        ApiEntry.Call(
            id: id,
            signature: withoutPublic(declared.signature),
            text: DocText(declared.docs),
            parameters: SwiftParameter.all(in: declared.signature)
        )
    }

    private static func member(_ id: Int, _ declared: SwiftDeclaration) -> ApiEntry.Member {
        ApiEntry.Member(id: id, name: declared.name, type: declared.type, text: DocText(declared.docs))
    }

    private static func withoutPublic(_ signature: String) -> String {
        signature.replacingOccurrences(of: "public ", with: "")
    }
}
