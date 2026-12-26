import PhotosUI
import SwiftUI
import UniformTypeIdentifiers

/// Has a person choose files.
@MainActor
public protocol PantrixFilePicker: Sendable {
    /// Shows a window to choose from, and gives what was chosen: nothing where the person closed it.
    ///
    /// The system's window gives a copy of each file in the app's temporary folder, which stands there for a day at the
    /// least: an app that needs it longer keeps its own. A file that iOS cannot hand over is left out. Among a person's
    /// photos iOS shows every kind, whichever is asked for: `request.accepts(_:)` tells the ones that are.
    ///
    /// - Parameter request: What may be chosen.
    func pick(_ request: PantrixFilePickRequest) async -> [PantrixFile]
}

/// How keeping a file ended.
public enum PantrixFileSaveResult: CaseIterable, Hashable, Sendable {
    /// It was kept where the person chose.
    case saved
    /// The person closed the window.
    case cancelled
    /// It could not be kept.
    case failed
}

/// Has a person keep a file the app made.
@MainActor
public protocol PantrixFileSaver: Sendable {
    /// Shows a window to choose the place in, and gives how it ended.
    ///
    /// - Parameter file: The file.
    func save(_ file: PantrixFile) async -> PantrixFileSaveResult
}

extension EnvironmentValues {
    /// What the components choose files with: the system's own windows inside a theme, unless a test or an app gives
    /// another.
    @Entry public var pantrixFilePicker: (any PantrixFilePicker)?

    /// What the components keep files with: the system's own window inside a theme, unless a test or an app gives
    /// another.
    @Entry public var pantrixFileSaver: (any PantrixFileSaver)?
}

extension View {
    /// Takes the files that are dropped on the view, from another app beside this one.
    ///
    /// - Parameters:
    ///   - enabled: Whether files are taken.
    ///   - onOver: Told when something is dragged over the view and when it leaves.
    ///   - onFiles: Takes the files.
    public func fileDropTarget(
        enabled: Bool = true,
        onOver: @escaping (Bool) -> Void = { _ in },
        onFiles: @escaping ([PantrixFile]) -> Void
    ) -> some View {
        modifier(FileDropTarget(isEnabled: enabled, onOver: onOver, onFiles: onFiles))
    }
}

private struct FileDropTarget: ViewModifier {
    let isEnabled: Bool
    let onOver: (Bool) -> Void
    let onFiles: ([PantrixFile]) -> Void
    @State private var isOver = false

    func body(content: Content) -> some View {
        content
            .onDrop(of: isEnabled ? [.item] : [], isTargeted: $isOver) { providers in
                guard isEnabled, !providers.isEmpty else { return false }
                Task {
                    let files = await TemporaryFiles.load(
                        providers.map { ($0, $0.registeredContentTypes.first ?? .item) }
                    )
                    if !files.isEmpty { onFiles(files) }
                }
                return true
            }
            .onChange(of: isOver) { onOver(isOver) }
    }
}

/// The system's own windows for choosing files and photos, over a theme's window.
struct SystemFilePicker: PantrixFilePicker {
    let root: PantrixWindowRoot

    func pick(_ request: PantrixFilePickRequest) async -> [PantrixFile] {
        guard let presenter = root.presenter else { return [] }
        return request.imagesOnly
            ? await photos(request, over: presenter) : await documents(request, over: presenter)
    }

    private func documents(_ request: PantrixFilePickRequest, over presenter: UIViewController) async -> [PantrixFile] {
        var types: [UTType] = []
        for type in request.accept.flatMap(\.contentTypes) where !types.contains(type) { types.append(type) }
        let picker = UIDocumentPickerViewController(
            forOpeningContentTypes: types.isEmpty ? [.item] : types,
            asCopy: true
        )
        picker.allowsMultipleSelection = request.multiple
        let urls = await DocumentWindow().show(picker, over: presenter)
        return urls.map { PantrixFile(url: $0) }
    }

    private func photos(_ request: PantrixFilePickRequest, over presenter: UIViewController) async -> [PantrixFile] {
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        configuration.selectionLimit = request.multiple ? 0 : 1
        return await PhotoWindow().show(PHPickerViewController(configuration: configuration), over: presenter)
    }
}

/// The system's own window for keeping a file, over a theme's window.
struct SystemFileSaver: PantrixFileSaver {
    let root: PantrixWindowRoot

    func save(_ file: PantrixFile) async -> PantrixFileSaveResult {
        guard let copy = try? await TemporaryFiles.copy(of: file) else { return .failed }
        defer { try? FileManager.default.removeItem(at: copy.deletingLastPathComponent()) }
        // Asked for now: the app may have closed a sheet of its own while a large file was copied.
        guard let presenter = root.presenter else { return .failed }
        let window = UIDocumentPickerViewController(forExporting: [copy], asCopy: true)
        return await DocumentWindow().show(window, over: presenter).isEmpty ? .cancelled : .saved
    }
}

/// Shows a window of documents and waits for what is chosen in it.
private final class DocumentWindow: NSObject, UIDocumentPickerDelegate {
    private var continuation: CheckedContinuation<[URL], Never>?

    func show(_ picker: UIDocumentPickerViewController, over presenter: UIViewController) async -> [URL] {
        picker.delegate = self
        return await withCheckedContinuation { continuation in
            self.continuation = continuation
            presenter.present(picker, animated: true)
        }
    }

    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) { end(urls) }

    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) { end([]) }

    private func end(_ urls: [URL]) {
        continuation?.resume(returning: urls)
        continuation = nil
    }
}

/// Shows the person's photos and waits for what is chosen in them.
private final class PhotoWindow: NSObject, PHPickerViewControllerDelegate, UIAdaptivePresentationControllerDelegate {
    private var continuation: CheckedContinuation<[PantrixFile], Never>?

    func show(_ picker: PHPickerViewController, over presenter: UIViewController) async -> [PantrixFile] {
        picker.delegate = self
        return await withCheckedContinuation { continuation in
            self.continuation = continuation
            presenter.present(picker, animated: true)
            // A swipe that closes the window tells nobody else.
            picker.presentationController?.delegate = self
        }
    }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        Task { end(await TemporaryFiles.load(results.map { ($0.itemProvider, .image) })) }
    }

    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) { end([]) }

    private func end(_ files: [PantrixFile]) {
        continuation?.resume(returning: files)
        continuation = nil
    }
}

/// Copies of files that another app or the photos lend, which are gone once they are handed over.
enum TemporaryFiles {
    /// How long a copy is left where it is, in seconds. An upload in the background may go on after the app was closed.
    private static let age: TimeInterval = 24 * 60 * 60
    private static let home = FileManager.default.temporaryDirectory.appending(path: "com.pantrixui.files")

    /// Takes away the copies that have stood for their time: iOS empties the folder only when it needs the room.
    static func clear(in home: URL = home, now: Date = .now) {
        let files = FileManager.default
        let folders = try? files.contentsOfDirectory(at: home, includingPropertiesForKeys: [.creationDateKey])
        for folder in folders ?? [] {
            let made = try? folder.resourceValues(forKeys: [.creationDateKey]).creationDate
            if let made, now.timeIntervalSince(made) > age { try? files.removeItem(at: folder) }
        }
    }

    /// A place in a folder of its own for each file, so that it keeps its name. A name from another app may hold a
    /// path, which would lead out of the folder: its slashes go.
    static func place(for name: String) throws -> URL {
        let safe = [".", ".."].contains(name) ? "file" : name.replacing("/", with: "-")
        clear()
        let folder = home.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        return folder.appending(path: safe)
    }

    /// Copies a file under its own name, away from the main actor. One on the disk is copied there and is never held in
    /// memory, however large it is.
    @concurrent
    static func copy(of file: PantrixFile) async throws -> URL {
        let target = try place(for: file.name)
        if let url = file.url {
            // What a link leads to, and not the link.
            try FileManager.default.copyItem(at: url.resolvingSymlinksInPath(), to: target)
        } else {
            try await file.readBytes().write(to: target, options: .atomic)
        }
        return target
    }

    /// Loads what some providers lend, in their order. One that cannot be loaded is left out.
    @MainActor
    static func load(_ providers: [(NSItemProvider, UTType)]) async -> [PantrixFile] {
        var files: [PantrixFile] = []
        for (provider, type) in providers {
            if let file = await load(provider, as: type) { files.append(file) }
        }
        return files
    }

    @MainActor
    private static func load(_ provider: NSItemProvider, as type: UTType) async -> PantrixFile? {
        let suggested = provider.suggestedName
        return await withCheckedContinuation { continuation in
            _ = provider.loadFileRepresentation(for: type) { lent, _, _ in
                // Copied here: the file that is lent is taken away when this returns.
                let copy = lent.flatMap { lent -> URL? in
                    guard let target = try? place(for: name(suggested, for: lent)) else { return nil }
                    guard (try? FileManager.default.copyItem(at: lent, to: target)) != nil else { return nil }
                    return target
                }
                continuation.resume(returning: copy.map { PantrixFile(url: $0) })
            }
        }
    }

    /// The name a file is known by, with the extension it was lent with.
    static func name(_ suggested: String?, for lent: URL) -> String {
        guard let suggested, !suggested.allSatisfy(\.isWhitespace) else { return lent.lastPathComponent }
        let end = lent.pathExtension
        let hasItsEnd = end.isEmpty || suggested.lowercased().hasSuffix(".\(end.lowercased())")
        return hasItsEnd ? suggested : "\(suggested).\(end)"
    }
}
