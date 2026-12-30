import Foundation
import Testing

@testable import PantrixTools

struct ReleaseTests {
    private func version(_ text: String) throws -> Version { try #require(Version(text)) }

    @Test func `a version is three numbers, and they are in their order`() throws {
        #expect(
            Version("1.0") == nil && Version("1.0.0-beta") == nil && Version("01.0.0") == nil
                && Version("v1.0.0") == nil
        )
        #expect(try version("1.10.0") > version("1.9.3"))
        #expect(try version("2.0.0") > version("1.10.0"))
    }

    @Test func `what was unreleased stands under the version, and the ones before it stay`() throws {
        let log = """
            # Changelog

            ## [Unreleased]

            ### Fixed

            - A thing.

            ## [1.0.0] - 2026-12-25

            ### Added

            - Another.
            """
        let released = Changelog(Changelog(log).releasing(try version("1.0.1"), from: "Unreleased", on: "2027-01-02"))
        #expect(released.section("Unreleased")?.isEmpty == true)
        #expect(released.section("1.0.1") == "### Fixed\n\n- A thing.")
        #expect(released.section("1.0.0") == "### Added\n\n- Another.")
        #expect(released.section("2.0.0") == nil)
        #expect(released.text.contains("\n## [1.0.1] - 2027-01-02\n"))
    }

    @Test func `a version comes after the last, breaks nothing in its major one and adds in a minor one`() throws {
        let last = try version("1.2.3")
        func check(_ text: String, _ entries: String = "### Fixed\n- A thing.", broken: [String] = []) throws {
            try Release.check(try version(text), after: last, saying: entries, broken: broken)
        }
        try check("1.2.4")
        try check("1.3.0", "### Added\n- A thing.")
        try check("2.0.0", broken: ["PantrixButton.init(_:action:)"])
        #expect(throws: Release.Problem.self) { try check("1.2.3") }
        #expect(throws: Release.Problem.self) { try check("1.2.4", "### Added\n- A thing.") }
        #expect(throws: Release.Problem.self) { try check("1.3.0", broken: ["PantrixButton.init(_:action:)"]) }
        #expect(throws: Release.Problem.self) { try check("1.3.0", "") }
        try Release.check(try version("1.0.0"), after: nil, saying: "- A thing.", broken: [])
        // A small addition comes in a patch where the maintainer says so, and a call is broken in none.
        let added = "### Added\n- A thing."
        try Release.check(try version("1.2.4"), after: last, saying: added, broken: [], mayAdd: true)
        #expect(throws: Release.Problem.self) {
            try Release.check(try version("1.2.4"), after: last, saying: added, broken: ["B"], mayAdd: true)
        }
    }

    @Test func `the table says which release a version follows, the newest first and each once`() throws {
        let readme = """
            | pantrix-ui-ios | Pantrix UI (Compose Multiplatform) |
            | :--- | :--- |

            ## Contributing
            """
        let first = Release.mapping(try version("1.0.0"), to: "1.0.0", in: readme)
        let second = Release.mapping(try version("1.1.0"), to: "1.2.0", in: first)
        #expect(second.contains("| :--- | :--- |\n| 1.1.0 | 1.2.0 |\n| 1.0.0 | 1.0.0 |\n\n## Contributing"))
        #expect(Release.mapping(try version("1.1.0"), to: "1.2.0", in: second) == second)
    }

    @Test func `the notes have an item on a line, and a heading by itself`() {
        let text = "The first\nversion.\n\n### Added\n\n- One that\n  runs on.\n- Two."
        #expect(Release.unwrapped(text) == "The first version.\n\n### Added\n\n- One that runs on.\n- Two.")
    }

    @Test func `the documents' file is named by its version and holds them from its root on`() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "release-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: folder) }
        let pages = folder.appending(path: "written/pages")
        try FileManager.default.createDirectory(at: pages, withIntermediateDirectories: true)
        try "One".write(to: pages.appending(path: "button.md"), atomically: true, encoding: .utf8)
        let release = try Release("1.2.0", of: Repository(root: folder))
        let file = folder.appending(path: release.documentsName)
        try Release.zip(folder.appending(path: "written"), into: file)
        #expect(file.lastPathComponent == "pantrix-ui-ios-documents-1.2.0.zip")
        let names = try Shell.run(["unzip", "-Z1", file.path]).split(separator: "\n")
        #expect(names.contains("pages/button.md"))
    }

    @Test func `the calls of an older dump are held against a newer one`() {
        let old = "A.init(_:size:) | init(_ text: String, size: Size = .medium)\nB | struct B\n"
        let new = "A.init(_:size:color:) | init(_ text: String, size: Size = .medium, color: Color? = nil)\n"
        #expect(PublicAPI.broken(from: old, to: PublicAPI.symbols(in: new, of: "A")) == ["B"])
    }

    @Test func `a closure that need not be given breaks no call, and one that has to be does`() {
        let old = "A.init(_:icon:) | init(_ text: String, @ViewBuilder icon: () -> Icon = { EmptyView() })\n"
        func broken(_ added: String) -> [String] {
            let now = "init<Icon, Badge>(_ text: String, @ViewBuilder icon: () -> Icon = { EmptyView() }, \(added))"
            let new = "A.init(_:icon:badge:) | \(now)\n"
            return PublicAPI.broken(from: old, to: PublicAPI.symbols(in: new, of: "A"))
        }
        #expect(broken("@ViewBuilder badge: @escaping () -> Badge = { EmptyView() }").isEmpty)
        #expect(broken("badge: @escaping (_ row: [String: Int], _ place: Int) -> Badge? = noSlot").isEmpty)
        #expect(broken("@ViewBuilder badge: () -> Badge") == ["A.init(_:icon:)"])
        #expect(broken("badge: Range<Int, Int>") == ["A.init(_:icon:)"])
    }

    @Test func `an empty app takes the package from its address, by a version or a commit`() throws {
        for (requirement, kind) in [
            (EmptyApp.Requirement.version("1.0.0"), "exactVersion"), (.revision("7d83bec"), "revision")
        ] {
            let project = EmptyApp.project(requirement, "https://example.com/package")
            let data = try PropertyListSerialization.data(fromPropertyList: project, format: .xml, options: 0)
            #expect(String(decoding: data, as: UTF8.self).contains(kind))
        }
    }
}
