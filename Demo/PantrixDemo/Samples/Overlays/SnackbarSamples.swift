import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A short message about something the app has just done: "Conversation archived", "Changes saved". It has at most one
/// action, never takes the focus and never blocks the app.
///
/// A snackbar is not drawn, it is asked for: `PantrixSnackbarState.show` puts it in the queue, and a
/// `PantrixSnackbarHost` puts it on the screen when its turn comes. There is usually a single host, at the root of the
/// app; a `PantrixScaffold` that is given the queue sets the host up itself, and gives the queue to every screen inside
/// it as `pantrixSnackbars` in the environment.
///
/// - **In turn, one at a time.** One snackbar is on the screen at a time; the others wait in the order they were asked
///   for. `show` is an `async` function: once the snackbar has left, it returns how it left.
/// - **One action.** `actionLabel` gives the snackbar a single action: "Undo". The result is `.actionPerformed` if the
///   action was pressed, and `.dismissed` if not.
/// - **Duration.** A snackbar without an action leaves after four seconds (`.short`); `.long` is ten. One with an
///   action stays until the action is taken or it is closed (`.untilDismissed`), and has a close button. The time waits
///   while a finger or a pointer is on the snackbar, and then starts again.
/// - **Six tones.** `tone` picks the colour, the icon and the way it is announced together. The four semantic tones
///   (`.info`, `.success`, `.warning`, `.danger`) have an icon; `.primary` and the default, `.neutral`, have none.
/// - **Ways to leave.** Its time runs out, its action or its close button is pressed, it is swiped sideways,
///   VoiceOver's escape gesture is made on it, or the app dismisses it (`PantrixSnackbarData.dismiss`).
/// - **Placement.** It appears along the top edge, in the middle; `PantrixSnackbarStyle(placement:)` puts it along the
///   bottom edge or in one of the bottom corners instead. It stays inside the window's safe area.
/// - **The colour is the host's.** `PantrixSnackbarColors` is given to the host, not to the snackbar, and paints every
///   snackbar of that host; the icon and the way it is announced still come from the tone.
/// - **VoiceOver.** A snackbar is announced without interrupting what is being read; only the `.danger` tone
///   interrupts.
/// - **Under a dialog and a sheet.** A snackbar belongs to the app: a dialog or a sheet opened over the host covers it.
enum SnackbarSamples: DemoSamples {
    static let api = [
        "PantrixSnackbarHost", "PantrixSnackbarState", "EnvironmentValues.pantrixSnackbars", "PantrixSnackbarData",
        "PantrixSnackbarTone", "PantrixSnackbarDuration", "PantrixSnackbarResult", "PantrixSnackbarPlacement",
        "PantrixSnackbarStyle", "PantrixSnackbarColors"
    ]

    static let examples = [
        DemoExample("A message") { SnackbarMessageSample() },
        DemoExample("Tones") { SnackbarTonesSample() },
        DemoExample("An action and its result") { SnackbarUndoSample() },
        DemoExample("Duration and close button") { SnackbarDurationsSample() },
        DemoExample("Snackbars that come in turn") { SnackbarQueueSample() },
        DemoExample("A snackbar the app dismisses") { SnackbarDismissedByTheAppSample() },
        DemoExample("A colour given to the host") { SnackbarOwnColorsSample() },
        DemoExample("A host of its own: placement, style and colour") { SnackbarOwnHostSample() }
    ]
}

/// The least there is to write: a message. The queue does not come here as a parameter; the scaffold gives it to every
/// screen inside it, and a screen reads it from the environment (`pantrixSnackbars`). `show` is an `async` function, so
/// it is called in a `Task`. A snackbar without an action leaves by itself after four seconds.
///
/// A `Task` that is started as a button is pressed does not end with the screen: leave the page, and the snackbar
/// stays. One that is to go with its screen is asked for in a task that the screen keeps and cancels, or in `.task`.
/// Outside a scaffold, where nothing gives the queue, `snackbars` is nil and the button does nothing.
private struct SnackbarMessageSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars

    var body: some View {
        PantrixButton(String(localized: "Save draft"), variant: .outline, tagKey: "save_draft") {
            Task { await snackbars?.show(String(localized: "Draft saved"), tagKey: "draft_saved") }
        }
    }
}

/// The snackbar's six tones: each button asks the app's queue for a snackbar in that tone. `tone` picks the colour of
/// one of the theme's roles, an icon in the four semantic tones, and how the snackbar is announced: `.danger`
/// interrupts what VoiceOver is saying, and the others are announced without interrupting. A snackbar is filled in
/// every tone: from the role's `color` and `onColor`, not its pale `container`.
///
/// Those with an action stay until the action is taken or they are closed; those without one leave by themselves after
/// four seconds. The snackbars of buttons pressed one after another come in turn, one at a time. How each one left is
/// written under the buttons.
private struct SnackbarTonesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var last: String?

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            ForEach(ToneMessage.all, id: \.tone) { sample in
                PantrixButton("\(sample.tone)", variant: .outline, tagKey: "show_\(sample.tone)") {
                    Task {
                        let result = await snackbars?.show(
                            sample.message,
                            actionLabel: sample.action,
                            tone: sample.tone,
                            tagKey: "\(sample.tone)"
                        )
                        if let result { last = "\(sample.tone): \(result)" }
                    }
                }
            }
        }
        if let last {
            PantrixText(
                String(localized: "Last snackbar → \(last)"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary
            )
        }
    }
}

/// A tone, a message that suits it, and an action where there is one.
private struct ToneMessage {
    let tone: PantrixSnackbarTone
    let message: String
    var action: String?

    static var all: [ToneMessage] {
        [
            ToneMessage(
                tone: .neutral,
                message: String(localized: "Conversation archived"),
                action: String(localized: "Undo")
            ),
            ToneMessage(
                tone: .primary,
                message: String(localized: "A new version is ready"),
                action: String(localized: "Update")
            ),
            ToneMessage(tone: .info, message: String(localized: "Sync pauses on mobile data")),
            ToneMessage(tone: .success, message: String(localized: "Changes saved")),
            ToneMessage(
                tone: .warning,
                message: String(localized: "Storage is almost full"),
                action: String(localized: "Manage")
            ),
            ToneMessage(
                tone: .danger,
                message: String(localized: "Upload failed"),
                action: String(localized: "Retry")
            )
        ]
    }
}

/// `actionLabel` gives the snackbar a single action. Once the snackbar has left, `show` returns how it left:
/// `.actionPerformed` if the action was pressed; `.dismissed` if its time ran out, it was closed or the app dismissed
/// it. Pressing "Undo" puts the conversation back in the inbox.
///
/// A snackbar with an action does not leave by itself: a few seconds are not enough for some people to reach the
/// action. That is why its default duration is `.untilDismissed`, and it has a close button.
private struct SnackbarUndoSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var inbox = 5

    var body: some View {
        PantrixButton(String(localized: "Archive a conversation"), variant: .outline, tagKey: "archive") {
            inbox -= 1
            Task {
                let result = await snackbars?.show(
                    String(localized: "Conversation archived"),
                    actionLabel: String(localized: "Undo"),
                    tagKey: "archived"
                )
                if result == .actionPerformed { inbox += 1 }
            }
        }
        .disabled(inbox == 0)
        PantrixText(
            String(localized: "Conversations in the inbox: \(inbox)"),
            color: theme.colors.textSecondary
        )
    }
}

/// `duration` says how long the snackbar stays when nobody acts on it: `.short` is four seconds, `.long` ten;
/// `.untilDismissed` is until it is closed. A snackbar that stays until it is closed has a close button; `closeButton:
/// true` puts one on a short snackbar too.
///
/// Hold a finger on the snackbar, or on an iPad the pointer over it: its time waits, and starts again once it is let
/// go. Swiping the snackbar sideways sends it away without waiting for its time.
private struct SnackbarDurationsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixButton("short", variant: .outline, tagKey: "show_short") {
                Task { await snackbars?.show(String(localized: "Link copied"), duration: .short, tagKey: "short") }
            }
            PantrixButton("long", variant: .outline, tagKey: "show_long") {
                Task {
                    await snackbars?.show(
                        String(localized: "Export complete: the file is in the Downloads folder"),
                        duration: .long,
                        tagKey: "long"
                    )
                }
            }
            PantrixButton("untilDismissed", variant: .outline, tagKey: "show_until_dismissed") {
                Task {
                    await snackbars?.show(
                        String(localized: "Update downloaded: it will be installed on restart"),
                        duration: .untilDismissed,
                        tagKey: "until_dismissed"
                    )
                }
            }
            PantrixButton(
                String(localized: "short, with a close button"),
                variant: .outline,
                tagKey: "show_with_close"
            ) {
                Task {
                    await snackbars?.show(
                        String(localized: "File moved to the bin"),
                        closeButton: true,
                        tagKey: "with_close"
                    )
                }
            }
        }
    }
}

/// Three snackbars are asked for one after another; they come on the screen in the order they were asked for, one at a
/// time. `show` waits until its own turn has come and gone. The app's single queue keeps the order: a snackbar that
/// another example asks for waits in the same line.
///
/// "Cancel the rest" cancels this example's tasks: when the task that called `show` is cancelled, the snackbar on the
/// screen leaves, and those whose turn has not come are never shown.
private struct SnackbarQueueSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var uploads: [Task<Void, Never>] = []

    private var files: [String] {
        [String(localized: "Report.pdf"), String(localized: "Budget.xlsx"), String(localized: "Presentation.key")]
    }

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Upload three files"), variant: .outline, tagKey: "upload_three") {
                uploads += files.map { file in
                    Task {
                        await snackbars?.show(
                            String(localized: "\(file) uploaded"),
                            tone: .success,
                            tagKey: "uploaded"
                        )
                    }
                }
            }
            PantrixButton(String(localized: "Cancel the rest"), variant: .text, tagKey: "cancel_uploads") {
                for upload in uploads { upload.cancel() }
                uploads = []
            }
        }
    }
}

/// Some snackbars are dismissed by the app, not the person: once the connection is back there is no point in saying
/// "You're offline". `PantrixSnackbarState.current` is the snackbar on the screen, or nil; `dismiss()` takes it away,
/// and `show` returns `.dismissed`. "Back online" is enabled only while this example's snackbar is on the screen.
///
/// This snackbar stays until it is dismissed and has no close button (`closeButton: false`); swiping it sideways still
/// sends it away.
private struct SnackbarDismissedByTheAppSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixSnackbars) private var snackbars

    var body: some View {
        let onScreen = snackbars?.current
        FlowRow(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Go offline"), variant: .outline, tagKey: "go_offline") {
                Task {
                    await snackbars?.show(
                        String(localized: "You're offline: changes will sync when the connection is back"),
                        duration: .untilDismissed,
                        closeButton: false,
                        tone: .warning,
                        tagKey: "offline"
                    )
                }
            }
            PantrixButton(String(localized: "Back online"), variant: .outline, tagKey: "back_online") {
                onScreen?.dismiss()
            }
            .disabled(onScreen?.tagKey != "offline")
        }
    }
}

/// The colour is given not to the snackbar but to the host that shows it: `PantrixSnackbarHost(state, colors:
/// PantrixSnackbarColors(container: …, content: …))`. The app's host stands at its root, so what the switch says is
/// kept there too, in the demo's own settings (`DemoSettings`), which the host reads. While it is on, every snackbar is
/// drawn with the same fill; its icon and the way it is announced still come from its tone.
///
/// Turn the switch on, then ask for a snackbar from here or from "Tones". The switch stands under the button, away from
/// the edge the snackbar appears at.
private struct SnackbarOwnColorsSample: View {
    @Environment(DemoSettings.self) private var settings
    @Environment(\.pantrixSnackbars) private var snackbars

    var body: some View {
        @Bindable var settings = settings
        PantrixButton(String(localized: "Finish the backup"), variant: .outline, tagKey: "back_up") {
            Task { await snackbars?.show(String(localized: "Backup complete"), tone: .success, tagKey: "backed_up") }
        }
        PantrixSwitchButton(
            checked: $settings.hasOwnSnackbars,
            label: String(localized: "In the app's own colour"),
            supportingText: String(
                localized: "When on, snackbars are filled with the colour given to their host, not with their tone's"
            ),
            tagKey: "own_snackbar_colors"
        )
    }
}

/// There is usually a single host, at the root of the app. Here, to show what its parameters do, there is a second host
/// in a box, with a queue of its own: a `PantrixSnackbarState` is the queue, and `PantrixSnackbarHost` shows it. The
/// host is the last child of the box's `ZStack`: it fills the room it is given and stands above the content.
///
/// `style` changes the placement and the geometry: `placement` picks one of four places, and `maxWidth` keeps the
/// snackbar to 320 points. In a narrow box the snackbar fills the box; start, centre and end only differ in a wide one.
/// `colors` paints every snackbar of this host: the fill is the app's own purple, and the icon is still the tone's.
///
/// The snackbar the queue shows is its `current` (`PantrixSnackbarData`): the line under the box writes its message,
/// and "Remove" closes it with `dismiss()`, without waiting out its time.
private struct SnackbarOwnHostSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var snackbars = PantrixSnackbarState()
    @State private var placement = PantrixSnackbarPlacement.bottomCenter

    var body: some View {
        let own = theme.ownColor
        ScrollView(.horizontal) {
            PantrixSegmentButton(
                options: [
                    PantrixSegmentOption(value: .top, label: String(localized: "Top"), tagKey: "top"),
                    PantrixSegmentOption(
                        value: .bottomStart,
                        label: String(localized: "Bottom start"),
                        tagKey: "bottom_start"
                    ),
                    PantrixSegmentOption(
                        value: .bottomCenter,
                        label: String(localized: "Bottom centre"),
                        tagKey: "bottom_center"
                    ),
                    PantrixSegmentOption(
                        value: .bottomEnd,
                        label: String(localized: "Bottom end"),
                        tagKey: "bottom_end"
                    )
                ],
                selected: $placement,
                fullWidth: false,
                tagKey: "placement"
            )
            .fixedSize()
        }
        .scrollIndicators(.hidden)
        PantrixSurface(border: theme.colors.divider) {
            ZStack {
                PantrixButton(String(localized: "Show in this box"), variant: .outline, tagKey: "show_boxed") {
                    Task {
                        await snackbars.show(
                            String(localized: "The box's own snackbar"),
                            tone: .success,
                            tagKey: "boxed"
                        )
                    }
                }
                PantrixSnackbarHost(
                    snackbars,
                    style: PantrixSnackbarStyle(placement: placement, maxWidth: 320),
                    colors: PantrixSnackbarColors(container: own.color, content: own.onColor)
                )
            }
            .frame(maxWidth: .infinity)
            .frame(height: 220)
        }
        let shown = snackbars.current
        PantrixText(
            shown.map { String(localized: "In the box: \($0.message)") } ?? String(localized: "No snackbar in the box"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
        if let shown {
            PantrixButton(String(localized: "Remove"), variant: .outline, size: .small, tagKey: "dismiss_boxed") {
                shown.dismiss()
            }
        }
    }
}
