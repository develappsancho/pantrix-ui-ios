import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The short label that stands beside the control it names: the name of a button that shows only an icon, a label that
/// is cut short in full. It shows what the control already says: VoiceOver reads the control itself, and the label is
/// hidden from it. So the control's `accessibilityLabel` or its text has to be the same words; a tooltip is no place to
/// say anything new.
///
/// It comes up by itself and takes nothing from the app: it takes no focus, and the control goes on working. It takes
/// no press from the control but the long press that asks for the name.
///
/// - **Pointer.** The label comes up once the pointer has rested on the control for the style's `pointerRestMillis`,
///   and goes as the pointer leaves. The pointer may cross onto the label and rest there. A click on the control puts
///   the label away; it does not come up again until the pointer has left and come back.
/// - **Keyboard.** Escape puts the label away, and the focus stays where it is. The focus alone brings no label up.
/// - **Touch.** A long press on the control brings the label up, and it stays until the next press beside it. The long
///   press that asks for the name does not press the control; a tap only presses the control and brings no label up.
/// - **Side.** `side` says which side of the control the label stands on: the top by default. The label is centred on
///   the control on that side; where there is no room it takes the opposite side, and it comes no closer to the
///   window's edges than the style's `margin`.
/// - **State.** Whether the label is up is one state (`state`): the pointer and a long press change it. A screen can
///   change it too: it holds a `PantrixTooltipState` in its `@State` and calls `show()` and `dismiss()`.
/// - **Can be turned off.** `enabled: false` puts the label away and keeps it from coming up: for a control whose name
///   is already in view.
/// - **Puts itself away.** The label is put away while its control is under a dialog, a sheet or an open popover, when
///   the control scrolls out of view, and when the window changes size.
/// - **One label.** A window has one label up at a time: when a new one comes up, the one before it goes.
/// - **Colours and style.** The label is in the tone opposite the theme's: dark in the light theme, light in the dark.
///   `colors` (`PantrixTooltipColors`) gives it a colour of its own; `style` (`PantrixTooltipStyle`) gives the corners,
///   the spacing, the maximum width and the pointer's wait.
/// - **On which control.** The anchor is a control that is pressed, a button or an icon, or a text that is only read. A
///   control with a long press of its own, a text field or text that can be selected, loses that press to the tooltip.
enum TooltipSamples: DemoSamples {
    static let api = [
        "PantrixTooltip", "PantrixTooltipState", "PantrixPopoverSide", "PantrixTooltipStyle", "PantrixTooltipColors"
    ]

    static let examples = [
        DemoExample("Toolbar") { TooltipToolbarSample() },
        DemoExample("Side") { TooltipSidesSample() },
        DemoExample("Truncated label") { TooltipCutLabelSample() },
        DemoExample("A hint the screen brings up") { TooltipHintFromTheScreenSample() },
        DemoExample("Can be turned off") { TooltipTurnedOffSample() },
        DemoExample("Its own style") { TooltipOwnStyleSample() },
        DemoExample("Its own colours") { TooltipOwnColorsSample() },
        DemoExample("On a button that opens a popover") { TooltipOnAPopoversButtonSample() },
        DemoExample("In a dialog") { TooltipInADialogSample() },
        DemoExample("Icon where it is narrow, text where it is wide") { TooltipIconWhereItIsNarrowSample() },
        DemoExample("Room that narrows while the window stays the same") { TooltipRoomThatNarrowsSample() }
    ]
}

/// At its plainest: `PantrixTooltip` wraps the control it names. Four buttons show only an icon: the tooltip shows each
/// one's name and `accessibilityLabel` says it to VoiceOver. The two are the same words.
///
/// Hold a finger on a button, or rest the pointer on it: its name comes up. A tap and a click press the button; the
/// long press that asks for the name does not. The card's "Last event" line says which button was pressed last.
private struct TooltipToolbarSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            NamedIconButton(icon: .refresh, name: String(localized: "Refresh"), tagKey: "refresh")
            NamedIconButton(icon: .search, name: String(localized: "Search"), tagKey: "search")
            NamedIconButton(icon: .zoomIn, name: String(localized: "Zoom in"), tagKey: "zoom_in")
            NamedIconButton(icon: .zoomOut, name: String(localized: "Zoom out"), tagKey: "zoom_out")
        }
    }
}

/// A button that shows only an icon, with its name in a tooltip.
private struct NamedIconButton: View {
    @Environment(\.exampleLog) private var log
    let icon: PantrixVector
    let name: String
    let tagKey: String

    var body: some View {
        PantrixTooltip(name, tagKey: tagKey) {
            PantrixIconButton(icon, accessibilityLabel: name, tagKey: tagKey) {
                log(String(localized: "\(name) button pressed"))
            }
        }
    }
}

/// `side` says which side of the control the label stands on; the label is centred on the control on that side. By
/// default it stands above the control: `.top`. `.start` and `.end` follow the reading direction: where a line is
/// written from left to right, `.start` is the left. Where the side asked for has no room, the label takes the opposite
/// side.
private struct TooltipSidesSample: View {
    @State private var side = PantrixPopoverSide.top

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: .top, label: String(localized: "Top"), tagKey: "top"),
                PantrixSegmentOption(value: .bottom, label: String(localized: "Bottom"), tagKey: "bottom"),
                PantrixSegmentOption(value: .start, label: String(localized: "Start"), tagKey: "start"),
                PantrixSegmentOption(value: .end, label: String(localized: "End"), tagKey: "end")
            ],
            selected: $side,
            tagKey: "tooltip_side"
        )
        PantrixTooltip(".\(side)", side: side, tagKey: "side") {
            PantrixButton(String(localized: "Hover or long-press"), variant: .outline, tagKey: "side_target") {}
        }
        .frame(maxWidth: .infinity)
    }
}

/// A file name cut short on one line because it does not fit its column: the tooltip shows the name in full. The label
/// is never wider than the style's `maxWidth`; the long name wraps inside it.
///
/// The anchor here is not a control that is pressed but a text that is only read: the label comes up when a finger is
/// held on it or the pointer rests on it.
private struct TooltipCutLabelSample: View {
    var body: some View {
        let fileName = String(
            localized: "2026 third quarter sales report, northern region, second draft and notes.pdf"
        )
        PantrixTooltip(fileName, side: .bottom, tagKey: "file") {
            PantrixText(fileName, maxLines: 1, tagKey: "file_name").frame(width: 220, alignment: .leading)
        }
    }
}

/// Whether the label is up is a state, and the screen can hold it itself: a `PantrixTooltipState`. `hint.show()` brings
/// the label up without anyone touching the control: a hint on the first run, the name of a control that has just
/// changed. `hint.dismiss()` puts it away, and so does a press anywhere else.
///
/// The pointer and a long press change that same state too: `hint.visible` says whether the label is up, whoever
/// brought it up.
private struct TooltipHintFromTheScreenSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var hint = PantrixTooltipState()

    var body: some View {
        let name = String(localized: "Add to favourites")
        HStack(spacing: theme.spacing.sm) {
            PantrixTooltip(name, side: .bottom, state: hint, tagKey: "favourite") {
                PantrixIconButton(.star, accessibilityLabel: name, tagKey: "favourite") {
                    log(String(localized: "Added to favourites"))
                }
            }
            PantrixButton(String(localized: "Show hint"), tagKey: "show_hint") { hint.show() }
            PantrixButton(String(localized: "Hide"), variant: .text, tagKey: "hide_hint") { hint.dismiss() }
        }
    }
}

/// While `enabled` is false nothing brings the label up, and a label that is already up is put away. It is for a
/// control whose name is already in view. Turn the switch on: the button's tooltip starts working.
private struct TooltipTurnedOffSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOn = false

    var body: some View {
        let save = String(localized: "Save")
        PantrixSwitchButton(
            checked: $isOn,
            label: String(localized: "This button's tooltip is on"),
            tagKey: "tooltip_on"
        )
        // The tooltip shows the button's name and says nothing new: VoiceOver reads the button, not the label.
        PantrixTooltip(save, enabled: isOn, tagKey: "save") {
            PantrixButton(save, tagKey: "save") { log(String(localized: "\(save) button pressed")) }
        }
    }
}

/// `style` changes the geometry of this tooltip alone: the fields of `PantrixTooltipStyle` that are given change, and
/// the rest comes from the theme's style. The first button's label comes up the moment the pointer is over it:
/// `pointerRestMillis: 0`. The second's label has fully rounded corners (`.full`) and more room around its text, and
/// stands 12 points from the button.
///
/// `pointerRestMillis` is the pointer's wait alone, 400 milliseconds in the library's style: a finger brings the label
/// up once it has been held for half a second.
private struct TooltipOwnStyleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let calendar = String(localized: "Calendar")
        let inbox = String(localized: "Inbox")
        HStack(spacing: theme.spacing.sm) {
            PantrixTooltip(calendar, style: PantrixTooltipStyle(pointerRestMillis: 0), tagKey: "instant") {
                PantrixIconButton(.calendar, accessibilityLabel: calendar, tagKey: "instant") {}
            }
            PantrixTooltip(
                inbox,
                style: PantrixTooltipStyle(shape: .full, horizontalPadding: 16, verticalPadding: 8, gap: 12),
                tagKey: "roomy"
            ) {
                PantrixIconButton(.inbox, accessibilityLabel: inbox, tagKey: "roomy") {}
            }
        }
    }
}

/// Given no colours, the label is in the tone opposite the theme's: dark in the light theme, light in the dark.
/// `colors` gives the label colours of its own: here the app's own purple, which is in none of the theme's roles. Only
/// the fields of `PantrixTooltipColors` that are given change.
///
/// On a fill that has no role, `content` is given too: the theme does not know what reads on that fill. Where the fill
/// is the colour of one of the theme's roles, such as `theme.colors.primary.color`, the text by itself takes the colour
/// the theme pairs with that role.
private struct TooltipOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log

    var body: some View {
        let own = theme.ownColor
        let name = String(localized: "Pro feature")
        PantrixTooltip(
            name,
            colors: PantrixTooltipColors(container: own.color, content: own.onColor),
            tagKey: "own"
        ) {
            PantrixIconButton(.info, accessibilityLabel: name, tagKey: "own") {
                log(String(localized: "\(name) button pressed"))
            }
        }
    }
}

/// The tooltip of a button that opens a popover: `PantrixTooltip` is inside the popover's `anchor`. When the popover
/// opens the button is under it, and the label is put away. It does not come back when the popover closes either:
/// nobody is asking for the button's name then.
private struct TooltipOnAPopoversButtonSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        let more = String(localized: "More")
        PantrixPopover(visible: $isOpen, side: .bottom, tagKey: "more") {
            PantrixTooltip(more, tagKey: "more") {
                PantrixIconButton(.moreHorizontal, accessibilityLabel: more, tagKey: "more") { isOpen = true }
            }
        } content: {
            PantrixText(String(localized: "Rename, move or delete."))
        }
        .onChange(of: isOpen) { if !isOpen { log(String(localized: "More popover closed")) } }
    }
}

/// The tooltips of the buttons in a dialog: the label stands beside the control inside the dialog, and over the dialog
/// where it needs the room. The page underneath is out of reach while the dialog is open, and so are its tooltips.
/// Closing the dialog takes the label with it, and Escape puts the label away before the dialog.
private struct TooltipInADialogSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        PantrixButton(String(localized: "File details…"), variant: .outline, tagKey: "file_details") { isOpen = true }
            .pantrixDialog(
                visible: $isOpen,
                title: String(localized: "Report.pdf"),
                message: String(localized: "2.4 MB. Modified yesterday."),
                tagKey: "file_details"
            ) {
                PantrixButton(String(localized: "Close"), variant: .text, tagKey: "close_details") { isOpen = false }
            } content: {
                HStack(spacing: theme.spacing.sm) {
                    NamedIconButton(
                        icon: .star,
                        name: String(localized: "Add to favourites"),
                        tagKey: "file_favourite"
                    )
                    NamedIconButton(icon: .folder, name: String(localized: "Move to folder"), tagKey: "file_move")
                }
            }
            .onChange(of: isOpen) { if !isOpen { log(String(localized: "File details closed")) } }
    }
}

/// An icon alone where it is narrow, a button with text where it is wide. The button learns its own room from
/// `PantrixWindowReader`: where it is narrow, as on an iPhone held upright, a tooltip shows its name; where it is wide,
/// as on an iPad, the name is written on the button and there is no tooltip.
///
/// The reader fills the room it is given, so it is given a height. When its room crosses the breakpoint the one button
/// takes the other's place, and a label that is up goes with the button it names; the label is also put away whenever
/// the window changes size.
private struct TooltipIconWhereItIsNarrowSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log

    var body: some View {
        let files = String(localized: "Files")
        PantrixWindowReader { room in
            if room.isNarrow {
                PantrixTooltip(files, side: .end, tagKey: "files") {
                    PantrixIconButton(.folder, accessibilityLabel: files, variant: .outline, tagKey: "files") {
                        log(String(localized: "Files button pressed (icon)"))
                    }
                }
            } else {
                PantrixButton(files, variant: .outline, tagKey: "files") {
                    log(String(localized: "Files button pressed (text)"))
                }
            }
        }
        .frame(height: theme.platform.minTouchTarget)
    }
}

/// Room that narrows while the window stays the same: as with a pane that is dragged or a side menu that slides open.
/// Press the button: three seconds later the box widens or narrows. Within those three seconds bring up the icon's
/// label or open the popover: when the room changes, the buttons that hold them are taken away, and the label and the
/// popover go with them.
///
/// `ViewThatFits` shows the buttons with their names where both fit side by side, and the two icons where they do not.
/// An open label and an open popover are layers over the window, and a layer closes as the view it was opened from
/// leaves the screen.
private struct TooltipRoomThatNarrowsSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isNarrow = true

    var body: some View {
        PantrixButton(
            isNarrow ? String(localized: "Widen in 3 seconds") : String(localized: "Narrow in 3 seconds"),
            variant: .outline,
            tagKey: "room"
        ) {
            Task {
                try? await Task.sleep(for: .seconds(3))
                isNarrow.toggle()
                log(isNarrow ? String(localized: "Room narrowed") : String(localized: "Room widened"))
            }
        }
        ViewThatFits(in: .horizontal) {
            WrittenButtonsInTheRoom()
            IconsInTheRoom()
        }
        .frame(width: isNarrow ? 140 : 300, alignment: .leading)
    }
}

/// What the narrow room shows: an icon whose name stands in a tooltip, and an icon that opens a popover.
private struct IconsInTheRoom: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        let files = String(localized: "Files")
        let info = String(localized: "Info")
        HStack(spacing: theme.spacing.sm) {
            PantrixTooltip(files, tagKey: "room_files") {
                PantrixIconButton(.folder, accessibilityLabel: files, variant: .outline, tagKey: "room_files") {}
            }
            PantrixPopover(visible: $isOpen, side: .bottom, tagKey: "room_info") {
                PantrixIconButton(.info, accessibilityLabel: info, variant: .outline, tagKey: "room_info") {
                    isOpen = true
                }
            } content: {
                PantrixText(String(localized: "It is narrow here."))
            }
            .onChange(of: isOpen) { if !isOpen { log(String(localized: "Info popover closed")) } }
        }
    }
}

/// What the wide room shows: the same two controls, with their names written on them.
private struct WrittenButtonsInTheRoom: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Files"), variant: .outline, tagKey: "room_files") {}
            PantrixPopover(visible: $isOpen, side: .bottom, tagKey: "room_info") {
                PantrixButton(String(localized: "Info"), variant: .outline, tagKey: "room_info") { isOpen = true }
            } content: {
                PantrixText(String(localized: "It is wide here."))
            }
            .onChange(of: isOpen) { if !isOpen { log(String(localized: "Info popover closed")) } }
        }
    }
}
