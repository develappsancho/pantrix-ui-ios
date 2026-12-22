import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing

@testable import PantrixComponents

struct FileDropTests {
    private func file(_ name: String, _ type: String, bytes: Int = 4) -> PantrixFile {
        PantrixFile(name: name, data: Data(count: bytes), mimeType: type)
    }

    @Test func `files are told apart by their kind, their size and how many there are`() {
        let files = [
            file("a.txt", "text/plain"), file("big.pdf", "application/pdf", bytes: 90),
            file("one.pdf", "application/pdf"), file("two.pdf", "application/pdf")
        ]
        let one = ScreenedFiles(files, for: PantrixFilePickRequest(accept: [.pdf], multiple: false), maxSize: 10)
        #expect(one.accepted.map(\.name) == ["one.pdf"])
        #expect(one.rejected.map(\.reason) == [.type, .size, .count])
        let many = ScreenedFiles(files, for: PantrixFilePickRequest(accept: [.any], multiple: true), maxSize: nil)
        #expect(many.accepted.count == 4)
        #expect(many.rejected.isEmpty)
    }

    @Test func `a press opens the picker, and what fits is taken`() async throws {
        let taken = Box<[String]>([])
        let refused = Box<[PantrixFileRejection]>([])
        let picker = PantrixTestFilePicker(files: [
            file("one.pdf", "application/pdf"), file("two.pdf", "application/pdf", bytes: 90)
        ])
        let stage = try await Stage(filePicker: picker) {
            PantrixFileDrop(accept: [.pdf], multiple: true, maxSize: 10, tagKey: "contract") {
                taken.value += $0.map(\.name)
            } onRejected: {
                refused.value += $0.map(\.reason)
            }
        }
        #expect(try stage.element("FileDrop_contract").label.contains("Choose"))
        try await stage.activate("FileDrop_contract")
        try await stage.view.settle { !taken.value.isEmpty }
        #expect(picker.requests == [PantrixFilePickRequest(accept: [.pdf], multiple: true)])
        #expect(taken.value == ["one.pdf"])
        #expect(refused.value == [.size])
        #expect(stage.told == ["FileDrop.browse(FileDrop_contract)", "FileDrop.files(FileDrop_contract)"])
        #expect(stage.analytics.events.last?.props == ["count": "1", "rejected": "1", "via": "picker"])
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a zone says what is wrong, and one that is disabled opens nothing`() async throws {
        let picker = PantrixTestFilePicker(files: [file("one.pdf", "application/pdf")])
        let stage = try await Stage {
            PantrixFileDrop(supportingText: "Add a file", error: true, picker: picker, tagKey: "wrong") { _ in }
            PantrixFileDrop(label: "Drop it", picker: picker, tagKey: "off") { _ in }.disabled(true)
        }
        #expect(try stage.element("FileDrop_wrong").value == "Add a file")
        #expect(try !stage.element("FileDrop_off").isEnabled)
        try? await stage.activate("FileDrop_off")
        #expect(picker.requests.isEmpty)
    }

    @Test func `the zone is painted for what is over it, on a ground and on a fill`() {
        let colors = PantrixColors.light
        func paint(_ own: PantrixFileDropColors? = nil, enabled: Bool = true, over: Bool = false, error: Bool = false)
            -> FileDropPaint
        {
            FileDropPaint(own, in: colors, isEnabled: enabled, isOver: over, isInError: error, isHovered: false)
        }
        #expect(paint().edge == colors.border)
        #expect(paint(over: true).edge == colors.primary.color)
        #expect(paint(over: true).fill == colors.primary.container)
        #expect(paint(error: true).edge == colors.danger.color)
        #expect(paint(enabled: false).content == colors.textDisabled)
        let onAFill = paint(.init(container: .black, content: .white))
        #expect(onAFill.action == .white)
        #expect(onAFill.edge != colors.border)
    }

    @Test func `a file's row names it, and is taken away`() async throws {
        let removed = Box(0)
        let stage = try await Stage {
            PantrixFileItem(name: "report.pdf", size: 2048, progress: 0.4, tagKey: "report") { removed.value += 1 }
            PantrixFileItem(name: "photo.png", size: 10, error: "Too large", tagKey: "photo")
        }
        let words = stage.view.elements.map(\.label)
        #expect(words.contains { $0.contains("report.pdf") && $0.contains("2") })
        #expect(words.contains { $0.contains("photo.png") && $0.contains("Too large") })
        #expect(words.contains { $0.contains("40%") })
        try await stage.activate("FileItem_report.IconButton_remove")
        #expect(removed.value == 1)
        #expect(try stage.element("FileItem_report.IconButton_remove").label == "Remove report.pdf")
        #expect(await stage.findings.settled().isEmpty)
    }
}
