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

    var id: String { name }
}

/// The library's own source, which the app carries: the API of a page is read from what the page is built with, and so
/// says what is true of it.
actor LibrarySource {
    static let shared = LibrarySource()

    private var entries: [String: ApiEntry] = [:]

    private lazy var files: [Data] = {
        guard let folder = Bundle.main.url(forResource: "Sources", withExtension: nil),
            let found = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil)
        else { return [] }
        return found.compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
            .sorted { $0.path < $1.path }
            .compactMap { try? Data(contentsOf: $0, options: .mappedIfSafe) }
    }()

    /// The declarations of these names, in their order, without one that is not there.
    func entries(_ names: [String]) -> [ApiEntry] { names.compactMap(entry) }

    private func entry(_ name: String) -> ApiEntry? {
        if let known = entries[name] { return known }
        let parts = name.split(separator: ".").map(String.init)
        guard let last = parts.last else { return nil }
        let owner = parts.count > 1 ? parts.dropLast().joined(separator: ".") : nil
        let wanted = Data(last.utf8)
        var found: [SwiftDeclaration] = []
        for file in files where file.range(of: wanted) != nil {
            let declared = SwiftFile(String(decoding: file, as: UTF8.self)).declarations
            if let owner {
                for type in declared where type.name == owner && (type.isPublic || type.kind == .extended) {
                    found += type.members.filter { $0.name == last && ($0.isPublic || type.isPublic) }
                }
            } else {
                found += declared.filter { $0.name == last && ($0.isPublic || $0.kind == .extended) }
            }
        }
        let entry = Self.entry(name, found)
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
            return !["body", "id", "hash", "==", "preset", "name"].contains(member.name)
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
