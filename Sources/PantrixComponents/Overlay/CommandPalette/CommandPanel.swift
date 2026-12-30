import PantrixFoundation
import SwiftUI

/// The palette's panel: its field, the commands under it, and what stands under them.
struct CommandPanel: View {
    let parts: PaletteParts
    let look: PaletteLook
    @Binding var query: String
    /// Whether the field takes the focus as the panel opens.
    var takesFocus = true
    let onCancel: () -> Void
    let onRun: (_ command: PantrixCommand, _ via: String) -> Void
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixTestScope) private var scope
    @Environment(\.modalInsets) private var insets
    /// The command the highlight was moved to, and what was typed by then: with something else typed it is the first
    /// one's again.
    @State private var moved: (command: String, query: String)?
    @FocusState private var isTyping: Bool

    var body: some View {
        let list = list
        let highlighted = highlighted(in: list.runnable)
        frame {
            HuggingColumn {
                header
                PantrixHorizontalDivider(color: look.paint.line)
                contents(list, highlighted)
                    .frame(maxHeight: look.fillsTheWindow ? .infinity : nil, alignment: .top)
                    .layoutPriority(-1)
                if let footer = parts.footer { foot(footer()) }
            }
        }
        .onAppear { if takesFocus { isTyping = true } }
        .task(id: query) { await said(list.listed.count) }
        .checkContrast("CommandPalette") { [paint = look.paint] in
            [
                .init("content on container", paint.content, on: paint.container, need: .text),
                .init("heading on container", paint.heading, on: paint.container, need: .text)
            ]
        }
    }

    /// The commands that match what is typed now.
    private var list: CommandList {
        CommandList(parts.commands, matching: query, language: theme.locale.language)
    }

    private func highlighted(in runnable: [PantrixCommand]) -> PantrixCommand? {
        runnable.first { $0.key == moved?.command && moved?.query == query } ?? runnable.first
    }

    private func frame(@ViewBuilder _ content: () -> some View) -> some View {
        PantrixSurface(
            color: look.paint.container,
            shape: look.fillsTheWindow ? .rectangle : theme.shape(look.style.shape ?? .large),
            elevation: look.fillsTheWindow ? 0 : look.style.elevation ?? 0
        ) {
            if look.fillsTheWindow {
                content().padding(insets).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            } else {
                HuggingFrame(maxHeight: look.style.maxHeight ?? .infinity) { content() }
                    .frame(maxWidth: look.style.maxWidth)
            }
        }
    }

    // MARK: The field

    /// The keys that are typed fast come before what the ones before them did is drawn: each asks for the commands as
    /// they are by then, or Enter would run the one that was marked before the last letter.
    private var header: some View {
        HStack(spacing: 0) {
            field.padding(theme.spacing.md)
                .onSubmit { if let highlighted = highlighted(in: list.runnable) { onRun(highlighted, "key") } }
                .onKeyPress(keys: [.upArrow, .downArrow, .pageUp, .pageDown], phases: [.down, .repeat]) { press in
                    move(press.key) ? .handled : .ignored
                }
            if look.fillsTheWindow {
                PantrixButton(theme.strings.cancel, variant: .text, tagKey: "cancel", action: onCancel)
                    .padding(.trailing, theme.spacing.sm)
            }
        }
        .clearOfWindowControls(.leading)
        // The field is named inside the palette, where that has a key.
        .environment(\.pantrixTestScope, look.tag ?? scope)
    }

    private var field: some View {
        let words = parts.placeholder ?? theme.strings.searchCommands
        let size = theme.iconSize(theme.style(PantrixTextFieldStyle.self).iconSize ?? .large)
        return PantrixTextField(
            text: $query,
            placeholder: words,
            showClearButton: true,
            accessibilityLabel: words,
            tagKey: "query"
        ) {
            PantrixIcon(.search, size: size)
        } trailingIcon: {
            // The list says that it is being searched: the spinner is for the eye.
            PantrixSpinner(size: size, tagKey: "searching")
                .opacity(parts.isSearching ? 1 : 0)
                .accessibilityHidden(true)
        }
        // What is typed is looked for as it is typed: a keyboard that puts a word of its own in its place would look
        // for something else.
        .autocorrectionDisabled()
        .textInputAutocapitalization(.never)
        .submitLabel(.go)
        .focused($isTyping)
    }

    private func move(_ key: KeyEquivalent) -> Bool {
        let runnable = list.runnable
        guard !runnable.isEmpty else { return false }
        let steps: [KeyEquivalent: Int] = [.downArrow: 1, .upArrow: -1, .pageDown: 5, .pageUp: -5]
        guard let step = steps[key] else { return false }
        let highlighted = highlighted(in: runnable)
        let place = runnable.firstIndex { $0.key == highlighted?.key } ?? 0
        moved = (runnable[min(max(place + step, 0), runnable.count - 1)].key, query)
        return true
    }

    // MARK: The commands

    /// What a list with nothing in it says: it is being searched, or has nothing that matches.
    private var nothing: String {
        parts.isSearching ? theme.strings.searching : parts.emptyText ?? theme.strings.noMatches
    }

    @ViewBuilder
    private func contents(_ list: CommandList, _ highlighted: PantrixCommand?) -> some View {
        if !list.listed.isEmpty || parts.groups.contains(where: \.loading) {
            CommandRows(list: list, groups: parts.groups, highlighted: highlighted?.key, look: look) {
                onRun($0, "click")
            }
        } else if let empty = parts.empty, !parts.isSearching {
            VStack(spacing: theme.spacing.sm) { empty(query) }
                .environment(\.pantrixContentColor, look.paint.heading)
                .environment(\.pantrixTextStyle, theme.typography.body)
                .padding(.horizontal, look.style.itemHorizontalPadding)
                .padding(.vertical, theme.spacing.lg)
                .frame(maxWidth: .infinity)
        } else {
            PantrixText(nothing, style: theme.typography.body, color: look.paint.heading, textAlign: .center)
                .padding(.horizontal, look.style.itemHorizontalPadding)
                .padding(.vertical, theme.spacing.lg)
                .frame(maxWidth: .infinity)
        }
    }

    private func foot(_ content: some View) -> some View {
        VStack(spacing: 0) {
            PantrixHorizontalDivider(color: look.paint.line)
            content
                .environment(\.pantrixContentColor, look.paint.heading)
                .environment(\.pantrixTextStyle, theme.typography.footnote)
                .padding(.horizontal, look.style.itemHorizontalPadding)
                .padding(.vertical, theme.spacing.sm)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Says how many commands are left, once the typing pauses. Nothing is said before something is typed.
    private func said(_ count: Int) async {
        guard !query.isBlank, (try? await Task.sleep(for: .milliseconds(700))) != nil else { return }
        AccessibilityNotification.Announcement(count == 0 ? nothing : theme.strings.itemCount(count)).post()
    }
}

/// The commands under their groups' headings.
struct CommandRows: View {
    let list: CommandList
    let groups: [PantrixCommandGroup]
    let highlighted: String?
    let look: PaletteLook
    let onRun: (PantrixCommand) -> Void
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        // Where one command has an icon, the labels of all of them start where its label does.
        let hasIcons = list.listed.contains { $0.command.icon != nil || $0.command.leading != nil }
        ScrollViewReader { reader in
            HuggingScroll {
                Rows(isLong: list.listed.count > 60) {
                    ForEach(Array(list.sections.enumerated()), id: \.offset) { place, section in
                        let group = groups.first { $0.name == section.group }
                        if let name = section.group {
                            heading(name, count: group?.count)
                        } else if place > 0 {
                            PantrixHorizontalDivider(color: look.paint.line).padding(.vertical, theme.spacing.xs)
                        }
                        ForEach(section.commands, id: \.command.key) { listed in
                            CommandRow(
                                listed: listed,
                                isHighlighted: listed.command.key == highlighted,
                                hasIconRoom: hasIcons,
                                look: look
                            ) { onRun(listed.command) }
                        }
                        if let group { end(of: group) }
                    }
                    ForEach(waiting, id: \.name) { group in
                        heading(group.name, count: group.count)
                        end(of: group)
                    }
                }
                .padding(.vertical, theme.spacing.xs)
            }
            .onChange(of: highlighted) { if let highlighted { reader.scrollTo(highlighted) } }
        }
    }

    /// The groups that are listed though none of the commands names them.
    private var waiting: [PantrixCommandGroup] {
        // Only where something else is listed: a list of nothing but notes would hide the palette's empty place.
        guard !list.listed.isEmpty || groups.contains(where: \.loading) else { return [] }
        let shown = Set(list.sections.compactMap(\.group))
        return groups.filter { ($0.loading || $0.note != nil) && !shown.contains($0.name) }
    }

    private func heading(_ name: String, count: String?) -> some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixText(
                name,
                style: theme.typography.footnote,
                color: look.paint.heading,
                maxLines: 1,
                role: .heading(level: 3)
            )
            .frame(maxWidth: .infinity, alignment: .leading)
            if let count { PantrixText(count, style: theme.typography.footnote, color: look.paint.heading) }
        }
        .padding(.horizontal, look.style.itemHorizontalPadding)
        .padding(.top, theme.spacing.sm)
        .padding(.bottom, theme.spacing.xs)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func end(of group: PantrixCommandGroup) -> some View {
        if group.loading {
            VStack(alignment: .leading, spacing: 0) {
                ForEach([0.55, 0.35], id: \.self) { share in
                    PantrixSkeleton()
                        .frame(height: theme.spacing.md)
                        .shareOfTheWidth(share)
                        .padding(.horizontal, look.style.itemHorizontalPadding)
                        .frame(maxWidth: .infinity, minHeight: look.style.itemHeight, alignment: .leading)
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(theme.strings.loading)
        }
        if let note = group.note {
            HStack(spacing: theme.spacing.xs) {
                group.noteLeading?().environment(\.pantrixContentColor, look.paint.heading)
                PantrixText(note, style: theme.typography.footnote, color: look.paint.heading)
            }
            .padding(.horizontal, look.style.itemHorizontalPadding)
            .padding(.vertical, theme.spacing.xs)
            .accessibilityElement(children: .combine)
        }
    }
}

/// The rows one under the other. The ones of a long list are made as they come into view: how tall that is is of no
/// matter, as it is taller than the panel.
private struct Rows<Content: View>: View {
    let isLong: Bool
    @ViewBuilder let content: Content

    var body: some View {
        if isLong {
            LazyVStack(alignment: .leading, spacing: 0) { content }
        } else {
            VStack(alignment: .leading, spacing: 0) { content }
        }
    }
}

/// One command of the list.
private struct CommandRow: View {
    let listed: ListedCommand
    let isHighlighted: Bool
    let hasIconRoom: Bool
    let look: PaletteLook
    let run: () -> Void
    private var around = Surroundings()

    init(
        listed: ListedCommand,
        isHighlighted: Bool,
        hasIconRoom: Bool,
        look: PaletteLook,
        run: @escaping () -> Void
    ) {
        self.listed = listed
        self.isHighlighted = isHighlighted
        self.hasIconRoom = hasIconRoom
        self.look = look
        self.run = run
    }

    private var command: PantrixCommand { listed.command }

    private func ink(or usual: Color) -> Color {
        if !command.enabled { return look.paint.disabled }
        return isHighlighted ? look.paint.highlightedContent : usual
    }

    var body: some View {
        let ink = ink(or: look.paint.content)
        Button(action: run) { line(ink, quiet: self.ink(or: look.paint.heading)) }
            .buttonStyle(
                PressStyle { label, state in
                    label
                        .background(isHighlighted ? look.paint.highlightedContainer : .clear)
                        .overlay { PressCover(state: state, ink: ink, shape: .rectangle) }
                        .contentShape(.rect)
                }
            )
            .disabled(!command.enabled)
            .accessibilityAddTraits(isHighlighted ? .isSelected : [])
            .accessibilityValue(command.shortcut?.written(strings: around.theme.strings) ?? "")
            .checkName("Command", name: command.label)
            .checkContrast("CommandPalette") { [paint = look.paint, isHighlighted, isEnabled = command.enabled] in
                guard isHighlighted, isEnabled else { return [] }
                return [
                    .init(
                        "highlightedContent on highlightedContainer",
                        paint.highlightedContent,
                        on: paint.highlightedContainer,
                        need: .text
                    )
                ]
            }
            .pantrixTestTag(around.partTag("Command", command.tagKey ?? command.key, at: 0, in: look.tag))
            .id(command.key)
    }

    private func line(_ ink: Color, quiet: Color) -> some View {
        let theme = around.theme
        let style = look.style
        return HStack(spacing: style.iconGap) {
            start(ink)
            label(ink, quiet: quiet)
            if let trailing = command.trailing {
                trailing()
                    .environment(\.pantrixContentColor, quiet)
                    .environment(\.pantrixTextStyle, theme.typography.footnote)
            }
            if let shortcut = command.shortcut {
                // The row says the shortcut as a whole.
                KeycapRow(
                    keys: shortcut.keys(strings: around.theme.strings),
                    size: .medium,
                    style: nil,
                    container: theme.colors.background,
                    border: isHighlighted ? look.paint.highlightedContent.asLineOnAFill : look.paint.line,
                    content: quiet
                )
                .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, style.itemHorizontalPadding)
        .frame(minHeight: max(style.itemHeight ?? 0, theme.platform.minTouchTarget))
    }

    @ViewBuilder
    private func start(_ ink: Color) -> some View {
        let size = around.theme.iconSize(look.style.iconSize ?? .extraLarge)
        if let leading = command.leading {
            leading().environment(\.pantrixContentColor, ink).frame(minWidth: size)
        } else if let icon = command.icon {
            PantrixIcon(icon, size: size, tint: ink)
        } else if hasIconRoom {
            Color.clear.frame(width: size, height: size)
        }
    }

    private func label(_ ink: Color, quiet: Color) -> some View {
        let type = around.theme.typography
        return VStack(alignment: .leading, spacing: 0) {
            PantrixText(
                marked,
                style: command.monospace ? type.code : type.body,
                color: ink,
                maxLines: 1,
                role: .label
            )
            if let text = command.supportingText {
                PantrixText(text, style: type.footnote, color: quiet, maxLines: 1)
            }
        }
        .padding(.vertical, command.supportingText == nil ? 0 : around.theme.spacing.xs)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The label with the letters that were typed in a heavier weight.
    private var marked: AttributedString {
        var label = AttributedString(command.label)
        for place in listed.found {
            let start = label.characters.index(label.startIndex, offsetBy: place.lowerBound)
            let end = label.characters.index(start, offsetBy: place.count)
            label[start..<end].inlinePresentationIntent = .stronglyEmphasized
        }
        return label
    }
}
