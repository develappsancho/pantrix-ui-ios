import Accessibility
import PantrixFoundation
import SwiftUI

/// A zone that takes files: a press opens the system's picker, and files dragged from another app are dropped on it.
///
/// The files that fit come to `onFiles`, and the ones that do not to `onRejected`, each with the reason. A screen
/// reader is told how many of each there were.
///
/// ```swift
/// PantrixFileDrop(accept: [.pdf], maxSize: 10_000_000, tagKey: "contract") { files in
///     contract = files.first
/// } onRejected: { rejected in
///     problem = message(for: rejected)
/// }
/// ```
public struct PantrixFileDrop: View {
    private var around = Surroundings()
    @Environment(\.pantrixFilePicker) private var systemPicker
    @State private var isOver = false
    private let accept: [PantrixFileType]
    private let multiple: Bool
    private let maxSize: Int?
    private let label: String?
    private let supportingText: String?
    private let error: Bool
    private let picker: (any PantrixFilePicker)?
    private let style: PantrixFileDropStyle?
    private let colors: PantrixFileDropColors?
    private let actionLabel: String?
    private let dragOverLabel: String?
    private let tagKey: String?
    private let onFiles: ([PantrixFile]) -> Void
    private let onRejected: ([PantrixRejectedFile]) -> Void

    /// - Parameters:
    ///   - accept: The kinds of file the zone takes.
    ///   - multiple: Whether it takes more than one at once.
    ///   - maxSize: The most bytes a file may have, or nil for any number.
    ///   - label: The zone's first line: "Choose files" in the reader's language unless given.
    ///   - supportingText: Help under the zone, or the message while there is an error.
    ///   - error: Whether a file is missing or wrong: the edge and the supporting text turn to the danger role.
    ///   - picker: What a press opens: the screen's own `pantrixFilePicker` unless given.
    ///   - style: This zone's own changes to the theme's `PantrixFileDropStyle`.
    ///   - colors: The zone's own colours, in place of the theme's.
    ///   - actionLabel: The zone's second line: "or drop them here" in the reader's language unless given.
    ///   - dragOverLabel: What the zone says while files are held over it.
    ///   - tagKey: The zone's automation key: the zone is `FileDrop_<tagKey>`. Without one it has no tag.
    ///   - onFiles: Takes the files that fit.
    ///   - onRejected: Takes the files that do not, with the reason of each.
    public init(
        accept: [PantrixFileType] = [.any],
        multiple: Bool = false,
        maxSize: Int? = nil,
        label: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        picker: (any PantrixFilePicker)? = nil,
        style: PantrixFileDropStyle? = nil,
        colors: PantrixFileDropColors? = nil,
        actionLabel: String? = nil,
        dragOverLabel: String? = nil,
        tagKey: String? = nil,
        onFiles: @escaping ([PantrixFile]) -> Void,
        onRejected: @escaping ([PantrixRejectedFile]) -> Void = { _ in }
    ) {
        precondition(maxSize ?? 0 >= 0, "A zone takes files of no fewer than no bytes, and was given \(maxSize ?? 0)")
        self.accept = accept
        self.multiple = multiple
        self.maxSize = maxSize
        self.label = label
        self.supportingText = supportingText
        self.error = error
        self.picker = picker
        self.style = style
        self.colors = colors
        self.actionLabel = actionLabel
        self.dragOverLabel = dragOverLabel
        self.tagKey = tagKey
        self.onFiles = onFiles
        self.onRejected = onRejected
    }

    /// Makes a zone that files are held over, or are not, for a picture of it.
    init(isOver: Bool) {
        self.init { _ in }
        _isOver = State(initialValue: isOver)
    }

    public var body: some View {
        let theme = around.theme
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            zone
            if let supportingText {
                PantrixText(
                    supportingText,
                    style: theme.typography.footnote,
                    color: error
                        ? colors?.error ?? theme.colors.danger.color
                        : colors?.supporting ?? theme.colors.textSecondary
                )
            }
        }
    }

    private var zone: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixFileDropStyle.self, override: style)
        let tag = around.tag("FileDrop", tagKey)
        return Button {
            around.track("FileDrop", "browse", tag: tag)
            let request = request
            Task { take(await (picker ?? systemPicker)?.pick(request) ?? [], via: "picker", tag: tag) }
        } label: {
            EmptyView()
        }
        .buttonStyle(PressStyle { _, state in look(state, resolved) })
        .fileDropTarget(enabled: around.isEnabled) {
            isOver = $0
        } onFiles: { files in
            around.track("FileDrop", "drop", tag: tag)
            take(files, via: "drop", tag: tag)
        }
        .accessibilityValue(error ? supportingText ?? theme.strings.invalidInput : "")
        .checkName("FileDrop", name: words.label)
        .checkContrast("FileDrop") { [isEnabled = around.isEnabled, isOver, paint = paint(PressState())] in
            guard isEnabled else { return [] }
            // While something is over the zone its action keeps its place and is not seen.
            return [.init("content on container", paint.content, on: paint.fill, need: .text)]
                + (isOver ? [] : [.init("action on container", paint.action, on: paint.fill, need: .text)])
        }
        .pantrixTestTag(tag)
    }

    private func look(_ state: PressState, _ style: PantrixFileDropStyle) -> some View {
        let theme = around.theme
        let paint = paint(state)
        let shape = theme.shape(style.shape ?? .medium)
        return VStack(spacing: style.gap) {
            PantrixIcon(.upload, size: theme.iconSize(style.iconSize ?? .extraLarge), tint: paint.content)
            PantrixText(
                isOver ? words.over : words.label,
                style: theme.typography.body.merged(with: PantrixTextStyle(weight: .semibold)),
                color: paint.content,
                textAlign: .center
            )
            // Kept where it stands while something is over the zone, so that the zone does not change its height.
            PantrixText(words.action, style: theme.typography.body, color: paint.action, textAlign: .center)
                .opacity(isOver ? 0 : 1)
        }
        .padding(style.padding ?? 0)
        .frame(maxWidth: .infinity, minHeight: style.minHeight)
        .background(paint.fill)
        .overlay { PressCover(state: PressState(isPressed: state.isPressed), ink: paint.content, shape: .rectangle) }
        .clipShape(shape)
        .edge(paint.edge, width: style.borderWidth ?? 0, in: shape, dash: style.dash)
        .animation(theme.motion.animation(theme.motion.fast), value: paint)
        .focusRing(state.isFocused, shape: shape, color: around.ring, width: theme.platform.focusRingWidth)
        .contentShape(shape)
    }

    private func paint(_ state: PressState) -> FileDropPaint {
        FileDropPaint(
            colors,
            in: around.colors,
            isEnabled: around.isEnabled,
            isOver: isOver && around.isEnabled,
            isInError: error,
            isHovered: state.isHovered
        )
    }

    /// A phone's zone is pressed far more often than anything is dropped on it: its words put the picker first.
    private var words: (label: String, action: String, over: String) {
        let strings = around.theme.strings
        return (label ?? strings.chooseFiles, actionLabel ?? strings.orDropHere, dragOverLabel ?? strings.dropToAdd)
    }

    private var request: PantrixFilePickRequest { PantrixFilePickRequest(accept: accept, multiple: multiple) }

    private func take(_ files: [PantrixFile], via way: String, tag: String?) {
        guard !files.isEmpty else { return }
        let screened = ScreenedFiles(files, for: request, maxSize: maxSize)
        let (taken, refused) = (screened.accepted.count, screened.rejected.count)
        around.track(
            "FileDrop",
            "files",
            tag: tag,
            props: ["count": "\(taken)", "rejected": "\(refused)", "via": way]
        )
        if taken > 0 { onFiles(screened.accepted) }
        if refused > 0 { onRejected(screened.rejected) }
        let strings = around.theme.strings
        let news = [
            taken > 0 ? strings.filesAdded(taken) : nil, refused > 0 ? strings.filesRejected(refused) : nil
        ]
        AccessibilityNotification.Announcement(news.compactMap(\.self).joined(separator: strings.sentenceSeparator))
            .post()
    }
}
