import PantrixFoundation

/// Why a `PantrixFileDrop` did not take a file.
public enum PantrixFileRejection: CaseIterable, Hashable, Sendable {
    /// It is of a kind the zone does not take.
    case type
    /// It is larger than the zone takes.
    case size
    /// The zone takes one file, and this was another.
    case count
}

/// A file a `PantrixFileDrop` did not take, and why.
public struct PantrixRejectedFile: Hashable, Sendable {
    /// The file.
    public let file: PantrixFile
    /// Why it was not taken.
    public let reason: PantrixFileRejection

    /// - Parameters:
    ///   - file: The file.
    ///   - reason: Why it was not taken.
    public init(_ file: PantrixFile, reason: PantrixFileRejection) {
        self.file = file
        self.reason = reason
    }
}

/// Some files told apart by whether a zone takes them.
struct ScreenedFiles: Equatable {
    private(set) var accepted: [PantrixFile] = []
    private(set) var rejected: [PantrixRejectedFile] = []

    /// - Parameters:
    ///   - files: The files, in the order they came.
    ///   - request: What the zone takes.
    ///   - maxSize: The most bytes a file may have, or nil for any number.
    init(_ files: [PantrixFile], for request: PantrixFilePickRequest, maxSize: Int?) {
        for file in files {
            if !request.accepts(file) {
                rejected.append(PantrixRejectedFile(file, reason: .type))
            } else if let maxSize, file.size ?? 0 > maxSize {
                rejected.append(PantrixRejectedFile(file, reason: .size))
            } else if !request.multiple, !accepted.isEmpty {
                rejected.append(PantrixRejectedFile(file, reason: .count))
            } else {
                accepted.append(file)
            }
        }
    }
}
