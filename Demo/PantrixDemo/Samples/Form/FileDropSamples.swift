import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI
import UIKit

/// Where the user gives the app a file: a zone with a dashed edge that opens the system's picker when pressed and takes
/// the files dropped on it. Choosing and reading go by the foundation's file API, `PantrixFilePicker` and
/// `PantrixFile`.
///
/// - **Pressing.** Pressing the zone opens the system's picker: Files, or the photo picker where only pictures are
///   taken. Neither asks for a permission.
/// - **Dropping.** Files are dragged over the zone from an app beside this one, as on an iPad, and dropped. While
///   something is dragged over it the zone turns the primary role's colour and says "Drop to add". Its words put
///   choosing first, and dropping under it.
/// - **Screening.** `accept` sets the kinds taken, `maxSize` the largest size, `multiple` more than one file. Files
///   that do not fit go to `onRejected` with their reasons (kind, size, number), the rest to `onFiles`; what to say is
///   the app's.
/// - **The zone keeps no state.** The app keeps the files taken and lists them under the zone as `PantrixFileItem`
///   rows: the name (its middle cut when long), the size in the language's way, the remove button, an optional progress
///   and an error.
/// - **Reading.** A `PantrixFile` carries its name, size and type, and reads its bytes when `readBytes()` asks. The
///   file on the disk is there too, in `url`.
/// - **VoiceOver.** The whole zone is one button. How many files were taken and how many were not is announced; with
///   `error` the supporting text is read as the error.
/// - **Size.** The zone is at least 140 points tall, and a row at least 56.
enum FileDropSamples: DemoSamples {
    static let api = [
        "PantrixFileDrop", "PantrixFileItem", "PantrixFileDropStyle", "PantrixFileDropColors", "PantrixFileItemStyle",
        "PantrixRejectedFile", "PantrixFileRejection", "PantrixFile", "PantrixFileType", "PantrixFilePicker",
        "PantrixFilePickRequest", "EnvironmentValues.pantrixFilePicker", "View.fileDropTarget"
    ]

    static let examples = [
        DemoExample("Attachments: kinds, size and rows") { FileDropAttachmentsSample() },
        DemoExample("One picture and the reason it was refused") { FileDropAvatarSample() },
        DemoExample("The zone's own words, colours, and disabled") { FileDropOwnWordsSample() },
        DemoExample("A low area and dense rows in their own style") { FileDropOwnStyleSample() }
    ]
}

/// A form's attachments: PDF or pictures, several, each at most 10 MB. Every file taken becomes a row and gets a bar
/// that fills as if it were being sent; the remove button deletes the row. The ones not taken are written in the
/// supporting text with their reasons.
private struct FileDropAttachmentsSample: View {
    @State private var attachments: [PantrixFile] = []
    @State private var refused: [PantrixRejectedFile] = []

    var body: some View {
        PantrixFileDrop(
            accept: [.pdf, .images],
            multiple: true,
            maxSize: 10_000_000,
            supportingText: refused.isEmpty
                ? String(localized: "PDF or a picture, each at most 10 MB") : refused.reasons,
            error: !refused.isEmpty,
            tagKey: "attachments"
        ) { files in
            attachments += files
            refused = []
        } onRejected: { files in
            refused = files
        }
        ForEach(attachments, id: \.self) { file in
            SendingFile(file: file) { attachments.removeAll { $0 == file } }
        }
    }
}

/// One picture, at most 2 MB: a profile picture. The photo picker opens. The chosen picture is read and shown; a larger
/// one, or a file that is no picture, is refused, and why is written under the zone as an error.
private struct FileDropAvatarSample: View {
    @State private var avatar: PantrixFile?
    @State private var refused: [PantrixRejectedFile] = []
    @State private var picture: Image?

    var body: some View {
        PantrixFileDrop(
            accept: [.images],
            maxSize: 2_000_000,
            label: String(localized: "Choose a profile picture"),
            supportingText: refused.isEmpty ? String(localized: "A picture, at most 2 MB") : refused.reasons,
            error: !refused.isEmpty,
            tagKey: "avatar"
        ) { files in
            avatar = files.first
            refused = []
        } onRejected: { files in
            refused = Array(files.prefix(1))
        }
        .task(id: avatar) {
            // The bytes are read only when asked for: here, once the zone's work is done.
            let bytes = try? await avatar?.readBytes()
            picture = bytes.flatMap(UIImage.init(data:)).map(Image.init(uiImage:))
        }
        if let picture {
            PantrixImage(picture, accessibilityLabel: String(localized: "The chosen picture"))
                .frame(width: 96, height: 96)
        }
        if let avatar {
            PantrixFileItem(name: avatar.name, size: avatar.size, tagKey: "avatar") { self.avatar = nil }
        }
    }
}

/// The zone's own words and colours: the caller writes all three of its lines (its first line, the other way in under
/// it, and what it says while a file is over it), and its fill and edge are the app's own colour. A word not given is
/// the theme's. While the switch is off the zone takes nothing: it is not pressed, what is dropped on it is not taken,
/// and it is drawn faint.
private struct FileDropOwnWordsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isOpen = true
    @State private var taken = 0

    var body: some View {
        let own = theme.ownColor
        PantrixSwitchButton(checked: $isOpen, label: String(localized: "The zone takes files"), tagKey: "accepting")
        PantrixFileDrop(
            multiple: true,
            label: String(localized: "Drop your reports here"),
            colors: PantrixFileDropColors(container: own.container, action: own.onContainer, border: own.color),
            actionLabel: String(localized: "or choose them from Files"),
            dragOverLabel: String(localized: "Let go to add them to the report"),
            tagKey: "reports"
        ) { files in
            taken += files.count
        }
        .disabled(!isOpen)
        PantrixText(
            String(localized: "Files taken: \(taken)"),
            color: theme.colors.textSecondary,
            tagKey: "taken"
        )
    }
}

/// In their own style: `PantrixFileDropStyle` gives the drop area's least height, its corners, its dashed line, its
/// icon and the room in it, `PantrixFileItemStyle` a file row's height and its progress line. Every field not given is
/// the preset's.
private struct FileDropOwnStyleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var files: [PantrixFile] = []

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            PantrixFileDrop(
                multiple: true,
                style: PantrixFileDropStyle(
                    shape: .large,
                    minHeight: 72,
                    padding: 8,
                    dashLength: 4,
                    dashGap: 4,
                    iconSize: .fixed(20),
                    gap: 4
                ),
                tagKey: "low"
            ) {
                files += $0
            }
            ForEach(files, id: \.self) { file in
                SendingFile(
                    file: file,
                    style: PantrixFileItemStyle(minHeight: 40, verticalPadding: 4, progressHeight: 2)
                ) {
                    files.removeAll { $0 == file }
                }
            }
        }
    }
}

/// A file's row, as if the file were being sent: its bar fills in a few steps.
private struct SendingFile: View {
    let file: PantrixFile
    var style: PantrixFileItemStyle?
    let onRemove: () -> Void
    @State private var steps = 0

    var body: some View {
        PantrixFileItem(
            name: file.name,
            size: file.size,
            progress: steps < 10 ? Double(steps) / 10 : nil,
            style: style,
            tagKey: file.name,
            onRemove: onRemove
        )
        .task {
            while steps < 10, (try? await Task.sleep(for: .milliseconds(150))) != nil { steps += 1 }
        }
    }
}

extension [PantrixRejectedFile] {
    /// Why the files were not taken, each reason with its own files, as it is said to the person.
    fileprivate var reasons: String {
        PantrixFileRejection.allCases.compactMap { reason in
            let names = filter { $0.reason == reason }.map(\.file.name).joined(separator: ", ")
            guard !names.isEmpty else { return nil }
            return switch reason {
            case .type: String(localized: "This kind is not taken: \(names)")
            case .size: String(localized: "Too large: \(names)")
            case .count: String(localized: "Only one file is taken: \(names)")
            }
        }
        .joined(separator: " · ")
    }
}
