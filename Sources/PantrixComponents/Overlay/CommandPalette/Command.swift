import PantrixFoundation
import SwiftUI

/// One command of a command palette: what a person reads, where it is listed, and what else finds it.
///
/// ```swift
/// PantrixCommand(
///     key: "rename",
///     label: String(localized: "Rename"),
///     group: String(localized: "File"),
///     shortcut: PantrixShortcut("r", command: true)
/// )
/// ```
public struct PantrixCommand: Identifiable {
    /// The command's own key, the same in every language: what the palette's `run` event is given, and its row's
    /// automation key unless `tagKey` is given. No two commands of a palette have one key.
    public let key: String
    /// What the command does, as a person reads it.
    public let label: String
    /// The heading the command is listed under, or nil for one listed under none.
    public let group: String?
    /// What stands before the label, or nil for nothing.
    public let icon: PantrixVector?
    /// The keys that run the same thing, written at the row's end as the system writes them. Binding them is
    /// `commandShortcuts`'s.
    public let shortcut: PantrixShortcut?
    /// Other words that find the command: what another app calls it.
    public let keywords: [String]
    /// Whether the command can be run now. One that cannot is listed, faint, and the arrows pass it by.
    public let enabled: Bool
    /// A second line under the label, smaller and quieter: what the command opens. A search finds the command by it.
    public let supportingText: String?
    /// Whether the command is listed whatever is typed: one the app found itself for it. It comes first in its group.
    public let alwaysListed: Bool
    /// Whether the label is set in the code's type, as an id or a path is.
    public let monospace: Bool
    /// The row's automation key, where it is not `key`.
    public let tagKey: String?
    let leading: (@MainActor () -> AnyView)?
    let trailing: (@MainActor () -> AnyView)?

    /// The command's key.
    public var id: String { key }

    /// - Parameters:
    ///   - key: The command's own key, the same in every language.
    ///   - label: What the command does, as a person reads it.
    ///   - group: The heading the command is listed under, or nil.
    ///   - icon: What stands before the label, or nil for nothing.
    ///   - shortcut: The keys that run the same thing.
    ///   - keywords: Other words that find the command.
    ///   - enabled: Whether the command can be run now.
    ///   - supportingText: A second line under the label.
    ///   - alwaysListed: Whether the command is listed whatever is typed.
    ///   - monospace: Whether the label is set in the code's type.
    ///   - tagKey: The row's automation key, where it is not `key`.
    ///   - leading: What stands before the label in place of an icon: a request's method on a tag.
    ///   - trailing: What stands after the label and before the shortcut: a short value.
    public init<Leading: View, Trailing: View>(
        key: String,
        label: String,
        group: String? = nil,
        icon: PantrixVector? = nil,
        shortcut: PantrixShortcut? = nil,
        keywords: [String] = [],
        enabled: Bool = true,
        supportingText: String? = nil,
        alwaysListed: Bool = false,
        monospace: Bool = false,
        tagKey: String? = nil,
        @ViewBuilder leading: @escaping @MainActor () -> Leading = { EmptyView() },
        @ViewBuilder trailing: @escaping @MainActor () -> Trailing = { EmptyView() }
    ) {
        self.key = key
        self.label = label
        self.group = group
        self.icon = icon
        self.shortcut = shortcut
        self.keywords = keywords
        self.enabled = enabled
        self.supportingText = supportingText
        self.alwaysListed = alwaysListed
        self.monospace = monospace
        self.tagKey = tagKey
        self.leading = heldSlot(leading)
        self.trailing = heldSlot(trailing)
    }
}

/// What a command palette says of one of its groups besides its commands.
///
/// A group that no listed command names is listed too while it is `loading` or has a `note`.
public struct PantrixCommandGroup {
    /// The group, as its commands name it.
    public let name: String
    /// A line under the group's commands: why something is not there.
    public let note: String?
    /// Whether the group's commands are still being searched: rows of placeholders stand under its heading.
    public let loading: Bool
    /// What the heading writes at its end, as the app words it: `3 matches`.
    public let count: String?
    let noteLeading: (@MainActor () -> AnyView)?

    /// - Parameters:
    ///   - name: The group, as its commands name it.
    ///   - note: A line under the group's commands.
    ///   - loading: Whether the group's commands are still being searched.
    ///   - count: What the heading writes at its end.
    ///   - noteLeading: What stands before the note: a lock.
    public init<NoteLeading: View>(
        name: String,
        note: String? = nil,
        loading: Bool = false,
        count: String? = nil,
        @ViewBuilder noteLeading: @escaping @MainActor () -> NoteLeading = { EmptyView() }
    ) {
        self.name = name
        self.note = note
        self.loading = loading
        self.count = count
        self.noteLeading = heldSlot(noteLeading)
    }
}

extension View {
    /// Runs the commands that have a shortcut as it is pressed, wherever the focus is.
    ///
    /// - Parameters:
    ///   - commands: The commands. One that has no shortcut, or cannot be run now, is not heard.
    ///   - onRun: Runs a command.
    public func commandShortcuts(
        _ commands: [PantrixCommand],
        onRun: @escaping (_ command: PantrixCommand) -> Void
    ) -> some View {
        background {
            ZStack {
                ForEach(commands.filter { $0.shortcut != nil }) { command in
                    if let shortcut = command.shortcut {
                        Color.clear.onShortcut(shortcut, title: command.label, enabled: command.enabled) {
                            onRun(command)
                        }
                    }
                }
            }
            .frame(width: 0, height: 0)
        }
    }
}
