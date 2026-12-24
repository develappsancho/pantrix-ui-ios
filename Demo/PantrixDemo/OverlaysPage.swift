import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What opens over a page: dialogs, sheets, popovers.
struct OverlaysPage: View {
    @State private var snackbars = PantrixSnackbarState()

    var body: some View {
        ZStack {
            page.environment(\.pantrixSnackbars, snackbars)
            PantrixSnackbarHost(snackbars)
        }
    }

    private var page: some View {
        Page("Overlays") {
            Part("Dialogs") { Dialogs() }
            Part("Sheets") { Sheets() }
            Part("Popovers") { Popovers() }
            Part("Menus") { Menus() }
            Part("Commands") { Commands() }
            Part("Selects") { Selects() }
            Part("Snackbars") { Snackbars() }
            Part("Diagnostics") { Diagnostics() }
        }
    }
}

private struct Dialogs: View {
    @State private var isDeleting = false
    @State private var isRenaming = false
    @State private var isReading = false
    @State private var name = "report.pdf"
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack {
            PantrixButton(String(localized: "Delete"), variant: .outline, tagKey: "delete") { isDeleting = true }
            PantrixButton(String(localized: "Rename"), variant: .outline, tagKey: "rename") { isRenaming = true }
            PantrixButton(String(localized: "Terms"), variant: .outline, tagKey: "terms") { isReading = true }
        }
        .pantrixDialog(
            visible: $isDeleting,
            title: String(localized: "Delete this file?"),
            message: String(localized: "It cannot be brought back."),
            icon: .delete,
            tagKey: "delete"
        ) {
            PantrixButton(String(localized: "Cancel"), variant: .text, tagKey: "cancel") { isDeleting = false }
            PantrixButton(String(localized: "Delete"), tagKey: "confirm") { isDeleting = false }
        }
        .pantrixDialog(visible: $isRenaming, title: String(localized: "Rename the file"), tagKey: "rename") {
            PantrixButton(String(localized: "Cancel"), variant: .text, tagKey: "rename_cancel") { isRenaming = false }
            PantrixButton(String(localized: "Rename"), tagKey: "rename_confirm") { isRenaming = false }
        } content: {
            PantrixTextField(text: $name, label: String(localized: "Name"), tagKey: "file_name")
        }
        .pantrixModal(visible: $isReading, paneTitle: String(localized: "Terms of use"), tagKey: "terms") {
            PantrixSurface(shape: theme.shapes.lg) {
                PantrixText(String(localized: "Accept the terms of use to go on.")).padding(theme.spacing.lg)
            }
        }
    }
}

private struct Sheets: View {
    @State private var opened: PantrixSheetEdge?
    @State private var isHalf = false
    @State private var sort = 0
    @State private var note = ""
    @Environment(\.pantrixTheme) private var theme

    private func isOpen(_ edge: PantrixSheetEdge) -> Binding<Bool> {
        Binding {
            opened == edge
        } set: {
            if !$0 { opened = nil }
        }
    }

    var body: some View {
        HStack {
            PantrixButton(String(localized: "Sort"), variant: .outline, tagKey: "sheet_bottom") { opened = .bottom }
            PantrixButton(String(localized: "Orders"), variant: .outline, tagKey: "sheet_half") { isHalf = true }
            PantrixButton(String(localized: "Details"), variant: .outline, tagKey: "sheet_end") { opened = .end }
            PantrixButton(String(localized: "Form"), variant: .outline, tagKey: "sheet_adaptive") { opened = .adaptive }
        }
        .pantrixSheet(visible: isOpen(.bottom), title: String(localized: "Sort by"), tagKey: "sort") {
            VStack(alignment: .leading) {
                ForEach(0..<3) { index in
                    PantrixRadioButton(selected: sort == index, label: "\(index + 1)", tagKey: "sort_\(index + 1)") {
                        sort = index
                    }
                }
            }
            .padding(.horizontal, theme.spacing.lg)
        }
        .pantrixSheet(visible: $isHalf, title: String(localized: "Orders"), halfOpen: true, tagKey: "orders") {
            ForEach(1..<41) { number in
                PantrixText(verbatimOrder(number)).padding(theme.spacing.lg)
            }
        }
        .pantrixSheet(visible: isOpen(.end), title: String(localized: "Details"), edge: .end, tagKey: "details") {
            PantrixText(String(localized: "It cannot be brought back.")).padding(theme.spacing.lg)
        }
        .pantrixSheet(visible: isOpen(.adaptive), title: String(localized: "Form"), edge: .adaptive, tagKey: "form") {
            PantrixTextArea(text: $note, label: String(localized: "Note"), tagKey: "note").padding(theme.spacing.lg)
        }
    }

    private func verbatimOrder(_ number: Int) -> String { "#\(1_000 + number)" }
}

private struct Popovers: View {
    @State private var isExplained = false
    @State private var isFiltering = false
    @State private var inStock = true

    var body: some View {
        HStack {
            PantrixPopover(
                visible: $isExplained,
                alignment: .start,
                title: String(localized: "Awaiting payment"),
                tagKey: "status"
            ) {
                PantrixButton(String(localized: "Status"), variant: .outline, tagKey: "status") { isExplained = true }
            } content: {
                PantrixText(String(localized: "The order leaves once the payment is in."))
            }
            Spacer()
            PantrixPopover(
                visible: $isFiltering,
                side: .top,
                alignment: .end,
                presentation: .adaptive,
                tagKey: "filters"
            ) {
                PantrixButton(String(localized: "Filters"), variant: .outline, tagKey: "filters") { isFiltering = true }
            } content: {
                PantrixSwitchButton(checked: $inStock, label: String(localized: "In stock"), tagKey: "in_stock")
            }
        }
    }
}

private struct Menus: View {
    @State private var isOpen = false
    @State private var isInASheet = false
    @State private var isSortedByName = true

    var body: some View {
        HStack {
            PantrixMenu(visible: $isOpen, presentation: .popover, tagKey: "file") {
                PantrixButton(String(localized: "File"), variant: .outline, tagKey: "file") { isOpen = true }
            } content: {
                rows
            }
            PantrixMenu(visible: $isInASheet, title: String(localized: "File"), tagKey: "file_sheet") {
                PantrixButton(String(localized: "In a sheet"), variant: .outline, tagKey: "file_sheet") {
                    isInASheet = true
                }
            } content: {
                rows
            }
            Spacer()
            PantrixTooltip(String(localized: "Refresh"), tagKey: "refresh") {
                PantrixIconButton(.refresh, accessibilityLabel: String(localized: "Refresh"), tagKey: "refresh") {}
            }
        }
    }

    @ViewBuilder
    private var rows: some View {
        PantrixMenuItem(String(localized: "Copy"), icon: .copy, shortcut: "⌘C", tagKey: "copy") {}
        PantrixMenuItem(String(localized: "Sort by name"), selected: isSortedByName, tagKey: "sort") {
            isSortedByName.toggle()
        }
        PantrixDivider()
        PantrixMenuItem(String(localized: "Delete"), icon: .delete, destructive: true, tagKey: "delete") {}
    }
}

private struct Selects: View {
    @State private var country: String?
    @State private var plan = 1
    @State private var days: Set<Int> = [1, 3]

    private let countries = [
        "Argentina", "Brazil", "Canada", "Denmark", "Egypt", "Finland", "Germany", "Hungary", "India", "Japan",
        "Kenya", "Latvia", "Mexico", "Norway", "Türkiye"
    ]

    var body: some View {
        PantrixSelect(
            options: countries.map { .init(value: $0, label: $0, tagKey: $0) },
            selected: $country,
            label: String(localized: "Country"),
            placeholder: String(localized: "Choose a country"),
            searchable: true,
            tagKey: "country"
        )
        PantrixSelect(
            options: (1..<4).map {
                .init(
                    value: $0,
                    label: "\($0)",
                    icon: .star,
                    enabled: $0 < 3,
                    supportingText: String(localized: "The order leaves once the payment is in.")
                )
            },
            selected: $plan,
            label: String(localized: "Plan"),
            presentation: .adaptive,
            tagKey: "plan"
        )
        PantrixMultiSelect(
            options: (1..<8).map { .init(value: $0, label: "\($0)") },
            selected: $days,
            label: String(localized: "Open days"),
            tagKey: "days"
        )
    }
}

private struct Commands: View {
    @State private var isOpen = false
    @State private var last = ""

    var body: some View {
        PantrixButton(String(localized: "Search the commands"), variant: .outline, tagKey: "commands") { isOpen = true }
            .pantrixCommandPalette(
                visible: $isOpen,
                commands: [
                    .init(
                        key: "new",
                        label: String(localized: "New file"),
                        group: String(localized: "File"),
                        icon: .plus,
                        shortcut: PantrixShortcut("n", command: true)
                    ),
                    .init(
                        key: "save",
                        label: String(localized: "Save"),
                        group: String(localized: "File"),
                        enabled: false
                    ),
                    .init(key: "search", label: String(localized: "Search"), icon: .search),
                    .init(key: "settings", label: String(localized: "Settings"), icon: .settings)
                ],
                tagKey: "commands"
            ) { command in
                isOpen = false
                last = command.label
            }
        if !last.isEmpty { PantrixText(last) }
    }
}

/// A part of the page with a button that does not read, and what the checks say of it.
private struct Diagnostics: View {
    @State private var findings = PantrixFindings()

    var body: some View {
        PantrixTheme(diagnostics: findings) {
            PantrixDiagnosticsInspector(findings: findings) {
                PantrixButton(
                    String(localized: "It hardly reads"),
                    colors: PantrixButtonColors(container: Color(white: 0.6), content: Color(white: 0.8)),
                    tagKey: "pale"
                ) {}
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            }
            .frame(height: 140)
        }
    }
}

private struct Snackbars: View {
    @Environment(\.pantrixSnackbars) private var snackbars

    var body: some View {
        HStack {
            PantrixButton(String(localized: "Archive"), variant: .outline, tagKey: "archive") {
                Task {
                    await snackbars?.show(
                        String(localized: "Conversation archived"),
                        actionLabel: String(localized: "Undo"),
                        tagKey: "archived"
                    )
                }
            }
            PantrixButton(String(localized: "Save"), variant: .outline, tagKey: "save") {
                Task { await snackbars?.show(String(localized: "Saved"), tone: .success, tagKey: "saved") }
            }
        }
    }
}
