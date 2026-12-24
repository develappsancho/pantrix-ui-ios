import PantrixFoundation
import SwiftUI

@testable import PantrixComponents

extension Scene {
    nonisolated static var overlays: [Scene] {
        [
            Scene("PantrixSnackbarHost", hasFields: true, gaps: 2) { SnackbarHostScene() },
            Scene("PantrixDialog", hasFields: true, gaps: 5) { DialogScene() },
            Scene("PantrixCommandPalette", hasFields: true) { CommandPaletteScene() },
            Scene("PantrixModal") { ModalScene() },
            Scene("PantrixSheet", hasFields: true) { SheetScene() },
            Scene("PantrixPopover", hasFields: true) { PopoverScene() },
            Scene("PantrixTooltip") { TooltipScene() }, Scene("PantrixMenu", hasFields: true) { MenuScene() },
            Scene("PantrixSelect", hasFields: true) { SelectScene() },
            Scene("PantrixMultiSelect", hasFields: true) { MultiSelectScene() },
            Scene("PantrixDiagnosticsInspector", hasFields: true) { DiagnosticsInspectorScene() }
        ]
    }
}

private struct SnackbarHostScene: View {
    private let snackbars: [(PantrixSnackbarTone, String, String)] = [
        (.neutral, "Conversation archived", "Undo"), (.primary, "A new version is ready", "Update"),
        (.info, "Syncing pauses on mobile data", "Settings"), (.success, "Changes saved", "View"),
        (.warning, "Storage is almost full", "Manage"), (.danger, "The upload failed", "Retry")
    ]
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            ForEach(snackbars, id: \.1) { tone, message, action in
                ShownSnackbar(message: message, action: action, tone: tone).frame(height: 104)
            }
        }
        .background(theme.colors.background)
    }
}

struct ShownSnackbar: View {
    let message: String
    let action: String
    var tone = PantrixSnackbarTone.neutral
    @State private var state = PantrixSnackbarState()

    var body: some View {
        PantrixSnackbarHost(state).task { await state.show(message, actionLabel: action, tone: tone) }
    }
}

/// The theme's scrim over the page, with a card on it.
private struct OnScrim<Card: View>: View {
    @Environment(\.pantrixTheme) private var theme
    @ViewBuilder let card: Card

    var body: some View {
        card.padding(theme.spacing.lg).frame(maxWidth: .infinity).background(theme.colors.scrim)
    }
}

private struct DialogScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let style = theme.style(PantrixDialogStyle.self)
        let paint = DialogPaint(nil, in: theme.colors)
        VStack(spacing: 0) {
            OnScrim {
                DialogCard(
                    head: DialogHead(title: "Delete this file?", message: "It is removed from every device."),
                    style: style,
                    paint: paint
                ) {
                    PantrixButton("Cancel", variant: .text) {}
                    PantrixButton("Delete", variant: .destructive) {}
                } content: {
                    EmptyView()
                }
            }
            OnScrim {
                DialogCard(
                    head: DialogHead(
                        title: "Replace the file?",
                        message: "A file named Report.pdf is here already.",
                        icon: .warning
                    ),
                    style: style,
                    paint: paint
                ) {
                    PantrixButton("Cancel", variant: .text) {}
                    PantrixButton("Keep both", variant: .outline) {}
                    PantrixButton("Replace") {}
                } content: {
                    PantrixCheckbox(checked: .constant(true), label: "Do this for every file")
                }
            }
        }
        .background(theme.colors.background)
    }
}

private struct CommandPaletteScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        OnScrim {
            CommandPanel(
                parts: PaletteParts(commands: [
                    PantrixCommand(
                        key: "new",
                        label: "New file",
                        group: "File",
                        icon: .plus,
                        shortcut: PantrixShortcut("n", command: true)
                    ), PantrixCommand(key: "delete", label: "Delete", group: "File", enabled: false),
                    PantrixCommand(
                        key: "zoom",
                        label: "Zoom in",
                        group: "View",
                        icon: .zoomIn,
                        shortcut: PantrixShortcut("=", command: true)
                    ),
                    PantrixCommand(
                        key: "search",
                        label: "Search files",
                        icon: .search,
                        shortcut: PantrixShortcut("f", command: true, shift: true)
                    )
                ]),
                look: PaletteLook(
                    style: theme.style(PantrixCommandPaletteStyle.self),
                    paint: CommandPalettePaint(nil, in: theme.colors),
                    tag: nil
                ),
                query: .constant(""),
                takesFocus: false,
                onCancel: {},
                onRun: { _, _ in }
            )
        }
        .background(theme.colors.background)
    }
}

private struct ModalScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            onTheScrim(.top) {
                PantrixSurface(shape: theme.shapes.lg, elevation: theme.elevation.lg) {
                    VStack(spacing: 0) {
                        PantrixListItem("Installation", action: {}, leading: { PantrixIcon(.file) })
                        PantrixListItem("Themes", selected: true, action: {}, leading: { PantrixIcon(.file) })
                    }
                    .padding(theme.spacing.sm)
                }
            }
            onTheScrim(.center) {
                PantrixSurface(shape: theme.shapes.lg) {
                    PantrixText("Accept the terms of use to go on.").padding(theme.spacing.lg)
                }
            }
        }
        .background(theme.colors.background)
    }

    private func onTheScrim(_ alignment: Alignment, @ViewBuilder _ content: () -> some View) -> some View {
        content()
            .padding(theme.spacing.xl)
            .frame(maxWidth: .infinity)
            .frame(height: 200, alignment: alignment)
            .background(theme.colors.scrim)
    }
}

private struct SheetScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let style = theme.style(PantrixSheetStyle.self)
        VStack(spacing: 0) {
            sheet("Sort by", .bottom, style) {
                PantrixRadioGroup(
                    options: [
                        .init(value: "name", label: "Name"), .init(value: "date", label: "Date modified"),
                        .init(value: "size", label: "Size")
                    ],
                    selected: .constant("name")
                )
                .padding(.horizontal, theme.spacing.lg)
            }
            .padding(.top, theme.spacing.xl)
            .background(theme.colors.scrim)
            sheet("Report.pdf", .end, style) {
                PantrixText("PDF document, 2.4 MB").padding(.horizontal, theme.spacing.lg)
            }
            .padding(.leading, style.margin)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .frame(height: 200)
            .background(theme.colors.scrim)
            sheet("Docs", .start, style) { PantrixText("Installation").padding(.horizontal, theme.spacing.lg) }
                .padding(.trailing, style.margin)
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(height: 200)
                .background(theme.colors.scrim)
        }
        .background(theme.colors.background)
    }

    private func sheet(
        _ title: String,
        _ edge: PantrixSheetEdge,
        _ style: PantrixSheetStyle,
        @ViewBuilder _ content: @escaping () -> some View
    ) -> some View {
        SheetSurface(
            isShown: true,
            sheet: SheetTraits(title: title, edge: edge).along(edge),
            style: style,
            paint: SheetPaint(nil, in: theme.colors),
            onDismiss: { _ in },
            titleTrailing: { EmptyView() },
            content: content
        )
    }
}

private struct PopoverScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let style = theme.style(PantrixPopoverStyle.self)
        let paint = PopoverPaint(nil, in: theme.colors)
        let spacing = theme.spacing
        VStack(alignment: .leading, spacing: style.gap) {
            PantrixButton("Details", variant: .outline) {}
            PopoverSurface(title: "Delivery", style: style, paint: paint, padding: style.padding ?? spacing.lg) {
                PantrixText("Arrives on Tuesday between 9 and 12.")
                PantrixLink("Track the parcel") {}
            }
            PantrixSurface {
                VStack(alignment: .leading, spacing: style.gap) {
                    PantrixIconButton(.info, accessibilityLabel: "The payment") {}
                    PopoverSurface(title: nil, style: style, paint: paint, padding: style.padding ?? spacing.lg) {
                        PantrixText("Paid on 3 October with the card ending in 4242.")
                    }
                }
                .padding(spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.top, spacing.lg)
        }
        .padding(spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.colors.background)
    }
}

private struct TooltipScene: View {
    private let longName = "Quarterly report for the northern region, second draft with the notes.pdf"
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let style = theme.style(PantrixTooltipStyle.self)
        let paint = TooltipPaint(nil, in: theme.colors)
        let spacing = theme.spacing
        VStack(alignment: .leading, spacing: style.gap) {
            TooltipLabel(text: "Refresh", style: style, paint: paint)
            PantrixIconButton(.refresh, accessibilityLabel: "Refresh") {}
            TooltipLabel(text: longName, style: style, paint: paint).padding(.top, spacing.lg)
            PantrixText(longName, maxLines: 1)
            PantrixSurface {
                VStack(alignment: .leading, spacing: style.gap) {
                    TooltipLabel(text: "Search", style: style, paint: paint)
                    PantrixIconButton(.search, accessibilityLabel: "Search") {}
                }
                .padding(spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.top, spacing.lg)
        }
        .padding(spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.colors.background)
    }
}

private struct MenuScene: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let style = theme.style(PantrixMenuStyle.self)
        let paint = MenuPaint(nil, in: theme.colors)
        let spacing = theme.spacing
        VStack(alignment: .leading, spacing: style.gap) {
            PantrixButton("File", variant: .outline) {}
            MenuPanel(style: style, paint: paint) {
                EmptyView()
            } content: {
                PantrixMenuItem("Search", icon: .search, shortcut: "Ctrl+F") {}
                PantrixMenuItem("Refresh", icon: .refresh, shortcut: "F5") {}
                PantrixMenuItem("Share", icon: .upload, supportingText: "Anyone with the link can view") {}
                PantrixMenuItem("Move to a folder", icon: .folder) {}.disabled(true)
                PantrixDivider()
                PantrixMenuItem("Delete", icon: .close, destructive: true) {}
            }
            PantrixSurface {
                VStack(alignment: .leading, spacing: style.gap) {
                    PantrixIconButton(.moreHorizontal, accessibilityLabel: "More") {}
                    MenuPanel(style: style, paint: paint) {
                        EmptyView()
                    } content: {
                        PantrixMenuItem("Edit") {}
                        PantrixMenuItem("Share") {}
                    }
                }
                .padding(spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.top, spacing.lg)
        }
        .padding(spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.colors.background)
    }
}

/// The list of a select that is open.
private struct OpenList: View {
    let options: [PantrixSelectOption<String>]
    let chosen: Set<Int>
    var isSeveral = false
    var searchWords: String?
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        SelectList(
            list: SelectListTraits(
                component: isSeveral ? "MultiSelect" : "Select",
                isSeveral: isSeveral,
                options: options.map(\.row),
                chosen: chosen,
                style: theme.style(PantrixSelectStyle.self),
                paint: SelectPaint(nil, in: theme.colors),
                tag: nil,
                tagKey: nil,
                search: searchWords.map {
                    .init(
                        placeholder: $0,
                        style: nil,
                        colors: nil,
                        height: theme.style(PantrixTextFieldStyle.self).height ?? 0
                    )
                },
                isSheet: false,
                isLoading: false
            ),
            isAbove: false
        ) { _ in }
        .frame(maxWidth: .infinity)
    }
}

private struct SelectScene: View {
    private let plans: [PantrixSelectOption<String>] = [
        .init(value: "free", label: "Free"), .init(value: "pro", label: "Pro"), .init(value: "team", label: "Team")
    ]
    private let folders: [PantrixSelectOption<String>] = [
        .init(value: "documents", label: "Documents", icon: .folder),
        .init(value: "pictures", label: "Pictures", icon: .star),
        .init(value: "archive", label: "Archive", icon: .inbox, enabled: false)
    ]
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: theme.spacing.lg) {
            PantrixSelect(
                options: plans,
                selected: .constant(nil),
                label: "Plan",
                placeholder: "Choose a plan",
                supportingText: "You can change it later."
            )
            VStack(spacing: theme.style(PantrixSelectStyle.self).gap) {
                PantrixSelect(options: folders, selected: .constant("pictures"), label: "Folder")
                OpenList(options: folders, chosen: [1])
            }
            PantrixSelect(
                options: plans,
                selected: .constant(nil),
                label: "Plan",
                placeholder: "Choose a plan",
                supportingText: "Choose a plan to go on.",
                error: true
            )
            PantrixSelect(options: plans, selected: .constant("team"), label: "Plan").disabled(true)
        }
        .padding(theme.spacing.lg)
        .background(theme.colors.background)
    }
}

private struct MultiSelectScene: View {
    private let projects: [PantrixSelectOption<String>] = [
        .init(value: "compose", label: "Rorty Compose Android", icon: .folder),
        .init(value: "android", label: "Rorty Android", icon: .folder),
        .init(value: "swiftui", label: "Rorty SwiftUI iOS", icon: .folder),
        .init(value: "uikit", label: "Rorty UIKIT iOS", icon: .folder, enabled: false)
    ]
    private let languages: [PantrixSelectOption<String>] = [
        .init(value: "kotlin", label: "Kotlin"), .init(value: "swift", label: "Swift"),
        .init(value: "dart", label: "Dart")
    ]
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: theme.spacing.lg) {
            PantrixMultiSelect(
                options: projects,
                selected: .constant([]),
                placeholder: "All projects (4)",
                accessibilityLabel: "Projects"
            )
            VStack(spacing: theme.style(PantrixSelectStyle.self).gap) {
                PantrixMultiSelect(options: projects, selected: .constant(["compose", "swiftui"]), label: "Projects")
                OpenList(options: projects, chosen: [0, 2], isSeveral: true)
            }
            PantrixMultiSelect(
                options: projects,
                selected: .constant(["compose", "android", "swiftui"]),
                label: "Projects",
                supportingText: "The lists below show these alone.",
                valueText: "3 projects"
            )
            OpenList(options: languages, chosen: [1], isSeveral: true, searchWords: "Search a language")
        }
        .padding(theme.spacing.lg)
        .background(theme.colors.background)
    }
}

private struct DiagnosticsInspectorScene: View {
    @State private var findings = PantrixFindings()

    var body: some View {
        SceneFrame { theme in
            PantrixDiagnosticsInspector(findings: findings) {
                PantrixCard(variant: .outlined) {
                    PantrixText("Orders", style: theme.typography.headline)
                    PantrixText("Three orders wait to be sent.")
                    Spacer(minLength: 0)
                }
            }
            .frame(height: 160)
        }
        .onAppear {
            findings.report(
                PantrixFinding(
                    check: .lowContrast,
                    component: "Button",
                    testTag: "Button_send",
                    message: "The content of Button reads at 2.10:1."
                )
            )
            findings.report(
                PantrixFinding(
                    check: .missingName,
                    component: "IconButton",
                    testTag: "IconButton_more",
                    message: "IconButton has a blank name."
                )
            )
        }
    }
}
