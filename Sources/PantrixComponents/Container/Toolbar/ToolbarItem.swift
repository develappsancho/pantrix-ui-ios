import PantrixFoundation
import SwiftUI

/// One thing a `PantrixToolbar` holds: a button with words, a button with an icon alone, a button that opens a menu, or
/// a line between two groups.
///
/// Each has a key, the same in every language and one to a bar, and a priority. Where the bar is too narrow for all of
/// them the ones of the lowest priority give way first: a button with an icon leaves its words out, and then goes into
/// the bar's menu.
public struct PantrixToolbarItem {
    enum Kind {
        case button(Press, variant: PantrixButtonVariant, isSelected: Bool)
        case iconButton(Press)
        case menu(Press, variant: PantrixButtonVariant, items: [PantrixToolbarMenuItem])
        case divider
    }

    struct Press {
        let label: String
        let icon: PantrixVector?
        let isEnabled: Bool
        var accessibilityLabel: String?
        var action: @MainActor () -> Void = {}
    }

    let key: String
    var priority = 0
    var tagKey: String?
    let kind: Kind

    /// A button with words, and an icon before them where it has one: the icon alone, its words for a tooltip and a
    /// screen reader, where the bar has no room for the words.
    ///
    /// - Parameters:
    ///   - key: What names the item in the bar and in the menu.
    ///   - label: What the button does.
    ///   - icon: What stands before the words, and for the button where they have no room. A button without one goes
    ///     into the menu then.
    ///   - variant: How the button is drawn in the bar. In the menu a destructive one has the menu's destructive
    ///     colour.
    ///   - enabled: Whether the button can be pressed now.
    ///   - priority: How long the item stays in the bar as the room runs short.
    ///   - accessibilityLabel: What a screen reader calls the button, where its words alone do not say what it does.
    ///   - selected: Whether the button is the one in effect among buttons that each show one view.
    ///   - tagKey: The item's automation key, where it is not `key`: it is `Action_<tagKey>` in the bar and in the
    ///     menu.
    ///   - action: What a press does, in the bar or in the menu.
    public static func button(
        key: String,
        label: String,
        icon: PantrixVector? = nil,
        variant: PantrixButtonVariant = .text,
        enabled: Bool = true,
        priority: Int = 0,
        accessibilityLabel: String? = nil,
        selected: Bool = false,
        tagKey: String? = nil,
        action: @escaping @MainActor () -> Void
    ) -> PantrixToolbarItem {
        let press = Press(
            label: label,
            icon: icon,
            isEnabled: enabled,
            accessibilityLabel: accessibilityLabel,
            action: action
        )
        return PantrixToolbarItem(
            key: key,
            priority: priority,
            tagKey: tagKey,
            kind: .button(press, variant: variant, isSelected: selected)
        )
    }

    /// A button with an icon alone, its label for a tooltip and a screen reader, and the row's words in the menu.
    ///
    /// - Parameters:
    ///   - key: What names the item in the bar and in the menu.
    ///   - icon: What stands for what the button does.
    ///   - label: What the button does, in a word or two.
    ///   - enabled: Whether the button can be pressed now.
    ///   - priority: How long the item stays in the bar as the room runs short.
    ///   - tagKey: The item's automation key, where it is not `key`.
    ///   - action: What a press does, in the bar or in the menu.
    public static func iconButton(
        key: String,
        icon: PantrixVector,
        label: String,
        enabled: Bool = true,
        priority: Int = 0,
        tagKey: String? = nil,
        action: @escaping @MainActor () -> Void
    ) -> PantrixToolbarItem {
        PantrixToolbarItem(
            key: key,
            priority: priority,
            tagKey: tagKey,
            kind: .iconButton(Press(label: label, icon: icon, isEnabled: enabled, action: action))
        )
    }

    /// A button that opens a menu: a choice among several, as a document's format, with a chevron after its words. In
    /// the bar's own menu it is one row, which shows its items in the menu's place.
    ///
    /// - Parameters:
    ///   - key: What names the item in the bar and in the menu.
    ///   - label: What the button says: the choice in effect, or what the menu is for.
    ///   - items: The rows of its menu.
    ///   - icon: What stands for the button where its words have no room.
    ///   - variant: How the button is drawn in the bar.
    ///   - enabled: Whether the button can be pressed now.
    ///   - priority: How long the item stays in the bar as the room runs short.
    ///   - accessibilityLabel: What a screen reader calls the button: the choice in effect and what pressing changes.
    ///   - tagKey: The item's automation key, where it is not `key`.
    public static func menu(
        key: String,
        label: String,
        items: [PantrixToolbarMenuItem],
        icon: PantrixVector? = nil,
        variant: PantrixButtonVariant = .text,
        enabled: Bool = true,
        priority: Int = 0,
        accessibilityLabel: String? = nil,
        tagKey: String? = nil
    ) -> PantrixToolbarItem {
        let press = Press(label: label, icon: icon, isEnabled: enabled, accessibilityLabel: accessibilityLabel)
        return PantrixToolbarItem(
            key: key,
            priority: priority,
            tagKey: tagKey,
            kind: .menu(press, variant: variant, items: items)
        )
    }

    /// A line between two groups of a bar. It is drawn only where something stands on either side of it.
    ///
    /// - Parameter key: What names the line.
    public static func divider(key: String) -> PantrixToolbarItem { PantrixToolbarItem(key: key, kind: .divider) }

    var isDivider: Bool { if case .divider = kind { true } else { false } }

    /// Whether the item can be pressed now, which a line cannot.
    var isEnabled: Bool {
        switch kind {
        case .button(let press, _, _), .iconButton(let press), .menu(let press, _, _): press.isEnabled
        case .divider: false
        }
    }

    /// How many forms the item has: its words, and its icon alone.
    var forms: Int {
        switch kind {
        case .button(let press, _, _), .menu(let press, _, _): press.icon == nil ? 1 : 2
        case .iconButton, .divider: 1
        }
    }
}

/// A row of a menu a `PantrixToolbar` opens: of one of its buttons, or of the bar's own "…", which holds it whatever
/// the room.
public struct PantrixToolbarMenuItem {
    /// What names the row: the same in every language, one to a menu.
    public let key: String
    /// What the row does, in a word or two.
    public let label: String
    /// What stands before the words, or nil for nothing.
    public let icon: PantrixVector?
    /// Whether the row can be chosen now.
    public let enabled: Bool
    /// Whether the row is the choice in effect among rows that each choose one thing.
    public let selected: Bool
    /// Whether the row deletes, or undoes something that cannot be had back.
    public let destructive: Bool
    /// The row's automation key, where it is not `key`: it is `MenuItem_<tagKey>` inside the menu's tag.
    public let tagKey: String?
    /// What choosing the row does, once the menu has been closed.
    public let action: @MainActor () -> Void

    /// - Parameters:
    ///   - key: What names the row.
    ///   - label: What the row does.
    ///   - icon: What stands before the words, or nil for nothing.
    ///   - enabled: Whether the row can be chosen now.
    ///   - selected: Whether the row is the choice in effect.
    ///   - destructive: Whether the row deletes, or undoes something that cannot be had back.
    ///   - tagKey: The row's automation key, where it is not `key`.
    ///   - action: What choosing the row does, once the menu has been closed.
    public init(
        key: String,
        label: String,
        icon: PantrixVector? = nil,
        enabled: Bool = true,
        selected: Bool = false,
        destructive: Bool = false,
        tagKey: String? = nil,
        action: @escaping @MainActor () -> Void
    ) {
        self.key = key
        self.label = label
        self.icon = icon
        self.enabled = enabled
        self.selected = selected
        self.destructive = destructive
        self.tagKey = tagKey
        self.action = action
    }
}
