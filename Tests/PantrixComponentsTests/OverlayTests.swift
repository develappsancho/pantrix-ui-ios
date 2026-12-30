import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing

@testable import PantrixComponents

struct OverlayTests {
    @Test func `a dialog asks, is answered, and says that it was dismissed`() async throws {
        let isOpen = Box(false)
        let answer = Box("")
        let stage = try await Stage {
            PantrixButton("Delete", tagKey: "open") { isOpen.value = true }
                .pantrixDialog(
                    visible: Bindable(isOpen).value,
                    title: "Delete this file?",
                    message: "It cannot be brought back.",
                    icon: .delete,
                    tagKey: "delete"
                ) {
                    PantrixButton("Cancel", variant: .text, tagKey: "cancel") { isOpen.value = false }
                    PantrixButton("Delete", tagKey: "confirm") {
                        answer.value = "deleted"
                        isOpen.value = false
                    }
                }
        }
        #expect(!stage.has("Dialog_delete"))
        try await stage.activate("Button_open")
        try await stage.view.settle { stage.has("Button_confirm") }
        #expect(stage.said.contains("Delete this file?"))
        #expect(stage.said.contains("It cannot be brought back."))
        #expect(stage.told.contains("Dialog.open(Dialog_delete)"))
        try await stage.activate("Button_confirm")
        #expect(answer.value == "deleted")
        try await stage.view.settle { !stage.has("Dialog_delete") }
        #expect(!stage.told.contains("Dialog.dismiss(Dialog_delete)"), "an answer is no dismissal")
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `what an overlay holds stands as it would, with room for a focus ring round it`() async throws {
        let frames = Box<[CGFloat: (whole: CGRect, inner: CGRect)]>([:])
        for reach: CGFloat in [0, 4] {
            let stage = try await Stage {
                HuggingScroll(reach: EdgeInsets(all: reach)) {
                    Color.green.frame(width: 200, height: 80).placed {
                        frames.value[reach, default: (.zero, .zero)].inner = $0
                    }
                }
                .placed { frames.value[reach, default: (.zero, .zero)].whole = $0 }
            }
            await stage.view.settle()
            let scroll = try #require(stage.view.scrolls.first)
            let place = scroll.convert(scroll.bounds, to: nil)
            let inner = try #require(frames.value[reach]).inner
            #expect(inner.minY - place.minY == reach && place.maxY - inner.maxY == reach, "\(place) \(inner)")
            #expect(inner.minX - place.minX >= reach)
        }
        #expect(frames.value[0]?.whole == frames.value[4]?.whole && frames.value[0]?.inner == frames.value[4]?.inner)
    }

    @Test func `a field is typed into again once a dialog goes, and not once a select does`() async throws {
        let isOpen = Box(false)
        let plan = Box<Int?>(nil)
        let stage = try await Stage {
            PantrixTextField(text: .constant("Ada"), label: "Name", tagKey: "name")
                .pantrixDialog(visible: Bindable(isOpen).value, title: "Delete?", tagKey: "delete") {
                    PantrixButton("Cancel", tagKey: "cancel") { isOpen.value = false }
                }
            PantrixSelect(
                options: [.init(value: 1, label: "One", tagKey: "one")],
                selected: Bindable(plan).value,
                label: "Plan",
                tagKey: "plan"
            )
        }
        let field = try #require(stage.view.fields.first)
        field.becomeFirstResponder()
        await stage.view.settle()
        isOpen.value = true
        try await stage.view.settle { stage.has("Button_cancel") && !field.isFirstResponder }
        try await stage.activate("Button_cancel")
        try await stage.view.settle { field.isFirstResponder }
        // The keyboard would cover what was chosen.
        try await stage.activate("Select_plan")
        try await stage.view.settle { stage.has("Select_plan.SelectOption_one") && !field.isFirstResponder }
        try await stage.activate("Select_plan.SelectOption_one")
        try await stage.view.settle { !stage.has("Select_plan.SelectOption_one") }
        await stage.view.settle()
        #expect(plan.value == 1 && !field.isFirstResponder)
    }

    @Test func `a modal and a sheet hold what they are given`() async throws {
        let isModal = Box(false)
        let isSheet = Box(false)
        let stage = try await Stage {
            PantrixButton("Modal", tagKey: "modal") { isModal.value = true }
                .pantrixModal(visible: Bindable(isModal).value, paneTitle: "Terms", tagKey: "terms") {
                    PantrixButton("Accept", tagKey: "accept") { isModal.value = false }
                }
            PantrixButton("Sheet", tagKey: "sheet") { isSheet.value = true }
                .pantrixSheet(visible: Bindable(isSheet).value, title: "Details", edge: .end, tagKey: "details") {
                    PantrixText("Two items", tagKey: "items")
                }
        }
        try await stage.activate("Button_modal")
        try await stage.view.settle { stage.has("Button_accept") }
        try await stage.activate("Button_accept")
        try await stage.view.settle { !stage.has("Button_accept") }
        try await stage.activate("Button_sheet")
        try await stage.view.settle { stage.has("Text_items") }
        #expect(stage.has("Sheet_details"))
        #expect(stage.told.contains("Sheet.open(Sheet_details)"))
        try await stage.activate("SheetClose_details")
        #expect(!isSheet.value)
        #expect(stage.told.last == "Sheet.dismiss(Sheet_details)")
        try await stage.view.settle { !stage.has("Text_items") }
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a menu opens beside its button, and a choice in it closes it`() async throws {
        let isOpen = Box(false)
        let chosen = Box("")
        let stage = try await Stage {
            PantrixMenu(visible: Bindable(isOpen).value, tagKey: "file") {
                PantrixButton("File", tagKey: "file") { isOpen.value = true }
            } content: {
                PantrixMenuItem("Rename", icon: .file, shortcut: "F2", tagKey: "rename") { chosen.value = "rename" }
                PantrixMenuItem("Move", tagKey: "move") { chosen.value = "move" }.disabled(true)
                PantrixMenuItem("Delete", destructive: true, supportingText: "For good", tagKey: "delete") {
                    chosen.value = "delete"
                }
            }
        }
        try await stage.activate("Button_file")
        try await stage.view.settle { stage.has("Menu_file.MenuItem_rename") }
        #expect(try stage.element("Menu_file.MenuItem_rename").label.contains("Rename"))
        #expect(try !stage.element("Menu_file.MenuItem_move").isEnabled)
        try await stage.activate("Menu_file.MenuItem_delete")
        #expect(chosen.value == "delete")
        #expect(!isOpen.value)
        #expect(stage.told.contains("Menu.open(Menu_file)"))
        #expect(stage.told.contains("MenuItem.click(Menu_file.MenuItem_delete)"))
        try await stage.view.settle { !stage.has("Menu_file.MenuItem_delete") }
    }

    @Test func `a popover stands beside its anchor, inside the window`() async throws {
        let isOpen = Box(false)
        let stage = try await Stage {
            PantrixPopover(visible: Bindable(isOpen).value, title: "Delivery", tagKey: "delivery") {
                PantrixButton("Details", tagKey: "details") { isOpen.value = true }
            } content: {
                PantrixText("Arrives on Tuesday", tagKey: "arrival")
            }
        }
        try await stage.activate("Button_details")
        try await stage.view.settle { stage.has("Text_arrival") }
        #expect(stage.has("Popover_delivery"))
        let window = CGRect(x: 0, y: 0, width: 402, height: 874)
        #expect(window.contains(try stage.element("Text_arrival").frame))
        isOpen.value = false
        try await stage.view.settle { !stage.has("Text_arrival") }
        #expect(stage.told == ["Button.click(Button_details)", "Popover.open(Popover_delivery)"])
    }

    @Test func `what stands in a filled overlay is written in what reads on it`() {
        let theme = PantrixColors.light
        let (fill, ink) = (theme.primary.color, theme.primary.onColor)
        #expect(PopoverPaint(nil, in: theme).content == nil, "on a ground each thing has its own")
        #expect(DialogPaint(nil, in: theme).content == nil)
        #expect(SheetPaint(nil, in: theme).content == nil)
        #expect(PopoverPaint(PantrixPopoverColors(container: fill), in: theme).content == ink)
        #expect(DialogPaint(PantrixDialogColors(container: fill), in: theme).content == ink)
        #expect(SheetPaint(PantrixSheetColors(container: fill), in: theme).content == ink)
        #expect(SheetPaint(PantrixSheetColors(container: .purple, title: .yellow), in: theme).content == .yellow)
        #expect(DialogPaint(PantrixDialogColors(container: fill, content: .black), in: theme).content == .black)
        #expect(PopoverPaint(PantrixPopoverColors(container: .purple, content: .white), in: theme).title == .white)
    }

    @Test func `a sheet's own colour is written in by what it holds`() async throws {
        let seen = Heard<Color?>()
        let stage = try await Stage {
            Color.clear.pantrixSheet(
                visible: .constant(true),
                title: "Filter",
                colors: PantrixSheetColors(container: PantrixColors.light.primary.color),
                tagKey: "filter"
            ) {
                Probe { seen.append($0.pantrixContentColor) }.frame(height: 20)
                PantrixText("Open", tagKey: "open")
            }
        }
        try await stage.view.settle { stage.has("Text_open") }
        #expect(seen.last == PantrixColors.light.primary.onColor)
    }

    @Test func `a tooltip is shown and put away by its state`() async throws {
        let state = PantrixTooltipState()
        let stage = try await Stage {
            PantrixTooltip("Refresh", state: state, tagKey: "refresh") {
                PantrixIconButton(.refresh, accessibilityLabel: "Refresh", tagKey: "refresh") {}
            }
        }
        #expect(!stage.has("Tooltip_refresh"))
        state.show()
        #expect(state.visible)
        state.toggle()
        #expect(!state.visible)
        state.show()
        await stage.view.settle()
        state.dismiss()
        await stage.view.settle()
        #expect(!stage.has("Tooltip_refresh"))
    }

    @Test func `a single field in a sheet stands where it is drawn`() async throws {
        let stage = try await Stage {
            Color.clear.pantrixSheet(visible: .constant(true), title: "Tag", tagKey: "tag") {
                PantrixTextField(text: .constant(""), label: "Name", tagKey: "name").padding(16)
            }
        }
        try await stage.view.settle { stage.has("TextField_name") }
        #expect(try stage.element("TextField_name").frame.height < 120)
    }

    @Test func `a select says its note, and its choice as its value`() async throws {
        let stage = try await Stage {
            PantrixSelect(
                options: [.init(value: 1, label: "Standard", tagKey: "one")],
                selected: .constant(1),
                label: "Delivery",
                tagKey: "delivery"
            ) {
                PantrixText("Free")
            }
        }
        let box = try stage.element("Select_delivery")
        #expect(box.label.contains("Delivery") && box.label.contains("Free"), "\(box.label)")
        #expect(box.value == "Standard")
    }

    @Test func `a select shows what is chosen, and its list chooses`() async throws {
        let plan = Box<String?>(nil)
        let stage = try await Stage {
            PantrixSelect(
                options: [
                    .init(value: "free", label: "Free", tagKey: "free"),
                    .init(value: "pro", label: "Pro", icon: .star, tagKey: "pro"),
                    .init(value: "old", label: "Old", enabled: false, tagKey: "old")
                ],
                selected: Bindable(plan).value,
                label: "Plan",
                placeholder: "Choose a plan",
                tagKey: "plan"
            )
        }
        #expect(try stage.element("Select_plan").label.contains("Plan"))
        try await stage.activate("Select_plan")
        try await stage.view.settle { stage.tags.contains { $0.hasSuffix("pro") } }
        let pro = try #require(stage.tags.first { $0.hasSuffix("pro") })
        try await stage.activate(pro)
        #expect(plan.value == "pro")
        #expect(try stage.element("Select_plan").value.contains("Pro"))
        #expect(stage.told.first == "Select.open(Select_plan)")
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a select of several keeps its list open`() async throws {
        let days = Box<Set<Int>>([1])
        let stage = try await Stage {
            PantrixMultiSelect(
                options: (1..<4).map { .init(value: $0, label: "Day \($0)", tagKey: "day_\($0)") },
                selected: Bindable(days).value,
                label: "Days",
                searchable: true,
                tagKey: "days"
            )
        }
        try await stage.activate("MultiSelect_days")
        try await stage.view.settle { stage.tags.contains { $0.hasSuffix("day_3") } }
        let (first, third) = (
            try #require(stage.tags.first { $0.hasSuffix("day_1") }),
            try #require(stage.tags.first { $0.hasSuffix("day_3") })
        )
        try await stage.activate(third)
        #expect(days.value == [1, 3])
        try await stage.activate(first)
        #expect(days.value == [3])
        #expect(try stage.element("MultiSelect_days").value.contains("Day 3"))
    }

    @Test func `what a multi-select has is joined as its language joins a list`() async throws {
        let stage = try await Stage(locale: .arabic) {
            PantrixMultiSelect(
                options: [.init(value: 1, label: "A"), .init(value: 2, label: "B")],
                selected: .constant([1, 2]),
                label: "L",
                tagKey: "letters"
            )
        }
        let element = try stage.element("MultiSelect_letters")
        #expect(
            (element.label + element.value).contains("A\(PantrixStrings.arabic.listSeparator)B"),
            "\(element.value)"
        )
    }

    @Test func `a palette runs the command that is pressed and closes`() async throws {
        let isOpen = Box(false)
        let ran = Box("")
        let stage = try await Stage {
            PantrixButton("Commands", tagKey: "commands") { isOpen.value = true }
                .pantrixCommandPalette(
                    visible: Bindable(isOpen).value,
                    commands: [
                        PantrixCommand(key: "new", label: "New file", group: "File", icon: .plus),
                        PantrixCommand(key: "zoom", label: "Zoom in", group: "View", supportingText: "By a step")
                    ],
                    tagKey: "all"
                ) {
                    ran.value = $0.key
                    isOpen.value = false
                }
        }
        try await stage.activate("Button_commands")
        try await stage.view.settle { stage.tags.contains { $0.hasSuffix("Command_zoom") } }
        let zoom = try #require(stage.tags.first { $0.hasSuffix("Command_zoom") })
        try await stage.activate(zoom)
        #expect(ran.value == "zoom")
        #expect(stage.told.contains("CommandPalette.run(CommandPalette_all)"))
        try await stage.view.settle { !stage.tags.contains { $0.hasSuffix("Command_zoom") } }
    }

    @Test func `a snackbar is answered on the screen`() async throws {
        let state = PantrixSnackbarState()
        let stage = try await Stage { PantrixSnackbarHost(state).frame(height: 200) }
        let answer = Task { await state.show("Archived", actionLabel: "Undo", tone: .success, tagKey: "archived") }
        try await stage.view.settle { stage.tags.contains { $0.hasPrefix("Snackbar") && $0.contains("ction") } }
        let action = try #require(stage.tags.first { $0.hasPrefix("Snackbar") && $0.contains("ction") })
        try await stage.activate(action)
        #expect(await answer.value == .actionPerformed)
        #expect(stage.told.contains("Snackbar.open(Snackbar_archived)"))
        #expect(stage.told.contains("Snackbar.action(Snackbar_archived)"))
    }

    @Test func `the inspector lists what the checks found, and clears it`() async throws {
        let findings = PantrixFindings()
        findings.report(
            PantrixFinding(check: .missingName, component: "IconButton", testTag: "IconButton_more", message: "No name")
        )
        let stage = try await Stage {
            PantrixDiagnosticsInspector(findings: findings, tagKey: "inspector") {
                PantrixText("A page").frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(height: 300)
        }
        let button = try #require(stage.tags.first { $0.contains("inspector") && $0.contains("findings") })
        try await stage.activate(button)
        try await stage.view.settle { stage.said.contains { $0.contains("No name") } }
        let clear = try #require(stage.tags.first { $0.contains("inspector") && $0.contains("clear") })
        try await stage.activate(clear)
        #expect(findings.all.isEmpty)
    }

    @Test func `a side sheet's title and cross stand as far in as its style says, and the cross in a button`() throws {
        func drawn(_ style: PantrixSheetStyle?, title: String?, _ colors: PantrixSheetColors) throws -> CGRect {
            let sheet = SheetTraits(title: title, edge: .end, scrolls: false).along(.end)
            let ink = try #require(
                Ink {
                    SheetPanel(
                        sheet: sheet,
                        style: PantrixSheetStyle.preset.merged(with: style),
                        paint: SheetPaint(colors, in: .light),
                        drag: SheetDrag(),
                        onClose: {},
                        titleTrailing: { EmptyView() },
                        content: { EmptyView() }
                    )
                    .frame(width: 400, height: 200)
                }
            )
            return ink.bounds
        }
        let words = PantrixSheetColors(container: .white, title: .black, closeIcon: .white)
        let usual = try drawn(nil, title: "Details", words)
        let further = try drawn(PantrixSheetStyle(horizontalPadding: 24), title: "Details", words)
        #expect(further.minX - usual.minX == 24 - PantrixSpacing().lg)
        // The button's edge is as far in as the title, as large as the theme's icon button.
        let framed = PantrixSheetStyle(horizontalPadding: 24, closeButtonShape: .medium)
        let edge = PantrixSheetColors(container: .white, closeIcon: .white, closeBorder: .black)
        let button = try drawn(framed, title: nil, edge)
        #expect(button.width == 40 && button.height == 40 && button.maxX == 376, "\(button)")
        let filled = PantrixSheetColors(container: .white, closeIcon: .white, closeContainer: .black)
        #expect(try drawn(framed, title: nil, filled).width == 40)
        // Without a shape the cross stands alone, whatever its colours.
        #expect(try drawn(nil, title: nil, edge).isNull)
        #expect(SheetPaint(nil, in: .light).closeBorder == PantrixColors.light.border)
        #expect(PantrixSheetStyle(horizontalPadding: 20).scaled(by: 0.5).horizontalPadding == 10)
    }

    @Test func `a cross in a button closes its sheet`() async throws {
        let isOpen = Box(true)
        let stage = try await Stage {
            Color.clear.pantrixSheet(
                visible: Bindable(isOpen).value,
                title: "Details",
                edge: .end,
                style: PantrixSheetStyle(closeButtonShape: .medium),
                tagKey: "details"
            ) {
                PantrixText("Two items", tagKey: "items")
            }
        }
        try await stage.view.settle { stage.has("SheetClose_details") }
        #expect(try stage.element("SheetClose_details").label == "Close")
        #expect(try stage.element("SheetClose_details").frame.width >= 44)
        try await stage.activate("SheetClose_details")
        #expect(!isOpen.value)
        #expect(await stage.findings.settled().isEmpty)
    }
}
