import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A setting that is on or off and takes effect at once: a track, a thumb that slides on it, and the label beside it.
/// Notifications, Wi-Fi, battery saver and the like. An answer that can be wrong is for a checkbox: a switch is a
/// setting.
///
/// The switch changes nothing by itself: it is what `checked` says. A press and a drag write the value asked for into
/// the binding; the caller holds the state.
///
/// - **One target.** The track, the label and the supporting text are one target: a press on the words turns the switch
///   too. The row takes the 44 points a finger needs, small as the track is.
/// - **Dragging the thumb.** Let go past the middle of the track, the thumb turns the switch on, and short of the
///   middle it turns it off; let go on the side it started from, it settles back and nothing is written. The drag runs
///   with the reading direction: in a right-to-left layout the on end is on the left.
/// - **As iOS draws it.** The thumb is one size in every state and always white, there is a shadow under it, and the
///   track has no edge. `PantrixSwitchStyle` has a size for each state, for a design whose thumb grows as it is turned
///   on and while it is held.
/// - **VoiceOver.** The row is heard as one switch: its name is its label, and whether it is on or off is said in the
///   theme's language. A switch with no label gets its name from `accessibilityLabel`.
/// - **Error.** `error` turns only the supporting text to the theme's `danger` role, and VoiceOver is told. The switch
///   itself keeps its colours.
/// - **Form.** The `PantrixSwitchButton` that takes a `field` gets its value, its error and its name from the form's
///   field. The rule's message shows after the first change or on an attempt to submit the form, and takes the place of
///   the supporting text.
/// - **Read-only and disabled.** With `readOnly: true` the switch takes no press, no drag and no focus, and still says
///   its name and its state. `.disabled(true)` draws the switch in the disabled colours.
/// - **Its own colours.** `PantrixSwitchColors` takes the colour of the track on and off, of the thumb on and off, and
///   of the edge, each on its own; one that is left out stays the theme's. A disabled switch is drawn in the theme's
///   colours even when it is given colours.
/// - **Style.** `PantrixSwitchStyle` gives the track's width and height, the thumb's size off, on and pressed, the
///   edge's width and the thumb's shadow. `labelStyle` gives the label's type; the track stands on its first line.
/// - **The switch at the end.** `controlPosition: .end` puts the track after the label, as a settings screen has it: it
///   stands at the end of the width the row is given, and the label wraps in the room left.
/// - **Motion.** The thumb slides, and the track turns to the `primary` colour with it. In a theme with reduced motion
///   both happen at once.
enum SwitchSamples: DemoSamples {
    static let api = ["PantrixSwitchButton", "PantrixSwitchStyle", "PantrixSwitchColors", "PantrixControlPosition"]

    static let examples = [
        DemoExample("Label and supporting text") { SwitchButtonLabelledSample() },
        DemoExample("Without a label: in a row of the app's own") { SwitchButtonWithoutALabelSample() },
        DemoExample("Error") { SwitchButtonErrorSample() },
        DemoExample("A setting bound to a form") { SwitchButtonInAFormSample() },
        DemoExample("Disabled and read-only") { SwitchButtonDisabledAndReadOnlySample() },
        DemoExample("Its own colours") { SwitchButtonOwnColorsSample() },
        DemoExample("Style") { SwitchButtonOwnStyleSample() },
        DemoExample("The switch at the end") { SwitchButtonAtTheEndSample() }
    ]
}

/// At its plainest: the `checked` binding gives the state and takes the value asked for. The track, the label and the
/// supporting text are one target: a press on the words turns the switch too.
///
/// Drag the thumb: let go of it past the middle of the track and the switch turns. Let go short of the middle and it
/// settles back, and nothing is written into the binding.
private struct SwitchButtonLabelledSample: View {
    @State private var notifies = true

    var body: some View {
        PantrixSwitchButton(
            checked: $notifies,
            label: String(localized: "Notifications"),
            supportingText: String(localized: "Order updates and reminders"),
            tagKey: "notifications"
        )
    }
}

/// A row with the words at its start and the switch at its end can be a row of the app's own: the words are a
/// `PantrixText` of their own, and the switch has no label. `accessibilityLabel` tells VoiceOver the switch's name.
///
/// In this layout the words are no part of the target: what is pressed is the switch and the room for a finger kept
/// around it.
private struct SwitchButtonWithoutALabelSample: View {
    @State private var isOn = false

    var body: some View {
        HStack {
            PantrixText(String(localized: "Wi-Fi"))
            Spacer()
            PantrixSwitchButton(checked: $isOn, accessibilityLabel: String(localized: "Wi-Fi"), tagKey: "wifi")
        }
        .frame(maxWidth: 360)
    }
}

/// `error` turns the supporting text to the theme's `danger` role, and VoiceOver is told the input is invalid. The
/// switch itself keeps its colours: a switch is a setting, and an answer that can be wrong belongs to a checkbox.
///
/// Here the example works the error out itself: `error` is true while the switch is off. Turn the switch on: the text
/// goes back to the colour it had.
private struct SwitchButtonErrorSample: View {
    @State private var isLocated = false

    var body: some View {
        PantrixSwitchButton(
            checked: $isLocated,
            label: String(localized: "Location"),
            supportingText: isLocated
                ? String(localized: "Stores near you are shown")
                : String(localized: "Stores cannot be searched while location is off"),
            error: !isLocated,
            tagKey: "location"
        )
    }
}

/// The `PantrixSwitchButton` that takes a `field` is bound to a form's field: its value, its error and its name come
/// from the field, and it is given no `checked`. The field's id is the automation key: the test tag is
/// `SwitchButton_two_step`.
///
/// Press "Save" while two-step sign-in is off: the message of the `.mustBeTrue` rule takes the place of the supporting
/// text, and the switch is brought into view. Turn the switch on and try again: the app's snackbar says the settings
/// were saved.
private struct SwitchButtonInAFormSample: View {
    @Environment(\.pantrixSnackbars) private var snackbars
    @State private var form = PantrixFormState()

    var body: some View {
        PantrixSwitchButton(
            field: form.field("two_step", false, .mustBeTrue(String(localized: "Your organisation requires this"))),
            label: String(localized: "Two-step sign-in"),
            supportingText: String(localized: "A code is sent by text message at every sign-in")
        )
        PantrixButton(String(localized: "Save"), form: form, tagKey: "save_settings") { save() }
    }

    private func save() {
        Task {
            await form.submit { try? await Task.sleep(for: .seconds(1)) }
            await snackbars?.show(String(localized: "Settings saved"), tagKey: "saved")
        }
    }
}

/// `.disabled(true)`, SwiftUI's own, draws the switch in the disabled colours: it takes no press and no drag, and
/// VoiceOver says that it is dimmed. The thumb's place still shows whether it is on or off.
///
/// With `readOnly: true` the switch takes no press, no drag and no focus either, but its colours do not change, and it
/// still says its name and its state.
private struct SwitchButtonDisabledAndReadOnlySample: View {
    var body: some View {
        PantrixSwitchButton(checked: .constant(true), label: String(localized: "Disabled"), tagKey: "off")
            .disabled(true)
        PantrixSwitchButton(
            checked: .constant(true),
            readOnly: true,
            label: String(localized: "Read-only"),
            supportingText: String(localized: "Cannot be turned; it only shows its state"),
            tagKey: "read_only"
        )
    }
}

/// `colors` changes only the fields it is given: here the colours of the track and of the thumb while the switch is on.
/// Turn the switch off: the track and the thumb are in the theme's colours. In between, the track and the thumb turn
/// from one colour to the other as the thumb slides.
///
/// The app's purple is in none of the theme's roles; the colour of the thumb on such a track is the caller's to give as
/// well. A disabled switch is drawn in the theme's colours even when it is given colours.
private struct SwitchButtonOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var savesBattery = true

    var body: some View {
        PantrixSwitchButton(
            checked: $savesBattery,
            label: String(localized: "Battery saver"),
            supportingText: String(
                localized: """
                    When on, the track's and the thumb's colours are given from outside; when off, they are the theme's
                    """
            ),
            colors: PantrixSwitchColors(checkedTrack: theme.ownColor.color, checkedThumb: theme.ownColor.onColor),
            tagKey: "battery_saver"
        )
    }
}

/// `style` changes the geometry of one switch. Only the fields that are given change; the rest comes from the theme's
/// style.
///
/// The first switch is given three fields: the thumb is always white (`thumbAlwaysLight`), with a shadow under it
/// (`thumbShadow`), and the track has no edge when it is off (`strokeWidth: 0`). They are the library's own too: they
/// are for a theme that draws its switches otherwise. The second is a larger track: the track's width and height and
/// the thumb's size in its three states are given together. Its label is set by `labelStyle` in the theme's `callout`,
/// in bold; the track stands on that type's first line.
private struct SwitchButtonOwnStyleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isLight = true
    @State private var isLarge = false

    var body: some View {
        PantrixSwitchButton(
            checked: $isLight,
            label: String(localized: "White thumb, with a shadow and no edge"),
            style: PantrixSwitchStyle(strokeWidth: 0, thumbAlwaysLight: true, thumbShadow: 2),
            tagKey: "light_thumb"
        )
        PantrixSwitchButton(
            checked: $isLarge,
            label: String(localized: "Large track"),
            style: PantrixSwitchStyle(
                trackWidth: 64,
                trackHeight: 36,
                thumbSizeOff: 28,
                thumbSizeOn: 28,
                thumbSizePressed: 28
            ),
            labelStyle: theme.typography.callout.merged(with: PantrixTextStyle(weight: .bold)),
            tagKey: "large_track"
        )
    }
}

/// A settings screen: the track after the label (`controlPosition: .end`). The rows take the column's width by
/// themselves, the tracks stand one under another at the column's end, and a long label wraps in the room left.
private struct SwitchButtonAtTheEndSample: View {
    @State private var isOnline = true
    @State private var savesBattery = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PantrixSwitchButton(
                checked: $isOnline,
                label: String(localized: "Wi-Fi"),
                controlPosition: .end,
                tagKey: "wifi_end"
            )
            PantrixSwitchButton(
                checked: $savesBattery,
                label: String(localized: "Battery saver"),
                supportingText: String(localized: "Cuts back refreshing in the background and some visual effects"),
                controlPosition: .end,
                tagKey: "saver_end"
            )
        }
        .frame(maxWidth: 360)
    }
}
