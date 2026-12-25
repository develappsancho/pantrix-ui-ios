import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// `PantrixTwoPane`, which lays two panes side by side or one above the other, and the helpers that say how many panes
/// a layout shows and where the fold of a folding iPhone is.
///
/// What stands side by side in a wide window is most often two things: a list and what is chosen in it, a document and
/// its properties, a video and its controls. `PantrixTwoPane` lays the two out in one room: it gives the first the
/// share or the width it is told, and puts the layout's gutter between them. On an iPhone that folds, where the fold
/// divides the room, the panes meet exactly there: one on one side of the fold, the other on the other side; nothing
/// falls on the fold.
///
/// - **Side by side or one above the other.** `orientation: .sideBySide` puts the first pane at the start and the
///   second at the end; `.stacked` the first above and the second below.
/// - **Share or size of its own.** `firstSize: .fraction(0.4)` gives the first pane 40% of the room, `.fixed(320)` 320
///   points; the second takes the rest. The gap between them is `gap`, unless given the gutter of `theme.layout(for:
///   window)`.
/// - **A handle to drag.** Given a binding, `firstSize: $size`, a handle stands in the gap between the panes: a finger,
///   a pointer and a keyboard make the first pane larger and smaller by it. The size is written into the binding in the
///   kind it had, a share as a share. The handle's bar takes colours of its own with `PantrixPaneHandleColors`.
/// - **A strip over the edges.** A finger catches the handle by a strip 44 points wide. Where the gap is narrower the
///   strip lies over the panes' edges, and there only a drag along the handle's way moves it: a press and a scroll are
///   the pane's.
/// - **Each pane a window.** What stands in a pane reads that pane's size as its window: `\.pantrixWindow` in the
///   environment. The posture stays the window's, so `paneCount()` in one half of a book still says two.
/// - **They meet at the fold.** On an iPhone held like a book, the upright fold parts panes side by side; put on a
///   table, the fold lying across parts panes one above the other. Then neither the share nor the gap holds: the split
///   is at the fold, and the gap is the strip the system asks to keep clear around it, `PantrixWindowFold.clearance`:
///   20 points on each side of the fold.
/// - **Reading direction.** In a language read from right to left, the first of two panes side by side is on the right.
///   The fold stays where it is on the screen; the first pane is on its start side.
/// - **How many panes.** `window.paneCount()` says how many panes the window has room for: one in `compact` and
///   `medium`, two from `expanded` on, and three from `large` on for a layout that has a third, `paneCount(maxPanes:
///   3)`. On an iPhone held like a book there are at least two at any width. `PantrixTwoPane` always draws both; when
///   to show one is the layout's decision.
/// - **Your own layout.** `PantrixFoldsReader { folds in … }` gives the folds that run through its content, measured
///   from the content's own corner: whoever writes a layout of their own that goes by the fold draws it by them.
/// - **Preview and test.** `PantrixWindowFrame` makes a box a window of its own: it tells what it holds the window it
///   is given, and measures its fold from the box's corner. The "Book" and "Table" windows of this page's cards are
///   drawn so.
/// - **Where it is read from.** The fold is read from the system from iOS 27.1 on. Under an earlier iOS and on a device
///   that does not fold the window is flat, and the panes are split by the share.
enum AdaptiveTwoPaneSamples: DemoSamples {
    static let api = [
        "PantrixTwoPane", "PantrixTwoPaneOrientation", "PantrixPaneSize", "PantrixPaneHandleColors",
        "PantrixWindow.paneCount", "PantrixFoldsReader", "PantrixWindowFrame", "PantrixWindowFold"
    ]

    static let examples = [
        DemoExample("A list and what is opened, side by side", windowed: true, folds: true) {
            AdaptiveTwoPaneInboxSample()
        },
        DemoExample("One pane or two: paneCount", windowed: true, folds: true) { AdaptiveTwoPaneCountSample() },
        DemoExample("On a table: the video above, the controls below", windowed: true, folds: true) {
            AdaptiveTwoPaneTabletopSample()
        },
        DemoExample("Share, size of its own, orientation and reading direction") { AdaptiveTwoPaneSizesSample() },
        DemoExample("A handle to drag: the text above, the tree below") { AdaptiveTwoPaneHandleSample() },
        DemoExample("Your own layout: PantrixFoldsReader", windowed: true, folds: true) {
            AdaptiveTwoPaneFoldsInNodeSample()
        },
        DemoExample("A window that folds, in a preview") { AdaptiveTwoPaneWindowFrameSample() }
    ]
}

// MARK: - The inbox

/// A message of an inbox.
private struct Mail: Identifiable {
    let id: String
    let from: String
    let subject: String
    let body: String

    static var all: [Mail] {
        [
            Mail(
                id: "1",
                from: "Elif Kaya",
                subject: String(localized: "Tomorrow's meeting"),
                body: String(
                    localized: "I moved the meeting to 10 o'clock. Could you share the slides a day before?"
                )
            ),
            Mail(
                id: "2",
                from: "Can Demir",
                subject: String(localized: "Release notes"),
                body: String(localized: "I added the notes for release 1.4. Write if you see anything missing.")
            ),
            Mail(
                id: "3",
                from: "Ayşe Yılmaz",
                subject: String(localized: "Design review"),
                body: String(
                    localized: "The drafts of the new settings screen are ready; shall we look on Thursday?"
                )
            ),
            Mail(
                id: "4",
                from: "Mert Şahin",
                subject: String(localized: "Invoice"),
                body: String(localized: "The October invoice is attached. It can be paid until the 30th.")
            ),
            Mail(
                id: "5",
                from: "Zeynep Arslan",
                subject: String(localized: "Test results"),
                body: String(localized: "All the nightly tests passed; there is a warning on the iPad screen.")
            ),
            Mail(
                id: "6",
                from: "Deniz Aydın",
                subject: String(localized: "Lunch"),
                body: String(localized: "Shall we eat out as a team on Friday? Anyone with a place in mind, write.")
            ),
            Mail(
                id: "7",
                from: "Burak Çelik",
                subject: String(localized: "Accessibility"),
                body: String(localized: "I tried the whole flow with VoiceOver; two buttons have no name.")
            ),
            Mail(
                id: "8",
                from: "Selin Koç",
                subject: String(localized: "New joiner"),
                body: String(
                    localized: "A new developer joins the team on Monday; let's plan their first week."
                )
            ),
            Mail(
                id: "9",
                from: "Emre Öztürk",
                subject: String(localized: "Server maintenance"),
                body: String(
                    localized: "The servers will be under maintenance on Saturday night from 02:00 to 04:00."
                )
            ),
            Mail(
                id: "10",
                from: "Ece Polat",
                subject: String(localized: "User interviews"),
                body: String(localized: "I talked to five users this week; the notes are in the shared folder.")
            )
        ]
    }
}

/// The messages of an inbox: each row has the sender and the subject. The one that is opened is marked. The row at the
/// top of the list is its caller's to keep: a list made in another place starts there.
private struct Inbox: View {
    @Environment(\.pantrixTheme) private var theme
    @Binding var opened: String?
    @Binding var top: String?
    let tagKey: String

    var body: some View {
        PantrixSurface(border: theme.colors.border) {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Mail.all) { mail in
                        InboxRow(mail: mail, isOpened: mail.id == opened, tag: "\(tagKey)_mail_\(mail.id)") {
                            opened = mail.id
                        }
                    }
                }
                .scrollTargetLayout()
            }
            .scrollPosition(id: $top, anchor: .top)
        }
    }
}

/// A row of the inbox: who wrote and about what, over a line.
private struct InboxRow: View {
    @Environment(\.pantrixTheme) private var theme
    let mail: Mail
    let isOpened: Bool
    let tag: String
    let action: () -> Void

    var body: some View {
        let ink = isOpened ? theme.colors.primary.onContainer : nil
        VStack(spacing: 0) {
            Button(action: action) {
                VStack(alignment: .leading, spacing: theme.spacing.xs) {
                    PantrixText(mail.from, style: theme.typography.callout, color: ink, maxLines: 1)
                    PantrixText(
                        mail.subject,
                        style: theme.typography.footnote,
                        color: ink ?? theme.colors.textSecondary,
                        maxLines: 1
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(theme.spacing.md)
                .background(isOpened ? theme.colors.primary.container : .clear)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isOpened ? .isSelected : [])
            .pantrixTestTag(tag)
            PantrixHorizontalDivider()
        }
    }
}

/// The message that is opened. Where it stands alone, `onBack` goes back to the list, and a button for it is at its
/// top.
private struct Message: View {
    @Environment(\.pantrixTheme) private var theme
    let mail: Mail
    var onBack: (() -> Void)?

    var body: some View {
        PantrixSurface(border: theme.colors.border) {
            ScrollView {
                VStack(alignment: .leading, spacing: theme.spacing.sm) {
                    if let onBack {
                        PantrixButton(
                            String(localized: "Inbox"),
                            variant: .text,
                            tagKey: "back",
                            action: onBack
                        ) {
                            PantrixIcon(.arrowBack)
                        }
                    }
                    PantrixText(mail.subject, style: theme.typography.headline, tagKey: "message_subject")
                    PantrixText(mail.from, style: theme.typography.footnote, color: theme.colors.textSecondary)
                    PantrixText(mail.body)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(theme.spacing.lg)
            }
        }
    }
}

/// Stands in the second pane while there are two and no message has been opened yet.
private struct NothingOpened: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(border: theme.colors.border) {
            PantrixText(
                String(localized: "Pick a message to read"),
                color: theme.colors.textSecondary,
                textAlign: .center,
                tagKey: "nothing_opened"
            )
            .padding(theme.spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - Examples

/// An inbox and the message opened, side by side: the list 300 points, the message the rest. Press a message: the pane
/// beside it shows it.
///
/// Pick "Book" in the card's window selector: the fold is in the middle and the panes part exactly there. The list is
/// no longer 300 points but reaches the fold; the gap is the 20 point strip on each side of the fold. The faint strip
/// and the line over the example are where the fold is. In the other windows the list is 300 points and the layout's
/// gutter stands between them. In "Narrow" there is no room left for the message: the next example shows one pane
/// there.
private struct AdaptiveTwoPaneInboxSample: View {
    @State private var opened: String? = "1"
    @State private var top: String?

    var body: some View {
        PantrixTwoPane(firstSize: .fixed(300), tagKey: "inbox") {
            Inbox(opened: $opened, top: $top, tagKey: "inbox")
        } second: {
            if let mail = Mail.all.first(where: { $0.id == opened }) { Message(mail: mail) }
        }
        .frame(height: 420)
    }
}

/// The window says how many panes to show: `window.paneCount()`. Where there is room for two, the list and the message
/// stand side by side. Where there is not, one shows: the list first, the message once one is pressed, and the list
/// again with the "Inbox" button.
///
/// When the pane count changes, the list is made in another place and starts anew. Where it was scrolled to is not
/// lost: the example keeps the row at the list's top, not the list, and hands it to the list's
/// `scrollPosition(id:anchor:)`. Pick "Narrow" in the card's window selector, scroll the list, open a message, then
/// pick "Wide": the opened message and the list's place both stay.
///
/// "Narrow", "Medium" and "Cover" say one pane, "Short", "Wide" and "Book" two. The 951 points of "Book" are `expanded`
/// anyway; a narrower window held like a book takes two panes as well. In "Table" the fold lies across and does not
/// part panes side by side: the 669 point window is `medium` and shows one pane.
private struct AdaptiveTwoPaneCountSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @State private var opened: String?
    @State private var top: String?

    var body: some View {
        let panes = window.paneCount()
        let mail = Mail.all.first { $0.id == opened }
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            PantrixText(
                "paneCount(): \(panes)",
                style: theme.typography.footnote,
                color: theme.colors.textSecondary,
                tagKey: "pane_count"
            )
            Group {
                if panes >= 2 {
                    PantrixTwoPane(firstSize: .fixed(300), tagKey: "count") {
                        Inbox(opened: $opened, top: $top, tagKey: "count")
                    } second: {
                        if let mail { Message(mail: mail) } else { NothingOpened() }
                    }
                } else if let mail {
                    // In one pane an open message takes the list's place; the row at the list's top is kept while the
                    // list is gone.
                    Message(mail: mail) { opened = nil }
                } else {
                    Inbox(opened: $opened, top: $top, tagKey: "count")
                }
            }
            .frame(height: 420)
        }
    }
}

/// For a folding iPhone put on a table: what is looked at above, the controls below. `orientation: .stacked` puts the
/// first pane above; here the upper one takes 60% of the room.
///
/// Pick "Table" in the card's window selector: the window is 669 × 951 points and the fold lies across its middle. In
/// the tabletop posture the layout takes the window's whole height, `window.byPosture(flat: 360, tabletop:
/// window.size.height)`, and the panes part exactly at the fold: the video in the upper half, the controls in the
/// lower. In the other windows the layout is 360 points tall and is split by the share. In "Book" the fold is upright
/// and does not part panes one above the other: the share holds.
private struct AdaptiveTwoPaneTabletopSample: View {
    @Environment(\.pantrixWindow) private var window
    @State private var isPlaying = false
    @State private var second = 83
    private let length = 225

    var body: some View {
        PantrixTwoPane(orientation: .stacked, firstSize: .fraction(0.6), tagKey: "player") {
            Player(isPlaying: isPlaying, second: second, length: length)
        } second: {
            PlayerControls(isPlaying: $isPlaying) { second = min(max(second + $0, 0), length) }
        }
        .frame(height: window.byPosture(flat: 360, tabletop: window.size.height))
    }
}

/// Where the video plays: the sign of whether it plays in the middle, and under it how far it is.
private struct Player: View {
    @Environment(\.pantrixTheme) private var theme
    let isPlaying: Bool
    let second: Int
    let length: Int

    var body: some View {
        PantrixSurface(color: theme.colors.textPrimary, contentColor: theme.colors.background) {
            VStack(spacing: theme.spacing.sm) {
                PantrixIcon(isPlaying ? .pause : .play, size: 48)
                PantrixText("\(clock(second)) / \(clock(length))", tagKey: "video_time")
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    /// The minutes and the seconds: 01:23.
    private func clock(_ seconds: Int) -> String {
        Duration.seconds(seconds).formatted(.time(pattern: .minuteSecond(padMinuteToLength: 2)))
    }
}

/// The video's controls: back, play or pause, forward. `onSkip` is told how many seconds to go.
private struct PlayerControls: View {
    @Environment(\.pantrixTheme) private var theme
    @Binding var isPlaying: Bool
    let onSkip: (Int) -> Void

    var body: some View {
        PantrixSurface(border: theme.colors.border) {
            FlowRow(spacing: theme.spacing.sm) {
                PantrixButton(String(localized: "Back 10 s"), variant: .outline, tagKey: "rewind") { onSkip(-10) }
                PantrixButton(isPlaying ? String(localized: "Pause") : String(localized: "Play"), tagKey: "play") {
                    isPlaying.toggle()
                }
                PantrixButton(String(localized: "Forward 10 s"), variant: .outline, tagKey: "skip") { onSkip(10) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

/// The panes' size and orientation. With the selectors, change the first pane's share, the way the panes stand and the
/// reading direction: each pane writes its own size.
///
/// - **Share.** `.fraction(0.3)` gives the first pane 30% of the room left once the gap is taken out.
/// - **Fixed.** `.fixed(200)` gives the first pane 200 points; where the room is narrower, the first takes all of it.
/// - **One above the other.** With `.stacked` the share and the fixed size are of the height.
/// - **Right to left.** Side by side, the first pane goes to the right; one above the other, both stay where they are.
///   An app takes its reading direction from its language; here it was given to these two panes alone with
///   `.environment(\.layoutDirection, .rightToLeft)`.
private struct AdaptiveTwoPaneSizesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var size = PantrixPaneSize.fraction(0.5)
    @State private var orientation = PantrixTwoPaneOrientation.sideBySide
    @State private var direction = LayoutDirection.leftToRight

    var body: some View {
        VStack(spacing: theme.spacing.sm) {
            PantrixSegmentButton(
                options: [
                    PantrixSegmentOption(
                        value: .fraction(0.5),
                        label: String(localized: "Half and half"),
                        tagKey: "size_0"
                    ),
                    PantrixSegmentOption(value: .fraction(0.3), label: String(localized: "30%"), tagKey: "size_1"),
                    PantrixSegmentOption(value: .fixed(200), label: String(localized: "200 points"), tagKey: "size_2")
                ],
                selected: $size,
                tagKey: "size"
            )
            PantrixSegmentButton(
                options: [
                    PantrixSegmentOption(
                        value: .sideBySide,
                        label: String(localized: "Side by side"),
                        tagKey: "side_by_side"
                    ),
                    PantrixSegmentOption(
                        value: .stacked,
                        label: String(localized: "One above the other"),
                        tagKey: "stacked"
                    )
                ],
                selected: $orientation,
                tagKey: "orientation"
            )
            PantrixSegmentButton(
                options: [
                    PantrixSegmentOption(value: .leftToRight, label: String(localized: "Left to right"), tagKey: "ltr"),
                    PantrixSegmentOption(value: .rightToLeft, label: String(localized: "Right to left"), tagKey: "rtl")
                ],
                selected: $direction,
                tagKey: "direction"
            )
        }
        PantrixTwoPane(orientation: orientation, firstSize: size, tagKey: "sizes") {
            MeasuredPane(name: String(localized: "First"), color: theme.colors.primary.container)
        } second: {
            MeasuredPane(name: String(localized: "Second"), color: theme.colors.surface)
        }
        .frame(height: 240)
        .environment(\.layoutDirection, direction)
    }
}

/// A pane that writes its own size.
private struct MeasuredPane: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var size = CGSize.zero
    let name: String
    let color: Color

    var body: some View {
        let (width, height) = (Int(size.width.rounded()), Int(size.height.rounded()))
        PantrixSurface(color: color, border: theme.colors.border) {
            VStack(spacing: 0) {
                PantrixText(name, style: theme.typography.callout)
                PantrixText(
                    String(localized: "\(width) × \(height) points"),
                    style: theme.typography.footnote,
                    textAlign: .center
                )
            }
            // The sizes are written left to right: in a right-to-left line the width and the height would read swapped.
            .environment(\.layoutDirection, .leftToRight)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .onGeometryChange(for: CGSize.self, of: \.size) { size = $0 }
    }
}

/// The text above, the tree below, and a handle between them. Drag the handle, or with Full Keyboard Access come to it
/// with Tab and press the up and down arrows: the pane above grows taller or shorter, and each pane writes its own
/// size. Home and End take the pane above to its shortest and its tallest; no pane is made shorter than 120 points.
///
/// The handle comes with the binding, `firstSize: $size`. A share is written there as a share, and only then do the
/// panes move: the size is the app's to keep. VoiceOver reads the handle by the name "Pane size" with the share of the
/// room the pane above has; a swipe up or down on it changes the share. Where a fold divides the room there is no
/// handle: the fold places the panes.
///
/// Here the bar is in colours of its own, by `PantrixPaneHandleColors`: the strong border's at rest, the primary colour
/// under the pointer and in a drag. A colour left out, as the focused one, is the theme's.
private struct AdaptiveTwoPaneHandleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var size = PantrixPaneSize.fraction(0.5)

    var body: some View {
        PantrixTwoPane(
            orientation: .stacked,
            firstSize: $size,
            handleColors: PantrixPaneHandleColors(
                bar: theme.colors.borderStrong,
                hoveredBar: theme.colors.primary.color
            ),
            tagKey: "split"
        ) {
            MeasuredPane(name: String(localized: "Text"), color: theme.colors.primary.container)
        } second: {
            MeasuredPane(name: String(localized: "Tree"), color: theme.colors.surface)
        }
        .frame(height: 360)
    }
}

/// To write a layout of your own that goes by the fold: `PantrixFoldsReader` gives its content the folds that run
/// through it, in points and measured from the content's own corner. As the content moves, the window changes and the
/// iPhone is folded, it is told again. A fold that does not run through the content is not among them.
///
/// The toolbar here lines its buttons up in the middle. Where an upright fold crosses it, half of the buttons go before
/// the fold and half after it: no button falls on the fold. Pick "Book" in the card's window selector: the buttons part
/// on both sides of the fold, and the line below says where the strip to keep clear is in the bar.
private struct AdaptiveTwoPaneFoldsInNodeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.layoutDirection) private var direction

    var body: some View {
        PantrixFoldsReader { folds in
            let fold = folds.first { $0.isSeparating && $0.orientation == .vertical }
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                FoldAwareToolbar(strip: fold?.clearance, direction: direction, spacing: theme.spacing.sm) {
                    PantrixButton(String(localized: "Cut"), variant: .soft, tagKey: "tool_0") {}
                    PantrixButton(String(localized: "Copy"), variant: .soft, tagKey: "tool_1") {}
                    PantrixButton(String(localized: "Paste"), variant: .soft, tagKey: "tool_2") {}
                    PantrixButton(String(localized: "Delete"), variant: .soft, tagKey: "tool_3") {}
                }
                PantrixText(
                    words(for: fold),
                    style: theme.typography.footnote,
                    color: theme.colors.textSecondary,
                    tagKey: "fold_in_node"
                )
            }
        }
    }

    private func words(for fold: PantrixWindowFold?) -> String {
        guard let fold else { return String(localized: "No fold crosses this bar") }
        let (start, end) = (Int(fold.clearance.minX.rounded()), Int(fold.clearance.maxX.rounded()))
        let way = "\(fold.orientation)"
        return String(localized: "The fold is at \(start)–\(end) points of the bar, \(way)")
    }
}

/// Lines a toolbar's buttons up in the middle. Where a fold runs through it, half of them stand before the strip to
/// keep clear, against it, and half after it.
private struct FoldAwareToolbar: Layout {
    /// The strip, measured from the toolbar's corner, or nil where no fold runs through it.
    let strip: CGRect?
    let direction: LayoutDirection
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        return CGSize(width: proposal.width ?? length(of: sizes[...]), height: sizes.map(\.height).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let half = sizes.count / 2
        // No fold: all of them in the middle.
        var start = (bounds.width - length(of: sizes[...])) / 2
        var afterFold: CGFloat?
        if let strip {
            // The fold stays where it is on the screen, and a layout is written from the side where reading starts.
            let isRightToLeft = direction == .rightToLeft
            start = (isRightToLeft ? bounds.width - strip.maxX : strip.minX) - spacing - length(of: sizes[..<half])
            afterFold = (isRightToLeft ? bounds.width - strip.minX : strip.maxX) + spacing
        }
        for (index, subview) in subviews.enumerated() {
            if index == half, let afterFold { start = afterFold }
            subview.place(
                at: CGPoint(x: bounds.minX + start, y: bounds.midY),
                anchor: .leading,
                proposal: ProposedViewSize(sizes[index])
            )
            start += sizes[index].width + spacing
        }
    }

    /// How long a row of buttons is, with the room between them.
    private func length(of row: ArraySlice<CGSize>) -> CGFloat {
        row.map(\.width).reduce(0, +) + spacing * CGFloat(max(row.count - 1, 0))
    }
}

/// A window that folds, in a preview or a test: `PantrixWindowFrame` makes a box a window of its own. What it holds
/// reads the window it is given with `@Environment(\.pantrixWindow)` and measures the fold from the box's corner. Here
/// a window of 280 × 160 points was made, with a fold held half open like a book in its middle: the two panes in it
/// part exactly at the fold, and the narrow window says two panes in the book posture.
///
/// Where the fold is, is in points. The `bounds` of a `PantrixWindowFold` are the fold itself: here a line with no
/// thickness. `clearance` is the strip that what is touched keeps clear of; it is `bounds` unless given. In this window
/// the strip is 12 points on each side.
private struct AdaptiveTwoPaneWindowFrameSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let window = bookWindow(CGSize(width: 280, height: 160), margin: 12)
        PantrixWindowFrame(window) {
            PantrixTwoPane(tagKey: "framed") {
                MeasuredPane(name: String(localized: "Left page"), color: theme.colors.surface)
            } second: {
                MeasuredPane(name: String(localized: "Right page"), color: theme.colors.surface)
            }
        }
        .frame(width: window.size.width, height: window.size.height)
        .border(theme.colors.border)
        PantrixText(
            words(for: window),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary,
            tagKey: "framed_window"
        )
    }

    private func words(for window: PantrixWindow) -> String {
        let (width, panes) = ("\(window.widthClass)", window.paneCount())
        let isBook = window.posture.isBook ? String(localized: "yes") : String(localized: "no")
        return String(localized: "\(width) width · paneCount(): \(panes) · isBook: \(isBook)")
    }
}

/// A window with an upright fold in its middle, half open like a book. The fold is a line; a strip as wide as `margin`
/// on each side of it is kept clear of what is touched.
private func bookWindow(_ size: CGSize, margin: CGFloat) -> PantrixWindow {
    let line = CGRect(x: size.width / 2, y: 0, width: 0, height: size.height)
    let fold = PantrixWindowFold(
        bounds: line,
        orientation: .vertical,
        isHalfOpened: true,
        isSeparating: true,
        isOccluding: false,
        clearance: line.insetBy(dx: -margin, dy: 0)
    )
    return PantrixWindow(size: size, posture: PantrixWindowPosture(folds: [fold]))
}
