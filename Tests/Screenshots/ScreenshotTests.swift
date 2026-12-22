import Foundation
import SwiftUI
import Testing

/// Every component as it is drawn, in the light theme and the dark one, laid over the picture that was kept of it, and
/// over the Compose Multiplatform library's own where a checkout of it stands beside this one.
///
/// `./pantrix screenshots --record` keeps the pictures anew. A picture that has changed goes to `build/screenshots`,
/// beside the one that was kept and what sets them apart.
struct ScreenshotTests {
    /// Where the pictures are, and what is asked of the run.
    private nonisolated enum Place {
        static let root = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent()
        static let kept = root.appending(path: "Screenshots")
        static let changed = root.appending(path: "build/screenshots")
        static let isRecording = ProcessInfo.processInfo.environment["PANTRIX_RECORD"] == "1"

        /// The Compose Multiplatform library's pictures of iOS.
        static let compose = URL(
            filePath: ProcessInfo.processInfo.environment["PANTRIX_CMP_DIR"] ?? "../pantrix-ui-cmp",
            relativeTo: root
        ).appending(path: "ui/components/screenshots/iosSimulatorArm64")

        static let hasCompose = FileManager.default.fileExists(atPath: compose.path)

        static func write(_ picture: Picture, _ name: String, in folder: URL) throws {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            try picture.png?.write(to: folder.appending(path: "\(name).png"))
        }
    }

    @Test(arguments: Scene.all, [false, true]) func `a component is drawn as it was`(
        _ scene: Scene,
        dark: Bool
    ) throws {
        let name = scene.name + (dark ? "Dark" : "")
        let drawn = try #require(Picture(of: scene.view(dark: dark)))
        guard !Place.isRecording else {
            // One that has not changed is left as it is: each new file stays in the repository's history.
            let kept = Picture(at: Place.kept.appending(path: "\(name).png"))
            if kept.map({ isSame(drawn, as: $0) }) != true { try Place.write(drawn, name, in: Place.kept) }
            return
        }
        guard let kept = Picture(at: Place.kept.appending(path: "\(name).png")) else {
            Issue.record("There is no picture of \(name) yet: ./pantrix screenshots --record")
            return
        }
        if !isSame(drawn, as: kept) {
            try Place.write(drawn.beside(kept), name, in: Place.changed)
            Issue.record("\(name) is drawn another way than it was: build/screenshots/\(name).png")
        }
    }

    /// A step of the 256 of a colour comes from rounding, and is not seen.
    private func isSame(_ drawn: Picture, as kept: Picture) -> Bool {
        drawn.width == kept.width && drawn.height == kept.height && drawn.share(from: kept, further: 2) == 0
    }

    @Test(.enabled(if: Place.hasCompose), arguments: Scene.all.filter { $0.differs == nil }, [false, true])
    func `a component is drawn as the Compose Multiplatform library draws it`(_ scene: Scene, dark: Bool) throws {
        let name = scene.name + (dark ? "Dark" : "")
        let drawn = try #require(Picture(of: scene.view(dark: dark)))
        let compose = try #require(Picture(at: Place.compose.appending(path: "\(name).png")))
        let far = drawn.share(from: compose, further: 64, reach: Self.drift)
        let isAlike =
            drawn.width == compose.width && far <= Self.allowance
            && abs(drawn.height - compose.height) <= Self.drift
        guard !isAlike else { return }
        try Place.write(drawn.beside(compose), name, in: Place.changed.appending(path: "compose"))
        Issue.record(
            """
            \(name) is \(drawn.width) x \(drawn.height), and \(compose.width) x \(compose.height) there; \
            \(far.formatted(.percent.precision(.fractionLength(2)))) of it is drawn another way: \
            build/screenshots/compose/\(name).png
            """
        )
    }

    /// How many points a scene may be longer or shorter, and what stands low in it higher or lower: Compose rounds the
    /// height of a text to a whole pixel, and SwiftUI rounds it up.
    private static let drift = 6
    /// How much of a scene may be drawn another way, once that is left out: the edges of the letters, and a text that
    /// is set smaller to fit, whose size the two find in steps of their own.
    private static let allowance = 0.005
}
