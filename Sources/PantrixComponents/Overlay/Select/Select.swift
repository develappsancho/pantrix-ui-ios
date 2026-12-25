import PantrixFoundation
import SwiftUI

/// One option of a `PantrixSelect` or a `PantrixMultiSelect`: the value it stands for, what it says, and the group it
/// is listed in.
public struct PantrixSelectOption<Value> {
    /// What the select gives when the option is chosen, and compares with what is chosen.
    public let value: Value
    /// The option's text: its name for a screen reader, and what a search looks in.
    public let label: String
    /// What stands before the label, in the label's colour, or nil for nothing.
    public let icon: PantrixVector?
    /// Whether the option can be chosen. One that cannot stays in the list to be read.
    public let enabled: Bool
    /// The name of the group the option is listed in, or nil. The options of one group stand one after another under
    /// its name, with how many of them the list shows.
    public let group: String?
    /// A line under the label, smaller and quieter: what the option gives.
    public let supportingText: String?
    /// The option's automation key, the same in every language: inside a select with a key the option is
    /// `Select_<key>.SelectOption_<tagKey>`, or its place in the list without one. In a multi-select it is a
    /// `MultiSelectOption`.
    public let tagKey: String?
    let leading: (@MainActor () -> AnyView)?

    /// - Parameters:
    ///   - value: What the option stands for.
    ///   - label: The option's text.
    ///   - icon: What stands before the label, or nil for nothing.
    ///   - enabled: Whether the option can be chosen.
    ///   - group: The name of the group the option is listed in, or nil. Options are given in their groups' order.
    ///   - supportingText: A line under the label, or nil.
    ///   - tagKey: The option's automation key.
    ///   - leading: What stands before the label in place of an icon: a role's dot in its colour, a person's face. It
    ///     stands in the box too while the option is chosen.
    public init<Leading: View>(
        value: Value,
        label: String,
        icon: PantrixVector? = nil,
        enabled: Bool = true,
        group: String? = nil,
        supportingText: String? = nil,
        tagKey: String? = nil,
        @ViewBuilder leading: @escaping @MainActor () -> Leading = { EmptyView() }
    ) {
        self.value = value
        self.label = label
        self.icon = icon
        self.enabled = enabled
        self.group = group
        self.supportingText = supportingText
        self.tagKey = tagKey
        self.leading = heldSlot(leading)
    }

    @MainActor
    var row: SelectRowOption {
        SelectRowOption(
            label: label,
            icon: icon,
            isEnabled: enabled,
            group: group,
            supportingText: supportingText,
            tagKey: tagKey,
            leading: leading
        )
    }
}

/// One choice out of a list the control opens: a country, a currency, a plan.
///
/// It is a text field's box with a chevron at its end, with a field's label, placeholder, error and supporting text,
/// and a list that opens under the box, as wide as the box. Choosing an option closes it, and so do a press outside it
/// and Escape. Where the list is long, `searchable` puts a field over it.
///
/// ```swift
/// PantrixSelect(
///     options: countries.map { .init(value: $0.code, label: $0.name, tagKey: $0.code) },
///     selected: $country,
///     label: String(localized: "Country"),
///     searchable: true,
///     tagKey: "country"
/// )
/// ```
public struct PantrixSelect<Value: Equatable, Trailing: View, Footer: View, Empty: View>: View {
    private let options: [PantrixSelectOption<Value>]
    private let selected: Value?
    private let onSelect: (Value) -> Void
    private let field: (any AnyFormField)?
    private let words: SelectWords
    private let traits: SelectTraits
    private let trailing: () -> Trailing
    private let footer: () -> Footer
    private let empty: (String) -> Empty

    /// Makes a select nothing is chosen in at first.
    ///
    /// - Parameters:
    ///   - options: The choices, in the order they are shown. With none, the list says so.
    ///   - selected: What is chosen: the first option whose value it equals. Nil, or a value no option has, is nothing
    ///     chosen.
    ///   - label: What the choice is, written over the box: the control's name for a screen reader.
    ///   - placeholder: What the box shows while nothing is chosen.
    ///   - supportingText: Help under the box, or the message while there is an error.
    ///   - error: Whether the choice is wrong: the edge, the label and the supporting text turn to the danger role.
    ///   - searchable: Whether the list has a field to search its options by.
    ///   - searchPlaceholder: What the search field shows while it is empty: the theme's word for a search unless
    ///     given.
    ///   - style: This select's own changes to the theme's `PantrixSelectStyle`, which its list is drawn with.
    ///   - fieldStyle: Its own changes to the theme's `PantrixTextFieldStyle`, which its box is drawn with.
    ///   - colors: The list's own colours, in place of the theme's.
    ///   - fieldColors: The box's own colours, as a text field takes them.
    ///   - accessibilityLabel: What a screen reader calls the control where it has no `label`.
    ///   - presentation: How the list is shown: under the box, as a sheet from the bottom of the window, or the one in
    ///     a narrow window and the other in a wider one.
    ///   - loading: Whether the options are still being read: rows of placeholders stand after those there are.
    ///   - sheetTitle: The title of a list that is a sheet, where it is to be other than `label`.
    ///   - tagKey: The select's automation key: it is `Select_<tagKey>`, its list `SelectList_<tagKey>`, the list's
    ///     search field `SelectSearch_<tagKey>`, and its options are named inside it. Without one they have no tag.
    ///   - trailing: A note at the box's end, after the choice, while something is chosen.
    ///   - footer: What stands under the list's options, whatever is searched.
    ///   - empty: What the list shows where it has no rows, given what is searched: the theme's own words unless given.
    public init(
        options: [PantrixSelectOption<Value>],
        selected: Binding<Value?>,
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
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
        @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() },
        @ViewBuilder footer: @escaping () -> Footer = { EmptyView() },
        @ViewBuilder empty: @escaping (_ query: String) -> Empty = emptySlot
    ) {
        self.options = options
        self.selected = selected.wrappedValue
        onSelect = { selected.wrappedValue = $0 }
        field = nil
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
        self.trailing = trailing
        self.footer = footer
        self.empty = empty
    }

    /// Makes a select one of whose options is always chosen.
    ///
    /// - Parameters:
    ///   - options: The choices, in the order they are shown.
    ///   - selected: What is chosen: the first option whose value it equals.
    ///   - label: What the choice is, written over the box: the control's name for a screen reader.
    ///   - placeholder: What the box shows where no option has the value.
    ///   - supportingText: Help under the box, or the message while there is an error.
    ///   - error: Whether the choice is wrong: the edge, the label and the supporting text turn to the danger role.
    ///   - searchable: Whether the list has a field to search its options by.
    ///   - searchPlaceholder: What the search field shows while it is empty.
    ///   - style: This select's own changes to the theme's `PantrixSelectStyle`, which its list is drawn with.
    ///   - fieldStyle: Its own changes to the theme's `PantrixTextFieldStyle`, which its box is drawn with.
    ///   - colors: The list's own colours, in place of the theme's.
    ///   - fieldColors: The box's own colours, as a text field takes them.
    ///   - accessibilityLabel: What a screen reader calls the control where it has no `label`.
    ///   - presentation: How the list is shown.
    ///   - loading: Whether the options are still being read.
    ///   - sheetTitle: The title of a list that is a sheet, where it is to be other than `label`.
    ///   - tagKey: The select's automation key: it is `Select_<tagKey>`, and its options are named inside it.
    ///   - trailing: A note at the box's end, after the choice.
    ///   - footer: What stands under the list's options, whatever is searched.
    ///   - empty: What the list shows where it has no rows, given what is searched.
    public init(
        options: [PantrixSelectOption<Value>],
        selected: Binding<Value>,
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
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
        @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() },
        @ViewBuilder footer: @escaping () -> Footer = { EmptyView() },
        @ViewBuilder empty: @escaping (_ query: String) -> Empty = emptySlot
    ) {
        self.init(
            options: options,
            selected: Binding<Value?>(
                get: { selected.wrappedValue },
                set: { if let value = $0 { selected.wrappedValue = value } }
            ),
            label: label,
            placeholder: placeholder,
            supportingText: supportingText,
            error: error,
            searchable: searchable,
            searchPlaceholder: searchPlaceholder,
            style: style,
            fieldStyle: fieldStyle,
            colors: colors,
            fieldColors: fieldColors,
            accessibilityLabel: accessibilityLabel,
            presentation: presentation,
            loading: loading,
            sheetTitle: sheetTitle,
            tagKey: tagKey,
            trailing: trailing,
            footer: footer,
            empty: empty
        )
    }

    /// Makes a select that is a form's field, nothing chosen at first: its choice, its error and its key are the
    /// field's. The rules run as something is chosen.
    ///
    /// - Parameters:
    ///   - field: The form's field.
    ///   - options: The choices, in the order they are shown.
    ///   - label: What the choice is, written over the box: the control's name for a screen reader.
    ///   - placeholder: What the box shows while nothing is chosen.
    ///   - supportingText: Help under the box, while the field has no error to show there.
    ///   - searchable: Whether the list has a field to search its options by.
    ///   - searchPlaceholder: What the search field shows while it is empty.
    ///   - style: This select's own changes to the theme's `PantrixSelectStyle`, which its list is drawn with.
    ///   - fieldStyle: Its own changes to the theme's `PantrixTextFieldStyle`, which its box is drawn with.
    ///   - colors: The list's own colours, in place of the theme's.
    ///   - fieldColors: The box's own colours, as a text field takes them.
    ///   - accessibilityLabel: What a screen reader calls the control where it has no `label`.
    ///   - presentation: How the list is shown.
    ///   - loading: Whether the options are still being read.
    ///   - sheetTitle: The title of a list that is a sheet, where it is to be other than `label`.
    ///   - trailing: A note at the box's end, after the choice.
    ///   - footer: What stands under the list's options, whatever is searched.
    ///   - empty: What the list shows where it has no rows, given what is searched.
    public init(
        field: PantrixFormField<Value?>,
        options: [PantrixSelectOption<Value>],
        label: String? = nil,
        placeholder: String? = nil,
        supportingText: String? = nil,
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
        @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() },
        @ViewBuilder footer: @escaping () -> Footer = { EmptyView() },
        @ViewBuilder empty: @escaping (_ query: String) -> Empty = emptySlot
    ) {
        self.options = options
        selected = field.value
        onSelect = { value in
            field.value = value
            // Choosing is the whole of what is done here: the field is checked now, and not when the focus leaves.
            field.onFocusLost()
        }
        self.field = field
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
        self.trailing = trailing
        self.footer = footer
        self.empty = empty
    }

    public var body: some View {
        let chosen = options.firstIndex { $0.value == selected }
        SelectControl(
            component: "Select",
            isSeveral: false,
            options: options.map(\.row),
            chosen: chosen.map { [$0] } ?? [],
            valueText: chosen.map { options[$0].label },
            words: words,
            traits: traits,
            field: field,
            trailing: slot(trailing),
            footer: slot(footer),
            empty: Empty.self == EmptyView.self ? nil : { AnyView(empty($0)) }
        ) { index in
            onSelect(options[index].value)
        }
    }
}
