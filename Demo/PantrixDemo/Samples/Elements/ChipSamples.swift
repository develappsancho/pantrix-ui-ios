import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A chip is a compact action, a filter that goes on and off, or an item the user put in and can take out again: a
/// recipient, a tag, an applied filter.
///
/// There are two kinds of `PantrixChip`. The one that takes an `action` does something, and without one it only shows a
/// value; it can carry a remove button. The one that takes a `selected` binding is a filter: it is on or off.
/// `PantrixChoiceChip` is a chip of a row in which one is chosen.
///
/// - **Action.** A chip given an `action` is a button, and its name is its label. `leadingIcon` puts an icon before the
///   label.
/// - **Filter.** A filter that is on is drawn filled and carries a tick in the icon's place: it is not colour alone
///   that says it is on. VoiceOver hears a button that is selected or not. The chip keeps nothing by itself: it is
///   whatever `selected` says.
/// - **A filter's own slots.** A filter shows whatever is put before its label with `leading` and after it with
///   `trailing`: a dot in a type's colour, how many there are of that type. What stands before it is in the tick's
///   place, on and off alike: it says which type the chip is, and the fill that it is on. Text in both is drawn in the
///   icon's colour; the chip stays one target, and VoiceOver hears what the slots write with the label.
/// - **A single choice.** `PantrixChoiceChip` has one of a row chosen: the chosen one is drawn filled, carries no tick,
///   and VoiceOver hears it as the selected one. It takes an icon, or a mark of its own colour with `leading`, before
///   its label and a count with `trailing` after it; `PantrixChipColors(selectedBorder:)` gives the chosen one an edge.
/// - **Remove button.** `onRemove` puts a cross at the chip's end: it is a target of its own, and VoiceOver reads it
///   with the label, "Remove Ayşe Yılmaz". The chip does not take itself out; `onRemove` does.
/// - **A chip that only shows a value.** A chip given neither an `action` nor `selected` shows a value, and a filter or
///   a choice given `readOnly: true` only shows what was chosen: they take no press and no focus, but still tell
///   VoiceOver their names.
/// - **Long label.** A label too long for its room ends in an ellipsis; the icon and the cross stay whole.
/// - **Disabled.** With `.disabled(true)` neither the chip nor its cross can be pressed; the chip is drawn in the
///   theme's disabled colours.
/// - **Colours and style.** `colors` changes only the colours it gives, and `style` only the dimensions it gives.
/// - **Size.** The chip is a pill 32 points tall, and the room a finger needs is reserved around it. In a dense row
///   `PantrixChipStyle(reservesTouchTarget: false)` gives that room up, and a press just past the chip still reaches
///   it.
/// - **Automation.** A chip given a `tagKey` carries the tag `Chip_<tagKey>`, and its cross `ChipRemove_<tagKey>`. A
///   press is reported as a `Chip` event, and the event never carries the label's text.
enum ChipSamples: DemoSamples {
    static let api = ["PantrixChip", "PantrixChoiceChip", "PantrixChipStyle", "PantrixChipColors"]

    static let examples = [
        DemoExample("An action chip") { ChipActionsSample() },
        DemoExample("A selectable chip: filters") { ChipFiltersSample() },
        DemoExample("Filters with a dot and a count: their own slots") { ChipDotFiltersSample() },
        DemoExample("One choice") { ChipChoicesSample() },
        DemoExample("Removable chips: recipients") { ChipRecipientsSample() },
        DemoExample("A quieter word before it: filter conditions") { ChipConditionsSample() },
        DemoExample("Chips that only show a value") { ChipValuesOnlySample() },
        DemoExample("A long label") { ChipLongLabelAndWideChipSample() },
        DemoExample("Disabled chips") { ChipDisabledSample() },
        DemoExample("Its own colours") { ChipOwnColorsSample() },
        DemoExample("Shape and style") { ChipShapeAndStyleSample() }
    ]
}

/// The first form: a chip that takes an `action` is a button that does something when it is pressed, and its name is
/// its label. Its shortest form is the first chip: a label and an `action`. In the second, `leadingIcon` stands before
/// the label. The third is disabled with `.disabled(true)`: it is drawn faded and takes no press.
///
/// Press a chip: the line below says which one was pressed last.
private struct ChipActionsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var last: String?

    var body: some View {
        let share = String(localized: "Share")
        let calendar = String(localized: "Add to calendar")
        FlowRow(spacing: theme.spacing.sm) {
            PantrixChip(share, tagKey: "share") { last = share }
            PantrixChip(calendar, leadingIcon: .calendar, tagKey: "calendar") { last = calendar }
            PantrixChip(String(localized: "Archive"), tagKey: "archive") {}.disabled(true)
        }
        PantrixText(
            last.map { String(localized: "Last action: \($0)") } ?? String(localized: "No action pressed yet"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary,
            tagKey: "last_action"
        )
    }
}

/// The second form: a chip that takes a `selected` binding is a filter that goes on and off. The chip keeps nothing by
/// itself: a press writes the value the user asks for into the binding, and here the screen's state keeps the keys of
/// the filters that are on.
///
/// A filter that is on is drawn filled and carries a tick at its start; it is not colour alone that shows it is on. In
/// the filter that has an icon, "Favourites", the tick takes the icon's place and the chip's width does not change. The
/// filters are in a row that scrolls sideways; the line below says how many are on.
private struct ChipFiltersSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var on: Set = ["stock"]

    private var filters: [ChipFilter] {
        [
            ChipFilter(key: "stock", label: String(localized: "In stock")),
            ChipFilter(key: "sale", label: String(localized: "On sale")),
            ChipFilter(key: "starred", label: String(localized: "Favourites"), icon: .star),
            ChipFilter(key: "shipping", label: String(localized: "Free shipping")),
            ChipFilter(key: "new", label: String(localized: "New arrivals")),
            ChipFilter(key: "pickup", label: String(localized: "Store pickup"))
        ]
    }

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: theme.spacing.sm) {
                ForEach(filters, id: \.key) { filter in
                    PantrixChip(
                        filter.label,
                        selected: isOn(filter.key),
                        leadingIcon: filter.icon,
                        tagKey: "filter_\(filter.key)"
                    )
                }
            }
        }
        .scrollIndicators(.hidden)
        PantrixText(
            on.isEmpty ? String(localized: "No filters") : String(localized: "Filters on: \(on.count)"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary,
            tagKey: "filters_on"
        )
    }

    private func isOn(_ key: String) -> Binding<Bool> {
        Binding {
            on.contains(key)
        } set: { isOn in
            if isOn { on.insert(key) } else { on.remove(key) }
        }
    }
}

/// A filter: the key that is kept, the name that is shown, and an icon if it has one.
private struct ChipFilter {
    let key: String
    let label: String
    var icon: PantrixVector?
}

/// An event list's type filters: each type stands with a dot in its own colour before its label (`leading`) and how
/// many events it has after it (`trailing`). They are filters, not a single choice: several types are on at once, and a
/// press on one that is on turns it off. On a chip that is on the dot stays in the tick's place; the fill says that it
/// is on. The count is read with the label; the dot is not.
///
/// The line under them says how many types are on.
private struct ChipDotFiltersSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var on: Set = ["custom", "screen"]

    private var types: [CountedKind] {
        let colors = theme.colors
        return [
            CountedKind(key: "custom", label: String(localized: "Custom"), dot: colors.primary.color, count: 3_280_000),
            CountedKind(key: "screen", label: String(localized: "Screen"), dot: colors.success.color, count: 912_000),
            CountedKind(key: "network", label: String(localized: "Network"), dot: colors.info.color, count: 1_400_000),
            CountedKind(key: "crash", label: String(localized: "Crash"), dot: colors.danger.color, count: 86)
        ]
    }

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            ForEach(types, id: \.key) { type in
                PantrixChip(type.label, selected: isOn(type.key), tagKey: "type_\(type.key)") {
                    Circle().fill(type.dot).frame(width: 6, height: 6)
                } trailing: {
                    PantrixText(theme.strings.compact(Double(type.count), fractionDigits: 2))
                }
            }
        }
        PantrixText(
            summary,
            style: theme.typography.footnote,
            color: theme.colors.textSecondary,
            tagKey: "types_on"
        )
    }

    private var summary: String {
        switch on.count {
        case 0: String(localized: "No type is on")
        case 1: String(localized: "1 type on")
        default: String(localized: "\(on.count) types on")
        }
    }

    private func isOn(_ key: String) -> Binding<Bool> {
        Binding {
            on.contains(key)
        } set: { isOn in
            if isOn { on.insert(key) } else { on.remove(key) }
        }
    }
}

/// A kind of thing in a list: its name, the colour of its dot, and how many there are of it.
private struct CountedKind {
    let key: String
    let label: String
    let dot: Color
    let count: Int
}

/// Chips that choose one of a row: a list's status filter, or a page's range of days. The chosen one is drawn filled
/// and outlined, with no tick: several ticks would say that several are chosen. VoiceOver hears each as a button, and
/// the chosen one as selected. Pressing the chosen chip again changes nothing.
///
/// Each writes a dot of its own colour before the label (`leading`) and how many there are after it (`trailing`). The
/// line under them says which one is chosen.
private struct ChipChoicesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var chosen = "all"

    private var choices: [CountedKind] {
        let colors = theme.colors
        return [
            CountedKind(key: "all", label: String(localized: "All"), dot: colors.textSecondary, count: 12),
            CountedKind(key: "active", label: String(localized: "Active"), dot: colors.success.color, count: 9),
            CountedKind(key: "paused", label: String(localized: "Paused"), dot: colors.warning.color, count: 3)
        ]
    }

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: theme.spacing.sm) {
                ForEach(choices, id: \.key) { choice in
                    PantrixChoiceChip(
                        choice.label,
                        selected: choice.key == chosen,
                        colors: PantrixChipColors(selectedBorder: theme.colors.primary.color),
                        tagKey: "choice_\(choice.key)"
                    ) {
                        chosen = choice.key
                    } leading: {
                        Circle().fill(choice.dot).frame(width: 6, height: 6)
                    } trailing: {
                        PantrixText(theme.strings.number(choice.count))
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
        PantrixText(
            String(localized: "Chosen: \(choices.first { $0.key == chosen }?.label ?? "")"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary,
            tagKey: "choice_shown"
        )
    }
}

/// `onRemove` puts a cross at the chip's end. The cross is a button in its own right: VoiceOver says "Remove Ayşe
/// Yılmaz", so the crosses of a row can be told apart. The chip does not take itself out; it is the code here that
/// takes the recipient out of the list.
///
/// A press on the chip itself opens the recipient; a press on the cross does not. Recipients that do not fit in the row
/// go on to the next one. "Restore" puts them all back.
private struct ChipRecipientsSample: View {
    private static let people = [
        ChipRecipient(key: "ayse", name: "Ayşe Yılmaz"),
        ChipRecipient(key: "ibrahim", name: "İbrahim Öztürk"),
        ChipRecipient(key: "ilker", name: "İlker Kaya"),
        ChipRecipient(key: "selin", name: "Selin Çağlar")
    ]

    @Environment(\.pantrixTheme) private var theme
    @State private var kept = people
    @State private var opened: ChipRecipient?

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            ForEach(kept, id: \.key) { person in
                PantrixChip(person.name, leadingIcon: .person, tagKey: "recipient_\(person.key)") {
                    opened = person
                } onRemove: {
                    kept.removeAll { $0 == person }
                    if opened == person { opened = nil }
                }
            }
        }
        HStack(spacing: theme.spacing.sm) {
            PantrixText(
                opened.map { String(localized: "Opened: \($0.name)") }
                    ?? String(localized: "Recipients: \(kept.count)"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary,
                tagKey: "recipients"
            )
            PantrixButton(String(localized: "Restore"), variant: .text, size: .small, tagKey: "restore") {
                kept = Self.people
            }
            .disabled(kept.count == Self.people.count)
        }
    }
}

/// A recipient: a key for tests, which is not made of the name, and the name.
private struct ChipRecipient: Hashable {
    let key: String
    let name: String
}

/// A step's filters: each a condition written with a quieter word before it, `where device_brand = Samsung`. A
/// removable chip's `leading` slot takes a word in the icon's place, which may be larger than an icon; `trailing` puts
/// a count after the label, before the cross. Both take the icon's quiet colour. VoiceOver reads the words with the
/// label, and the cross by itself.
private struct ChipConditionsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var conditions = ["device_brand = Samsung", "os_version ≥ 14", "country = TR"]

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            ForEach(Array(conditions.enumerated()), id: \.element) { place, condition in
                PantrixChip(
                    condition,
                    tagKey: "condition_\(place)",
                    onRemove: { conditions.removeAll { $0 == condition } },
                    leading: { PantrixText(place == 0 ? String(localized: "where") : String(localized: "and")) },
                    trailing: { if place == 0 { PantrixText(theme.strings.number(12_480)) } }
                )
            }
        }
    }
}

/// Two chips that cannot be pressed. "Members only" is a filter and was given `readOnly: true`: it takes no press and
/// no focus, but still tells VoiceOver its name and that it is on. "Draft", given no `action`, only shows a value: it
/// is one item for VoiceOver.
///
/// Neither of them is disabled: they are drawn in their own colours, and simply have nothing to press.
private struct ChipValuesOnlySample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixChip(String(localized: "Members only"), selected: .constant(true), readOnly: true, tagKey: "locked")
            PantrixChip(String(localized: "Draft"), tagKey: "draft")
        }
    }
}

/// A label too long for its room ends in an ellipsis. The icon and the cross take their room first and the label is
/// given what is left: a long label gets shorter, while its icon and its cross stay whole. This chip cannot be pressed
/// but can be removed: a chip given no `action` still carries its cross when `onRemove` is given.
private struct ChipLongLabelAndWideChipSample: View {
    var body: some View {
        PantrixChip(
            String(localized: "Third-quarter reports as they were sent to the board, with all their attachments"),
            leadingIcon: .folder,
            tagKey: "long",
            onRemove: {}
        )
    }
}

/// With `.disabled(true)` the chip cannot be pressed, and it says so to VoiceOver too. A disabled chip is drawn in the
/// theme's disabled colours: a filter that is on takes the disabled fill; a chip without a fill stays without one, and
/// its label fades. Along with the chip, its cross cannot be pressed either.
///
/// The last chip was given `colors`, but it was drawn like the others all the same: so that a disabled chip looks the
/// same everywhere in a product, it uses the theme's colours and not its own.
private struct ChipDisabledSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let own = theme.ownColor
        FlowRow(spacing: theme.spacing.sm) {
            PantrixChip(String(localized: "In stock"), selected: .constant(true), tagKey: "disabled_on")
                .disabled(true)
            PantrixChip(String(localized: "On sale"), selected: .constant(false), tagKey: "disabled_off")
                .disabled(true)
            PantrixChip(
                "Selin Çağlar",
                leadingIcon: .person,
                tagKey: "disabled_recipient",
                action: {},
                onRemove: {}
            )
            .disabled(true)
            PantrixChip(
                String(localized: "My collection"),
                selected: .constant(true),
                colors: PantrixChipColors(selectedContainer: own.color, selectedContent: own.onColor),
                tagKey: "disabled_own_colors"
            )
            .disabled(true)
        }
    }
}

/// Two chips whose colours were given by the caller. The first is a filled action: its fill, its label and its icon
/// were given, and its edge was removed with `Color.clear`. The second is a filter, and only the colours it is drawn in
/// while it is on were given: while it is off it is drawn in the theme's. Press the filter to turn it off and see the
/// difference.
///
/// `PantrixChipColors` changes only the colours that are given; one that is left out is decided by the theme's role.
private struct ChipOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var isInCollection = true

    var body: some View {
        let own = theme.ownColor
        HStack(spacing: theme.spacing.sm) {
            PantrixChip(
                String(localized: "New season"),
                leadingIcon: .star,
                colors: PantrixChipColors(
                    container: own.container,
                    content: own.onContainer,
                    icon: own.onContainer,
                    border: .clear
                ),
                tagKey: "new_season"
            ) {}
            PantrixChip(
                String(localized: "My collection"),
                selected: $isInCollection,
                colors: PantrixChipColors(selectedContainer: own.color, selectedContent: own.onColor),
                tagKey: "my_collection"
            )
        }
    }
}

/// `style` changes this chip's geometry alone; the fields it leaves out come from the theme's style. The first chip has
/// no style: the library's chip is a pill. The second's corners are slightly rounded with `.small`. The third's are
/// fully rounded with `.full`, which is the library's own shape too: it is for a theme whose chips have corners. The
/// fourth is 40 points tall with 20 points beside its label. The last one's edge is dashed with `borderDash`: a chip
/// that offers to add something, as "+ Add rule" after the rules it adds to, is set apart from the others so.
private struct ChipShapeAndStyleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixChip(String(localized: "No style"), tagKey: "plain") {}
            PantrixChip(
                String(localized: "Slightly rounded"),
                style: PantrixChipStyle(shape: .small),
                tagKey: "rounded"
            ) {}
            PantrixChip(String(localized: "Fully rounded"), style: PantrixChipStyle(shape: .full), tagKey: "pill") {}
            PantrixChip(
                String(localized: "Tall"),
                style: PantrixChipStyle(height: 40, horizontalPadding: 20),
                tagKey: "tall"
            ) {}
            PantrixChip(
                String(localized: "Add rule"),
                leadingIcon: .plus,
                style: PantrixChipStyle(borderDash: PantrixDividerDash(3)),
                tagKey: "add_rule"
            ) {}
        }
    }
}
