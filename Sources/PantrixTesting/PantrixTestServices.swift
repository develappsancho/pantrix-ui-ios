import Foundation
import PantrixFoundation
import Synchronization

/// A clipboard of the test's own, which leaves the device's alone.
public final class PantrixTestClipboard: PantrixClipboard {
    /// What the clipboard can do, for a test of a device that will not have it written or read.
    public let traits: PantrixClipboardTraits
    /// Every text that was put on it, the first first.
    public private(set) var texts: [String] = []

    /// - Parameter traits: What the clipboard can do: everything unless told.
    nonisolated public init(traits: PantrixClipboardTraits = PantrixClipboardTraits()) { self.traits = traits }

    /// The text that is on it, or nil while it is empty.
    public var text: String? { texts.last }

    /// Puts a text on it, as another app would: what the screen is to paste.
    ///
    /// - Parameter text: The text.
    public func putText(_ text: String) { texts.append(text) }

    /// Empties it and forgets what was put on it.
    public func clear() { texts = [] }

    /// Keeps a text the screen copies.
    ///
    /// - Parameter text: The text.
    /// - Returns: Whether the clipboard took it.
    public func copyText(_ text: String) async -> Bool {
        if traits.writable { texts.append(text) }
        return traits.writable
    }

    /// Gives the screen the text it pastes.
    ///
    /// - Returns: The text, or nil where there is none or it may not be read.
    public func readText() async -> String? { traits.readable ? text : nil }
}

/// A clock that stands still until a test moves it.
public final class PantrixTestClock: Sendable {
    /// How far the clock on the wall is ahead of UTC at a moment, in seconds.
    public let utcOffset: PantrixUTCOffset
    private let moment: Mutex<Date>

    /// - Parameters:
    ///   - now: The moment that is now.
    ///   - utcOffset: How far the clock on the wall is ahead of UTC at a moment, in seconds: not at all unless told.
    public init(now: Date, utcOffset: @escaping PantrixUTCOffset = { _ in 0 }) {
        moment = Mutex(now)
        self.utcOffset = utcOffset
    }

    /// The moment that is now. A screen reads it when it is drawn again.
    public var now: Date {
        get { moment.withLock { $0 } }
        set { moment.withLock { $0 = newValue } }
    }

    /// The clock as a screen reads it, for a test that gives it to the environment itself.
    public var clock: PantrixClock { PantrixClock(now: { self.now }, utcOffset: utcOffset) }

    /// Moves the clock on.
    ///
    /// - Parameter seconds: How far, in seconds.
    public func advance(by seconds: TimeInterval) { moment.withLock { $0 += seconds } }
}

/// Picks the files a test gave it, without a window.
public final class PantrixTestFilePicker: PantrixFilePicker {
    /// The files a person would choose from.
    public var files: [PantrixFile]
    /// What the screen asked for, the first request first.
    public private(set) var requests: [PantrixFilePickRequest] = []

    /// - Parameter files: The files a person would choose from: none unless told, as if they closed the window.
    nonisolated public init(files: [PantrixFile] = []) { self.files = files }

    /// Gives the files the request takes.
    ///
    /// - Parameter request: What may be chosen.
    /// - Returns: The files, one where one is asked for.
    public func pick(_ request: PantrixFilePickRequest) async -> [PantrixFile] {
        requests.append(request)
        let shown = files.filter(request.accepts)
        return request.multiple ? shown : Array(shown.prefix(1))
    }
}

/// Keeps the files a screen saves, without a window.
public final class PantrixTestFileSaver: PantrixFileSaver {
    /// How the saving ends.
    public var result: PantrixFileSaveResult
    /// Every file that was to be saved, the first first.
    public private(set) var files: [PantrixFile] = []

    /// - Parameter result: How the saving ends: the file is saved unless told.
    nonisolated public init(result: PantrixFileSaveResult = .saved) { self.result = result }

    /// Keeps a file.
    ///
    /// - Parameter file: The file.
    /// - Returns: The result the test gave.
    public func save(_ file: PantrixFile) async -> PantrixFileSaveResult {
        files.append(file)
        return result
    }
}

/// A text a screen shared.
public struct PantrixSharedText: Hashable, Sendable {
    /// The text itself.
    public var text: String
    /// What the share sheet would show over it, or nil for nothing.
    public var title: String?

    /// - Parameters:
    ///   - text: The text itself.
    ///   - title: What the share sheet would show over it, or nil for nothing.
    public init(_ text: String, title: String? = nil) {
        self.text = text
        self.title = title
    }
}

/// The files a screen shared at once.
public struct PantrixSharedFiles: Hashable, Sendable {
    /// The files themselves.
    public var files: [PantrixFile]
    /// What was said beside them, or nil for nothing.
    public var text: String?
    /// What they were about, or nil for nothing: a mail's subject.
    public var title: String?

    /// - Parameters:
    ///   - files: The files themselves.
    ///   - text: What was said beside them, or nil for nothing.
    ///   - title: What they were about, or nil for nothing.
    public init(files: [PantrixFile], text: String? = nil, title: String? = nil) {
        self.files = files
        self.text = text
        self.title = title
    }
}

/// Keeps the texts and the files a screen shares, without a sheet.
public final class PantrixTestShareSheet: PantrixShareSheet {
    /// How the sharing ends.
    public var result: PantrixShareResult
    /// Whether the sheet takes files. One that does not ends in failure for them, whatever `result` is.
    public let takesFiles: Bool
    /// Every text that was to be shared, the first first.
    public private(set) var shared: [PantrixSharedText] = []
    /// The files that were to be shared, those of one sheet together, the first first.
    public private(set) var sharedFiles: [PantrixSharedFiles] = []

    /// - Parameters:
    ///   - result: How the sharing ends: it is shared unless told.
    ///   - takesFiles: Whether the sheet takes files.
    nonisolated public init(result: PantrixShareResult = .shared, takesFiles: Bool = true) {
        self.result = result
        self.takesFiles = takesFiles
    }

    /// Keeps a text.
    ///
    /// - Parameters:
    ///   - text: The text.
    ///   - title: What the sheet would show over it, or nil for nothing.
    /// - Returns: The result the test gave.
    public func share(_ text: String, title: String?) async -> PantrixShareResult {
        shared.append(PantrixSharedText(text, title: title))
        return result
    }

    /// Keeps some files.
    ///
    /// - Parameters:
    ///   - files: The files, one at the least.
    ///   - text: What is said beside them, or nil for nothing.
    ///   - title: What they are about, or nil for nothing.
    /// - Returns: The result the test gave, or failure where the sheet takes no files.
    public func share(files: [PantrixFile], text: String?, title: String?) async -> PantrixShareResult {
        files.checkThereIsOne()
        guard takesFiles else { return .failed }
        sharedFiles.append(PantrixSharedFiles(files: files, text: text, title: title))
        return result
    }
}
