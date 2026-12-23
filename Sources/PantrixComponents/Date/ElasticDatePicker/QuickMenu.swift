import PantrixFoundation
import SwiftUI

/// A panel of an app's own in an elastic date picker's quick menu: a title over what it holds, with a line between it
/// and the menu's other parts.
public struct PantrixElasticQuickPanel {
    /// What the panel is called, a heading over it.
    public let title: String
    let content: @MainActor () -> AnyView

    /// - Parameters:
    ///   - title: What the panel is called, a heading over it.
    ///   - content: What the panel holds. What is chosen in it is the app's to set.
    public init(title: String, @ViewBuilder content: @escaping @MainActor () -> some View) {
        self.title = title
        self.content = { @MainActor in AnyView(content()) }
    }
}

/// The parts of an elastic date picker's quick menu, for a menu in an order of the app's own.
///
/// Each part stands where it is put, and the menu draws a line between each two. One with nothing to show, the ranges
/// used lately where there are none, takes no room and no line. A part that is left out is not in the menu.
///
/// ```swift
/// PantrixElasticDatePicker(range: $range) { menu in
///     menu.commonlyUsed
///     menu.panel(String(localized: "Releases")) { ReleasePicker(range: $range) }
///     menu.quickSelect
/// }
/// ```
@MainActor
public struct PantrixElasticQuickMenu {
    let model: ElasticModel

    /// The last or the next amount of a unit, the buttons that move the range by its length, and Apply.
    public var quickSelect: some View { QuickSelect(model: model) }

    /// The ranges the picker offers by name, in two columns.
    @ViewBuilder
    public var commonlyUsed: some View {
        let ranges = model.commonlyUsed
        if !ranges.isEmpty {
            RangeList(
                title: model.wording.strings.commonlyUsed,
                ranges: ranges.map { ($0.label, $0.range) },
                columns: 2,
                key: "commonly_used",
                model: model
            )
        }
    }

    /// The ranges used lately, the latest first, where there are any.
    @ViewBuilder
    public var recentlyUsed: some View {
        if let ranges = model.options.recentlyUsed?.ranges, !ranges.isEmpty {
            RangeList(
                title: model.wording.strings.recentlyUsed,
                ranges: ranges.map { (model.wording.range($0, named: model.commonlyUsed), $0) },
                columns: 1,
                key: "recently_used",
                model: model
            )
        }
    }

    /// The picker's own panels, each a part of its own.
    public var customPanels: some View {
        ForEach(model.options.quickPanels.indices, id: \.self) { index in
            let panel = model.options.quickPanels[index]
            QuickPart(title: panel.title, content: panel.content)
        }
    }

    /// The refresh by itself, where the picker takes a change of it.
    @ViewBuilder
    public var autoRefresh: some View {
        if let change = model.calls.changeAutoRefresh { AutoRefreshSection(model: model, change: change) }
    }

    /// A panel of the app's own.
    ///
    /// - Parameters:
    ///   - title: What the panel is called, a heading over it.
    ///   - content: What the panel holds.
    public func panel(_ title: String, @ViewBuilder content: @escaping () -> some View) -> some View {
        QuickPart(title: title, content: content)
    }
}

/// The quick menu: its parts in the app's order where it gave one, a line between each two.
struct QuickMenu: View {
    let model: ElasticModel
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        Group(subviews: parts) { parts in
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                ForEach(parts) { part in
                    if part.id != parts.first?.id { PantrixDivider() }
                    part.frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    @ViewBuilder
    private var parts: some View {
        let menu = PantrixElasticQuickMenu(model: model)
        if model.options.layout == .autoRefreshOnly {
            menu.autoRefresh
        } else if let own = model.options.quickMenu {
            own(menu)
        } else {
            menu.quickSelect
            menu.commonlyUsed
            menu.recentlyUsed
            menu.customPanels
            menu.autoRefresh
        }
    }
}

/// A part of the quick menu with its name over it.
private struct QuickPart<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            SectionName(name: title)
            content()
        }
    }
}

/// The last or the next amount of a unit and Apply. It starts at the range on show where that is such a range, and at
/// the last 15 minutes where not.
private struct QuickSelect: View {
    let model: ElasticModel
    /// What was changed since the range on show was set.
    @State private var isLast: Bool?
    @State private var typed: String?
    @State private var unit: PantrixTimeUnit?
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let strings = theme.strings
        let start = QuickRange(of: model.range)
        let quick = QuickRange(
            isLast: isLast ?? start.isLast,
            amount: (typed.map { Int($0) } ?? start.amount) ?? 0,
            unit: unit ?? start.unit
        )
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            header
            QuickSelectRow(
                gap: theme.spacing.sm,
                shown: (
                    box(of: quick.isLast ? strings.lastTime : strings.nextTime),
                    box(of: strings.timeWords.unit(quick.unit, count: quick.amount))
                )
            ) {
                PantrixSelect(
                    options: [
                        .init(value: true, label: strings.lastTime), .init(value: false, label: strings.nextTime)
                    ],
                    selected: Binding {
                        quick.isLast
                    } set: {
                        isLast = $0
                    },
                    accessibilityLabel: strings.timeTense,
                    tagKey: model.key("direction")
                )
                PantrixTextField(
                    text: Binding {
                        typed ?? "\(start.amount)"
                    } set: {
                        typed = String(digits(of: $0).prefix(4))
                    },
                    // A few digits: the field's own room at its sides would take most of the row's share.
                    style: PantrixTextFieldStyle(horizontalPadding: theme.spacing.sm),
                    accessibilityLabel: strings.timeValue,
                    tagKey: model.key("amount")
                )
                .numberKeyboard(withReturnKey: true)
                .submitLabel(.done)
                PantrixSelect(
                    options: PantrixTimeUnit.allCases.map {
                        .init(value: $0, label: strings.timeWords.unit($0, count: quick.amount))
                    },
                    selected: Binding {
                        quick.unit
                    } set: {
                        unit = $0
                    },
                    accessibilityLabel: strings.timeUnit,
                    tagKey: model.key("unit")
                )
                ApplyButton(tagKey: model.key("quick_apply"), canApply: quick.amount > 0) {
                    model.apply(quick.range, closes: true)
                }
            }
        }
        .onChange(of: model.range) { (isLast, typed, unit) = (nil, nil, nil) }
    }

    /// The section's name, and the buttons that move the range on show by its own length and keep the menu open.
    private var header: some View {
        let strings = theme.strings
        return HStack(spacing: 0) {
            SectionName(name: strings.quickSelect).frame(maxWidth: .infinity, alignment: .leading)
            PantrixIconButton(
                .chevronBack,
                accessibilityLabel: strings.previousTimeWindow,
                tagKey: model.key("previous")
            ) {
                if let range = model.moved(-1) { model.apply(range, closes: false) }
            }
            PantrixIconButton(
                .chevronForward,
                accessibilityLabel: strings.nextTimeWindow,
                tagKey: model.key("next")
            ) {
                if let range = model.moved(1) { model.apply(range, closes: false) }
            }
        }
    }

    /// How wide a select's box is for some words: its room at its start, the words, and its chevron's slot.
    private func box(of words: String) -> CGFloat {
        let look = FieldSkin.outlined(nil, nil)
            .look(in: theme, around: PantrixTextFieldColors(), state: FieldState(), isOneLine: true)
        let width = measured(words, in: look.typed, width: .infinity, typeSize).width.rounded(.up)
        return width + look.sidePadding + look.besideSlot + look.slot
    }
}

/// The last or the next amount of a unit, as a quick select makes a range of it.
struct QuickRange: Equatable {
    let isLast: Bool
    let amount: Int
    let unit: PantrixTimeUnit

    init(isLast: Bool, amount: Int, unit: PantrixTimeUnit) {
        self.isLast = isLast
        self.amount = amount
        self.unit = unit
    }

    /// What a quick select of a range starts at.
    init(of range: PantrixTimeRange) {
        switch (range.start, range.end) {
        case (.relative(let amount, let unit, nil), .now) where amount < 0:
            self.init(isLast: true, amount: -amount, unit: unit)
        case (.now, .relative(let amount, let unit, nil)) where amount > 0:
            self.init(isLast: false, amount: amount, unit: unit)
        default: self.init(isLast: true, amount: 15, unit: .minutes)
        }
    }

    var range: PantrixTimeRange {
        isLast
            ? PantrixTimeRange(start: .relative(-amount, unit), end: .now)
            : PantrixTimeRange(start: .now, end: .relative(amount, unit))
    }
}

/// Ranges by their names under a heading, each a link that hands it over: in columns, the first half in the first. They
/// are laid out a row at a time, so that a name on two lines makes its row taller and the next ones stay level.
private struct RangeList: View {
    let title: String
    let ranges: [(name: String, range: PantrixTimeRange)]
    let columns: Int
    let key: String
    let model: ElasticModel
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let rows = (ranges.count + columns - 1) / columns
        // A line of its words and the theme's `sm`: as close as Elastic UI sets its links.
        let height = theme.typography.label.resolved(for: typeSize).lineHeight + theme.spacing.sm
        QuickPart(title: title) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(alignment: .top, spacing: theme.spacing.md) {
                        ForEach(0..<columns, id: \.self) { column in
                            Group {
                                let index = row + column * rows
                                if index < ranges.count { link(index, height) } else { Color.clear.frame(height: 0) }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            }
        }
    }

    private func link(_ index: Int, _ height: CGFloat) -> some View {
        PantrixLink(
            ranges[index].name,
            style: theme.typography.label,
            tagKey: model.key("\(key)_\(index)")
        ) {
            model.apply(ranges[index].range, closes: true)
        }
        .inARow(of: height)
    }
}
