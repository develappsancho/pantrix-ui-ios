import Foundation
import UniformTypeIdentifiers

/// A file a person gave the app, or one the app made: its name, its size, its kind, and what is in it.
///
/// What is in it is read only when it is asked for: a list of files shows their names and sizes without holding them.
public struct PantrixFile: Hashable, Sendable {
    private enum Content: Hashable, Sendable {
        case data(Data)
        case url(URL)
    }

    /// The file's name with its extension: `report.pdf`.
    public let name: String
    /// How many bytes it has, or nil where that is not known.
    public let size: Int?
    /// Its kind as MIME writes it: `application/pdf`.
    public let mimeType: String
    private let content: Content

    /// Makes a file of what the app has.
    ///
    /// - Parameters:
    ///   - name: The file's name with its extension.
    ///   - data: What is in it.
    ///   - mimeType: Its kind: what its extension says unless given.
    public init(name: String, data: Data, mimeType: String? = nil) {
        self.name = name
        size = data.count
        self.mimeType = mimeType ?? Self.mimeType(of: name)
        content = .data(data)
    }

    /// Makes a file of one on the disk. It is not read.
    ///
    /// - Parameters:
    ///   - url: Where it is.
    ///   - name: Its name, where it is not the one it has there.
    public init(url: URL, name: String? = nil) {
        let name = name ?? url.lastPathComponent
        self.name = name
        size = try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize
        mimeType = Self.mimeType(of: name)
        content = .url(url)
    }

    /// Where the file is on the disk, or nil for one the app made in memory.
    public var url: URL? {
        guard case .url(let url) = content else { return nil }
        return url
    }

    /// What is in the file.
    public func readBytes() async throws -> Data {
        switch content {
        case .data(let data): data
        case .url(let url): try await Self.read(url)
        }
    }

    @concurrent
    private static func read(_ url: URL) async throws -> Data { try Data(contentsOf: url) }

    /// What a name's extension says of a file's kind, `application/octet-stream` where it says nothing.
    static func mimeType(of name: String) -> String {
        fileExtension(of: name).flatMap { UTType(filenameExtension: $0)?.preferredMIMEType }
            ?? "application/octet-stream"
    }

    /// A name's extension in small letters, or nil for one without: `.profile` is a name, and has none.
    static func fileExtension(of name: String) -> String? {
        guard let dot = name.lastIndex(of: "."), dot != name.startIndex else { return nil }
        let rest = name[name.index(after: dot)...]
        return rest.isEmpty ? nil : rest.lowercased()
    }
}

/// A kind of file: a MIME type, either half of which may be `*`, and the extensions that say the same.
public struct PantrixFileType: Hashable, Sendable {
    /// The kind as MIME writes it: `image/*`.
    public let mimeType: String
    /// The extensions of such files, without their dots.
    public let extensions: [String]

    /// - Parameters:
    ///   - mimeType: The kind: `application/pdf`, `image/*`.
    ///   - extensions: The extensions of such files, without their dots.
    public init(_ mimeType: String, extensions: [String] = []) {
        let halves = mimeType.split(separator: "/", omittingEmptySubsequences: false)
        precondition(
            halves.count == 2 && !halves.contains { $0.allSatisfy(\.isWhitespace) },
            "A MIME type is a type and a subtype, either of which may be *: \(mimeType)"
        )
        precondition(
            !extensions.contains { $0.isEmpty || $0.hasPrefix(".") },
            "An extension is named without its dot: \(extensions)"
        )
        self.mimeType = mimeType
        self.extensions = extensions
    }

    /// Every file.
    public static let any = PantrixFileType("*/*")
    /// Pictures.
    public static let images = PantrixFileType(
        "image/*",
        extensions: ["png", "jpg", "jpeg", "gif", "webp", "heic", "heif", "bmp", "avif", "svg"]
    )
    /// Films.
    public static let videos = PantrixFileType("video/*", extensions: ["mp4", "mov", "m4v", "webm", "mkv", "avi"])
    /// Sounds.
    public static let audio = PantrixFileType("audio/*", extensions: ["mp3", "m4a", "aac", "wav", "ogg", "flac"])
    /// PDF documents.
    public static let pdf = PantrixFileType("application/pdf", extensions: ["pdf"])
    /// Plain texts.
    public static let text = PantrixFileType("text/*", extensions: ["txt", "csv", "md", "log"])

    /// Whether a file is of this kind, by its MIME type or by its extension.
    ///
    /// - Parameter file: The file.
    public func accepts(_ file: PantrixFile) -> Bool {
        let own = mimeType.lowercased().split(separator: "/")
        let bare = file.mimeType.prefix { $0 != ";" }.trimmingCharacters(in: .whitespaces).lowercased()
        let theirs = bare.split(separator: "/")
        let matches = theirs.count == 2 && zip(own, theirs).allSatisfy { $0 == "*" || $0 == $1 }
        let isAny = own == ["*", "*"]
        let named = PantrixFile.fileExtension(of: file.name)
        return isAny || matches || extensions.contains { $0.lowercased() == named }
    }

    /// The kinds the system's own windows know this one by.
    var contentTypes: [UTType] {
        let whole: UTType? =
            switch mimeType.lowercased() {
            case "*/*": .item
            case "image/*": .image
            case "video/*": .movie
            case "audio/*": .audio
            case "text/*": .text
            default: UTType(mimeType: mimeType)
            }
        // An extension the system knows nothing of gives a kind made on the spot, which fits no file.
        return ([whole] + extensions.map { UTType(filenameExtension: $0) }).compactMap { $0 }.filter { !$0.isDynamic }
    }
}

/// What a person is asked to choose files by.
public struct PantrixFilePickRequest: Hashable, Sendable {
    /// The kinds of file that may be chosen.
    public let accept: [PantrixFileType]
    /// Whether more than one may be chosen.
    public let multiple: Bool

    /// - Parameters:
    ///   - accept: The kinds of file that may be chosen, one at the least.
    ///   - multiple: Whether more than one may be chosen.
    public init(accept: [PantrixFileType] = [.any], multiple: Bool = false) {
        precondition(!accept.isEmpty, "A picker shows some kind of file: give .any for every file")
        self.accept = accept
        self.multiple = multiple
    }

    /// Whether a file is of a kind that may be chosen.
    ///
    /// - Parameter file: The file.
    public func accepts(_ file: PantrixFile) -> Bool { accept.contains { $0.accepts(file) } }

    /// Whether only pictures may be chosen: they are chosen from the person's photos.
    public var imagesOnly: Bool { accept.allSatisfy { $0.mimeType.lowercased().hasPrefix("image/") } }
}
