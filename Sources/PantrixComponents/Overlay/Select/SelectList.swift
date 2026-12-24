import PantrixFoundation
import SwiftUI

/// An option of a select, whatever it stands for.
struct SelectRowOption {
    let label: String
    let icon: PantrixVector?
    let isEnabled: Bool
    let group: String?
    let supportingText: String?
    let tagKey: String?
    let leading: (() -> AnyView)?
}

/// What a select's list holds, and what it is drawn with.
struct SelectListTraits {
    /// The control's name without `Pantrix`.
    let component: String
    /// Whether several options can be chosen.
    let isSeveral: Bool
    let options: [SelectRowOption]
    let chosen: Set<Int>
    let style: PantrixSelectStyle
    let paint: SelectPaint
    let tag: String?
    let tagKey: String?
    /// How the options are searched, or nil for a list that has no field for it.
    let search: Search?
    let isSheet: Bool
    let isLoading: Bool
    var footer: (() -> AnyView)?
    var empty: ((String) -> AnyView)?

    /// The field a list is searched by.
    struct Search {
        let placeholder: String?
        let style: PantrixTextFieldStyle?
        let colors: PantrixTextFieldColors?
        /// How tall the field is.
        let height: CGFloat
    }

    func rowHeight(_ theme: PantrixThemeValues) -> CGFloat {
        max(style.itemHeight ?? 0, theme.platform.minTouchTarget)
    }

    /// What a row leaves at its sides. The hairline round the panel is counted in.
    func inset(_ theme: PantrixThemeValues) -> CGFloat {
        isSheet ? theme.spacing.lg : (style.horizontalPadding ?? 0) - hairline
    }

    /// How tall the list is with some of its rows, at the most.
    func height(ofRows rows: Int, _ theme: PantrixThemeValues) -> CGFloat {
        let around = (style.verticalPadding ?? 0) * 2 + (search.map { $0.height + hairline * 2 } ?? 0)
        return min(around + rowHeight(theme) * CGFloat(rows), style.maxHeight ?? .infinity)
    }

    /// The options whose label holds what is typed, by their place.
    func matching(_ typed: String, language: String) -> [Int] {
        guard !typed.isEmpty else { return Array(options.indices) }
        let query = typed.folded(for: language)
        return options.indices.filter { options[$0].label.folded(for: language).contains(query) }
    }
}

/// The row a keyboard's arrows are on.
struct SelectMark {
    /// The row an arrow goes to: the next that can be chosen, and from the last one round to the first.
    ///
    /// - Parameters:
    ///   - mark: The row it is on, or nil before the first arrow.
    ///   - start: Where it starts: the first chosen row, or nil.
    ///   - stops: The rows that can be chosen, in the order they stand.
    ///   - isForward: Whether the arrow points down.
    static func next(from mark: Int?, start: Int?, among stops: [Int], isForward: Bool) -> Int? {
        guard let place = (mark ?? start).flatMap(stops.firstIndex(of:)) else {
            return isForward ? stops.first : stops.last
        }
        return stops[(place + (isForward ? 1 : stops.count - 1)) % stops.count]
    }
}

/// The list of a select: its rows, the field they are searched by and what stands under them.
struct SelectList: View {
    let list: SelectListTraits
    /// Whether the list stands over its box: the field stands next to the box then, under the rows.
    let isAbove: Bool
    let onPick: (Int) -> Void
    @Environment(\.pantrixTheme) private var theme
    @State private var query = ""
    /// The row the arrows went to, and what was typed by then.
    @State private var moved: (row: Int, typed: String)?
    @FocusState private var holdsTheKeys: Bool

    private var typed: String { query.trimmingCharacters(in: .whitespaces) }

    /// The rows that match what is typed now.
    private var listed: [Int] { list.matching(typed, language: theme.locale.language) }

    /// The row the keyboard is on: the one the arrows went to, and the first that can be chosen once something else is
    /// typed.
    private var mark: Int? {
        if let moved, moved.typed == typed { return moved.row }
        return typed.isEmpty ? nil : listed.first { list.options[$0].isEnabled }
    }

    var body: some View {
        let listed = listed
        let first = first(in: listed)
        let mark = mark
        panel {
            HuggingColumn {
                // Next to the box, over the rows or under them, and the same field in either place.
                search.columnOrder(isAbove ? 2 : 0)
                rows(listed, first, mark).layoutPriority(-1).columnOrder(1)
                if let footer = list.footer { foot(footer()).columnOrder(1) }
            }
        }
    }

    /// The first chosen row, which the arrows start from.
    private func first(in listed: [Int]) -> Int? {
        listed.first { list.chosen.contains($0) && list.options[$0].isEnabled }
    }

    @ViewBuilder
    private func panel(@ViewBuilder _ content: () -> some View) -> some View {
        if list.isSheet {
            content().frame(maxWidth: .infinity, alignment: .topLeading)
        } else {
            PantrixSurface(
                color: list.paint.container,
                shape: theme.shape(list.style.shape ?? .medium),
                border: list.paint.border,
                elevation: list.style.elevation ?? 0
            ) {
                HuggingFrame(maxHeight: list.style.maxHeight ?? .infinity) {
                    content().frame(maxWidth: .infinity, alignment: .topLeading)
                }
            }
        }
    }

    // MARK: The rows

    private func rows(_ listed: [Int], _ first: Int?, _ mark: Int?) -> some View {
        ScrollViewReader { reader in
            HuggingScroll {
                VStack(alignment: .leading, spacing: 0) {
                    if listed.isEmpty, !list.isLoading { nothing }
                    ForEach(Array(listed.enumerated()), id: \.element) { place, index in
                        if let group = headed(place, in: listed) { head(group, count: run(from: place, in: listed)) }
                        SelectRow(
                            option: list.options[index],
                            index: index,
                            list: list,
                            isMarked: mark == index
                        ) { onPick(index) }
                    }
                    if list.isLoading { loadingRows }
                }
            }
            // The rows stand inside the hairline round the panel, as a menu's do.
            .padding(.horizontal, list.isSheet ? 0 : hairline)
            .padding(.vertical, list.style.verticalPadding)
            .onAppear { if let first { reader.scrollTo(first, anchor: .center) } }
            .onChange(of: mark) { if let mark { reader.scrollTo(mark) } }
        }
        .modifier(
            ListKeys(isOn: list.search == nil, holdsTheKeys: $holdsTheKeys) { heard($0) }
        )
    }

    /// The group a row is the first of, or nil.
    private func headed(_ place: Int, in listed: [Int]) -> String? {
        let group = list.options[listed[place]].group
        return place > 0 && list.options[listed[place - 1]].group == group ? nil : group
    }

    /// How many rows of one group stand from a place on.
    private func run(from place: Int, in listed: [Int]) -> Int {
        let group = list.options[listed[place]].group
        return listed[place...].prefix { list.options[$0].group == group }.count
    }

    private func head(_ name: String, count: Int) -> some View {
        let type = theme.typography[list.style.groupRole ?? .footnote]
            .merged(with: PantrixTextStyle(weight: list.style.groupWeight))
        return HStack(spacing: list.style.iconGap ?? 0) {
            PantrixText(name, style: type, color: list.paint.quiet, maxLines: 1)
                .frame(maxWidth: .infinity, alignment: .leading)
            PantrixText(theme.strings.number(count), style: type, color: list.paint.quiet, maxLines: 1)
        }
        .padding(.horizontal, list.inset(theme))
        .padding(.vertical, theme.spacing.xs)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private var nothing: some View {
        let strings = theme.strings
        Group {
            if let empty = list.empty {
                empty(typed)
                    .environment(\.pantrixContentColor, list.paint.quiet)
                    .environment(\.pantrixTextStyle, theme.typography.label)
                    .padding(.vertical, list.style.verticalPadding)
            } else {
                PantrixText(
                    list.options.isEmpty ? strings.noOptions : strings.noMatches,
                    style: theme.typography.label,
                    color: list.paint.quiet
                )
            }
        }
        .padding(.horizontal, list.inset(theme))
        .frame(maxWidth: .infinity, minHeight: list.rowHeight(theme), alignment: .leading)
    }

    private var loadingRows: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach([0.6, 0.4, 0.7], id: \.self) { share in
                PantrixSkeleton()
                    .frame(height: theme.spacing.md)
                    .shareOfTheWidth(share)
                    .padding(.horizontal, list.inset(theme))
                    .frame(maxWidth: .infinity, minHeight: list.rowHeight(theme), alignment: .leading)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(theme.strings.loading)
    }

    private func foot(_ content: some View) -> some View {
        content
            .environment(\.pantrixContentColor, list.paint.quiet)
            .environment(\.pantrixTextStyle, theme.typography.footnote)
            .padding(.horizontal, list.inset(theme))
            .padding(.vertical, list.style.verticalPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: The search

    @ViewBuilder
    private var search: some View {
        if let search = list.search {
            VStack(spacing: 0) {
                if isAbove { PantrixDivider(color: list.paint.border) }
                SearchField(
                    component: "\(list.component)Search",
                    query: $query,
                    placeholder: search.placeholder ?? theme.strings.search,
                    style: search.style,
                    colors: search.colors,
                    ink: SearchInk(
                        text: list.paint.content,
                        placeholder: list.paint.hint,
                        icon: list.paint.quiet
                    ),
                    tagKey: list.tagKey
                )
                .onKeyPress(keys: [.upArrow, .downArrow], phases: [.down, .repeat]) { press in
                    heard(press.key) ? .handled : .ignored
                }
                .onSubmit { if let mark { onPick(mark) } }
                // Inside the hairline at the panel's edge the field is at, and at its sides.
                .padding(.horizontal, hairline)
                .padding(isAbove ? .bottom : .top, hairline)
                if !isAbove { PantrixDivider(color: list.paint.border) }
            }
        }
    }

    // MARK: The keyboard

    /// Keys that are typed fast come before what the ones before them did is drawn: each asks for the rows as they are
    /// by then.
    private func heard(_ key: KeyEquivalent) -> Bool {
        let listed = listed
        let stops = listed.filter { list.options[$0].isEnabled }
        func go(to row: Int?) { moved = row.map { ($0, typed) } }
        switch key {
        case .downArrow, .upArrow:
            go(to: SelectMark.next(from: mark, start: first(in: listed), among: stops, isForward: key == .downArrow))
        case .home: go(to: stops.first)
        case .end: go(to: stops.last)
        case .return, .space:
            guard let mark else { return false }
            onPick(mark)
        default: return false
        }
        return true
    }
}

/// Has a list without a field of its own hear a keyboard.
private struct ListKeys: ViewModifier {
    let isOn: Bool
    let holdsTheKeys: FocusState<Bool>.Binding
    let hear: (KeyEquivalent) -> Bool

    func body(content: Content) -> some View {
        if isOn {
            content
                .focusable(interactions: .edit)
                .focused(holdsTheKeys)
                .focusEffectDisabled()
                .onKeyPress(keys: [.upArrow, .downArrow, .home, .end, .return, .space], phases: [.down, .repeat]) {
                    hear($0.key) ? .handled : .ignored
                }
                .onAppear { holdsTheKeys.wrappedValue = true }
        } else {
            content
        }
    }
}

/// One option in the list.
private struct SelectRow: View {
    let option: SelectRowOption
    let index: Int
    let list: SelectListTraits
    let isMarked: Bool
    let pick: () -> Void
    private var around = Surroundings()
    @Environment(\.dynamicTypeSize) private var typeSize

    init(
        option: SelectRowOption,
        index: Int,
        list: SelectListTraits,
        isMarked: Bool,
        pick: @escaping () -> Void
    ) {
        self.option = option
        self.index = index
        self.list = list
        self.isMarked = isMarked
        self.pick = pick
    }

    private var isChosen: Bool { list.chosen.contains(index) }
    private var isFilled: Bool { isChosen && !list.isSeveral }

    private var ink: Color {
        guard option.isEnabled else { return list.paint.disabled }
        return isFilled ? list.paint.selectedContent : list.paint.content
    }

    var body: some View {
        let theme = around.theme
        let strings = theme.strings
        let part = "\(list.component)Option"
        Button(action: pick) { line }
            .buttonStyle(
                PressStyle { label, state in
                    label
                        .background(isFilled ? list.paint.selectedContainer : .clear)
                        .overlay { PressCover(state: state, ink: ink, shape: .rectangle) }
                        .focusRing(
                            state.isFocused || isMarked,
                            shape: .rectangle,
                            color: isFilled ? list.paint.selectedRing : list.paint.ring,
                            width: theme.platform.focusRingWidth,
                            inset: true
                        )
                        .contentShape(.rect)
                }
            )
            .disabled(!option.isEnabled)
            .accessibilityAddTraits(list.isSeveral ? .isToggle : isChosen ? .isSelected : [])
            .accessibilityValue(list.isSeveral ? (isChosen ? strings.on : strings.off) : "")
            .checkName(part, name: option.label)
            .checkContrast("Select") { [ink, paint = list.paint, isEnabled = option.isEnabled, isFilled] in
                guard isEnabled else { return [] }
                return isFilled
                    ? [.init("selectedContent on selectedContainer", ink, on: paint.selectedContainer, need: .text)]
                    : [.init("content on container", ink, on: paint.container, need: .text)]
            }
            .pantrixTestTag(around.partTag(part, option.tagKey, at: index, in: list.tag))
            .id(index)
    }

    private var line: some View {
        let theme = around.theme
        let gap = list.style.iconGap ?? 0
        let iconSize = theme.iconSize(list.style.iconSize ?? .large)
        let quiet = option.isEnabled ? list.paint.quiet : list.paint.disabled
        return HStack(spacing: gap) {
            if list.isSeveral {
                CheckboxBox(
                    state: isChosen ? .on : .off,
                    paint: CheckboxPaint(nil, in: theme.colors, isEnabled: option.isEnabled, isInError: false),
                    style: theme.style(PantrixCheckboxStyle.self),
                    isFocused: false
                )
            }
            // A mark stands on the label's line, and not between the label and what is under it.
            HStack(alignment: option.supportingText == nil ? .center : .firstTextBaseline, spacing: gap) {
                mark(iconSize)
                RowLabel(
                    text: option.label,
                    color: ink,
                    style: theme.typography.label,
                    supportingText: option.supportingText,
                    supportingColor: quiet,
                    supportingStyle: theme.typography.footnote
                )
            }
            if isFilled { PantrixIcon(.check, size: iconSize, tint: ink) }
        }
        .padding(.horizontal, list.inset(theme))
        .padding(.vertical, option.supportingText == nil ? 0 : theme.spacing.xs)
        .frame(minHeight: list.rowHeight(theme))
    }

    @ViewBuilder
    private func mark(_ size: CGFloat) -> some View {
        Group {
            if let leading = option.leading {
                leading().environment(\.pantrixContentColor, ink)
            } else if let icon = option.icon {
                PantrixIcon(icon, size: size, tint: ink)
            }
        }
        .onTheFirstLine(around.theme.typography.label.resolved(for: typeSize).baseline)
    }
}
