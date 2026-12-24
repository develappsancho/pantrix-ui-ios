import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Several choices out of a list: the projects a page is narrowed to, the days a shop is open. It is a select's box and
/// list; the difference is in its rows: every option is a check box, a press ticks it or clears it, and the list stays
/// open for the next choice. A press outside it, Escape and a box scrolled out of view close the list.
///
/// What is chosen is the app's and not the component's: the `selected` binding holds the set of what is ticked, and a
/// press on a row writes the whole of the new set there.
///
/// - **The text in the box.** The box shows the labels of what is ticked, in the options' order and with a comma
///   between them, and cuts what does not fit at one line. With nothing ticked, `placeholder` shows.
/// - **Summary.** Given `valueText`, the box shows it in place of the labels while something is ticked: a count, or one
///   word for all of them.
/// - **Search.** `searchable` puts a search field in the list that narrows the options by their labels. While it is
///   typed in, the arrows move among the rows that match, and Return ticks or clears the row the arrows are on.
/// - **Options.** The options are a select's `PantrixSelectOption`: a value, a label and, if wanted, an icon. An option
///   with `enabled: false` stays in the list and is read, but cannot be ticked.
/// - **Keyboard.** It is a select's: with a keyboard attached the arrows move among the rows and go round from the last
///   to the first, and Home and End go to the first and the last row. Return and the space bar tick or clear.
/// - **Form.** A `PantrixMultiSelect` that takes `field` gets its choices, its error and its automation key from the
///   form's field: the field's value is the set of what is ticked.
/// - **Error and disabled.** `error` and `.disabled(true)` work as in a select: an error turns the box's border, its
///   label and the text under it to the `danger` role; a disabled box takes no focus and its list does not open.
/// - **Colours and style.** It shares a select's style and colours: `PantrixSelectStyle` and `PantrixSelectColors`, and
///   `PantrixTextFieldStyle` and `PantrixTextFieldColors` for its box. A product that restyles its selects restyles
///   these with them. The check boxes stay in the theme's colour.
/// - **Automation.** `tagKey` tags the box `MultiSelect_<tagKey>`, its list `MultiSelectList_<tagKey>` and the search
///   field `MultiSelectSearch_<tagKey>`. The options are named inside the box:
///   `MultiSelect_projects.MultiSelectOption_compose`.
enum MultiSelectSamples: DemoSamples {
    static let api = [
        "PantrixMultiSelect", "PantrixSelectOption", "PantrixSelectStyle", "PantrixSelectColors",
        "PantrixTextFieldStyle", "PantrixTextFieldColors"
    ]

    static let examples = [
        DemoExample("Projects") { MultiSelectProjectsSample() },
        DemoExample("Summary text") { MultiSelectSummarySample() },
        DemoExample("Searchable") { MultiSelectSearchableSample() },
        DemoExample("Partly disabled") { MultiSelectPartlyDisabledSample() },
        DemoExample("Form field") { MultiSelectInAFormSample() },
        DemoExample("Error and disabled") { MultiSelectErrorAndDisabledSample() },
        DemoExample("Its own colours") { MultiSelectOwnColorsSample() },
        DemoExample("Style") { MultiSelectOwnStyleSample() }
    ]
}

/// A filter that narrows a list by project. Every row is a check box: a press ticks it or clears it, and the list stays
/// open. The box shows the labels of what is ticked, in the options' order, and the placeholder while nothing is
/// ticked. Here all the projects are shown while none is ticked, and the box says so in its placeholder.
///
/// It has no label; `accessibilityLabel` tells VoiceOver its name. The card's "Last event" line says how many are
/// ticked after each press; most of the other examples have the same line.
private struct MultiSelectProjectsSample: View {
    @Environment(\.exampleLog) private var log
    @State private var chosen: Set<Project> = []

    var body: some View {
        PantrixMultiSelect(
            options: Project.options,
            selected: $chosen,
            placeholder: String(localized: "All projects (\(Project.allCases.count))"),
            accessibilityLabel: String(localized: "Projects"),
            tagKey: "projects"
        )
        .frame(maxWidth: 360)
        .onChange(of: chosen) {
            log(
                chosen.isEmpty
                    ? String(localized: "Showing all projects")
                    : String(localized: "Projects selected: \(chosen.count)")
            )
        }
    }
}

/// A project by its key for tests, each with a folder before its name.
private enum Project: String, CaseIterable {
    case compose, android, swiftui, uikit

    var name: String {
        switch self {
        case .compose: "Rorty Compose Android"
        case .android: "Rorty Android"
        case .swiftui: "Rorty SwiftUI iOS"
        case .uikit: "Rorty UIKIT iOS"
        }
    }

    static var options: [PantrixSelectOption<Project>] {
        allCases.map { PantrixSelectOption(value: $0, label: $0.name, icon: .folder, tagKey: $0.rawValue) }
    }
}

/// Given `valueText`, the box shows it in place of the labels while something is ticked: here "5 days". With many
/// options ticked the box does not overflow.
///
/// With nothing ticked the placeholder still shows: clear every day and the box says "Closed".
private struct MultiSelectSummarySample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var chosen: Set<Day> = [.mon, .tue, .wed, .thu, .fri]

    var body: some View {
        PantrixMultiSelect(
            options: Day.options(in: theme.strings),
            selected: $chosen,
            label: String(localized: "Open days"),
            placeholder: String(localized: "Closed"),
            valueText: chosen.count == 1 ? String(localized: "1 day") : String(localized: "\(chosen.count) days"),
            tagKey: "open_days"
        )
        .frame(maxWidth: 360)
        .onChange(of: chosen) { log(String(localized: "Days selected: \(chosen.count)")) }
    }
}

/// A day of the week by its key for tests. Its name is the theme's word for it, in the theme's language.
private enum Day: String, CaseIterable {
    case mon, tue, wed, thu, fri, sat, sun

    static func options(in strings: PantrixStrings) -> [PantrixSelectOption<Day>] {
        zip(allCases, 1...).map { day, number in
            PantrixSelectOption(value: day, label: strings.weekday(number), tagKey: day.rawValue)
        }
    }
}

/// `searchable: true` puts a search field in the list: the options narrow as you type. While the field is typed in, the
/// arrows move among the rows that match and Return ticks or clears the row the arrows are on; the list stays open, and
/// the search stays as it is.
///
/// Options the search does not show keep their ticks: tick a few languages, then search for something else. The labels
/// in the box and the count in the card's "Last event" line do not change.
private struct MultiSelectSearchableSample: View {
    /// The languages by their keys for tests.
    private static let languages: KeyValuePairs = [
        "kotlin": "Kotlin", "java": "Java", "swift": "Swift", "dart": "Dart", "typescript": "TypeScript",
        "javascript": "JavaScript", "python": "Python", "go": "Go", "rust": "Rust", "csharp": "C#", "ruby": "Ruby"
    ]

    @Environment(\.exampleLog) private var log
    @State private var chosen: Set<String> = []

    var body: some View {
        PantrixMultiSelect(
            options: Self.languages.map { PantrixSelectOption(value: $0.key, label: $0.value, tagKey: $0.key) },
            selected: $chosen,
            label: String(localized: "Languages you know"),
            placeholder: String(localized: "Choose languages"),
            searchable: true,
            searchPlaceholder: String(localized: "Search languages…"),
            tagKey: "skills"
        )
        .frame(maxWidth: 360)
        .onChange(of: chosen) { log(String(localized: "Languages selected: \(chosen.count)")) }
    }
}

/// `PantrixSelectOption(enabled: false)` disables a single option: the option stays in the list and is read, but it
/// takes no press and the arrow keys pass over it. Its check box is drawn in the disabled colours too.
private struct MultiSelectPartlyDisabledSample: View {
    @Environment(\.exampleLog) private var log
    @State private var chosen: Set = ["mail"]

    /// The channels: two of them are not in this plan, and cannot be ticked.
    private var channels: [PantrixSelectOption<String>] {
        [
            PantrixSelectOption(value: "mail", label: String(localized: "Email"), tagKey: "mail"),
            PantrixSelectOption(value: "sms", label: "SMS", enabled: false, tagKey: "sms"),
            PantrixSelectOption(value: "push", label: String(localized: "Push notification"), tagKey: "push"),
            PantrixSelectOption(value: "call", label: String(localized: "Phone call"), enabled: false, tagKey: "call")
        ]
    }

    var body: some View {
        PantrixMultiSelect(
            options: channels,
            selected: $chosen,
            label: String(localized: "Notification channels"),
            placeholder: String(localized: "No notifications"),
            supportingText: String(localized: "SMS and calls are not in this plan."),
            tagKey: "channels"
        )
        .frame(maxWidth: 360)
        .onChange(of: chosen) { log(String(localized: "Notification channels selected: \(chosen.count)")) }
    }
}

/// A `PantrixMultiSelect` that takes `field` is bound to a form's field: the field's value is the set of what is
/// ticked, its error takes the place of the supporting text, and its name is the automation key (`MultiSelect_roles`).
/// The rule `.satisfies` asks for at least one to be ticked.
///
/// Press "Invite" with nothing ticked: the box is in error, and the rule's message stands in the place of the
/// supporting text. Tick a role and clear it: the error comes back as soon as the last tick is cleared, because each
/// press on a row checks the field.
private struct MultiSelectInAFormSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var form = PantrixFormState()

    var body: some View {
        let roles = form.field(
            "roles",
            Set<Role>(),
            .satisfies(String(localized: "Choose at least one role")) { !$0.isEmpty }
        )
        PantrixMultiSelect(
            field: roles,
            options: Role.options,
            label: String(localized: "Roles"),
            placeholder: String(localized: "Choose roles"),
            supportingText: String(localized: "A person can have more than one role.")
        )
        .frame(maxWidth: 360)
        HStack(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Invite"), form: form, tagKey: "submit_roles") {
                Task { await form.submit { log(String(localized: "Invitation sent. Roles: \(roles.value.count)")) } }
            }
            PantrixButton(String(localized: "Reset"), variant: .text, tagKey: "reset_roles") {
                form.reset()
                log(String(localized: "Form reset"))
            }
        }
    }
}

/// A role a person can have. Its key for tests is the same in every language, and its name is not.
private enum Role: String, CaseIterable {
    case admin, editor, viewer

    var name: String {
        switch self {
        case .admin: String(localized: "Admin")
        case .editor: String(localized: "Editor")
        case .viewer: String(localized: "Viewer")
        }
    }

    static var options: [PantrixSelectOption<Role>] {
        allCases.map { PantrixSelectOption(value: $0, label: $0.name, tagKey: $0.rawValue) }
    }
}

/// `error: true` and `.disabled(true)` work as in a select. The border, the label and the text under a box in error are
/// in the theme's `danger` role, and VoiceOver reads that text with the box's name. A disabled box is drawn in the
/// disabled colours, takes no focus and does not open its list; it still shows what is ticked.
private struct MultiSelectErrorAndDisabledSample: View {
    var body: some View {
        PantrixMultiSelect(
            options: Role.options,
            selected: .constant([]),
            label: String(localized: "Roles"),
            placeholder: String(localized: "Choose roles"),
            supportingText: String(localized: "Choose at least one role"),
            error: true,
            tagKey: "roles_in_error"
        )
        .frame(maxWidth: 360)
        PantrixMultiSelect(
            options: Role.options,
            selected: .constant([.editor, .viewer]),
            label: String(localized: "Roles"),
            supportingText: String(localized: "Only an admin can change the roles."),
            tagKey: "roles_disabled"
        )
        .disabled(true)
        .frame(maxWidth: 360)
    }
}

/// `colors` takes a `PantrixSelectColors` and changes the list's ground, its text and its border; `fieldColors` takes a
/// `PantrixTextFieldColors` and changes the box's focused border. Here the list is in the soft fill of the app's own
/// purple.
///
/// The check boxes stay in the theme's colour. The selected row's fill (`selectedContainer`) is not used here: a list
/// of several choices shows a choice by its check box and fills no row.
private struct MultiSelectOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var chosen: Set<Project> = [.compose]

    var body: some View {
        let own = theme.ownColor
        PantrixMultiSelect(
            options: Project.options,
            selected: $chosen,
            label: String(localized: "Projects"),
            placeholder: String(localized: "All projects (\(Project.allCases.count))"),
            colors: PantrixSelectColors(container: own.container, content: own.onContainer, border: own.color),
            fieldColors: PantrixTextFieldColors(focusedBorder: own.color),
            tagKey: "own_projects"
        )
        .frame(maxWidth: 360)
        .onChange(of: chosen) { log(String(localized: "Projects selected: \(chosen.count)")) }
    }
}

/// The style is a select's too: `style` is the geometry of the list (`PantrixSelectStyle`), `fieldStyle` that of the
/// box (`PantrixTextFieldStyle`). Here the list's rows are 56 points tall (`itemHeight`), and the list is 240 points at
/// the most, with the options that do not fit scrolling inside it (`maxHeight`). The box's corners are fully round:
/// `PantrixTextFieldStyle(shape: .full)`.
///
/// Only the fields that are given change; the rest comes from the theme's style.
private struct MultiSelectOwnStyleSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var chosen: Set<Day> = [.sat, .sun]

    var body: some View {
        PantrixMultiSelect(
            options: Day.options(in: theme.strings),
            selected: $chosen,
            label: String(localized: "Delivery days"),
            placeholder: String(localized: "Choose days"),
            style: PantrixSelectStyle(maxHeight: 240, itemHeight: 56),
            fieldStyle: PantrixTextFieldStyle(shape: .full),
            tagKey: "styled_days"
        )
        .frame(maxWidth: 360)
    }
}
