import PantrixFoundation
import SwiftUI

/// What a select says.
struct SelectWords {
    var label: String?
    var placeholder: String?
    var supportingText: String?
    var accessibilityLabel: String?
    var sheetTitle: String?

    /// What the control is called, and its list with it.
    var name: String? { label ?? accessibilityLabel }
}

/// What a select is told besides its options and its words.
struct SelectTraits {
    var isInError = false
    var isSearchable = false
    var searchPlaceholder: String?
    var style: PantrixSelectStyle?
    var fieldStyle: PantrixTextFieldStyle?
    var colors: PantrixSelectColors?
    var fieldColors: PantrixTextFieldColors?
    var presentation = PantrixOverlayPresentation.popover
    var isLoading = false
    var tagKey: String?
}

/// A select of one choice or of several: a text field's box, and the list it opens.
struct SelectControl: View {
    /// The control's name without `Pantrix`.
    let component: String
    let isSeveral: Bool
    let options: [SelectRowOption]
    let chosen: Set<Int>
    /// What the box shows, or nil while nothing is chosen.
    let valueText: String?
    let words: SelectWords
    let traits: SelectTraits
    let field: (any AnyFormField)?
    var trailing: (() -> AnyView)?
    var footer: (() -> AnyView)?
    var empty: ((String) -> AnyView)?
    let pick: (Int) -> Void
    private var around = Surroundings()
    @Environment(\.textFieldColors) private var colorsAround
    @Environment(\.pantrixOverlayWindow) private var overlay
    @State private var isOpen = false
    @State private var isHovered = false
    @State private var kept = KeptWhileOpen<Bool>()
    @State private var place = FormFieldPlace()
    @State private var width = SelectWidth()

    init(
        component: String,
        isSeveral: Bool,
        options: [SelectRowOption],
        chosen: Set<Int>,
        valueText: String?,
        words: SelectWords,
        traits: SelectTraits,
        field: (any AnyFormField)?,
        trailing: (() -> AnyView)? = nil,
        footer: (() -> AnyView)? = nil,
        empty: ((String) -> AnyView)? = nil,
        pick: @escaping (Int) -> Void
    ) {
        self.component = component
        self.isSeveral = isSeveral
        self.options = options
        self.chosen = chosen
        self.valueText = valueText
        self.words = words
        self.traits = traits
        self.field = field
        self.trailing = trailing
        self.footer = footer
        self.empty = empty
        self.pick = pick
    }

    private var tag: String? { around.tag(component, traits.tagKey) }
    private var isShown: Bool { isOpen && around.isEnabled }
    private var supportingText: String? { field?.error ?? words.supportingText }
    private var isInError: Bool { traits.isInError || field?.error != nil }

    private var state: FieldState {
        FieldState(
            isEnabled: around.isEnabled,
            // The box is where the person still is while its list is open.
            isFocused: isShown,
            isHovered: isHovered && around.isEnabled,
            isInError: isInError
        )
    }

    var body: some View {
        let theme = around.theme
        let look = FieldSkin.outlined(traits.fieldStyle, traits.fieldColors)
            .look(in: theme, around: colorsAround, state: state, isOneLine: true)
        let style = theme.style(PantrixSelectStyle.self, override: traits.style)
        let isSheet = kept.taking(traits.presentation.isSheet(in: overlay), isOpen: isShown)
        let list = list(style, look, isSheet: isSheet)
        FieldShell(
            look: look,
            parts: FieldParts(label: words.label),
            supportingText: supportingText,
            idealWidth: width.ideal(options, words, isSeveral, look, style, theme)
        ) {
            box(look)
                .anchoredOverlay(
                    isShown: isShown && !isSheet,
                    traits: anchored(list, style),
                    onDismiss: close
                ) { isAbove in
                    SelectList(list: list, isAbove: isAbove, onPick: picked)
                }
        }
        .animation(theme.motion.animation(theme.motion.fast), value: state)
        .checkContrast(component) { [parts = FieldParts(label: words.label, placeholder: words.placeholder)] in
            look.pairs(parts, state, hasIcons: true)
        }
        .sheetHost(isShown: isShown && isSheet, sheet: sheet(list), onDismiss: { _ in close() }) {
            SelectList(list: list, isAbove: false, onPick: picked)
        }
        // A form that is not valid brings the box into view: its list would open over what is wrong with it.
        .modifier(FormFieldAnchor(field: field, place: place) {})
        .environment(\.isOfAField, true)
        .onChange(of: around.isEnabled) { isOpen = false }
        .onChange(of: isShown) { if isShown { around.track(component, "open", tag: tag) } }
    }

    // MARK: The box

    private func box(_ look: FieldLook) -> some View {
        let theme = around.theme
        let lead = isSeveral || chosen.count != 1 ? nil : chosen.first.map { options[$0] }
        let hasLead = lead?.leading != nil || lead?.icon != nil
        return Button(action: open) {
            HStack(spacing: 0) {
                if let lead, hasLead {
                    slot(look) {
                        if let leading = lead.leading {
                            leading()
                        } else if let icon = lead.icon {
                            PantrixIcon(icon, size: look.iconSize)
                        }
                    }
                }
                value(look)
                    .padding(.leading, hasLead ? look.besideSlot : look.sidePadding)
                    .padding(.trailing, look.besideSlot)
                slot(look) {
                    PantrixIcon(.chevronDown, size: look.iconSize)
                        .rotationEffect(.degrees(isShown ? 180 : 0))
                        .animation(theme.motion.animation(theme.motion.fast), value: isShown)
                }
            }
            .frame(minHeight: look.height)
            .contentShape(.rect)
        }
        // No press is drawn: a field shows none, and the list that opens is the answer to this one.
        .buttonStyle(
            PressStyle { label, state in
                label
                    .background(look.fill, in: look.shape)
                    .edge(look.edge, width: look.edgeWidth, in: look.shape)
                    .focusRing(
                        state.isFocused && !isShown,
                        shape: look.shape,
                        color: around.ring,
                        width: theme.platform.focusRingWidth
                    )
                    .minTouchTarget(theme.platform.minTouchTarget)
            }
        )
        .onHover { isHovered = $0 }
        .modifier(
            SpokenBox(
                name: spoken,
                value: valueText ?? words.placeholder ?? "",
                note: valueText == nil ? nil : trailing
            )
        )
        .accessibilityHint(isInError ? "" : supportingText ?? "")
        .checkName(component, name: words.accessibilityLabel ?? words.label ?? "")
        .pantrixTestTag(tag)
    }

    private func value(_ look: FieldLook) -> some View {
        HStack(spacing: around.theme.spacing.sm) {
            if let valueText {
                PantrixText(
                    valueText,
                    style: look.typed.merged(with: PantrixTextStyle(color: look.text)),
                    textAlign: .leading,
                    maxLines: 1
                )
                if let trailing {
                    // The choice is cut before what is said of it.
                    trailing()
                        .environment(\.pantrixContentColor, look.supporting)
                        .environment(\.pantrixTextStyle, around.theme.typography.footnote)
                        .layoutPriority(1)
                }
            } else {
                PantrixText(
                    words.placeholder ?? "",
                    style: look.placeholderStyle,
                    color: look.placeholder,
                    textAlign: .leading,
                    maxLines: 1
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func slot(_ look: FieldLook, @ViewBuilder _ content: () -> some View) -> some View {
        content()
            .environment(\.pantrixContentColor, look.icon)
            .environment(\.inkOnAFill, look.inkOnTheFill.map { InkOnAFill(given: look.icon, ink: $0) })
            .frame(minWidth: look.slot, minHeight: look.slot)
    }

    /// What a screen reader calls the box: its name, and what is wrong with it.
    private var spoken: String {
        let wrong = isInError ? supportingText ?? around.theme.strings.invalidInput : nil
        return around.theme.strings.listed(words.accessibilityLabel ?? words.label, wrong)
    }

    // MARK: The list

    private func list(_ style: PantrixSelectStyle, _ look: FieldLook, isSheet: Bool) -> SelectListTraits {
        SelectListTraits(
            component: component,
            isSeveral: isSeveral,
            options: options,
            chosen: chosen,
            style: style,
            paint: SelectPaint(traits.colors, in: around.colors),
            tag: tag,
            tagKey: traits.tagKey,
            search: traits.isSearchable
                ? .init(
                    placeholder: traits.searchPlaceholder,
                    style: traits.fieldStyle,
                    colors: traits.fieldColors,
                    height: look.height
                ) : nil,
            isSheet: isSheet,
            isLoading: traits.isLoading,
            footer: footer,
            empty: empty
        )
    }

    private func anchored(_ list: SelectListTraits, _ style: PantrixSelectStyle) -> AnchoredTraits {
        AnchoredTraits(
            placement: AnchoredPlacement(alignment: .start, gap: style.gap ?? 0, margin: style.margin ?? 0),
            matchesAnchorWidth: true,
            leastWidth: style.minListWidth ?? 0,
            // It opens under its box where the room there holds three of its rows, or all of them where it has fewer.
            // Once open it stays on its side while one row has room there: the keyboard comes as the search field is
            // pressed, and the list gets shorter under the finger rather than going elsewhere.
            least: RoomBeside.Least(
                toTakeASide: list.height(ofRows: min(max(options.count, 1), 3), around.theme),
                toStay: list.height(ofRows: 1, around.theme)
            ),
            paneTitle: words.name,
            tag: around.tag("\(component)List", traits.tagKey)
        )
    }

    private func sheet(_ list: SelectListTraits) -> SheetTraits {
        SheetTraits(
            title: words.sheetTitle ?? words.label,
            paneTitle: words.name,
            // The list scrolls itself, in the room the sheet leaves it under the title.
            scrolls: false,
            colors: PantrixSheetColors(container: list.paint.container),
            tag: around.tag("\(component)List", traits.tagKey)
        )
    }

    // MARK: What happens

    private func open() { if around.isEnabled { isOpen = true } }

    private func close() { isOpen = false }

    private func picked(_ index: Int) {
        let key = options[index].tagKey ?? "\(index)"
        if isSeveral {
            let isTicked = !chosen.contains(index)
            around.theme.haptics.perform(isTicked ? .toggleOn : .toggleOff)
            around.track(component, "toggle", tag: tag, props: ["option": key, "selected": "\(isTicked)"])
        } else {
            around.theme.haptics.perform(.selection)
            around.track(component, "select", tag: tag, props: ["option": key])
        }
        pick(index)
        if !isSeveral { isOpen = false }
    }
}

/// How wide a select is where its place asks for no width: as wide as its widest option needs, and not as what its box
/// happens to hold now.
@MainActor
private final class SelectWidth {
    private struct Asked: Equatable {
        let labels: [String]
        let hasMark: [Bool]
        let label: String?
        let placeholder: String?
        let type: PantrixTextStyle
        let style: PantrixSelectStyle
    }

    private var asked: Asked?
    private var width: CGFloat = 0

    func ideal(
        _ options: [SelectRowOption],
        _ words: SelectWords,
        _ isSeveral: Bool,
        _ look: FieldLook,
        _ style: PantrixSelectStyle,
        _ theme: PantrixThemeValues
    ) -> CGFloat {
        let now = Asked(
            labels: options.map(\.label),
            hasMark: options.map { $0.icon != nil || $0.leading != nil },
            label: words.label,
            placeholder: words.placeholder,
            type: look.typed,
            style: style
        )
        guard now != asked else { return width }
        asked = now
        let row = theme.typography.label
        func wide(_ text: String, _ type: PantrixTextStyle) -> CGFloat {
            measured(text, in: type, width: .infinity, .large).width.rounded(.up)
        }
        let gap = style.iconGap ?? 0
        let icon = theme.iconSize(style.iconSize ?? .large) + gap
        let inTheBox =
            (now.labels + [words.placeholder].compactMap(\.self)).map { wide($0, look.typed) }.max() ?? 0
        let around = look.sidePadding + look.besideSlot + look.slot
        let rows = zip(now.labels, now.hasMark).map { wide($0, row) + ($1 ? icon : 0) }.max()
        let mark = isSeveral ? (theme.style(PantrixCheckboxStyle.self).size ?? 0) + gap : icon
        let inTheList = rows.map { $0 + mark } ?? wide(theme.strings.noOptions, row)
        width = max(
            inTheBox + around + (now.hasMark.contains(true) && !isSeveral ? look.slot : 0),
            inTheList + (style.horizontalPadding ?? 0) * 2,
            words.label.map { wide($0, row) } ?? 0
        )
        return width
    }
}

/// What a screen reader hears of a select's box: its name, and what is chosen as its value.
private struct SpokenBox: ViewModifier {
    let name: String
    let value: String
    /// A note of the app's after the choice. It is a view, whose words only SwiftUI knows, and it takes a view's words
    /// for a name and not for a value: the note is heard after the name.
    let note: (() -> AnyView)?

    func body(content: Content) -> some View {
        Group {
            if let note {
                content.accessibilityLabel { _ in
                    Text(name)  // lint:allow BareText: It is heard and not drawn.
                    note()
                }
            } else {
                content.accessibilityLabel(name)
            }
        }
        .accessibilityValue(value)
    }
}
