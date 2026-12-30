import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A row of a list: a title, what leads it and what ends it, and a line or two under it. A row of an inbox, of settings
/// or of a search's results.
///
/// - **Lines.** The headline is the row's name; `supportingText` a line or two under it, smaller and quieter;
///   `overline` a short line over it; `trailingText` a short text at the end of the title's line, on its baseline: a
///   time, a count, a setting's value. The supporting text is cut at `supportingMaxLines` lines, two by default.
/// - **Before the supporting text.** `supportingLeading` begins the supporting text's line: a tag, a small icon, a dot.
///   It stands in the middle of the text's first line; where the two have no room it is the text that is cut.
/// - **What leads and ends it.** `leading` leads the row (an icon, an avatar, a picture) and `trailing` ends it (a
///   badge, a tag, a switch). Both are given the row's quiet colour. `chevron` puts a chevron at the row's end, which
///   says it leads on to another screen; it turns round where the layout is read from the right, and is not read out.
/// - **Pressing and choosing.** A row given an `action` is one target, at least the 44 points tall that a finger needs,
///   and shows the press, a faint fill under a pointer and the focus ring inside its own edges. `selected` fills the
///   row in the primary role's container colour and tells VoiceOver it is selected.
/// - **One element.** VoiceOver hears the row as a whole: the overline, the title, the trailing text, the supporting
///   text. A switch or a button at its end stays an element of its own.
/// - **A row that is a control.** A row given `checked` is a switch as a whole, and with `control: .checkbox` a
///   checkbox: a press anywhere on it turns it, it is one control to VoiceOver, and it lines up with the others.
///   `controlPosition` puts the control at the row's end or at its start.
/// - **The line.** `divider` draws a line under the row: `.full` from one side to the other, `.inset` from where the
///   text starts, as iOS's lists have it.
/// - **Height and type.** The rows are iOS's own: at least 44, 60 and 76 points tall with one, two and three lines. The
///   title is set in the theme's `body` type and the supporting text in its `label`; `headlineStyle`,
///   `supportingTextStyle` and `trailingTextStyle` change them.
/// - **Size.** `size` chooses the row's least height from four steps: `.extraSmall` a menu's, `.small` a pane's
///   actions', `.medium` the platform's own row, `.large` a row that leads with a large mark or a figure. The theme
///   gives each step's heights (the `extraSmall`, `small`, `medium` and `large` of `PantrixListItemStyle`).
enum ListItemSamples: DemoSamples {
    static let api = [
        "PantrixListItem", "PantrixListItemControl", "PantrixListItemDivider", "PantrixListItemSize",
        "PantrixListItemStyle", "PantrixListItemSizeStyle", "PantrixListItemColors"
    ]

    static let examples = [
        DemoExample("An inbox") { ListItemInboxSample() },
        DemoExample("Settings") { ListItemSettingsSample() },
        DemoExample("Three lines") { ListItemThreeLinesSample() },
        DemoExample("What a search found") { ListItemFoundSample() },
        DemoExample("A mark before the supporting text") { ListItemSupportingMarkSample() },
        DemoExample("The row itself is a switch") { ListItemControlsSample() },
        DemoExample("Four sizes") { ListItemSizesSample() },
        DemoExample("A style and colours of its own") { ListItemOwnSample() }
    ]
}

/// An inbox: who wrote, when, and about what. A press on a row chooses it; the chosen row is filled. The lines are
/// drawn from where the text starts, and leave the column of avatars whole.
private struct ListItemInboxSample: View {
    @State private var open = 0

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(InboxMessage.all.enumerated()), id: \.offset) { place, mail in
                PantrixListItem(
                    mail.from,
                    supportingText: mail.subject,
                    trailingText: mail.time,
                    selected: open == place,
                    divider: .inset,
                    tagKey: "mail_\(place)"
                ) {
                    open = place
                } leading: {
                    PantrixAvatar(accessibilityLabel: nil, initials: mail.initials)
                }
            }
        }
    }
}

/// A message in the inbox: who it is from, their initials, its subject and its time.
private struct InboxMessage {
    let from: String
    let initials: String
    let subject: String
    let time: String

    static var all: [InboxMessage] {
        [
            InboxMessage(
                from: "Ayşe Demir",
                initials: "AD",
                subject: String(localized: "The agenda of Monday's meeting"),
                time: "12:40"
            ),
            InboxMessage(
                from: "Mert Kaya",
                initials: "MK",
                subject: String(localized: "The design files are ready"),
                time: "11:05"
            ),
            InboxMessage(
                from: "Elif Şahin",
                initials: "EŞ",
                subject: String(localized: "Invoice: October"),
                time: String(localized: "Yesterday")
            )
        ]
    }
}

/// Settings: the rows that lead on to another screen have a chevron at their end, and a value before it where they have
/// one. The notifications' row is not pressed; the switch at its end is a control of its own. A row that is turned off
/// takes no press and is written faintly.
private struct ListItemSettingsSample: View {
    @State private var isNotifying = true

    var body: some View {
        VStack(spacing: 0) {
            PantrixListItem(
                String(localized: "Downloads"),
                trailingText: String(localized: "Wi-Fi only"),
                chevron: true,
                divider: .full,
                tagKey: "downloads",
                action: {},
                leading: { PantrixIcon(.download) }
            )
            PantrixListItem(
                String(localized: "Notifications"),
                supportingText: String(localized: "When a new message comes"),
                divider: .full,
                tagKey: "notifications",
                leading: { PantrixIcon(.inbox) },
                trailing: {
                    PantrixSwitchButton(
                        checked: $isNotifying,
                        accessibilityLabel: String(localized: "Notifications"),
                        tagKey: "notify"
                    )
                }
            )
            PantrixListItem(
                String(localized: "Backup"),
                supportingText: String(localized: "Not in your plan"),
                chevron: true,
                tagKey: "backup",
                action: {},
                leading: { PantrixIcon(.upload) }
            )
            .disabled(true)
        }
    }
}

/// Three lines, read and not pressed: the date over it, up to two lines of supporting text under it, a tag at its end.
/// In a row of three lines what leads and ends it stands at its top.
private struct ListItemThreeLinesSample: View {
    var body: some View {
        VStack(spacing: 0) {
            PantrixListItem(
                String(localized: "Order #1042"),
                supportingText: String(
                    localized: "Two books and a notebook. Shipped, and expected to arrive tomorrow."
                ),
                overline: String(localized: "28 October"),
                divider: .full,
                tagKey: "order_1042",
                trailing: { PantrixTag(String(localized: "On its way"), tone: .info) }
            )
            PantrixListItem(
                String(localized: "Order #1039"),
                supportingText: String(localized: "A pair of headphones."),
                overline: String(localized: "21 October"),
                tagKey: "order_1039",
                trailing: { PantrixTag(String(localized: "Delivered"), tone: .success) }
            )
        }
    }
}

/// A search's results: the word searched for is set in bold in the title (the `PantrixListItem` that takes an
/// `AttributedString`), and the supporting text says where it was found.
private struct ListItemFoundSample: View {
    private let typed = "Area"

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(["Text Area", "Filled Text Area"].enumerated()), id: \.offset) { place, title in
                PantrixListItem(
                    marked(title),
                    supportingText: String(localized: "Component · Form"),
                    tagKey: "found_\(place)",
                    action: {},
                    leading: { PantrixIcon(.search) }
                )
            }
        }
    }

    /// A title with what was typed in bold.
    private func marked(_ title: String) -> AttributedString {
        var marked = AttributedString(title)
        if let found = marked.range(of: typed) { marked[found].inlinePresentationIntent = .stronglyEmphasized }
        return marked
    }
}

/// The supporting text has a mark of its own before it (`supportingLeading`): the state of a shared file as a tag, and
/// that it is a favourite as a small icon, before who changed it. The mark stands in the middle of the text's line; on
/// a narrow screen the text is cut first. The icon is only a picture: what it says the text says in words too.
private struct ListItemSupportingMarkSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(spacing: 0) {
            PantrixListItem(
                String(localized: "Budget 2027"),
                supportingText: String(localized: "Elif Şahin changed it today at 12:40"),
                chevron: true,
                divider: .inset,
                supportingMaxLines: 1,
                tagKey: "file_budget",
                action: {},
                leading: { PantrixIcon(.file) },
                supportingLeading: { PantrixTag(String(localized: "Draft"), tone: .warning, size: .small) }
            )
            PantrixListItem(
                String(localized: "The contract"),
                supportingText: String(localized: "Favourite · Mert Kaya changed it yesterday"),
                chevron: true,
                supportingMaxLines: 1,
                tagKey: "file_contract",
                action: {},
                leading: { PantrixIcon(.file) },
                supportingLeading: { PantrixIcon(.star, size: theme.iconSizes.xs) }
            )
        }
    }
}

/// The row itself is a control: the first two are a switch each, and those under them a checkbox each, with the box at
/// the start (`controlPosition`). Press anywhere on a row to turn it; its words start where those of the row on top do,
/// which leads on to another screen. A switch that is pressed by itself goes into `trailing`.
private struct ListItemControlsSample: View {
    @State private var isDark = true
    @State private var savesData = false
    @State private var chosen: Set = ["invoice"]

    var body: some View {
        VStack(spacing: 0) {
            PantrixListItem(
                String(localized: "Language"),
                trailingText: String(localized: "English"),
                chevron: true,
                tagKey: "language"
            ) {}
            PantrixListItem(
                String(localized: "Dark theme"),
                checked: $isDark,
                supportingText: String(localized: "Easy on the eyes at night"),
                tagKey: "dark_theme"
            )
            PantrixListItem(
                String(localized: "Data saver"),
                checked: $savesData,
                divider: .full,
                tagKey: "data_saver"
            )
            choice("invoice", String(localized: "The invoice"))
            choice("contract", String(localized: "The contract"))
        }
    }

    private func choice(_ key: String, _ name: String) -> some View {
        let isChosen = Binding {
            chosen.contains(key)
        } set: { isOn in
            if isOn { chosen.insert(key) } else { chosen.remove(key) }
        }
        return PantrixListItem(
            name,
            checked: isChosen,
            control: .checkbox,
            controlPosition: .start,
            tagKey: "choose_\(key)"
        )
    }
}

/// `size` takes the row's least height from a step of the family: the same row in four sizes, 36, 40, 44 and 52 points
/// tall. A menu's dense row, a pane's actions, the platform's own row and a tall row that reads a figure. A row that is
/// pressed, at whatever step, is never lower than the 44 points a finger needs.
private struct ListItemSizesSample: View {
    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(PantrixListItemSize.allCases.enumerated()), id: \.offset) { place, size in
                PantrixListItem(
                    name(of: size),
                    trailingText: "\(size)",
                    divider: .inset,
                    size: size,
                    tagKey: "size_\(place)",
                    leading: { PantrixIcon(.folder) }
                )
            }
        }
    }

    private func name(of size: PantrixListItemSize) -> String {
        switch size {
        case .extraSmall: String(localized: "Extra small")
        case .small: String(localized: "Small")
        case .medium: String(localized: "Medium")
        case .large: String(localized: "Large")
        }
    }
}

/// Its own style and colours: the row of two lines is 52 points tall in place of 60 (the `medium` step of
/// `PantrixListItemStyle`), the title in the theme's `callout` role, the chosen row in a success colour
/// (`PantrixListItemColors`), the description in the `footnote` type (`supportingTextStyle`), the price in the code
/// type (`trailingTextStyle`).
private struct ListItemOwnSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var chosen = 0

    private var plans: [(name: String, price: String)] {
        [
            (String(localized: "Weekly"), "29 ₺"),
            (String(localized: "Monthly"), "99 ₺"),
            (String(localized: "Yearly"), "990 ₺")
        ]
    }

    var body: some View {
        let success = theme.colors.success
        VStack(spacing: 0) {
            ForEach(Array(plans.enumerated()), id: \.offset) { place, plan in
                PantrixListItem(
                    plan.name,
                    supportingText: place == 2 ? String(localized: "Two months on us") : nil,
                    trailingText: plan.price,
                    selected: chosen == place,
                    style: PantrixListItemStyle(
                        headlineRole: .callout,
                        medium: PantrixListItemSizeStyle(twoLineHeight: 52)
                    ),
                    colors: PantrixListItemColors(
                        selectedContainer: success.container,
                        selectedContent: success.onContainer
                    ),
                    supportingTextStyle: theme.typography.footnote,
                    trailingTextStyle: theme.typography.code,
                    tagKey: "plan_\(place)"
                ) {
                    chosen = place
                }
            }
        }
    }
}
