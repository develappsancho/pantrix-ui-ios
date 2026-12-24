import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One choice out of a list: a country, a currency, a plan. Its box is a text field's box: its label above, its
/// supporting or error text below, a chevron at its end. A press on the box opens the list under the box, as wide as
/// the box.
///
/// The choice is the app's and not the component's: the box shows what the `selected` binding holds. A press on an
/// option writes the option's value there and closes the list; a press outside it, Escape and a box scrolled out of
/// view only close it.
///
/// It is for a list short enough to read, or one worth searching. For two or three options that should all be in view
/// at once, a radio group or a segment button is used; for actions, a menu; for more than one value,
/// `PantrixMultiSelect`.
///
/// - **A field's box.** `label`, `placeholder`, `supportingText` and `error` are as they are in a text field. While the
///   list is open the box is drawn as a field with the focus.
/// - **The selected row.** The selected option is marked by its row's fill and the tick at its end: not by a colour
///   alone. The list opens with the selected row in view.
/// - **Where the list goes.** The list opens under the box and stays there: if it does not fit the room below, it is
///   only as tall as that room and scrolls inside it. If there is not room for three of its rows below, it opens above
///   the box. Once it is open it stays on its side as long as there is room for one of its rows, even when the keyboard
///   comes up and leaves less room.
/// - **Search.** `searchable` puts a search field in the list that narrows the options by their labels; the list gets
///   as short as the rows that are left.
/// - **Options.** A `PantrixSelectOption` carries a value, a label and, if wanted, an icon. An option with `enabled:
///   false` stays in the list and is read, but cannot be chosen.
/// - **Groups and a note.** The option's `group` gathers options under their group's name, with how many of them the
///   list holds; a group's head is read as a heading and the arrow keys pass over it. `footer` puts a note under the
///   list in the quiet colour.
/// - **Keyboard.** With a keyboard attached the arrows move through the rows from the selected one on and go round from
///   the last to the first, Home and End go to the first and the last row, and Return and the space bar choose. Escape
///   closes the list.
/// - **Form.** The `PantrixSelect` that takes a `field` gets its choice, its error and its automation key from the
///   form's field.
/// - **Colours and style.** The list's colours are given with `colors` (`PantrixSelectColors`) and the box's with
///   `fieldColors` (`PantrixTextFieldColors`); the list's style with `style` (`PantrixSelectStyle`) and the box's with
///   `fieldStyle` (`PantrixTextFieldStyle`).
/// - **VoiceOver.** The box is a button named by its label: what is chosen is its value, and the supporting text its
///   hint. `accessibilityLabel` gives the name of a select that has no label.
/// - **Automation.** `tagKey` tags the box `Select_<tagKey>`, its list `SelectList_<tagKey>` and its search field
///   `SelectSearch_<tagKey>`. The options are named inside the box: `Select_country.SelectOption_tr`.
enum SelectSamples: DemoSamples {
    static let api = [
        "PantrixSelect", "PantrixSelectOption", "PantrixSelectStyle", "PantrixSelectColors", "PantrixTextFieldStyle",
        "PantrixTextFieldColors"
    ]

    static let examples = [
        DemoExample("One choice") { SelectOneChoiceSample() },
        DemoExample("Searchable") { SelectSearchableSample() },
        DemoExample("Groups and a note") { SelectGroupsSample() },
        DemoExample("Marks, notes and states") { SelectMarksAndStatesSample() },
        DemoExample("Partly disabled") { SelectPartlyDisabledSample() },
        DemoExample("Options with icons") { SelectWithIconsSample() },
        DemoExample("Workspace switcher") { SelectWorkspaceSwitcherSample() },
        DemoExample("Form field") { SelectInAFormSample() },
        DemoExample("Error and disabled") { SelectErrorAndDisabledSample() },
        DemoExample("A long list") { SelectLongListSample() },
        DemoExample("Width") { SelectWidthsSample() },
        DemoExample("Without a label") { SelectWithoutALabelSample() },
        DemoExample("Its own colours") { SelectOwnColorsSample() },
        DemoExample("Style") { SelectOwnStyleSample() },
        DemoExample("In a dialog") { SelectInADialogSample() },
        DemoExample("A sheet in a narrow window", windowed: true) { SelectAdaptiveSample() },
        DemoExample("In a part in another theme") { SelectInTheOtherThemeSample() }
    ]
}

/// At its plainest: the options and a `selected` binding. The box shows what is chosen, and `placeholder` while nothing
/// is; `label` is above the box and `supportingText` below it. The binding here is to a `Country?`, and nil is nothing
/// chosen; a binding to a value that is never nil is taken too.
///
/// Press the box: the list opens under it, as wide as the box, and the box is drawn as a field with the focus. A press
/// on an option chooses it and closes the list; a press outside it and Escape only close it. The card's "Last event"
/// line shows what was chosen last; most of the other examples have the same line.
private struct SelectOneChoiceSample: View {
    @Environment(\.exampleLog) private var log
    @State private var country: Country?

    var body: some View {
        PantrixSelect(
            options: Country.options,
            selected: $country,
            label: String(localized: "Country"),
            placeholder: String(localized: "Choose a country"),
            supportingText: String(localized: "Your invoice is issued with this country's tax."),
            tagKey: "country"
        )
        .frame(maxWidth: 360)
        .onChange(of: country) {
            if let country { log(String(localized: "Country selected: \(country.name)")) }
        }
    }
}

/// A country by its code, which is its key for tests too: the name is another in another language.
private enum Country: String, CaseIterable {
    case tr, de, gb, jp, us

    var name: String {
        switch self {
        case .tr: String(localized: "Türkiye")
        case .de: String(localized: "Germany")
        case .gb: String(localized: "United Kingdom")
        case .jp: String(localized: "Japan")
        case .us: String(localized: "United States of America")
        }
    }

    static var options: [PantrixSelectOption<Country>] {
        allCases.map { PantrixSelectOption(value: $0, label: $0.name, tagKey: $0.rawValue) }
    }
}

/// `searchable: true` puts a search field in the list: as you type, the options narrow to those whose label holds what
/// is typed, and the list gets as short as the rows that are left. `searchPlaceholder` is what the field shows while it
/// is empty.
///
/// The search field waits to be touched, so that no keyboard covers the list as it opens. While it is typed in, the
/// arrows move a mark among the rows that match, and Return chooses the marked row. As soon as something is typed the
/// mark is on the first match. When the keyboard comes up the list stays under the box: the page moves up to leave it
/// room, and the list gets shorter where that is not enough.
private struct SelectSearchableSample: View {
    /// The languages by their keys for tests.
    private static let languages: KeyValuePairs = [
        "kotlin": "Kotlin", "java": "Java", "swift": "Swift", "dart": "Dart", "typescript": "TypeScript",
        "javascript": "JavaScript", "python": "Python", "go": "Go", "rust": "Rust", "csharp": "C#", "ruby": "Ruby"
    ]

    @Environment(\.exampleLog) private var log
    @State private var language: String?

    var body: some View {
        PantrixSelect(
            options: Self.languages.map { PantrixSelectOption(value: $0.value, label: $0.value, tagKey: $0.key) },
            selected: $language,
            label: String(localized: "Select a language (searchable)"),
            placeholder: String(localized: "Choose a language"),
            searchable: true,
            searchPlaceholder: String(localized: "Search languages…"),
            tagKey: "language"
        )
        .frame(maxWidth: 360)
        .onChange(of: language) {
            if let language { log(String(localized: "Language selected: \(language)")) }
        }
    }
}

/// A step's event: custom events and screens, each in its own group (the option's `group`). A group's options are given
/// one after another and stand under the group's name; at the end of the head the list writes how many of that group's
/// options it holds, which drops as a search narrows it. The head is read as a heading, the arrow keys pass over it,
/// and a search does not look in it.
///
/// `footer` puts a quiet note under the list, whatever is searched: here what the list holds. The group heads are set
/// in the style's type, in bold (`PantrixSelectStyle(groupRole:groupWeight:)`).
private struct SelectGroupsSample: View {
    @State private var event = "checkout_started"

    private var events: [PantrixSelectOption<String>] {
        let custom = String(localized: "CUSTOM EVENTS")
        let screens = String(localized: "SCREENS")
        return [
            PantrixSelectOption(value: "app_open", label: "app_open", group: custom, tagKey: "app_open"),
            PantrixSelectOption(
                value: "checkout_started",
                label: "checkout_started",
                group: custom,
                tagKey: "checkout"
            ),
            PantrixSelectOption(value: "payment_failed", label: "payment_failed", group: custom, tagKey: "payment"),
            PantrixSelectOption(value: "home", label: String(localized: "Home"), group: screens, tagKey: "home"),
            PantrixSelectOption(value: "cart", label: String(localized: "Cart"), group: screens, tagKey: "cart")
        ]
    }

    var body: some View {
        PantrixSelect(
            options: events,
            selected: $event,
            label: String(localized: "The step's event"),
            searchable: true,
            searchPlaceholder: String(localized: "Search events…"),
            style: PantrixSelectStyle(groupRole: .caption, groupWeight: .bold),
            tagKey: "step_event",
            footer: { PantrixText(String(localized: "Events sent at least once in the last 30 days")) }
        )
        .frame(maxWidth: 360)
    }
}

/// An invitation's role. Each option has a mark of its own before it (the option's `leading`), here a dot in the role's
/// colour, and under its name what it may do (`supportingText`). The box shows the chosen one's mark; `trailing` puts a
/// quiet note after it.
///
/// The box is narrow, and the list under it wider than it (`PantrixSelectStyle(minListWidth:)`): the lines under the
/// roles fit. The mark stands on the name's line.
///
/// Where a search leaves nothing, `empty` writes words of its own with what was searched. While "Loading" is on
/// (`loading`), rows of placeholders stand at the list's end. In a narrow window, as on an iPhone held upright, the
/// list opens as a sheet (`presentation: .adaptive`), titled by `sheetTitle` and not by the field's label.
private struct SelectMarksAndStatesSample: View {
    @State private var role = "member"
    @State private var isLoading = false

    private var roles: [PantrixSelectOption<String>] {
        [
            PantrixSelectOption(
                value: "admin",
                label: String(localized: "Admin"),
                supportingText: String(localized: "Manages the members and the billing"),
                tagKey: "admin"
            ) {
                PantrixBadge(tone: .danger)
            },
            PantrixSelectOption(
                value: "member",
                label: String(localized: "Member"),
                supportingText: String(localized: "Opens and edits projects"),
                tagKey: "member"
            ) {
                PantrixBadge(tone: .primary)
            },
            PantrixSelectOption(
                value: "viewer",
                label: String(localized: "Viewer"),
                supportingText: String(localized: "Only reads"),
                tagKey: "viewer"
            ) {
                PantrixBadge(tone: .neutral)
            }
        ]
    }

    var body: some View {
        PantrixSwitchButton(checked: $isLoading, label: String(localized: "Loading"), tagKey: "role_loading")
        PantrixSelect(
            options: roles,
            selected: $role,
            label: String(localized: "Role"),
            searchable: true,
            style: PantrixSelectStyle(minListWidth: 280),
            presentation: .adaptive,
            loading: isLoading,
            sheetTitle: String(localized: "Pick the invitation's role"),
            tagKey: "invite_role",
            trailing: {
                PantrixText(role == "admin" ? String(localized: "Full access") : String(localized: "Limited"))
            },
            empty: { query in PantrixText(String(localized: "No role matches “\(query)”")) }
        )
        .frame(width: 220)
    }
}

/// `PantrixSelectOption(enabled: false)` disables a single option. The option stays in the list and is read, but it is
/// written in the disabled colour, a press on it does nothing and the arrow keys skip it: it is not taken out of the
/// list, so that what cannot be chosen is known to be there too.
private struct SelectPartlyDisabledSample: View {
    @Environment(\.exampleLog) private var log
    @State private var chosen: String?

    private var options: [PantrixSelectOption<String>] {
        [
            PantrixSelectOption(value: "active_1", label: String(localized: "Active option 1"), tagKey: "active_1"),
            PantrixSelectOption(
                value: "disabled_1",
                label: String(localized: "Disabled option"),
                enabled: false,
                tagKey: "disabled_1"
            ),
            PantrixSelectOption(value: "active_2", label: String(localized: "Active option 2"), tagKey: "active_2"),
            PantrixSelectOption(
                value: "disabled_2",
                label: String(localized: "Disabled option 2"),
                enabled: false,
                tagKey: "disabled_2"
            )
        ]
    }

    var body: some View {
        PantrixSelect(
            options: options,
            selected: $chosen,
            label: String(localized: "Option"),
            placeholder: String(localized: "Choose an option"),
            tagKey: "partly_disabled"
        )
        .frame(maxWidth: 360)
        .onChange(of: chosen) {
            if let option = options.first(where: { $0.value == chosen }) {
                log(String(localized: "Selected: \(option.label)"))
            }
        }
    }
}

/// `PantrixSelectOption(icon:)` puts an icon at the start of the option: the icon is in the label's colour, and
/// VoiceOver passes over it. The selected row is marked by its fill and by the tick at its end. The box shows the icon
/// of what is chosen before its label.
private struct SelectWithIconsSample: View {
    @Environment(\.exampleLog) private var log
    @State private var folder = Folder.documents

    var body: some View {
        PantrixSelect(
            options: Folder.allCases.map {
                PantrixSelectOption(value: $0, label: $0.name, icon: $0.icon, tagKey: $0.rawValue)
            },
            selected: $folder,
            label: String(localized: "Folder"),
            tagKey: "folder"
        )
        .frame(maxWidth: 360)
        .onChange(of: folder) { log(String(localized: "Folder selected: \(folder.name)")) }
    }
}

/// A folder: its name, and the icon before it.
private enum Folder: String, CaseIterable {
    case documents, favourites, inbox

    var name: String {
        switch self {
        case .documents: String(localized: "Documents")
        case .favourites: String(localized: "Favourites")
        case .inbox: String(localized: "Inbox")
        }
    }

    var icon: PantrixVector {
        switch self {
        case .documents: .folder
        case .favourites: .star
        case .inbox: .inbox
        }
    }
}

/// This is not a `PantrixSelect`. The box of a `PantrixSelect` is a text field's, with one line in it, and its list
/// holds options alone; when a trigger of the app's own and an action row under the rows are needed, the switcher is
/// built with `PantrixPopover` and these are written as the popover's content: with `PantrixTextField`, `PantrixAvatar`
/// and `PantrixDivider`.
///
/// The trigger is a row with an avatar, a name and a plan. The panel that opens has a search field, a heading, rows
/// with an avatar and a second line of text, a tick at the end of the selected row and, at the bottom, a row that
/// creates a new workspace. A press on a row selects it and closes the panel; the search starts empty each time the
/// panel opens.
private struct SelectWorkspaceSwitcherSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false
    @State private var query = ""
    @State private var current = SelectWorkspace.all[0]

    private var found: [SelectWorkspace] {
        let typed = query.trimmingCharacters(in: .whitespaces)
        return SelectWorkspace.all.filter { theme.locale.contains($0.name, typed) }
    }

    /// Whether the panel is open, as the popover knows it: it sets it as a press outside or Escape closes the panel.
    private var isShown: Binding<Bool> {
        Binding {
            isOpen
        } set: {
            isOpen = $0
            log(String(localized: "Workspace panel closed"))
        }
    }

    var body: some View {
        PantrixPopover(
            visible: isShown,
            alignment: .start,
            style: PantrixPopoverStyle(minWidth: 280, maxWidth: 280, maxHeight: 400),
            tagKey: "workspace"
        ) {
            SelectWorkspaceTrigger(workspace: current) {
                // Emptied as the panel opens and not as it closes: the list inside does not move while the panel fades.
                query = ""
                isOpen = true
            }
        } content: {
            PantrixTextField(
                text: $query,
                placeholder: String(localized: "Search workspaces…"),
                accessibilityLabel: String(localized: "Search workspaces"),
                tagKey: "workspace_search"
            )
            PantrixText(
                String(localized: "Workspaces"),
                style: theme.typography.label,
                color: theme.colors.textSecondary
            )
            if found.isEmpty {
                PantrixText(String(localized: "No workspaces match"), color: theme.colors.textSecondary)
            }
            ForEach(found, id: \.key) { workspace in
                SelectWorkspaceRow(workspace: workspace, isSelected: workspace == current) {
                    current = workspace
                    isOpen = false
                    log(String(localized: "Workspace: \(workspace.name)"))
                }
            }
            PantrixDivider()
            SelectWorkspaceCreateRow {
                isOpen = false
                log(String(localized: "Create workspace was pressed"))
            }
        }
    }
}

/// The trigger: the selected workspace's avatar, name and plan. A press opens the panel.
private struct SelectWorkspaceTrigger: View {
    @Environment(\.pantrixTheme) private var theme
    let workspace: SelectWorkspace
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: theme.spacing.sm) {
                PantrixAvatar(accessibilityLabel: nil, initials: workspace.initials, tone: .primary)
                VStack(alignment: .leading, spacing: 0) {
                    PantrixText(workspace.name, style: theme.typography.label, maxLines: 1)
                    PantrixText(
                        workspace.plan,
                        style: theme.typography.footnote,
                        color: theme.colors.textSecondary
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                PantrixIcon(.chevronDown, tint: theme.colors.textSecondary)
            }
            .padding(theme.spacing.sm)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .pantrixTestTag("workspace_trigger")
        .frame(maxWidth: 280)
    }
}

/// A workspace's row: its avatar, its name, how many projects it holds and, where it is selected, a tick at the end.
private struct SelectWorkspaceRow: View {
    @Environment(\.pantrixTheme) private var theme
    let workspace: SelectWorkspace
    let isSelected: Bool
    let action: () -> Void

    private var projects: String {
        workspace.projects == 1
            ? String(localized: "1 project") : String(localized: "\(workspace.projects) projects")
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: theme.spacing.sm) {
                PantrixAvatar(accessibilityLabel: nil, initials: workspace.initials, tone: .primary)
                VStack(alignment: .leading, spacing: 0) {
                    PantrixText(workspace.name, style: theme.typography.label, maxLines: 1)
                    PantrixText(
                        projects,
                        style: theme.typography.footnote,
                        color: theme.colors.textSecondary
                    )
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if isSelected { PantrixIcon(.check, tint: theme.colors.primary.color) }
            }
            .padding(.vertical, theme.spacing.xs)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .pantrixTestTag("workspace_\(workspace.key)")
    }
}

/// The action row at the panel's bottom, which creates a new workspace.
private struct SelectWorkspaceCreateRow: View {
    @Environment(\.pantrixTheme) private var theme
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: theme.spacing.sm) {
                PantrixIcon(.plus)
                PantrixText(String(localized: "Create workspace"), style: theme.typography.label)
            }
            .frame(maxWidth: .infinity, minHeight: theme.platform.minTouchTarget, alignment: .leading)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .pantrixTestTag("workspace_create")
    }
}

/// A workspace: its key for tests, its name, its initials, its plan and how many projects it holds.
private struct SelectWorkspace: Hashable {
    let key: String
    let name: String
    let initials: String
    let isFree: Bool
    let projects: Int

    var plan: String { isFree ? String(localized: "free") : "pro" }

    static let all = [
        SelectWorkspace(key: "rorty_live", name: "Rorty LIVE", initials: "RL", isFree: true, projects: 4),
        SelectWorkspace(key: "rorty_staging", name: "Rorty Staging", initials: "RS", isFree: true, projects: 2),
        SelectWorkspace(key: "pantrix_labs", name: "Pantrix Labs", initials: "PL", isFree: false, projects: 7)
    ]
}

/// The `PantrixSelect` that takes a `field` is bound to a form's field: the field's value is the choice, its error
/// takes the place of the supporting text, and its name is the automation key (`Select_plan`). A choice that has to be
/// made is built with a field that starts at nil and the rule `.required`.
///
/// Press "Send" without picking anything: the rule's message takes the place of the supporting text, and the select is
/// brought into view. A choice changes the field and is checked at once: once a plan is chosen the message goes away.
/// "Reset" takes the form back to the start.
private struct SelectInAFormSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var form = PantrixFormState()

    var body: some View {
        let plan = form.field("plan", Plan?.none, .required(String(localized: "Choose a plan to continue")))
        PantrixSelect(
            field: plan,
            options: Plan.options,
            label: String(localized: "Plan"),
            placeholder: String(localized: "Choose a plan"),
            supportingText: String(localized: "You can change it later.")
        )
        .frame(maxWidth: 360)
        HStack(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Send"), form: form, tagKey: "submit_plan") {
                Task { await form.submit { log(String(localized: "Form sent: \(plan.value?.name ?? "")")) } }
            }
            PantrixButton(String(localized: "Reset"), variant: .text, tagKey: "reset_plan") {
                form.reset()
                log(String(localized: "Form reset"))
            }
        }
    }
}

/// A plan of a product. Its key for tests is the same in every language, and its name is not.
private enum Plan: String, CaseIterable {
    case free, pro, team

    var name: String {
        switch self {
        case .free: String(localized: "Free")
        case .pro: "Pro"
        case .team: String(localized: "Team")
        }
    }

    static var options: [PantrixSelectOption<Plan>] {
        allCases.map { PantrixSelectOption(value: $0, label: $0.name, tagKey: $0.rawValue) }
    }
}

/// `error: true` turns the box's border, its label and the text below it to the theme's `danger` role; VoiceOver reads
/// the text below with the select's name. `.disabled(true)` draws the box in the disabled colours: the box takes no
/// focus and the list does not open.
///
/// Both are drawn as a text field is in those states. A disabled select still shows what is selected.
private struct SelectErrorAndDisabledSample: View {
    var body: some View {
        PantrixSelect(
            options: Plan.options,
            selected: .constant(nil),
            label: String(localized: "Plan"),
            placeholder: String(localized: "Choose a plan"),
            supportingText: String(localized: "Choose a plan to continue"),
            error: true,
            tagKey: "plan_in_error"
        )
        .frame(maxWidth: 360)
        PantrixSelect(
            options: Plan.options,
            selected: .constant(.team),
            label: String(localized: "Plan"),
            supportingText: String(localized: "Only an administrator can change the plan."),
            tagKey: "plan_disabled"
        )
        .disabled(true)
        .frame(maxWidth: 360)
    }
}

/// When the options pass the list's tallest height, the list scrolls. The list opens with the selected row in view near
/// its middle: here the thirty-sixth of sixty years is selected, and the list opens already scrolled to it.
///
/// No row shows the focus as the list opens; the first arrow key moves on from the selected row.
private struct SelectLongListSample: View {
    @Environment(\.exampleLog) private var log
    @State private var year = 1995

    var body: some View {
        PantrixSelect(
            options: (1960..<2020).map { PantrixSelectOption(value: $0, label: String($0), tagKey: String($0)) },
            selected: $year,
            label: String(localized: "Year of birth"),
            tagKey: "year"
        )
        .frame(maxWidth: 360)
        .onChange(of: year) { log(String(localized: "Year selected: \(String(year))")) }
    }
}

/// A select given no width is as wide as the room it stands in, as a text field is: the first box is like this. Two of
/// them in a row share it: the boxes in the middle. In the other examples `.frame(maxWidth: 360)` keeps the select from
/// getting wider than that on an iPad.
///
/// The box at the bottom is given `.fixedSize(horizontal: true, vertical: false)`: the select is asked how wide it
/// would be, and answers with what its options need. The box is as wide as its longest option and no wider, and stays
/// so whichever is chosen. A select in a toolbar or in a table's foot is built this way: the select of
/// `PantrixPageSize` is one too. Choose another currency: the box stands still.
///
/// The list is always as wide as its box. A label that does not fit the box is cut off on one line; in the box that is
/// as wide as its options no option is cut, nor in its row of the list.
private struct SelectWidthsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var alone = Currency.usd
    @State private var from = Currency.lira
    @State private var to = Currency.eur
    @State private var fitted = Currency.gbp

    var body: some View {
        PantrixSelect(
            options: Currency.options,
            selected: $alone,
            label: String(localized: "Currency"),
            tagKey: "currency"
        )
        .onChange(of: alone) { log(String(localized: "Currency: \(alone.name)")) }
        HStack(spacing: theme.spacing.sm) {
            PantrixSelect(
                options: Currency.options,
                selected: $from,
                label: String(localized: "Source"),
                tagKey: "currency_from"
            )
            .onChange(of: from) { log(String(localized: "Source currency: \(from.name)")) }
            PantrixSelect(
                options: Currency.options,
                selected: $to,
                label: String(localized: "Target"),
                tagKey: "currency_to"
            )
            .onChange(of: to) { log(String(localized: "Target currency: \(to.name)")) }
        }
        .frame(maxWidth: 480)
        PantrixSelect(
            options: Currency.options,
            selected: $fitted,
            accessibilityLabel: String(localized: "Currency"),
            tagKey: "currency_fitted"
        )
        .fixedSize(horizontal: true, vertical: false)
        .onChange(of: fitted) { log(String(localized: "In the box as wide as its options: \(fitted.name)")) }
    }
}

/// A currency by its code, which is its key for tests too.
private enum Currency: String, CaseIterable {
    case lira = "try"
    case eur, usd, gbp

    var name: String {
        switch self {
        case .lira: String(localized: "Turkish lira")
        case .eur: String(localized: "Euro")
        case .usd: String(localized: "US dollar")
        case .gbp: String(localized: "Pound sterling")
        }
    }

    static var options: [PantrixSelectOption<Currency>] {
        allCases.map { PantrixSelectOption(value: $0, label: $0.name, tagKey: $0.rawValue) }
    }
}

/// A select in a toolbar or at the head of a list has no label. `accessibilityLabel` tells VoiceOver its name; the list
/// that opens has that name too.
///
/// When no label is given, no room is kept above the box: the select takes only as much room as its box. This one is no
/// wider than its options need, as in the example above.
private struct SelectWithoutALabelSample: View {
    @State private var sort = "newest"

    var body: some View {
        PantrixSelect(
            options: [
                PantrixSelectOption(value: "newest", label: String(localized: "Newest"), tagKey: "newest"),
                PantrixSelectOption(value: "cheapest", label: String(localized: "Cheapest"), tagKey: "cheapest"),
                PantrixSelectOption(value: "nearest", label: String(localized: "Nearest"), tagKey: "nearest")
            ],
            selected: $sort,
            accessibilityLabel: String(localized: "Sort order"),
            tagKey: "sort"
        )
        .fixedSize(horizontal: true, vertical: false)
    }
}

/// `colors` is the list's colours and `fieldColors` the box's; both change only the fields that are given, and what is
/// not given stays the theme's. Here the selected row's fill and text (`PantrixSelectColors`) and the box's focused
/// border (`PantrixTextFieldColors`) are in the app's own colour.
///
/// Open the list: the box's border is in the app's purple, and the selected row in that purple's soft fill. A disabled
/// select is drawn in the theme's disabled colours, even when colours are given.
private struct SelectOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var plan = Plan.pro

    var body: some View {
        let own = theme.ownColor
        PantrixSelect(
            options: Plan.options,
            selected: $plan,
            label: String(localized: "Plan"),
            colors: PantrixSelectColors(selectedContainer: own.container, selectedContent: own.onContainer),
            fieldColors: PantrixTextFieldColors(focusedBorder: own.color),
            tagKey: "own_plan"
        )
        .frame(maxWidth: 360)
        .onChange(of: plan) { log(String(localized: "Plan selected: \(plan.name)")) }
    }
}

/// `style` is the list's geometry and `fieldStyle` the box's. Here the list's rows are 56 points tall (`itemHeight`),
/// the list is 180 points at its tallest and the options that do not fit scroll inside it (`maxHeight`), and there is a
/// 12-point gap between it and the box (`gap`). The box's corners are fully round: `PantrixTextFieldStyle(shape:
/// .full)`.
///
/// Only the fields that are given change; the rest comes from the theme's style. The list is as wide as its box unless
/// `minListWidth` asks for more, and a row is never shorter than the 44 points a finger needs.
private struct SelectOwnStyleSample: View {
    @State private var currency = Currency.lira

    var body: some View {
        PantrixSelect(
            options: Currency.options,
            selected: $currency,
            label: String(localized: "Currency"),
            style: PantrixSelectStyle(maxHeight: 180, gap: 12, itemHeight: 56),
            fieldStyle: PantrixTextFieldStyle(shape: .full),
            tagKey: "styled_currency"
        )
        .frame(maxWidth: 360)
    }
}

/// A select inside a dialog: the list opens over the dialog. A press outside the list closes the list alone, and the
/// dialog stays open; the next press outside the dialog closes the dialog.
///
/// Press "Edit address", open the list and press beside the dialog twice: first the list closes, then the dialog. The
/// select here is searchable.
private struct SelectInADialogSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isOpen = false
    @State private var country = Country.tr

    var body: some View {
        PantrixButton(String(localized: "Edit address"), variant: .outline, tagKey: "open_address_dialog") {
            isOpen = true
        }
        .pantrixDialog(
            visible: $isOpen,
            title: String(localized: "Delivery address"),
            message: String(localized: "Choose the country the order will be sent to."),
            tagKey: "address_dialog"
        ) {
            PantrixButton(String(localized: "OK"), variant: .text, tagKey: "close_address_dialog") { isOpen = false }
        } content: {
            PantrixSelect(
                options: Country.options,
                selected: $country,
                label: String(localized: "Country"),
                searchable: true,
                searchPlaceholder: String(localized: "Search countries…"),
                tagKey: "delivery_country"
            )
        }
        .onChange(of: isOpen) { if !isOpen { log(String(localized: "Address dialog closed")) } }
        .onChange(of: country) { log(String(localized: "Delivery country: \(country.name)")) }
    }
}

/// `presentation: .adaptive`: in a narrow window the list is a sheet from the bottom, its title the field's label and
/// its rows as wide as the sheet; in a wider one it is under the box. Pick "Narrow" and press the field. The default,
/// `.popover`, is under the box in every window; `PantrixMultiSelect` takes the same parameter.
private struct SelectAdaptiveSample: View {
    @State private var city: String?

    private var cities: [String] {
        [String(localized: "Istanbul"), "Ankara", String(localized: "Izmir"), "Bursa", "Antalya"]
    }

    var body: some View {
        PantrixSelect(
            options: cities.map { PantrixSelectOption(value: $0, label: $0) },
            selected: $city,
            label: String(localized: "City"),
            presentation: .adaptive,
            tagKey: "adaptive_city"
        )
        // The card's window is as tall as the example: it is kept tall so that a sheet opened in it has room.
        .frame(height: 400, alignment: .top)
    }
}

/// The list is in the colours of the theme it is called in. The part here is a second theme in the opposite colours to
/// the page (`PantrixTheme(darkTheme:)`): dark if the page is light, light if it is dark. The select is called inside
/// that theme, so both its box and the list it opens are in that theme's colours.
///
/// A theme draws no ground: the part's ground is the `PantrixSurface` inside the theme. This is the last example on the
/// page: when there is no room left below it, the list opens above the box.
private struct SelectInTheOtherThemeSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var plan: Plan?

    var body: some View {
        PantrixTheme(darkTheme: !theme.isDark) {
            PantrixSurface {
                PantrixSelect(
                    options: Plan.options,
                    selected: $plan,
                    label: String(localized: "Plan"),
                    placeholder: String(localized: "Choose a plan"),
                    tagKey: "plan_in_part"
                )
                .padding(theme.spacing.md)
            }
            .frame(maxWidth: 392)
        }
        .onChange(of: plan) {
            if let plan { log(String(localized: "Plan selected in the part: \(plan.name)")) }
        }
    }
}
