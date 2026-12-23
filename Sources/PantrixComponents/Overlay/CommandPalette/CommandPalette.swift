import PantrixFoundation
import SwiftUI

extension View {
    /// Shows a command palette over the window: every command of the app, found by its name and run from the keyboard,
    /// which is what `⌘K` opens.
    ///
    /// The palette is modal. Its field has the focus as it opens. The arrows move the highlight, the return key runs
    /// the highlighted command, and Escape and a press on the scrim close the palette. Closing it before a command does
    /// its work is up to `onRun`.
    ///
    /// ```swift
    /// .onShortcut(PantrixShortcut("k", command: true)) { isOpen = true }
    /// .pantrixCommandPalette(visible: $isOpen, commands: commands, tagKey: "app") { command in
    ///     isOpen = false
    ///     run(command.key)
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - visible: Whether the palette is shown. It is set to false as the person closes it.
    ///   - commands: Every command, in the order they are listed under their groups. No two have one key.
    ///   - placeholder: What the empty field shows: the theme's words for searching commands unless given.
    ///   - emptyText: What stands in the list's place while nothing matches: the theme's words for it unless given.
    ///   - style: This palette's own changes to the theme's `PantrixCommandPaletteStyle`.
    ///   - colors: The palette's own colours, in place of the theme's.
    ///   - query: What is typed in the field, for an app that searches for commands of its own as it changes. The
    ///     palette empties it as it closes.
    ///   - searching: Whether the app is searching for commands for what is typed: a spinner turns at the field's end.
    ///   - groups: What the palette says of its groups besides their commands.
    ///   - presentation: How the palette is shown: a panel near the top of the window, over the whole window, or the
    ///     one in a wide window and the other in a narrow one.
    ///   - tagKey: The palette's automation key: it is `CommandPalette_<tagKey>`, its field
    ///     `CommandPalette_<tagKey>.TextField_query` and a command's row `CommandPalette_<tagKey>.Command_<key>`.
    ///   - onRun: Runs a command. Close the palette here.
    ///   - footer: What stands under the list, past a line: the keys that move and run.
    ///   - empty: What stands in the list's place while nothing matches and the app is not searching, given what is
    ///     typed, in place of `emptyText`.
    public func pantrixCommandPalette(
        visible: Binding<Bool>,
        commands: [PantrixCommand],
        placeholder: String? = nil,
        emptyText: String? = nil,
        style: PantrixCommandPaletteStyle? = nil,
        colors: PantrixCommandPaletteColors? = nil,
        query: Binding<String>? = nil,
        searching: Bool = false,
        groups: [PantrixCommandGroup] = [],
        presentation: PantrixCommandPalettePresentation = .panel,
        tagKey: String? = nil,
        onRun: @escaping (_ command: PantrixCommand) -> Void,
        @ViewBuilder footer: @escaping () -> some View = { EmptyView() },
        @ViewBuilder empty: @escaping (_ query: String) -> some View = emptySlot
    ) -> some View {
        modifier(
            CommandPaletteModifier(
                visible: visible,
                parts: PaletteParts(
                    commands: commands,
                    placeholder: placeholder,
                    emptyText: emptyText,
                    isSearching: searching,
                    groups: groups,
                    footer: slot(footer),
                    empty: hasNothing(empty) ? nil : { AnyView(empty($0)) }
                ),
                style: style,
                colors: colors,
                query: query,
                presentation: presentation,
                tagKey: tagKey,
                onRun: onRun
            )
        )
    }
}

/// Whether a slot is the default one, which shows nothing.
private func hasNothing<Content: View>(_ slot: (String) -> Content) -> Bool { Content.self == EmptyView.self }

/// What a palette lists and says.
struct PaletteParts {
    var commands: [PantrixCommand]
    var placeholder: String?
    var emptyText: String?
    var isSearching = false
    var groups: [PantrixCommandGroup] = []
    var footer: (() -> AnyView)?
    var empty: ((String) -> AnyView)?
}

/// What a palette is drawn with.
struct PaletteLook {
    let style: PantrixCommandPaletteStyle
    let paint: CommandPalettePaint
    let tag: String?
    var fillsTheWindow = false
}

private struct CommandPaletteModifier: ViewModifier {
    @Binding var visible: Bool
    let parts: PaletteParts
    let style: PantrixCommandPaletteStyle?
    let colors: PantrixCommandPaletteColors?
    let query: Binding<String>?
    let presentation: PantrixCommandPalettePresentation
    let tagKey: String?
    let onRun: (PantrixCommand) -> Void
    var around = Surroundings()
    @Environment(\.pantrixOverlayWindow) private var overlay
    @State private var kept = KeptWhileOpen<Bool>()
    @State private var typed = ""

    func body(content: Content) -> some View {
        assert(Set(parts.commands.map(\.key)).count == parts.commands.count, "No two commands have one key")
        let resolved = around.theme.style(PantrixCommandPaletteStyle.self, override: style)
        let paint = CommandPalettePaint(colors, in: around.colors)
        let tag = around.tag("CommandPalette", tagKey)
        let fillsTheWindow = kept.taking(presentation.fillsTheWindow(overlay), isOpen: visible)
        let margin = resolved.margin ?? 0
        let query = query ?? $typed
        return
            content
            .modalHost(
                isShown: visible,
                traits: ModalTraits(
                    scrim: paint.scrim,
                    placement: fillsTheWindow ? .bottomUnderStatusBar : .top,
                    margin: fillsTheWindow
                        ? EdgeInsets()
                        : EdgeInsets(
                            top: margin + (resolved.topSpace ?? 0),
                            leading: margin,
                            bottom: margin,
                            trailing: margin
                        ),
                    paneTitle: around.theme.strings.commands,
                    tag: tag
                ),
                onDismiss: { dismiss($0.rawValue, tag) }
            ) {
                CommandPanel(
                    parts: parts,
                    look: PaletteLook(style: resolved, paint: paint, tag: tag, fillsTheWindow: fillsTheWindow),
                    query: query,
                    onCancel: { dismiss("cancel", tag) }
                ) { command, via in
                    around.track("CommandPalette", "run", tag: tag, props: ["command": command.key, "via": via])
                    onRun(command)
                }
                .onDisappear { query.wrappedValue = "" }
            }
            .onChange(of: visible, initial: true) {
                if visible { around.track("CommandPalette", "open", tag: tag) }
            }
    }

    private func dismiss(_ via: String, _ tag: String?) {
        around.track("CommandPalette", "dismiss", tag: tag, props: ["via": via])
        visible = false
    }
}
