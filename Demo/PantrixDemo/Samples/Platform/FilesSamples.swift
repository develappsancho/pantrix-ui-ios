import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Files, without a component: the system's own file picker, files dropped on a place, and the system's window for
/// keeping a file. `PantrixFileDrop` is built on the first two; a screen that wants a look of its own uses them
/// directly.
///
/// - **Picker.** `@Environment(\.pantrixFilePicker)` gives the system's picker inside a theme (`PantrixFilePicker`);
///   `pick(_:)` opens it and gives what was chosen, nothing where it was closed. `PantrixFilePickRequest` says what is
///   shown (`accept`) and whether several files can be chosen (`multiple`). Where only pictures are asked for the photo
///   picker opens.
/// - **Dropping.** `View.fileDropTarget(onOver:onFiles:)` takes the files dropped on a view from an app beside this
///   one, as on an iPad. `onOver` says `true` while something is dragged over it.
/// - **Saving.** `@Environment(\.pantrixFileSaver)` gives the system's window for keeping a file (`PantrixFileSaver`);
///   `save(_:)` writes the file where the person chooses in Files and says what became of it (`PantrixFileSaveResult`).
/// - **File.** `PantrixFile` carries its name, size and type; its content is read when `readBytes()` asks for it.
/// - **A screen's picker.** `.environment(\.pantrixFilePicker, …)` gives another picker in the place of the system's: a
///   preview or a test gives every picker of a screen the same one at once. `\.pantrixFileSaver` does the same for the
///   saver.
enum FilesSamples: DemoSamples {
    static let api = [
        "PantrixFilePicker", "EnvironmentValues.pantrixFilePicker", "PantrixFilePickRequest", "View.fileDropTarget",
        "PantrixFile", "PantrixFileType", "PantrixFileSaver", "EnvironmentValues.pantrixFileSaver",
        "PantrixFileSaveResult"
    ]

    static let examples = [
        DemoExample("Having a file chosen") { FilesPickSample() },
        DemoExample("Files dropped on a place") { FilesDropSample() },
        DemoExample("A screen with sample files") { FilesGivenPickerSample() },
        DemoExample("Having a file saved") { FilesSaveSample() },
        DemoExample("A screen with a sample saver") { FilesGivenSaverSample() }
    ]
}

/// The system's own picker: "Choose PDFs" lets only PDFs be chosen, and several of them
/// (`PantrixFilePickRequest(accept: [.pdf], multiple: true)`). The chosen ones are written underneath with their names
/// and sizes; on a cancel the list comes empty.
private struct FilesPickSample: View {
    @Environment(\.pantrixFilePicker) private var picker
    @State private var chosen: [PantrixFile] = []

    var body: some View {
        PantrixButton(String(localized: "Choose PDFs"), variant: .outline, tagKey: "pick_pdf") {
            let request = PantrixFilePickRequest(accept: [.pdf], multiple: true)
            Task { chosen = await picker?.pick(request) ?? [] }
        }
        FileLines(files: chosen, empty: String(localized: "No file chosen"))
    }
}

/// Files dropped on a place: the box carries `fileDropTarget`. On an iPad, open Files beside this app and drag a file
/// over the box: the box takes a colour while it is over it, and on a drop the files are written underneath. Where
/// there is no app beside this one, as on an iPhone, the picker is used.
private struct FilesDropSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isOver = false
    @State private var dropped: [PantrixFile] = []

    var body: some View {
        let (colors, shape) = (theme.colors, theme.shapes.md)
        PantrixText(
            isOver ? String(localized: "Drop") : String(localized: "Drag files here"),
            color: isOver ? colors.primary.onContainer : colors.textSecondary
        )
        .frame(maxWidth: .infinity, minHeight: 96)
        .background(isOver ? colors.primary.container : .clear, in: shape)
        .overlay { shape.strokeBorder(isOver ? colors.primary.color : colors.border) }
        .contentShape(.rect)
        .fileDropTarget {
            isOver = $0
        } onFiles: {
            dropped = $0
        }
        FileLines(files: dropped, empty: String(localized: "No file dropped"))
    }
}

/// Giving a screen its picker from outside: while "Sample files" is on, the screen gets a sample picker through
/// `.environment(\.pantrixFilePicker, …)`, and "Choose an offer" gives two sample files without opening the system's
/// picker; while it is off, the system's picker opens. The screen itself does not change, it reads its picker from the
/// environment: a preview or a test checks it this way. `PantrixFileDrop` takes its picker from there too, unless it is
/// given one.
private struct FilesGivenPickerSample: View {
    @Environment(\.pantrixFilePicker) private var picker
    @State private var hasSamples = true

    var body: some View {
        PantrixSwitchButton(checked: $hasSamples, label: String(localized: "Sample files"), tagKey: "sample_files")
        OfferScreen().environment(\.pantrixFilePicker, hasSamples ? SamplePicker() : picker)
    }
}

/// Gives two files without opening a window.
private struct SamplePicker: PantrixFilePicker {
    func pick(_ request: PantrixFilePickRequest) async -> [PantrixFile] {
        [
            PantrixFile(name: String(localized: "offer.pdf"), data: Data(count: 48_000)),
            PantrixFile(name: String(localized: "attachment.pdf"), data: Data(count: 12_000))
        ]
    }
}

/// An offer's screen: it has its file chosen with the picker of the environment.
private struct OfferScreen: View {
    @Environment(\.pantrixFilePicker) private var picker
    @State private var chosen: [PantrixFile] = []

    var body: some View {
        PantrixButton(String(localized: "Choose an offer"), variant: .outline, tagKey: "pick_offer") {
            let request = PantrixFilePickRequest(accept: [.pdf], multiple: true)
            Task { chosen = await picker?.pick(request) ?? [] }
        }
        FileLines(files: chosen, empty: String(localized: "No offer chosen"))
    }
}

/// Handing the user a file the app made: "Save the note" opens the system's window for keeping a file, the file is
/// written where the user chose in Files, and what became of it is written underneath: saved, or cancelled.
private struct FilesSaveSample: View {
    @Environment(\.pantrixFileSaver) private var saver
    @State private var result: PantrixFileSaveResult?

    var body: some View {
        PantrixButton(String(localized: "Save the note"), variant: .outline, tagKey: "save_note") {
            let text = String(localized: "Monday: go over the design")
            let note = PantrixFile(name: String(localized: "note.txt"), data: Data(text.utf8))
            Task { result = await saver?.save(note) ?? .failed }
        }
        SaveLine(result: result, tagKey: "note_result")
    }
}

/// Giving a screen its saver from outside: while "Sample saver" is on, the screen is given a saver through
/// `.environment(\.pantrixFileSaver, …)`, and "Save the report" takes the file without opening a window and says it was
/// saved; while it is off, the system's window opens. A preview or a test checks a screen this way, without changing
/// it.
private struct FilesGivenSaverSample: View {
    @Environment(\.pantrixFileSaver) private var saver
    @State private var hasSample = true

    var body: some View {
        PantrixSwitchButton(checked: $hasSample, label: String(localized: "Sample saver"), tagKey: "sample_saver")
        ReportScreen().environment(\.pantrixFileSaver, hasSample ? SampleSaver() : saver)
    }
}

/// Takes every file without opening a window.
private struct SampleSaver: PantrixFileSaver {
    func save(_ file: PantrixFile) async -> PantrixFileSaveResult { .saved }
}

/// A report's screen: it has its file saved with the saver of the environment.
private struct ReportScreen: View {
    @Environment(\.pantrixFileSaver) private var saver
    @State private var result: PantrixFileSaveResult?

    var body: some View {
        PantrixButton(String(localized: "Save the report"), variant: .outline, tagKey: "save_report") {
            let rows = String(localized: "month,visits\noctober,1200")
            let report = PantrixFile(name: String(localized: "report.csv"), data: Data(rows.utf8))
            Task { result = await saver?.save(report) ?? .failed }
        }
        SaveLine(result: result, tagKey: "report_result")
    }
}

/// What became of a file, or that it is not saved yet.
private struct SaveLine: View {
    @Environment(\.pantrixTheme) private var theme
    let result: PantrixFileSaveResult?
    let tagKey: String

    private var words: String {
        switch result {
        case nil: String(localized: "Not saved yet")
        case .saved: String(localized: "Saved")
        case .cancelled: String(localized: "Cancelled")
        case .failed: String(localized: "Could not be saved")
        }
    }

    var body: some View {
        PantrixText(words, style: theme.typography.footnote, color: theme.colors.textSecondary, tagKey: tagKey)
    }
}

/// The names and sizes of some files, or a word where there are none.
private struct FileLines: View {
    @Environment(\.pantrixTheme) private var theme
    let files: [PantrixFile]
    let empty: String

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            if files.isEmpty {
                PantrixText(empty, style: theme.typography.footnote, color: theme.colors.textSecondary)
            }
            ForEach(files, id: \.self) { file in
                let size = file.size.map { " · \(theme.strings.fileSize($0))" } ?? ""
                PantrixText(file.name + size, style: theme.typography.footnote)
            }
        }
    }
}
