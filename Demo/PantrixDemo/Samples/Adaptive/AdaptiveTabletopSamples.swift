import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Content that is looked at and the controls that are touched, laid out for how a folding iPhone is held: a video and
/// its player's buttons, a video call and its buttons, a camera's picture and its shutter.
///
/// `PantrixTabletopLayout` takes two parts, `content` and `controls`. With a folding iPhone laid half open on a table,
/// its hinge lying across, the content fills the half above the fold and the controls the half below: what is looked at
/// above, the hands below. Held like a book, the two stand at each side of the fold. On a screen that does not fold the
/// controls are under the content, or over it.
///
/// - **Flat.** `flatControls` is `.below` unless told otherwise: the controls stand at the bottom, as tall as they are,
///   and the content takes the rest. With `.overlay` the content takes the whole room and the controls lie over its
///   bottom.
/// - **On a table.** The content fills the half above the fold and the controls the half below; the fold's strip stays
///   clear. The controls are given the whole lower half, and arrange themselves in it.
/// - **Like a book.** The content stands before the fold, and the controls past it.
/// - **What the parts are told.** Both closures are given the `arrangement`: `.flat`, `.tabletop` or `.book`. The
///   controls can choose to be drawn larger on a table.
/// - **It looks at its own room.** Where the fold does not run through the layout's own room, the layout is flat.
/// - **State is kept.** As the posture changes the two parts stay the views they are, and take their new places at once
///   and with no motion: the video goes on from where it was.
/// - **Each part a window.** Everything in a part reads the part's room as its window (`pantrixWindow`).
/// - **Reading direction.** In a language written from the right, held like a book, the content is at the right of the
///   fold.
enum AdaptiveTabletopSamples: DemoSamples {
    static let api = ["PantrixTabletopLayout", "PantrixTabletopArrangement", "PantrixTabletopControls"]

    static let examples = [
        DemoExample("A video player", windowed: true, folds: true) { AdaptiveTabletopPlayerSample() },
        DemoExample("Controls over the video", windowed: true, folds: true) { AdaptiveTabletopOverlaySample() },
        DemoExample("A video call", windowed: true, folds: true) { AdaptiveTabletopCallSample() },
        DemoExample("On a folding iPhone: the parts write their measures", windowed: true, folds: true) {
            AdaptiveTabletopMeasuredSample()
        }
    ]
}

/// A video and its player. Flat, the buttons stand under the video, as tall as they are.
///
/// Choose "Table" in the card's window picker: the video moves above the fold and the buttons below it, where they take
/// the lower half; there the `arrangement` is `.tabletop`, so the buttons grow and the video's name is written too.
/// Press play there and choose "Book": the video goes on from where it was, and neither part is made anew.
///
/// In "Table" the fold is in the middle of a window 951 points tall: there the example is as tall as the window, so
/// that the fold runs through it. On a screen of an app the layout takes all the room it is given by itself.
private struct AdaptiveTabletopPlayerSample: View {
    @Environment(\.pantrixWindow) private var window
    @State private var playback = Playback()

    var body: some View {
        PantrixTabletopLayout(tagKey: "player") { _ in
            VideoPane(playback: playback, tagKey: "player")
        } controls: { arrangement in
            // On a table the whole lower half is the controls': the buttons grow, and the video's name is written too.
            PlayerControls(playback: $playback, isLarge: arrangement == .tabletop, tagKey: "player")
        }
        .frame(height: window.exampleHeight)
        .playing($playback)
    }
}

/// The same player with `flatControls: .overlay`: flat, the video takes the whole room and the buttons lie over its
/// bottom. On a table they still move below the fold. Over the video, where the `arrangement` is `.flat`, the buttons
/// have a dark, see-through ground, and what is on it is told by `pantrixContentColor` to be drawn in white, so that it
/// can be read.
private struct AdaptiveTabletopOverlaySample: View {
    @Environment(\.pantrixWindow) private var window
    @State private var playback = Playback()

    var body: some View {
        PantrixTabletopLayout(flatControls: .overlay, tagKey: "overlay") { _ in
            VideoPane(playback: playback, tagKey: "overlay")
        } controls: { arrangement in
            let isOnVideo = arrangement == .flat
            PlayerControls(playback: $playback, isLarge: arrangement == .tabletop, tagKey: "overlay")
                .environment(\.pantrixContentColor, isOnVideo ? .white : nil)
                .background(isOnVideo ? PantrixPalette.slate.shade950.opacity(0.6) : .clear)
        }
        .frame(height: window.exampleHeight)
        .playing($playback)
    }
}

/// A video call: the people above, the buttons below. Whether the microphone and the camera are on is kept in the
/// example; the people's tiles read it.
///
/// In "Table" the people stay above the fold and the buttons grow side by side below it: with the phone on a table, the
/// hands are there.
private struct AdaptiveTabletopCallSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @State private var isMuted = false
    @State private var isCameraOff = false

    var body: some View {
        PantrixTabletopLayout(tagKey: "call") { _ in
            CallPeople(isMuted: isMuted, isCameraOff: isCameraOff)
        } controls: { arrangement in
            let size: PantrixButtonSize = arrangement == .tabletop ? .large : .medium
            FlowRow(spacing: theme.spacing.sm) {
                PantrixButton(
                    isMuted ? String(localized: "Unmute") : String(localized: "Mute"),
                    variant: .outline,
                    size: size,
                    tagKey: "call_mute"
                ) {
                    isMuted.toggle()
                }
                PantrixButton(
                    isCameraOff ? String(localized: "Turn camera on") : String(localized: "Turn camera off"),
                    variant: .outline,
                    size: size,
                    tagKey: "call_camera"
                ) {
                    isCameraOff.toggle()
                }
                PantrixButton(String(localized: "End"), size: size, tagKey: "call_end") {}
            }
            .padding(theme.spacing.md)
        }
        .frame(height: window.exampleHeight)
    }
}

/// Each part writes its own size and window class, both read from `pantrixWindow`. In "Book" the window, 951 points
/// wide, is parted in two at the fold: the content on the left, the controls on the right. In "Table" the content is
/// above the fold and the controls below it, both 669 points wide. In a flat window the controls are as tall as they
/// are.
private struct AdaptiveTabletopMeasuredSample: View {
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        PantrixTabletopLayout(tagKey: "measured") { _ in
            MeasuredPart(name: String(localized: "Content"), tagKey: "measured_content")
        } controls: { arrangement in
            // The `arrangement` says how the two are laid out now: at a fold the controls have a half to fill.
            MeasuredPart(
                name: String(localized: "Controls"),
                fillsItsHeight: arrangement != .flat,
                tagKey: "measured_controls"
            )
        }
        .frame(height: window.exampleHeight)
    }
}

extension PantrixWindow {
    /// How tall an example is. On a table the fold is in the middle of the window, and the example is as tall as the
    /// window for the fold to run through it.
    fileprivate var exampleHeight: CGFloat { posture.isTabletop ? size.height : 420 }
}

/// A video of four minutes: whether it plays, and the second it is at.
private struct Playback {
    static let length = 240
    var isPlaying = false
    private(set) var second = 84

    /// How much of it has been played, up to 1.
    var share: Double { Double(second) / Double(Playback.length) }
    var time: String { Playback.time(at: second) }

    /// Moves it on, or back, by some seconds. Past its end it starts again.
    mutating func move(by seconds: Int) { second = (second + seconds + Playback.length) % Playback.length }

    /// A second as a player writes it: `1:24`.
    static func time(at second: Int) -> String {
        Duration.seconds(second).formatted(.time(pattern: .minuteSecond))
    }
}

extension View {
    /// Moves a video on for as long as it plays.
    fileprivate func playing(_ playback: Binding<Playback>) -> some View {
        task(id: playback.wrappedValue.isPlaying) {
            while playback.wrappedValue.isPlaying {
                guard (try? await Task.sleep(for: .milliseconds(250))) != nil else { return }
                playback.wrappedValue.move(by: 1)
            }
        }
    }
}

/// What stands for the video: a dark ground with the minute in its middle, and a play mark over it while it is paused.
private struct VideoPane: View {
    let playback: Playback
    let tagKey: String

    var body: some View {
        VStack(spacing: 0) {
            if !playback.isPlaying { PantrixIcon(.play, size: 48, tint: .white) }
            PantrixText(playback.time, color: .white, tagKey: "\(tagKey)_time")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(PantrixPalette.slate.shade800)
    }
}

/// The player's controls: how far the video is, and the buttons. Large, they have the video's name over them too.
private struct PlayerControls: View {
    @Environment(\.pantrixTheme) private var theme
    @Binding var playback: Playback
    let isLarge: Bool
    let tagKey: String

    var body: some View {
        let size: PantrixButtonSize = isLarge ? .large : .medium
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            if isLarge { PantrixText(String(localized: "A day on the Bosphorus"), style: theme.typography.headline) }
            PlayedLine(playback: playback)
            HStack(spacing: theme.spacing.sm) {
                PantrixIconButton(
                    .chevronBack,
                    accessibilityLabel: String(localized: "Rewind"),
                    size: size,
                    tagKey: "\(tagKey)_back"
                ) {
                    playback.move(by: -10)
                }
                PantrixIconButton(
                    playback.isPlaying ? .pause : .play,
                    accessibilityLabel: playback.isPlaying ? String(localized: "Pause") : String(localized: "Play"),
                    variant: .solid,
                    size: size,
                    tagKey: "\(tagKey)_play"
                ) {
                    playback.isPlaying.toggle()
                }
                PantrixIconButton(
                    .chevronForward,
                    accessibilityLabel: String(localized: "Fast forward"),
                    size: size,
                    tagKey: "\(tagKey)_forward"
                ) {
                    playback.move(by: 10)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(theme.spacing.md)
    }
}

/// How far the video is: a line, filled as far as it has been played, and the minute at its end.
private struct PlayedLine: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixContentColor) private var contentColor
    let playback: Playback

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            Capsule()
                .fill((contentColor ?? theme.colors.textPrimary).opacity(0.3))
                .overlay(alignment: .leading) {
                    GeometryReader { line in
                        Capsule()
                            .fill(theme.colors.primary.color)
                            .frame(width: line.size.width * playback.share)
                    }
                }
                .frame(height: 4)
            // The minutes are written from left to right, in a right-to-left language too.
            PantrixText("\(playback.time) / \(Playback.time(at: Playback.length))", style: theme.typography.footnote)
                .environment(\.layoutDirection, .leftToRight)
        }
    }
}

/// The people in the call, a tile for each.
private struct CallPeople: View {
    @Environment(\.pantrixTheme) private var theme
    let isMuted: Bool
    let isCameraOff: Bool

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PersonTile(
                name: String(localized: "You"),
                initials: String(localized: "Y"),
                note: isMuted ? String(localized: "Muted") : nil,
                hasCamera: !isCameraOff
            )
            PersonTile(name: "Deniz Aksoy", initials: "DA")
            PersonTile(name: "Can Öztürk", initials: "CÖ")
        }
        .padding(theme.spacing.md)
    }
}

/// One person in the call: a dark picture, or the theme's neutral ground while the camera is off.
private struct PersonTile: View {
    @Environment(\.pantrixTheme) private var theme
    let name: String
    let initials: String
    var note: String?
    var hasCamera = true

    var body: some View {
        PantrixSurface(
            color: hasCamera ? PantrixPalette.slate.shade800 : theme.colors.neutral.container,
            contentColor: hasCamera ? .white : nil
        ) {
            VStack(spacing: theme.spacing.xs) {
                PantrixAvatar(accessibilityLabel: nil, initials: initials)
                PantrixText(name, textAlign: .center)
                if let note { PantrixText(note, style: theme.typography.footnote, textAlign: .center) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityElement(children: .combine)
    }
}

/// A part's ground, with its name, its size and its window class in the middle.
private struct MeasuredPart: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    let name: String
    var fillsItsHeight = true
    let tagKey: String

    var body: some View {
        // The part is a window of its own: the size and the class are the part's.
        let size = "\(Int(window.size.width.rounded())) × \(Int(window.size.height.rounded()))"
        PantrixSurface(border: theme.colors.border) {
            PantrixText(
                "\(name): \(size) pt · \(window.widthClass)",
                style: theme.typography.footnote,
                color: theme.colors.textSecondary,
                textAlign: .center,
                tagKey: tagKey
            )
            // The measures are written from left to right: in a right-to-left paragraph the width and the height would
            // read swapped.
            .environment(\.layoutDirection, .leftToRight)
            .padding(theme.spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: fillsItsHeight ? .infinity : nil)
        }
    }
}
