import Foundation

/// The repository the tools work on, found from the folder they are run in.
public struct Repository: Sendable {
    public let root: URL

    public init(root: URL) { self.root = root }

    /// The repository around a folder: the nearest one above it that holds the parity check's pin.
    ///
    /// - Parameter folder: The folder to start from.
    public static func around(_ folder: URL) -> Repository? {
        var current = folder.standardizedFileURL
        while true {
            if FileManager.default.fileExists(atPath: current.appending(path: "Parity/pin.json").path) {
                return Repository(root: current)
            }
            let parent = current.deletingLastPathComponent()
            if parent.path == current.path { return nil }
            current = parent
        }
    }

    /// The library's modules, in the order they depend on one another.
    public static let modules = ["PantrixFoundation", "PantrixComponents", "PantrixCharts", "PantrixTesting"]

    /// Where the tools write their reports and Xcode its products: never part of the repository.
    public var build: URL { root.appending(path: "build") }

    /// Where a checkout of the Compose Multiplatform library stands, if there is one: beside this repository, or where
    /// `PANTRIX_CMP_DIR` says.
    public var compose: URL { checkout(at: ProcessInfo.processInfo.environment["PANTRIX_CMP_DIR"]) }

    /// - Parameter path: Where it stands, seen from this repository, or nil for beside it.
    func checkout(at path: String?) -> URL {
        // Seen from inside the folder: an address that does not end in a slash is taken for a file's, and what is
        // relative to it for a neighbour's of that file.
        let inside = root.appending(path: "", directoryHint: .isDirectory)
        return URL(filePath: path ?? "../pantrix-ui-cmp", relativeTo: inside).standardizedFileURL
    }

    /// A path inside the repository, as a finding names it.
    ///
    /// - Parameter file: The file to name.
    public func relative(_ file: URL) -> String {
        let path = file.standardizedFileURL.path
        let base = root.standardizedFileURL.path + "/"
        return path.hasPrefix(base) ? String(path.dropFirst(base.count)) : path
    }

    /// Every file of the repository, without the ones git is told to ignore.
    ///
    /// Before the repository has a `.git`, the folders no build leaves alone are left out by name.
    public func files() throws -> [URL] {
        if FileManager.default.fileExists(atPath: root.appending(path: ".git").path) {
            let names = try Shell.run(
                ["git", "ls-files", "--cached", "--others", "--exclude-standard", "-z"],
                in: root
            )
            return names.split(separator: "\0")
                .map { root.appending(path: String($0)) }
                .filter { FileManager.default.fileExists(atPath: $0.path) && !Self.isLink($0) }
        }
        let ignored: Set = [".build", ".swiftpm", "build", "DerivedData", "xcuserdata", ".DS_Store", "Local.xcconfig"]
        var found: [URL] = []
        let walk = FileManager.default.enumerator(at: root, includingPropertiesForKeys: [.isRegularFileKey])
        while let file = walk?.nextObject() as? URL {
            if ignored.contains(file.lastPathComponent) {
                walk?.skipDescendants()
            } else if try file.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true {
                found.append(file)
            }
        }
        return found.sorted { $0.path < $1.path }
    }

    /// Whether a file is only a link to another of the repository, which is read where it stands.
    private static func isLink(_ file: URL) -> Bool {
        (try? FileManager.default.destinationOfSymbolicLink(atPath: file.path)) != nil
    }

    /// The Swift files under one of the repository's folders.
    ///
    /// - Parameter folder: The folder's path in the repository, such as `Sources`.
    public func swiftFiles(under folder: String) throws -> [URL] {
        let base = root.appending(path: folder).standardizedFileURL.path + "/"
        return try files().filter { $0.pathExtension == "swift" && $0.standardizedFileURL.path.hasPrefix(base) }
    }
}
