import LinkPresentation
import SwiftUI
import UIKit

/// How sharing something ended.
public enum PantrixShareResult: CaseIterable, Hashable, Sendable {
    /// It was handed to another app.
    case shared
    /// The person closed the sheet.
    case cancelled
    /// It could not be shared.
    case failed
}

/// Hands a text to another app, or files with a text beside them.
///
/// ```swift
/// let card = PantrixFile(name: "result.png", data: png)
/// let result = await sheet.share(files: [card], text: "I solved it in three: \(link)")
/// ```
@MainActor
public protocol PantrixShareSheet: Sendable {
    /// Shows the sheet, and gives how it ended.
    ///
    /// - Parameters:
    ///   - text: What is shared.
    ///   - title: What it is about: a mail's subject. Nil for none.
    func share(_ text: String, title: String?) async -> PantrixShareResult

    /// Whether the sheet hands files over: the system's does. Where it does not, a screen offers to keep the file
    /// instead, with `pantrixFileSaver`.
    var takesFiles: Bool { get }

    /// Shows the sheet with files, those the app made itself among them, and gives how it ended: failed too where the
    /// sheet takes none.
    ///
    /// Each app takes the files, the text or both, as it is made to.
    ///
    /// - Parameters:
    ///   - files: What is shared, one at the least.
    ///   - text: What is said beside them, or nil for nothing.
    ///   - title: What they are about: a mail's subject. Nil for none.
    func share(files: [PantrixFile], text: String?, title: String?) async -> PantrixShareResult
}

extension PantrixShareSheet {
    /// A sheet hands texts over alone, unless it says otherwise.
    public var takesFiles: Bool { false }

    /// Hands nothing over: a sheet that `takesFiles` has its own.
    ///
    /// - Parameters:
    ///   - files: What is shared, one at the least.
    ///   - text: What is said beside them, or nil for nothing.
    ///   - title: What they are about: a mail's subject. Nil for none.
    public func share(files: [PantrixFile], text: String?, title: String?) async -> PantrixShareResult {
        files.checkThereIsOne()
        return .failed
    }

    /// Shows the sheet with files that need no title, and gives how it ended.
    ///
    /// - Parameters:
    ///   - files: What is shared, one at the least.
    ///   - text: What is said beside them, or nil for nothing.
    public func share(files: [PantrixFile], text: String? = nil) async -> PantrixShareResult {
        await share(files: files, text: text, title: nil)
    }
}

extension [PantrixFile] {
    /// A sheet of no files would be a sheet of nothing.
    package func checkThereIsOne() { precondition(!isEmpty, "A share sheet is shown for one file at the least") }
}

extension EnvironmentValues {
    /// What the components share with: the system's own sheet inside a theme, unless a test or an app gives another.
    @Entry public var pantrixShareSheet: (any PantrixShareSheet)?
}

/// The system's own share sheet, over a theme's window.
struct SystemShareSheet: PantrixShareSheet {
    let root: PantrixWindowRoot

    var takesFiles: Bool { true }

    func share(_ text: String, title: String?) async -> PantrixShareResult {
        await show([SharedText(text: text, title: title)])
    }

    /// Files are handed over by their addresses, so that each keeps its name: one in memory, or that is to have another
    /// name than on the disk, is copied first.
    func share(files: [PantrixFile], text: String?, title: String?) async -> PantrixShareResult {
        files.checkThereIsOne()
        var copies: [URL] = []
        var items: [Any] = []
        // What an app took may be read after the sheet has gone: only a copy nobody took is taken away here, and
        // `TemporaryFiles` takes the others once they have stood for a day.
        func end(_ result: PantrixShareResult) -> PantrixShareResult {
            if result != .shared {
                for copy in copies { try? FileManager.default.removeItem(at: copy.deletingLastPathComponent()) }
            }
            return result
        }
        for file in files {
            if let url = file.url, url.lastPathComponent == file.name {
                items.append(SharedFile(url: url, title: title))
            } else {
                guard let copy = try? await TemporaryFiles.copy(of: file) else { return end(.failed) }
                copies.append(copy)
                items.append(SharedFile(url: copy, title: title))
            }
        }
        if let text { items.append(SharedText(text: text, title: title)) }
        return end(await show(items))
    }

    private func show(_ items: [Any]) async -> PantrixShareResult {
        guard let presenter = root.presenter else { return .failed }
        return await withCheckedContinuation { continuation in
            let sheet = UIActivityViewController(activityItems: items, applicationActivities: nil)
            // iOS calls it again where an app was chosen, left, and the sheet is still there: only the first is an
            // answer.
            var isAnswered = false
            sheet.completionWithItemsHandler = { _, isCompleted, _, error in
                guard !isAnswered else { return }
                isAnswered = true
                continuation.resume(returning: error != nil ? .failed : isCompleted ? .shared : .cancelled)
            }
            // An iPad shows it as a popover, which has to point somewhere: at the middle of the window, without an
            // arrow.
            if let popover = sheet.popoverPresentationController, let view = presenter.view {
                popover.sourceView = view
                popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 0, height: 0)
                popover.permittedArrowDirections = []
            }
            presenter.present(sheet, animated: true)
        }
    }
}

/// A file with what it is about. The sheet draws its picture and writes its name by itself.
private final class SharedFile: NSObject, UIActivityItemSource {
    private let url: URL
    private let title: String?

    init(url: URL, title: String?) {
        self.url = url
        self.title = title
    }

    func activityViewControllerPlaceholderItem(_ controller: UIActivityViewController) -> Any { url }

    func activityViewController(
        _ controller: UIActivityViewController,
        itemForActivityType activityType: UIActivity.ActivityType?
    ) -> Any? { url }

    func activityViewController(
        _ controller: UIActivityViewController,
        subjectForActivityType activityType: UIActivity.ActivityType?
    ) -> String { title ?? "" }
}

/// A text with what it is about, which a mail takes as its subject and the other apps leave.
private final class SharedText: NSObject, UIActivityItemSource {
    private let text: String
    private let title: String?

    init(text: String, title: String?) {
        self.text = text
        self.title = title
    }

    func activityViewControllerPlaceholderItem(_ controller: UIActivityViewController) -> Any { text }

    func activityViewController(
        _ controller: UIActivityViewController,
        itemForActivityType activityType: UIActivity.ActivityType?
    ) -> Any? { text }

    func activityViewController(
        _ controller: UIActivityViewController,
        subjectForActivityType activityType: UIActivity.ActivityType?
    ) -> String { title ?? "" }

    /// What the sheet says over the apps: without it the sheet shows the app's icon and no word.
    func activityViewControllerLinkMetadata(_ controller: UIActivityViewController) -> LPLinkMetadata? {
        let metadata = LPLinkMetadata()
        metadata.title = title ?? text
        return metadata
    }
}
