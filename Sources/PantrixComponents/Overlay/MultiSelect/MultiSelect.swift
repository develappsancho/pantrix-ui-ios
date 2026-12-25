import PantrixFoundation
import SwiftUI

/// Several choices out of a list the control opens: the projects a page is narrowed to, the days a shop is open.
///
/// It is a `PantrixSelect` whose list takes several choices: every option is a check box, and the list stays open for
/// the next. The box shows the chosen labels in the options' order, or `valueText`.
///
/// ```swift
/// PantrixMultiSelect(
///     options: days.map { .init(value: $0, label: $0.name) },
///     selected: $open,
///     label: String(localized: "Open days"),
///     tagKey: "days"
/// )
/// ```
public struct PantrixMultiSelect<Value: Hashable, Footer: View, Empty: View>: View {
    private let options: [PantrixSelectOption<Value>]
    private let selected: Set<Value>
    private let onSelectionChange: (Set<Value>) -> Void
    private let field: (any AnyFormField)?
    private let valueText: String?
    private let words: SelectWords
    private let traits: SelectTraits
    @Environment(\.pantrixTheme) private var theme
    private let footer: () -> Footer
    private let empty: (String) -> Empty

    /// - Parameters:
    ///   - options: The choices, in the order they are shown. With none, the list says so.
    ///   - selected: The values that are chosen.
    ///   - label: What the choice is, written over the box: the control's name for a screen reader.
    ///   - placeholder: What the box shows while nothing is chosen.
    ///   - supportingText: Help under the box, or the message while there is an error.
    ///   - error: Whether the choice is wrong: the edge, the label and the supporting text turn to the danger role.
    ///   - valueText: What the box shows while something is chosen, in place of the chosen labels.
    ///   - searchable: Whether the list has a field to search its options by.
    ///   - searchPlaceholder: What the search field shows while it is empty: the theme's word for a search unless
    ///     given.
    ///   - style: This control's own changes to the theme's `PantrixSelectStyle`, which its list is drawn with.
    ///   - fieldStyle: Its own changes to the theme's `PantrixTextFieldStyle`, which its box is drawn with.
    ///   - colors: The list's own colours, in place of the theme's. The check boxes are the theme's.
    ///   - fieldColors: The box's own colours, as a text field takes them.
    ///   - accessibilityLabel: What a screen reader calls the control where it has no `label`.
    ///   - presentation: How the list is shown: under the box, as a sheet from the bottom of the window, or the one in
    ///     a narrow window and the other in a wider one.
    ///   - loading: Whether the options are still being read: rows of placeholders stand after those there are.
    ///   - sheetTitle: The title of a list that is a sheet, where it is to be other than `label`.
    ///   - tagKey: The control's automation key: it is `MultiSelect_<tagKey>`, its list `MultiSelectList_<tagKey>`, the
    ///     list's search field `MultiSelectSearch_<tagKey>`, and its options are named inside it.
    ///   - footer: What stands under the list's options, whatever is searched.
    ///   - empty: What the list shows where it has no rows, given what is searched: the theme's own words unless given.
    public init(
        options: [PantrixSelectOption<Value>],
        selected: Binding<Set<Value>>,
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        valueText: String? = nil,
        searchable: Bool = false,
        searchPlaceholder: String? = nil,
        style: PantrixSelectStyle? = nil,
        fieldStyle: PantrixTextFieldStyle? = nil,
        colors: PantrixSelectColors? = nil,
        fieldColors: PantrixTextFieldColors? = nil,
        accessibilityLabel: String? = nil,
        presentation: PantrixOverlayPresentation = .popover,
        loading: Bool = false,
        sheetTitle: String? = nil,
        tagKey: String? = nil,
        @ViewBuilder footer: @escaping () -> Footer = { EmptyView() },
        @ViewBuilder empty: @escaping (_ query: String) -> Empty = emptySlot
    ) {
        self.options = options
        self.selected = selected.wrappedValue
        onSelectionChange = { selected.wrappedValue = $0 }
        field = nil
        self.valueText = valueText
        words = SelectWords(
            label: label,
            placeholder: placeholder,
            supportingText: supportingText,
            accessibilityLabel: accessibilityLabel,
            sheetTitle: sheetTitle
        )
        traits = SelectTraits(
            isInError: error,
            isSearchable: searchable,
            searchPlaceholder: searchPlaceholder,
            style: style,
            fieldStyle: fieldStyle,
            colors: colors,
            fieldColors: fieldColors,
            presentation: presentation,
            isLoading: loading,
            tagKey: tagKey
        )
        self.footer = footer
        self.empty = empty
    }

    /// Makes a multi-select that is a form's field: its choices, its error and its key are the field's. The rules run
    /// as a choice is made or taken back.
    ///
    /// - Parameters:
    ///   - field: The form's field: a set of the options' values.
    ///   - options: The choices, in the order they are shown.
    ///   - label: What the choice is, written over the box: the control's name for a screen reader.
    ///   - placeholder: What the box shows while nothing is chosen.
    ///   - supportingText: Help under the box, while the field has no error to show there.
    ///   - valueText: What the box shows while something is chosen, in place of the chosen labels.
    ///   - searchable: Whether the list has a field to search its options by.
    ///   - searchPlaceholder: What the search field shows while it is empty.
    ///   - style: This control's own changes to the theme's `PantrixSelectStyle`, which its list is drawn with.
    ///   - fieldStyle: Its own changes to the theme's `PantrixTextFieldStyle`, which its box is drawn with.
    ///   - colors: The list's own colours, in place of the theme's.
    ///   - fieldColors: The box's own colours, as a text field takes them.
    ///   - accessibilityLabel: What a screen reader calls the control where it has no `label`.
    ///   - presentation: How the list is shown.
    ///   - loading: Whether the options are still being read.
    ///   - sheetTitle: The title of a list that is a sheet, where it is to be other than `label`.
    ///   - footer: What stands under the list's options, whatever is searched.
    ///   - empty: What the list shows where it has no rows, given what is searched.
    public init(
        field: PantrixFormField<Set<Value>>,
        options: [PantrixSelectOption<Value>],
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        valueText: String? = nil,
        searchable: Bool = false,
        searchPlaceholder: String? = nil,
        style: PantrixSelectStyle? = nil,
        fieldStyle: PantrixTextFieldStyle? = nil,
        colors: PantrixSelectColors? = nil,
        fieldColors: PantrixTextFieldColors? = nil,
        accessibilityLabel: String? = nil,
        presentation: PantrixOverlayPresentation = .popover,
        loading: Bool = false,
        sheetTitle: String? = nil,
        @ViewBuilder footer: @escaping () -> Footer = { EmptyView() },
        @ViewBuilder empty: @escaping (_ query: String) -> Empty = emptySlot
    ) {
        self.options = options
        selected = field.value
        onSelectionChange = { values in
            field.value = values
            // Ticking is the whole of what is done here: the field is checked now, and not when the focus leaves.
            field.onFocusLost()
        }
        self.field = field
        self.valueText = valueText
        words = SelectWords(
            label: label,
            placeholder: placeholder,
            supportingText: supportingText,
            accessibilityLabel: accessibilityLabel,
            sheetTitle: sheetTitle
        )
        traits = SelectTraits(
            isSearchable: searchable,
            searchPlaceholder: searchPlaceholder,
            style: style,
            fieldStyle: fieldStyle,
            colors: colors,
            fieldColors: fieldColors,
            presentation: presentation,
            isLoading: loading,
            tagKey: field.id
        )
        self.footer = footer
        self.empty = empty
    }

    public var body: some View {
        let chosen = options.indices.filter { selected.contains(options[$0].value) }
        SelectControl(
            component: "MultiSelect",
            isSeveral: true,
            options: options.map(\.row),
            chosen: Set(chosen),
            // In the options' own order, whichever was ticked first.
            valueText: chosen.isEmpty ? nil : valueText ?? labels(of: chosen),
            words: words,
            traits: traits,
            field: field,
            footer: slot(footer),
            empty: Empty.self == EmptyView.self ? nil : { AnyView(empty($0)) }
        ) { index in
            onSelectionChange(selected.symmetricDifference([options[index].value]))
        }
    }

    private func labels(of chosen: [Int]) -> String {
        chosen.map { options[$0].label }.joined(separator: theme.strings.listSeparator)
    }
}
