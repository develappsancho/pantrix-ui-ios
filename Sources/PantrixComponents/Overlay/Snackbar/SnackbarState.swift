import PantrixFoundation
import SwiftUI

/// How long a snackbar stays when the person does nothing with it.
public enum PantrixSnackbarDuration: CaseIterable, Hashable, Sendable {
    /// Four seconds.
    case short
    /// Ten seconds.
    case long
    /// Until the person acts on it or closes it, or the app takes it away.
    case untilDismissed

    /// How long that is, or nil for as long as it takes.
    var seconds: TimeInterval? {
        switch self {
        case .short: 4
        case .long: 10
        case .untilDismissed: nil
        }
    }
}

/// How a snackbar left.
public enum PantrixSnackbarResult: CaseIterable, Hashable, Sendable {
    /// The person pressed its action.
    case actionPerformed
    /// Its time ran out, the person closed it, or the app took it away.
    case dismissed
}

/// What a snackbar tells the person: one of the theme's colour roles, which also decides its icon and how it is
/// announced.
public enum PantrixSnackbarTone: CaseIterable, Hashable, Sendable {
    /// Something worth knowing that is neither good nor bad.
    case info
    /// Something that worked: saved, sent, uploaded.
    case success
    /// Something to look at before it becomes a problem.
    case warning
    /// Something that failed. The one tone that interrupts what a screen reader is saying.
    case danger
    /// Something the app wants noticed, in the brand's colour, without an icon.
    case primary
    /// Something the app did: a grey bar, without an icon.
    case neutral

    func role(in colors: PantrixColors) -> PantrixColor {
        switch self {
        case .info: colors.info
        case .success: colors.success
        case .warning: colors.warning
        case .danger: colors.danger
        case .primary: colors.primary
        case .neutral: colors.neutral
        }
    }

    var icon: PantrixVector? {
        switch self {
        case .info: .info
        case .success: .success
        case .warning: .warning
        case .danger: .error
        case .primary, .neutral: nil
        }
    }
}

/// A snackbar on the screen or waiting for its turn: what it says, and a way for the app to take it away.
@MainActor
public final class PantrixSnackbarData {
    /// What the snackbar says.
    public let message: String
    /// The action's label, or nil for a snackbar without one.
    public let actionLabel: String?
    /// How long it stays when nobody acts on it.
    public let duration: PantrixSnackbarDuration
    /// Whether it has a close button.
    public let closeButton: Bool
    /// What it tells the person.
    public let tone: PantrixSnackbarTone
    /// Its automation key: the snackbar is `Snackbar_<tagKey>`, its action `SnackbarAction_<tagKey>` and its close
    /// button `SnackbarClose_<tagKey>`.
    public let tagKey: String?

    fileprivate var answer: CheckedContinuation<PantrixSnackbarResult, Never>?
    fileprivate var onLeave: () -> Void = {}
    /// Whether the snackbar has not left yet.
    private(set) var isShowing = true

    init(
        message: String,
        actionLabel: String?,
        duration: PantrixSnackbarDuration,
        closeButton: Bool,
        tone: PantrixSnackbarTone,
        tagKey: String?
    ) {
        self.message = message
        self.actionLabel = actionLabel
        self.duration = duration
        self.closeButton = closeButton
        self.tone = tone
        self.tagKey = tagKey
    }

    /// Takes the snackbar away: `show` answers `dismissed`. It does nothing once the snackbar has left.
    public func dismiss() { leave(.dismissed) }

    func performAction() { leave(.actionPerformed) }

    private func leave(_ result: PantrixSnackbarResult) {
        guard isShowing else { return }
        isShowing = false
        answer?.resume(returning: result)
        answer = nil
        onLeave()
    }
}

/// The snackbars an app asks for: one on the screen at a time, the others waiting their turn in the order they were
/// asked for.
///
/// A `PantrixSnackbarHost` puts them on the screen. Keep one state for the part of the app one host covers, usually the
/// whole of it, so that snackbars from any screen queue behind each other.
@Observable
@MainActor
public final class PantrixSnackbarState {
    /// The snackbar on the screen, or nil.
    public private(set) var current: PantrixSnackbarData?
    @ObservationIgnored private var waiting: [PantrixSnackbarData] = []

    /// Makes one with nothing to show.
    public init() {}

    /// Shows a snackbar once the ones asked for before it have left, and tells how it left.
    ///
    /// Cancelling the task that asked for it takes the snackbar away, or drops it before its turn.
    ///
    /// - Parameters:
    ///   - message: What happened, in a short sentence.
    ///   - actionLabel: A short verb for the one thing the person can do about it, or nil.
    ///   - duration: How long the snackbar stays when nobody acts on it: `short`, or until it is dismissed where it has
    ///     an action, unless given. A few seconds are too few for some people to reach an action.
    ///   - closeButton: Whether the snackbar has a close button: one that stays until it is dismissed has it unless
    ///     told not to.
    ///   - tone: What the snackbar tells the person.
    ///   - tagKey: The snackbar's automation key: it is `Snackbar_<tagKey>`. Without one it has no tag.
    @discardableResult
    public func show(
        _ message: String,
        actionLabel: String? = nil,
        duration: PantrixSnackbarDuration? = nil,
        closeButton: Bool? = nil,
        tone: PantrixSnackbarTone = .neutral,
        tagKey: String? = nil
    ) async -> PantrixSnackbarResult {
        let stays = duration ?? (actionLabel == nil ? .short : .untilDismissed)
        let snackbar = PantrixSnackbarData(
            message: message,
            actionLabel: actionLabel,
            duration: stays,
            closeButton: closeButton ?? (stays == .untilDismissed),
            tone: tone,
            tagKey: tagKey
        )
        snackbar.onLeave = { [weak self, weak snackbar] in self?.left(snackbar) }
        return await withTaskCancellationHandler {
            await withCheckedContinuation { answer in
                snackbar.answer = answer
                if Task.isCancelled {
                    snackbar.dismiss()
                } else if current == nil {
                    current = snackbar
                } else {
                    waiting.append(snackbar)
                }
            }
        } onCancel: {
            Task { @MainActor in snackbar.dismiss() }
        }
    }

    private func left(_ snackbar: PantrixSnackbarData?) {
        waiting.removeAll { $0 === snackbar }
        if current === snackbar { current = waiting.isEmpty ? nil : waiting.removeFirst() }
    }
}

extension EnvironmentValues {
    /// The snackbars of the layout around the view, or nil where nothing gives them: a `PantrixScaffold` that is given
    /// its `snackbars` does, so that a screen inside it shows one without the state being handed down to it.
    ///
    /// ```swift
    /// @Environment(\.pantrixSnackbars) private var snackbars
    ///
    /// Task { await snackbars?.show(String(localized: "Saved")) }
    /// ```
    @Entry public var pantrixSnackbars: PantrixSnackbarState?
}
