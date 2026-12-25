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

/// Hands a text to another app.
@MainActor
public protocol PantrixShareSheet: Sendable {
    /// Shows the sheet, and gives how it ended.
    ///
    /// - Parameters:
    ///   - text: What is shared.
    ///   - title: What it is about: a mail's subject. Nil for none.
    func share(_ text: String, title: String?) async -> PantrixShareResult
}

extension EnvironmentValues {
    /// What the components share with: the system's own sheet inside a theme, unless a test or an app gives another.
    @Entry public var pantrixShareSheet: (any PantrixShareSheet)?
}

/// The system's own share sheet, over a theme's window.
struct SystemShareSheet: PantrixShareSheet {
    let root: PantrixWindowRoot

    func share(_ text: String, title: String?) async -> PantrixShareResult {
        guard let presenter = root.presenter else { return .failed }
        return await withCheckedContinuation { continuation in
            let sheet = UIActivityViewController(
                activityItems: [SharedText(text: text, title: title)],
                applicationActivities: nil
            )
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
