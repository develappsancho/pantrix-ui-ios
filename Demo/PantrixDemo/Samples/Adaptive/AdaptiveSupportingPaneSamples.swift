import Foundation
import PantrixCharts
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A screen's main content and a pane that supports it: a document and its comments, a chart and its filters, a map and
/// its results. Side by side where there is room; where there is not, the supporting pane opens in a sheet over the
/// main content, or in its place.
///
/// `PantrixSupportingPaneScaffold` looks at its own room, not at the window. From the style's `besideFrom` on,
/// `.expanded` unless told, and where the main content does not fall below the style's `minMainWidth`, the supporting
/// pane stands at the style's `side`, the end unless told, 360 points wide; the main content takes the rest. In a
/// narrower room the supporting pane is closed, and `show()` opens it.
///
/// What is shown is kept by a `PantrixSupportingPaneState`, which the screen holds in `@State`: it stays as a device is
/// turned and as a window changes its size. `show()` and `hide()` open and close the pane for the room it is in.
///
/// - **Beside.** In a wide room the supporting pane is open from the start; `hide()` puts it away and the main content
///   takes the whole room. Back is the app's: the scaffold leaves it alone.
/// - **A sheet in a narrow room.** `presentation` is `.sheet` by default: the supporting pane opens in a sheet in the
///   scaffold's own room, over the main content. In a `compact` room, an iPhone held upright, it comes from the bottom
///   and closes when dragged down; in a wider room it comes from the side, and closes when dragged towards it. Its
///   title is `supportingTitle`, with a close button beside it; a press on the scrim, a swipe from the scaffold's
///   leading edge, Escape and VoiceOver's escape gesture close it too.
/// - **In the main content's place in a narrow room.** `.pane` brings the supporting pane into the main content's
///   place, sliding in from the trailing edge. A swipe from its leading edge, which the pane follows, Escape and
///   VoiceOver's escape gesture bring the main content back.
/// - **The keyboard goes along.** A field of the main content that is typed into lets go of the keyboard as the pane
///   comes over it, and has it back as the pane goes.
/// - **As the room changes.** A narrower window does not open the sheet by itself, nor cover the main content. A
///   supporting pane open over the main content stays beside it as the window grows wider.
/// - **What the panes are told.** Each pane is given a `PantrixSupportingPaneScope`: `supportingPlace` says where the
///   supporting pane is (`.beside`, `.sheet`, `.inPlaceOfMain`), `isSupportingShown` whether it is in view. Beside, the
///   pane draws its own title and hide button; in the sheet the title is the scaffold's.
/// - **Resizable.** `resizable: true` puts a handle between panes that stand side by side: it is dragged, moved with
///   the arrow keys while it has the keyboard's focus, and VoiceOver can change its value. The width stays in the
///   state's `supportingWidth`.
/// - **A folding iPhone.** Held like a book, the two panes meet at the fold at any width; laid on a table, the main
///   content is above the fold and the supporting pane below it.
/// - **Each pane a window.** What stands in the main content, or in a supporting pane wherever that is, reads that
///   pane's size as its window: `\.pantrixWindow` in the environment.
/// - **State is kept.** The main content stays the same view as the room changes: a scroll and a text typed in it are
///   not lost. The supporting pane is made anew as it opens, and as it goes from beside the main content into the
///   sheet: a comment being written and a chosen filter are kept with the screen, and handed to the pane.
/// - **At the start.** `side: .start` in the style puts the supporting pane before the main content: as a chat's
///   conversations. Its side sheet comes from that side too.
/// - **Reading direction.** In a right-to-left layout a supporting pane at the end is on the left, and one at the start
///   on the right.
enum AdaptiveSupportingPaneSamples: DemoSamples {
    static let api = [
        "PantrixSupportingPaneScaffold", "PantrixSupportingPaneState", "PantrixSupportingPaneScope",
        "PantrixSupportingPanePlace", "PantrixSupportingPanePresentation", "PantrixSupportingPaneScaffoldStyle",
        "PantrixSupportingPaneSide"
    ]

    static let examples = [
        DemoExample("A document and its comments", windowed: true) { AdaptiveSupportingPaneDocumentSample() },
        DemoExample("A chart and its filters: the width is dragged", windowed: true) {
            AdaptiveSupportingPaneChartSample()
        },
        DemoExample("A map and its results: in the map's place in a narrow room", windowed: true) {
            AdaptiveSupportingPaneMapSample()
        },
        DemoExample("Hiding and showing it beside", windowed: true) { AdaptiveSupportingPaneToggleSample() },
        DemoExample("On a folding iPhone: split at the fold", windowed: true, folds: true) {
            AdaptiveSupportingPaneFoldSample()
        },
        DemoExample("Conversations at the start", windowed: true) { AdaptiveSupportingPaneAtStartSample() }
    ]
}

/// A report and its comments. In a wide room the comments stand beside the report; "Hide comments" above it puts them
/// away, and the report takes the whole room.
///
/// Pick "Narrow" in the card's window selector and press "Comments": the comments come in a sheet from the bottom. Drag
/// it down, press the scrim or press the close button: it closes. In "Medium" the sheet comes from the trailing edge.
///
/// Write something in the comment field and go from "Narrow" to "Wide": what you wrote stays. The supporting pane is
/// made anew as it leaves the sheet, so the text is kept by the example, in `draft`, and the pane is given a binding to
/// it. Beside the report the pane draws its own title and hide button (`supportingPlace == .beside`); in the sheet the
/// title and the close button are the scaffold's.
private struct AdaptiveSupportingPaneDocumentSample: View {
    @State private var comments = PantrixSupportingPaneState()
    @State private var draft = ""

    var body: some View {
        PantrixSupportingPaneScaffold(
            state: comments,
            mainTitle: String(localized: "Quarterly report"),
            supportingTitle: String(localized: "Comments"),
            tagKey: "document"
        ) { scaffold in
            DocumentPane(areCommentsShown: scaffold.isSupportingShown) {
                if scaffold.isSupportingShown { comments.hide() } else { comments.show() }
            }
        } supporting: { scaffold in
            // Beside, the pane draws its own title; in the sheet the title and the close button are the scaffold's.
            CommentsPane(draft: $draft, onHide: scaffold.supportingPlace == .beside ? { comments.hide() } : nil)
        }
        .frame(height: 460)
    }
}

/// A chart and its filters. The filters' values are kept in the example (`channels`, `isStacked`): both panes read
/// them, and the chart draws itself again as a filter changes.
///
/// `resizable: true`: in a wide room drag the handle between the panes; with a keyboard and Full Keyboard Access come
/// to it with Tab and move it with the arrow keys, of which the left one widens the filters. The width stays in
/// `supportingWidth`, and is where it was after going from "Wide" to "Narrow" and back. The style here,
/// `PantrixSupportingPaneScaffoldStyle(minSupportingWidth: 240)`, keeps the handle from making the filters narrower
/// than 240 points.
private struct AdaptiveSupportingPaneChartSample: View {
    @State private var filters = PantrixSupportingPaneState()
    @State private var channels = Set(SalesChannel.allCases)
    @State private var isStacked = false

    var body: some View {
        PantrixSupportingPaneScaffold(
            state: filters,
            mainTitle: String(localized: "Sales"),
            supportingTitle: String(localized: "Filters"),
            resizable: true,
            style: PantrixSupportingPaneScaffoldStyle(minSupportingWidth: 240),
            tagKey: "sales"
        ) { scaffold in
            ChartPane(channels: channels, isStacked: isStacked, areFiltersShown: scaffold.isSupportingShown) {
                if scaffold.isSupportingShown { filters.hide() } else { filters.show() }
            }
        } supporting: { scaffold in
            FiltersPane(
                channels: $channels,
                isStacked: $isStacked,
                onHide: scaffold.supportingPlace == .beside ? { filters.hide() } : nil
            )
        }
        .frame(height: 460)
    }
}

/// A map and its results, with `presentation: .pane`: in a narrow room the results open in the map's place, not in a
/// sheet. The back button at their top, a swipe from their leading edge and VoiceOver's escape gesture bring the map
/// back; the back button stands only then (`supportingPlace == .inPlaceOfMain`).
///
/// Press a result: its mark on the map grows. The choice is kept in the example, and both panes read it.
private struct AdaptiveSupportingPaneMapSample: View {
    @State private var results = PantrixSupportingPaneState()
    @State private var chosen: String?

    var body: some View {
        PantrixSupportingPaneScaffold(
            state: results,
            mainTitle: String(localized: "Map"),
            supportingTitle: String(localized: "Results"),
            presentation: .pane,
            tagKey: "places"
        ) { scaffold in
            // Beside, the results are in view already: the button stands only in a narrow room.
            MapPane(chosen: chosen, onResults: scaffold.supportingPlace == .beside ? nil : { results.show() })
        } supporting: { scaffold in
            ResultsPane(
                chosen: $chosen,
                onBack: scaffold.supportingPlace == .inPlaceOfMain ? { results.hide() } : nil
            )
        }
        .frame(height: 460)
    }
}

/// The state's two halves: `isShownBeside` keeps what a wide room shows, `isOpenOver` what a narrow room shows;
/// `isShown` reads the one of the room as it is. They are apart: a narrower window does not open the sheet by itself.
///
/// In "Wide" press "Hide", then go to "Narrow" and press "Show": the sheet opens. Go back to "Wide": the supporting
/// pane stands beside, and `isShownBeside` is "yes" again. `PantrixSupportingPaneState(initiallyShownBeside: false)`
/// starts it closed in a wide room too.
private struct AdaptiveSupportingPaneToggleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var notes = PantrixSupportingPaneState()

    var body: some View {
        PantrixSupportingPaneScaffold(
            state: notes,
            supportingTitle: String(localized: "Notes"),
            tagKey: "notes"
        ) { scaffold in
            PaneSurface {
                VStack(alignment: .leading, spacing: theme.spacing.sm) {
                    StateLines(scaffold: scaffold)
                    HStack(spacing: theme.spacing.sm) {
                        PantrixButton(String(localized: "Show"), tagKey: "notes_show") { notes.show() }
                        PantrixButton(String(localized: "Hide"), variant: .outline, tagKey: "notes_hide") {
                            notes.hide()
                        }
                    }
                }
                .padding(theme.spacing.md)
            }
        } supporting: { _ in
            PaneSurface {
                PantrixText(String(localized: "Notes"), style: theme.typography.headline, tagKey: "notes_title")
                    .padding(theme.spacing.md)
            }
        }
        .frame(height: 460)
    }
}

/// On a folding iPhone the two panes are split at the fold. Each pane writes the size and the class of the window it
/// reads, which are its own.
///
/// Pick "Book": the window is 951 points wide with an upright fold; the main content and the supporting pane are on
/// each side of it, and the gap between them is the strip of 20 points on each side of the fold. Pick "Table": the fold
/// lies across, the main content above it and the supporting pane below. A window of 669 points would show one pane on
/// a flat screen; on a folding iPhone laid on a table it shows two.
///
/// The scaffold looks for the fold in its own room. In "Table" the fold is in the middle of the window, which is 951
/// points tall: there the example is as tall as the window, so that the fold crosses it. On a screen the scaffold takes
/// the whole window anyway, and no height is written.
private struct AdaptiveSupportingPaneFoldSample: View {
    @Environment(\.pantrixWindow) private var window
    @State private var player = PantrixSupportingPaneState()

    var body: some View {
        PantrixSupportingPaneScaffold(
            state: player,
            mainTitle: String(localized: "Video"),
            supportingTitle: String(localized: "Controls"),
            tagKey: "player"
        ) { _ in
            MeasuredPane(name: String(localized: "Main content"), tagKey: "player_main_size")
        } supporting: { _ in
            MeasuredPane(name: String(localized: "Supporting pane"), tagKey: "player_supporting_size")
        }
        // On a table the fold is in the middle of the window: the example is as tall as the window.
        .frame(height: window.posture.isTabletop ? window.size.height : 460)
    }
}

/// A supporting pane at the start: as a chat's conversations, the list of what the main content shows stands before it
/// (`side: .start`). `besideFrom: .medium` keeps it beside in a `medium` window too, an iPad held upright: pick
/// "Medium". In "Narrow" the conversations open in a sheet from the bottom.
private struct AdaptiveSupportingPaneAtStartSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var conversations = PantrixSupportingPaneState()

    var body: some View {
        PantrixSupportingPaneScaffold(
            state: conversations,
            supportingTitle: String(localized: "Conversations"),
            style: PantrixSupportingPaneScaffoldStyle(supportingWidth: 240, side: .start, besideFrom: .medium),
            tagKey: "chats"
        ) { scaffold in
            PaneSurface {
                VStack(alignment: .leading, spacing: theme.spacing.sm) {
                    StateLines(scaffold: scaffold)
                    if scaffold.supportingPlace != .beside {
                        PantrixButton(String(localized: "Conversations"), tagKey: "chats_show") {
                            conversations.show()
                        }
                    }
                }
                .padding(theme.spacing.md)
            }
        } supporting: { _ in
            PaneSurface {
                VStack(alignment: .leading, spacing: theme.spacing.sm) {
                    PantrixText(String(localized: "This week's crash"), style: theme.typography.callout)
                    PantrixText(String(localized: "Payment requests"), style: theme.typography.callout)
                    PantrixText(String(localized: "Release 2.3.0"), style: theme.typography.callout)
                }
                .padding(theme.spacing.md)
            }
        }
        .frame(height: 460)
    }
}

/// The report itself: in its bar a button that opens and closes the comments.
private struct DocumentPane: View {
    @Environment(\.pantrixTheme) private var theme
    let areCommentsShown: Bool
    let onComments: () -> Void

    private var paragraphs: [String] {
        [
            String(
                localized: """
                    Sales rose twelve per cent in the third quarter over the one before. Most of the rise came from \
                    the internet.
                    """
            ),
            String(localized: "Sales in the stores stood still; two new stores open in October instead."),
            String(
                localized: """
                    New contracts came into force in the partner channel. Their effect shows in the fourth quarter.
                    """
            ),
            String(
                localized: """
                    The aim for next quarter is to grow five per cent in the stores while keeping internet sales.
                    """
            )
        ]
    }

    var body: some View {
        PaneSurface {
            VStack(alignment: .leading, spacing: 0) {
                PantrixTopBar(
                    String(localized: "Quarterly report"),
                    tagKey: "document",
                    actions: {
                        PantrixButton(
                            areCommentsShown ? String(localized: "Hide comments") : String(localized: "Comments"),
                            variant: .text,
                            tagKey: "document_comments",
                            action: onComments
                        )
                    }
                )
                ScrollView {
                    VStack(alignment: .leading, spacing: theme.spacing.md) {
                        ForEach(paragraphs, id: \.self) { PantrixText($0, style: theme.typography.body) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(theme.spacing.md)
                }
            }
        }
    }
}

/// The comments, and the field of a new one. Given `onHide`, a title and a hide button stand at its top.
private struct CommentsPane: View {
    @Environment(\.pantrixTheme) private var theme
    @Binding var draft: String
    let onHide: (() -> Void)?

    var body: some View {
        PaneSurface {
            VStack(alignment: .leading, spacing: 0) {
                if let onHide {
                    HideBar(
                        title: String(localized: "Comments"),
                        hideLabel: String(localized: "Hide comments"),
                        tagKey: "comments",
                        onHide: onHide
                    )
                }
                ScrollView {
                    VStack(alignment: .leading, spacing: theme.spacing.md) {
                        ForEach(DemoComment.all, id: \.author) { comment in
                            HStack(alignment: .top, spacing: theme.spacing.sm) {
                                PantrixAvatar(accessibilityLabel: nil, initials: comment.initials)
                                VStack(alignment: .leading, spacing: theme.spacing.xs) {
                                    PantrixText(comment.author, style: theme.typography.callout)
                                    PantrixText(comment.text, style: theme.typography.footnote)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(theme.spacing.md)
                }
                PantrixDivider()
                PantrixTextField(text: $draft, label: String(localized: "Write a comment"), tagKey: "comments_draft")
                    .padding(theme.spacing.md)
            }
        }
    }
}

/// The chart of the sales: only the chosen channels, side by side or on one another.
private struct ChartPane: View {
    @Environment(\.pantrixTheme) private var theme
    let channels: Set<SalesChannel>
    let isStacked: Bool
    let areFiltersShown: Bool
    let onFilters: () -> Void

    var body: some View {
        PaneSurface {
            VStack(alignment: .leading, spacing: 0) {
                PantrixTopBar(
                    String(localized: "Sales"),
                    tagKey: "sales",
                    actions: {
                        PantrixButton(
                            areFiltersShown ? String(localized: "Hide filters") : String(localized: "Filters"),
                            variant: .text,
                            tagKey: "sales_filters",
                            action: onFilters
                        )
                    }
                )
                PantrixBarChart(
                    data: MonthSales.quarter,
                    x: { $0.month },
                    values: SalesChannel.allCases.filter(channels.contains).map { channel in
                        PantrixChartValue(channel.rawValue, channel.name) { $0.sales[channel] }
                    },
                    stacking: isStacked ? .normal : nil,
                    accessibilityLabel: String(localized: "Sales of the chosen channels by month"),
                    tagKey: "sales_chart"
                )
                .padding(theme.spacing.md)
                .frame(maxHeight: .infinity)
            }
        }
    }
}

/// The chart's filters: the channels, and whether their bars stand on one another.
private struct FiltersPane: View {
    @Environment(\.pantrixTheme) private var theme
    @Binding var channels: Set<SalesChannel>
    @Binding var isStacked: Bool
    let onHide: (() -> Void)?

    var body: some View {
        PaneSurface {
            VStack(alignment: .leading, spacing: 0) {
                if let onHide {
                    HideBar(
                        title: String(localized: "Filters"),
                        hideLabel: String(localized: "Hide filters"),
                        tagKey: "filters",
                        onHide: onHide
                    )
                }
                ScrollView {
                    VStack(alignment: .leading, spacing: theme.spacing.sm) {
                        PantrixText(String(localized: "Channels"), style: theme.typography.callout)
                        ForEach(SalesChannel.allCases, id: \.self) { channel in
                            PantrixCheckbox(
                                checked: isChosen(channel),
                                label: channel.name,
                                tagKey: "filter_\(channel.rawValue)"
                            )
                        }
                        PantrixDivider()
                        PantrixSwitchButton(
                            checked: $isStacked,
                            label: String(localized: "Show stacked"),
                            tagKey: "filter_stacked"
                        )
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(theme.spacing.md)
                }
            }
        }
    }

    private func isChosen(_ channel: SalesChannel) -> Binding<Bool> {
        Binding {
            channels.contains(channel)
        } set: { isOn in
            if isOn { channels.insert(channel) } else { channels.remove(channel) }
        }
    }
}

/// A grid drawn in a map's place, and the marks of the places on it: the chosen place's mark is larger. The marks are
/// not read: the results name the same places.
private struct MapPane: View {
    @Environment(\.pantrixTheme) private var theme
    let chosen: String?
    let onResults: (() -> Void)?

    var body: some View {
        PaneSurface {
            VStack(alignment: .leading, spacing: 0) {
                bar
                Canvas { context, size in
                    let grid = Path { path in
                        for x in stride(from: 0, to: size.width, by: 48) {
                            path.move(to: CGPoint(x: x, y: 0))
                            path.addLine(to: CGPoint(x: x, y: size.height))
                        }
                        for y in stride(from: 0, to: size.height, by: 48) {
                            path.move(to: CGPoint(x: 0, y: y))
                            path.addLine(to: CGPoint(x: size.width, y: y))
                        }
                    }
                    context.stroke(grid, with: .color(theme.colors.border))
                    for place in DemoPlace.all {
                        let isChosen = place.key == chosen
                        let radius: CGFloat = isChosen ? 12 : 7
                        let mark = CGRect(
                            x: place.x * size.width - radius,
                            y: place.y * size.height - radius,
                            width: 2 * radius,
                            height: 2 * radius
                        )
                        let ink = isChosen ? theme.colors.primary.color : theme.colors.textSecondary
                        context.fill(Path(ellipseIn: mark), with: .color(ink))
                    }
                }
                .background(theme.colors.neutral.container)
                .accessibilityHidden(true)
            }
        }
    }

    @ViewBuilder
    private var bar: some View {
        let title = String(localized: "Map")
        if let onResults {
            PantrixTopBar(
                title,
                tagKey: "places_map",
                actions: {
                    PantrixButton(
                        String(localized: "Results"),
                        variant: .text,
                        tagKey: "places_results",
                        action: onResults
                    )
                }
            )
        } else {
            PantrixTopBar(title, tagKey: "places_map")
        }
    }
}

/// The list of the places. Given `onBack`, a back button at its top goes back to the map.
private struct ResultsPane: View {
    @Binding var chosen: String?
    let onBack: (() -> Void)?

    var body: some View {
        PaneSurface {
            VStack(alignment: .leading, spacing: 0) {
                if let onBack {
                    PantrixTopBar(String(localized: "Results"), tagKey: "places_list") {
                        PantrixBackButton(tagKey: "places_back", action: onBack)
                    }
                } else {
                    PantrixTopBar(String(localized: "Results"), tagKey: "places_list")
                }
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(DemoPlace.all, id: \.key) { place in
                            PantrixListItem(
                                place.name,
                                supportingText: place.kind,
                                selected: place.key == chosen,
                                divider: .full,
                                tagKey: "place_\(place.key)"
                            ) {
                                chosen = place.key
                            }
                        }
                    }
                }
            }
        }
    }
}

/// What the state and the scaffold say, a line each.
private struct StateLines: View {
    @Environment(\.pantrixTheme) private var theme
    let scaffold: PantrixSupportingPaneScope

    var body: some View {
        let state = scaffold.state
        line("supportingPlace: \(scaffold.supportingPlace)")
        line("isShown: \(yesNo(state.isShown))")
        line("isShownBeside: \(yesNo(state.isShownBeside))")
        line("isOpenOver: \(yesNo(state.isOpenOver))")
    }

    private func line(_ text: String) -> some View {
        PantrixText(text, style: theme.typography.footnote, color: theme.colors.textSecondary)
    }

    private func yesNo(_ value: Bool) -> String {
        value ? String(localized: "yes") : String(localized: "no")
    }
}

/// The top of a supporting pane that stands beside: its name and a button that hides it.
private struct HideBar: View {
    let title: String
    let hideLabel: String
    let tagKey: String
    let onHide: () -> Void

    var body: some View {
        PantrixTopBar(
            title,
            tagKey: tagKey,
            actions: {
                PantrixIconButton(.close, accessibilityLabel: hideLabel, tagKey: "\(tagKey)_hide", action: onHide)
            }
        )
    }
}

/// A pane with its name in its middle, and the size and the class of the window it reads: the pane's own.
private struct MeasuredPane: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    let name: String
    let tagKey: String

    var body: some View {
        let (width, height) = (Int(window.size.width.rounded()), Int(window.size.height.rounded()))
        let widthClass = "\(window.widthClass)"
        PaneSurface {
            PantrixText(
                String(localized: "\(name): \(width) × \(height) points · \(widthClass)"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary,
                textAlign: .center,
                tagKey: tagKey
            )
            .padding(theme.spacing.md)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

/// A pane's ground: a surface with a border, as large as the pane.
private struct PaneSurface<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    @ViewBuilder let content: Content

    var body: some View {
        PantrixSurface(border: theme.colors.border) {
            content.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}

/// A comment.
private struct DemoComment {
    let author: String
    let initials: String
    let text: String

    static var all: [DemoComment] {
        [
            DemoComment(
                author: "Ayşe Yılmaz",
                initials: "AY",
                text: String(localized: "Can we show where the internet sales came from on their own?")
            ),
            DemoComment(
                author: "Mert Kaya",
                initials: "MK",
                text: String(localized: "Are the dates of the store openings settled?")
            ),
            DemoComment(
                author: "Elif Demir",
                initials: "ED",
                text: String(localized: "A summary of the partner contracts is attached.")
            )
        ]
    }
}

/// A sales channel. Its key is the same in every language, and its name is not.
private enum SalesChannel: String, CaseIterable {
    case online, stores, partners

    var name: String {
        switch self {
        case .online: String(localized: "Internet")
        case .stores: String(localized: "Stores")
        case .partners: String(localized: "Partners")
        }
    }
}

/// A month's sales by channel.
private struct MonthSales {
    let month: String
    let sales: [SalesChannel: Double]

    /// The three months of a quarter.
    static var quarter: [MonthSales] {
        [
            MonthSales(month: String(localized: "Jul"), sales: [.online: 42, .stores: 30, .partners: 12]),
            MonthSales(month: String(localized: "Aug"), sales: [.online: 48, .stores: 29, .partners: 14]),
            MonthSales(month: String(localized: "Sep"), sales: [.online: 55, .stores: 31, .partners: 18])
        ]
    }
}

/// A place on the map: its name, its kind, and where on the map it is, as shares of it.
private struct DemoPlace {
    let key: String
    let name: String
    let kind: String
    let x: CGFloat
    let y: CGFloat

    static var all: [DemoPlace] {
        [
            DemoPlace(key: "0", name: "Moda Sahili", kind: String(localized: "Park"), x: 0.22, y: 0.64),
            DemoPlace(key: "1", name: "Kadıköy Çarşısı", kind: String(localized: "Market"), x: 0.48, y: 0.38),
            DemoPlace(key: "2", name: "Haydarpaşa", kind: String(localized: "Station"), x: 0.36, y: 0.18),
            DemoPlace(key: "3", name: "Yeldeğirmeni", kind: String(localized: "Neighbourhood"), x: 0.7, y: 0.52),
            DemoPlace(key: "4", name: "Fenerbahçe Parkı", kind: String(localized: "Park"), x: 0.82, y: 0.82)
        ]
    }
}
