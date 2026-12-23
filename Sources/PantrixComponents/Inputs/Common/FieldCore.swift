import Accessibility
import PantrixFoundation
import SwiftUI
import UIKit

/// A field as every one of them is made: its box, its text, its label and what stands under it.
struct FieldCore<Leading: View, Trailing: View>: View {
    private var around = Surroundings()
    @Environment(\.textFieldColors) private var colorsAround
    @Environment(\.isUnderPantrixModal) private var isUnderModal
    @Environment(\.dynamicTypeSize) private var typeSize
    @FocusState private var focus: FieldPart?
    @State private var isHovered = false
    @State private var isRevealed = false
    /// The focus is on its way from one part of the field to the other, and is not leaving it.
    @State private var isTurning = false
    @State private var place = FormFieldPlace()
    /// The room the text has, once it was laid out.
    @State private var room: CGFloat?

    private let component: String
    @Binding private var text: String
    private let field: PantrixFormField<String>?
    private let form: PantrixFormState?
    private let isWrong: Bool
    private let parts: FieldParts
    private let input: FieldInput
    private let skin: FieldSkin
    private let tagKey: String?
    private let leading: Leading
    private let trailing: Trailing

    /// - Parameters:
    ///   - component: The component's name without `Pantrix`.
    ///   - text: The text.
    ///   - field: The form's field the text is, or nil.
    ///   - form: The form the return key submits, or nil.
    ///   - error: Whether the text is wrong, for a field that is no form's.
    init(
        _ component: String,
        text: Binding<String>,
        field: PantrixFormField<String>? = nil,
        form: PantrixFormState? = nil,
        error: Bool = false,
        parts: FieldParts,
        input: FieldInput,
        skin: FieldSkin,
        leading: Leading,
        trailing: Trailing,
        tagKey: String?
    ) {
        precondition(input.rules.maxLength ?? 1 > 0 && input.softLimit ?? 1 > 0, "A text's limit is more than nought")
        precondition(input.lines?.lowerBound ?? 1 > 0, "A field has a line at the least")
        self.component = component
        _text = text
        self.field = field
        self.form = form
        isWrong = error
        self.parts = parts
        self.input = input
        self.skin = skin
        self.tagKey = tagKey
        self.leading = leading
        self.trailing = trailing
    }

    var body: some View {
        let state = state
        let look = skin.look(in: around.theme, around: colorsAround, state: state, isOneLine: input.isOneLine)
        decorated(look)
            .animation(around.theme.motion.animation(around.theme.motion.fast), value: state)
            .checkName(component, name: parts.accessibilityLabel ?? parts.label ?? "")
            .checkContrast(component) { [parts, hasIcons = hasLeading || hasTrailing] in
                look.pairs(parts, state, hasIcons: hasIcons)
            }
            .modifier(FormFieldAnchor(field: field, place: place) { take(focus: true) })
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
                if focus != nil { place.show() }
            }
            .onChange(of: focus) { before, after in heard(focus: after, before: before) }
            .modifier(SoftLimit(field: field, limit: input.softLimit, message: around.theme.strings.tooLong))
    }

    private var tag: String? { around.tag(component, tagKey) }

    private var isPastTheLimit: Bool { input.softLimit.map { text.count > $0 } ?? false }

    private var state: FieldState {
        FieldState(
            isEnabled: around.isEnabled,
            isFocused: focus != nil && !isUnderModal,
            isHovered: isHovered && around.isEnabled,
            isInError: isWrong || field?.error != nil || isPastTheLimit
        )
    }

    /// The help under the box, or the message of the form's field.
    private var supportingText: String? { field?.error ?? parts.supportingText }

    private var hasLeading: Bool { Leading.self != EmptyView.self }
    private var hasTrailing: Bool { Trailing.self != EmptyView.self }

    private var isHidden: Bool { input.kind != .plain && !(isRevealed && showsReveal) }
    private var showsReveal: Bool { input.kind == .secure(showsReveal: true) && around.isEnabled }

    // MARK: What is round the box

    @ViewBuilder
    private func decorated(_ look: FieldLook) -> some View {
        let gap = around.theme.spacing.xs
        if look.isFilled {
            VStack(alignment: .leading, spacing: gap) {
                box(look)
                underTheBox(look, hasCount: true)
            }
            .fieldWidth(look.width)
        } else if let column = look.labelColumn, let label = parts.label {
            HStack(alignment: .top, spacing: look.labelGap) {
                VStack(alignment: .leading, spacing: gap) {
                    name(label, look)
                    word(look)
                    if look.isCountAtLabel { count(look) }
                }
                // In the middle of the box's first line, and no higher than its top where it is taller.
                .frame(width: column, alignment: .leading)
                .frame(minHeight: look.height)
                VStack(alignment: .leading, spacing: gap) {
                    box(look)
                    underTheBox(look, hasCount: !look.isCountAtLabel)
                }
                .fieldWidth(look.width)
            }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                if let label = parts.label {
                    HStack(alignment: .bottom, spacing: around.theme.spacing.sm) {
                        name(label, look).frame(maxWidth: .infinity, alignment: .leading)
                        word(look)
                        if look.isCountAtLabel { count(look) }
                    }
                    .padding(.bottom, look.labelGap)
                }
                box(look)
                underTheBox(look, hasCount: !look.isCountAtLabel || parts.label == nil).padding(.top, gap)
            }
            .fieldWidth(look.width)
        }
    }

    /// The label for the eye: a screen reader hears it as the field's own name.
    private func name(_ label: String, _ look: FieldLook) -> some View {
        PantrixText(label, style: look.labelStyle, color: look.label, textAlign: .leading, role: .decorative)
    }

    @ViewBuilder
    private func word(_ look: FieldLook) -> some View {
        if let word = needed {
            PantrixText(word, style: around.theme.typography.caption, color: look.count, role: .decorative)
        }
    }

    /// Whether the field has to be filled in, in a word, or nil where nothing is said of it.
    private var needed: String? {
        let strings = around.theme.strings
        return parts.isRequired ? strings.required : parts.isOptional ? strings.optional : nil
    }

    @ViewBuilder
    private func underTheBox(_ look: FieldLook, hasCount: Bool) -> some View {
        let countIsHere = hasCount && parts.countLimit != nil
        if supportingText != nil || countIsHere {
            HStack(alignment: .top, spacing: around.theme.spacing.sm) {
                PantrixText(
                    supportingText ?? "",
                    style: look.supportingStyle,
                    color: look.supporting,
                    textAlign: .leading,
                    role: .decorative
                )
                .frame(maxWidth: .infinity, alignment: .leading)
                if countIsHere { count(look) }
            }
        }
    }

    @ViewBuilder
    private func count(_ look: FieldLook) -> some View {
        if let limit = parts.countLimit {
            CharacterCount(
                count: text.count,
                limit: limit,
                isInWords: parts.countsInWords,
                color: around.isEnabled && text.count > limit ? look.error : look.count
            )
        }
    }

    // MARK: The box

    private func box(_ look: FieldLook) -> some View {
        let clears = parts.showsClearButton && around.isEnabled && !input.isReadOnly && !text.isEmpty
        let endsInASlot = clears || showsReveal || hasTrailing
        return HStack(alignment: input.isOneLine ? .center : .top, spacing: 0) {
            if hasLeading { slot(look) { leading } }
            Group {
                if look.isFilled { labelled(look, endsInASlot) } else { lines(look, placeholder: parts.placeholder) }
            }
            .padding(.leading, hasLeading ? look.besideSlot : look.sidePadding)
            .padding(.trailing, endsInASlot ? look.besideSlot : look.sidePadding)
            .padding(.vertical, look.isFilled ? 0 : look.linePadding)
            if clears { slot(look) { clearButton(look) } }
            if showsReveal { slot(look) { revealButton(look) } }
            if hasTrailing { slot(look) { trailing } }
        }
        .frame(minHeight: look.height, alignment: input.isOneLine ? .center : .top)
        .background {
            // Beside the text a press goes to it as well.
            look.shape.fill(look.fill).contentShape(look.shape).onTapGesture { take(focus: true) }
        }
        .edge(look.edge, width: look.edgeWidth, in: look.shape)
        .onHover { isHovered = $0 }
    }

    private func slot(_ look: FieldLook, @ViewBuilder _ content: () -> some View) -> some View {
        content()
            .environment(\.pantrixContentColor, look.icon)
            .environment(\.inkOnAFill, look.inkOnTheFill.map { InkOnAFill(given: look.icon, ink: $0) })
            // In the middle of the box, or of its first line's room.
            .frame(minWidth: look.slot, minHeight: input.isOneLine ? look.slot : look.height)
    }

    /// The text of a filled box, under the label that floats over it once something is typed.
    private func labelled(_ look: FieldLook, _ endsInASlot: Bool) -> some View {
        let isRaised = parts.label == nil || state.isFocused || !text.isEmpty
        let footnote = around.theme.typography.footnote
        let labelLine = parts.label == nil ? 0 : footnote.resolved(for: typeSize).lineHeight
        let textLine = largest(look).resolved(for: typeSize).lineHeight
        let oneLine = max(look.height, look.linePadding * 2 + labelLine + textLine)
        let top = input.isOneLine ? (oneLine - labelLine - textLine) / 2 : look.linePadding
        return lines(look, placeholder: isRaised ? parts.placeholder : nil)
            // The text's line is its style's, though the font's own is lower: a box of one line is as tall as its style
            // says whatever the font.
            .frame(minHeight: input.isOneLine ? textLine : nil)
            .padding(.top, top + labelLine)
            .padding(.bottom, input.isOneLine ? top : look.linePadding)
            .frame(minHeight: oneLine, alignment: .top)
            .overlay(alignment: .topLeading) {
                if let label = parts.label {
                    FloatingLabel(
                        text: label,
                        color: look.label,
                        large: look.placeholderStyle,
                        small: footnote,
                        rest: oneLine / 2,
                        raised: top + labelLine / 2,
                        progress: isRaised ? 1 : 0
                    )
                }
            }
    }

    // MARK: The text

    /// The type the text is set in at its largest.
    private func largest(_ look: FieldLook) -> PantrixTextStyle {
        look.typed.merged(with: input.fit?.style).withItsFontsLines(for: typeSize)
    }

    private func lines(_ look: FieldLook, placeholder: String?) -> some View {
        let largest = largest(look)
        let resolved = largest.resolved(for: typeSize)
        let most = input.lines.map { $0.upperBound == .max ? .infinity : resolved.height(ofLines: $0.upperBound) }
        let height =
            input.lines.map { resolved.height(ofLines: $0.lowerBound)...(most ?? .infinity) }
            ?? resolved.naturalLineHeight...resolved.naturalLineHeight
        let shown = input.rules.shown(text)
        let typed = fitted(shown, largest, most)
        let blank = largest.merged(
            with: PantrixTextStyle(weight: input.fit?.style?.weight ?? look.placeholderStyle.weight)
        )
        let written = placeholder.map { fitted($0, blank, most, isPlaceholder: true) }
        let isSmaller = text.isEmpty ? written?.size != largest.size && written != nil : typed.size != largest.size
        let textHeight: (@Sendable (CGFloat) -> CGFloat)?
        if input.isOneLine {
            textHeight = nil
        } else {
            textHeight = { [typeSize] width in measured(shown, in: typed, width: width, typeSize).height }
        }
        return HStack(spacing: 0) {
            affix(parts.prefix, .trailing, blank, look)
            FieldLines(height: height, textHeight: textHeight, fills: isSmaller && !input.isOneLine) {
                FieldText(
                    text: $text,
                    input: input,
                    isHidden: isHidden,
                    name: spoken,
                    hint: state.isInError ? "" : supportingText ?? "",
                    placeholder: placeholder == parts.accessibilityLabel ? nil : placeholder,
                    cursor: isUnderModal ? .clear : look.cursor,
                    tag: tag,
                    focus: $focus,
                    submit: { if input.isOneLine { form?.requestSubmit() } }
                )
                .pantrixTextStyle(typed.colored(look.text))
                if let placeholder, let written, text.isEmpty {
                    PantrixText(
                        placeholder,
                        style: written,
                        color: look.placeholder,
                        textAlign: .leading,
                        maxLines: input.isOneLine ? 1 : nil,
                        role: .decorative
                    )
                    .allowsHitTesting(false)
                }
            }
            .onGeometryChange(for: CGFloat.self, of: \.size.width) { if input.fit != nil { room = $0 } }
            affix(parts.suffix, .leading, blank, look)
        }
        .onShortcut(
            PantrixShortcut(.return, command: true),
            enabled: (input.onSubmit != nil || form != nil) && !input.isOneLine && focus != nil,
            onTrigger: submitted
        )
    }

    /// The type a text is set in to fit its room, for a field that sets it smaller.
    private func fitted(
        _ text: String,
        _ largest: PantrixTextStyle,
        _ most: CGFloat?,
        isPlaceholder: Bool = false
    ) -> PantrixTextStyle {
        guard let fit = input.fit else { return largest }
        let least = fit.least ?? around.theme.typography.footnote.size ?? 0
        // A placeholder is a `Text` of SwiftUI's, which keeps a last word from standing alone.
        let sizes = TextFit(style: largest, least: least, breaks: isPlaceholder ? .standard : [])
        let size =
            if input.isOneLine {
                sizes.size(of: text, in: room, typeSize)
            } else {
                sizes.size(of: text, in: room.map { CGSize(width: $0, height: most ?? .infinity) }, typeSize)
            }
        return size == largest.size ? largest : sizes.style(at: size)
    }

    @ViewBuilder
    private func affix(_ words: String?, _ side: Edge.Set, _ style: PantrixTextStyle, _ look: FieldLook) -> some View {
        if let words, input.isOneLine {
            PantrixText(words, style: style, color: look.placeholder, maxLines: 1, role: .decorative)
                .fixedSize()
                .padding(side, around.theme.spacing.xs)
        }
    }

    /// What a screen reader calls the field: its name, whether it has to be filled in, and what is wrong with it.
    private var spoken: String {
        let name = parts.accessibilityLabel ?? parts.label ?? parts.placeholder
        let problem = isWrong || field?.error != nil ? supportingText : nil
        let strings = around.theme.strings
        let wrong = state.isInError ? problem ?? (isPastTheLimit ? strings.tooLong : strings.invalidInput) : nil
        return [name, needed, wrong].compactMap(\.self).filter { !$0.isEmpty }.joined(separator: ", ")
    }

    // MARK: The buttons

    private func clearButton(_ look: FieldLook) -> some View {
        FieldButton(
            icon: .close,
            name: around.theme.strings.clear,
            look: look,
            tag: around.tag("\(component)Clear", tagKey)
        ) {
            text = ""
            take(focus: true)
            around.track(component, "clear", tag: tag)
        }
    }

    private func revealButton(_ look: FieldLook) -> some View {
        let strings = around.theme.strings
        return FieldButton(
            icon: isRevealed ? .eyeOff : .eye,
            name: isRevealed ? strings.hidePassword : strings.showPassword,
            look: look,
            tag: around.tag("\(component)Reveal", tagKey)
        ) {
            let hadFocus = focus != nil
            isTurning = hadFocus
            isRevealed.toggle()
            around.track(component, "toggle", tag: tag, props: ["revealed": "\(isRevealed)"])
            // The other part is on the screen once this change is drawn.
            if hadFocus { Task { take(focus: true) } }
        }
    }

    // MARK: What happens

    private func take(focus takes: Bool) {
        guard around.isEnabled, !input.isReadOnly else { return }
        focus = takes ? (isHidden ? .hidden : .shown) : nil
    }

    private func heard(focus after: FieldPart?, before: FieldPart?) {
        guard !isTurning else {
            if after != nil { isTurning = false }
            return
        }
        if before == nil, after != nil {
            around.track(component, "focus", tag: tag)
            // SwiftUI brings the line that is typed into view, and the keyboard covers what is under it: the box's
            // edge, and the message there. With the keyboard up already nobody tells when it has.
            Task {
                try? await Task.sleep(for: .milliseconds(350))
                if focus != nil { place.show() }
            }
        } else if before != nil, after == nil {
            field?.onFocusLost()
        }
    }

    private func submitted() {
        if let onSubmit = input.onSubmit { onSubmit() } else { form?.requestSubmit() }
        around.track(component, "submit", tag: tag)
    }
}

extension View {
    /// Gives a field the width of its place, and its own where its place asks for none.
    fileprivate func fieldWidth(_ width: CGFloat) -> some View {
        frame(minWidth: 0, idealWidth: width, maxWidth: .infinity, alignment: .leading)
    }
}

extension PantrixTextStyle {
    /// This style with lines no lower than the font's own: a field does not put them closer together.
    fileprivate func withItsFontsLines(for typeSize: DynamicTypeSize) -> PantrixTextStyle {
        let resolved = resolved(for: typeSize)
        guard resolved.lineHeight < resolved.naturalLineHeight else { return self }
        var style = self
        style.lineHeight = resolved.naturalLineHeight / typeSize.scale
        return style
    }

    fileprivate func colored(_ color: Color) -> PantrixTextStyle { merged(with: PantrixTextStyle(color: color)) }
}

/// Holds a form's field to a limit that an edit may pass.
private struct SoftLimit: ViewModifier {
    let field: PantrixFormField<String>?
    let limit: Int?
    let message: String

    func body(content: Content) -> some View {
        content.onChange(of: limit, initial: true) {
            guard let limit else { return }
            field?.componentRule = PantrixRule { [message] in $0.count > limit ? message : nil }
        }
        .onDisappear { if limit != nil { field?.componentRule = nil } }
    }
}

/// A small button in a field's slot.
private struct FieldButton: View {
    @Environment(\.pantrixTheme) private var theme
    let icon: PantrixVector
    let name: String
    let look: FieldLook
    let tag: String?
    let action: () -> Void

    var body: some View {
        let target = theme.platform.minTouchTarget
        Button(action: action) { PantrixIcon(icon, size: look.iconSize, tint: look.icon) }
            .buttonStyle(
                PressStyle { label, state in
                    label
                        .frame(width: look.iconSize + look.iconPadding, height: look.iconSize + look.iconPadding)
                        .background { PressCover(state: state, ink: look.icon, shape: .capsule) }
                        .focusRing(
                            state.isFocused,
                            shape: .capsule,
                            color: look.icon,
                            width: theme.platform.focusRingWidth
                        )
                        // As wide as a finger needs, where an icon's slot is narrower.
                        .frame(minWidth: max(look.slot, target), minHeight: min(look.height, target))
                        .contentShape(.rect)
                }
            )
            .accessibilityLabel(name)
            .pantrixTestTag(tag)
    }
}

/// A filled field's label: in the box's middle while the field is empty, and small over the text from then on.
private struct FloatingLabel: View, Animatable {
    let text: String
    let color: Color?
    let large: PantrixTextStyle
    let small: PantrixTextStyle
    /// Where the label's middle is at rest, and once it is raised, from the box's top.
    let rest: CGFloat
    let raised: CGFloat
    /// How far the label is raised, from 0 to 1.
    var progress: Double

    nonisolated var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let size = (large.size ?? 0) + ((small.size ?? 0) - (large.size ?? 0)) * progress
        let style = (progress < 0.5 ? large : small).merged(with: PantrixTextStyle(size: size))
        PantrixText(text, style: style, color: color, textAlign: .leading, maxLines: 1, role: .decorative)
            .frame(height: 2 * (rest + (raised - rest) * progress))
            .allowsHitTesting(false)
    }
}

/// How many of its characters a text has, and how far past its limit it is.
private struct CharacterCount: View {
    @Environment(\.pantrixTheme) private var theme
    let count: Int
    let limit: Int
    let isInWords: Bool
    let color: Color

    var body: some View {
        let strings = theme.strings
        let over = count - limit
        PantrixText(
            isInWords && over > 0
                ? strings.overLimit(over) : "\(strings.number(count))/\(strings.number(limit))",
            style: theme.typography.footnote,
            color: color,
            maxLines: 1
        )
        .fixedSize()
        .accessibilityLabel(said)
        // Told at the limit alone, and once the typing pauses: a person who types hears each letter as well.
        .task(id: count) {
            guard count >= limit, (try? await Task.sleep(for: .seconds(1))) != nil else { return }
            AccessibilityNotification.Announcement(said).post()
        }
    }

    private var said: String {
        isInWords && count > limit
            ? theme.strings.overLimit(count - limit) : theme.strings.characterCount(count, max: limit)
    }
}
