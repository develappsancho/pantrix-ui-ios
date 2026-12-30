import PantrixFoundation
import SwiftUI

/// A switch: a setting that is on or off and takes effect at once, and the label it is the switch of.
///
/// The track, the label and the supporting text are one target: a press anywhere on them turns the switch, and a screen
/// reader hears one switch, named by its label. The thumb can be dragged too.
///
/// ```swift
/// PantrixSwitchButton(checked: $notifications, label: String(localized: "Notifications"), controlPosition: .end)
/// ```
public struct PantrixSwitchButton: View {
    private var around = Surroundings()
    private let checked: Binding<Bool>
    private let isReadOnly: Bool
    private let label: String?
    private let supportingText: String?
    private let error: Bool
    private let style: PantrixSwitchStyle?
    private let colors: PantrixSwitchColors?
    private let accessibilityLabel: String?
    private let labelStyle: PantrixTextStyle?
    private let controlPosition: PantrixControlPosition
    private let tagKey: String?
    private let field: PantrixFormField<Bool>?

    /// - Parameters:
    ///   - checked: Whether the switch is on.
    ///   - readOnly: Whether it only shows what was chosen: it takes no press, no focus and no finger's room, and
    ///     is not drawn as disabled.
    ///   - label: The text beside the track: part of the target, and the switch's name for a screen reader.
    ///   - supportingText: Help under the label in a smaller type, or the message while there is an error.
    ///   - error: Whether the value is wrong: the supporting text turns to the danger role.
    ///   - style: This switch's own changes to the theme's `PantrixSwitchStyle`.
    ///   - colors: The switch's own colours, in place of the theme's. A disabled switch keeps the theme's.
    ///   - accessibilityLabel: What a screen reader calls the switch in place of its label, for one that has none.
    ///   - labelStyle: The type the label is set in: the theme's `label` unless given.
    ///   - controlPosition: Where the track stands: before the label, or after it, as a settings screen has it.
    ///   - tagKey: The switch's automation key: it is `SwitchButton_<tagKey>`. Without one it has no tag.
    public init(
        checked: Binding<Bool>,
        readOnly: Bool = false,
        label: String? = nil,
        supportingText: String? = nil,
        error: Bool = false,
        style: PantrixSwitchStyle? = nil,
        colors: PantrixSwitchColors? = nil,
        accessibilityLabel: String? = nil,
        labelStyle: PantrixTextStyle? = nil,
        controlPosition: PantrixControlPosition = .start,
        tagKey: String? = nil
    ) {
        self.checked = checked
        isReadOnly = readOnly
        self.label = label
        self.supportingText = supportingText
        self.error = error
        self.style = style
        self.colors = colors
        self.accessibilityLabel = accessibilityLabel
        self.labelStyle = labelStyle
        self.controlPosition = controlPosition
        self.tagKey = tagKey
        field = nil
    }

    /// Makes a switch that is a form's field: its value, its error and its key are the field's.
    ///
    /// - Parameters:
    ///   - field: The form's field.
    ///   - label: The text beside the track: part of the target, and the switch's name for a screen reader.
    ///   - supportingText: Help under the label, while the field has no error to show there.
    ///   - style: This switch's own changes to the theme's `PantrixSwitchStyle`.
    ///   - colors: The switch's own colours, in place of the theme's.
    ///   - accessibilityLabel: What a screen reader calls the switch in place of its label, for one that has none.
    ///   - labelStyle: The type the label is set in: the theme's `label` unless given.
    ///   - controlPosition: Where the track stands beside its label.
    public init(
        field: PantrixFormField<Bool>,
        label: String? = nil,
        supportingText: String? = nil,
        style: PantrixSwitchStyle? = nil,
        colors: PantrixSwitchColors? = nil,
        accessibilityLabel: String? = nil,
        labelStyle: PantrixTextStyle? = nil,
        controlPosition: PantrixControlPosition = .start
    ) {
        checked = Binding {
            field.value
        } set: {
            field.value = $0
            field.onFocusLost()
        }
        isReadOnly = false
        self.label = label
        self.supportingText = field.error ?? supportingText
        error = field.error != nil
        self.style = style
        self.colors = colors
        self.accessibilityLabel = accessibilityLabel
        self.labelStyle = labelStyle
        self.controlPosition = controlPosition
        tagKey = field.id
        self.field = field
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixSwitchStyle.self, override: style)
        let isLight = resolved.thumbAlwaysLight == true
        let paint = SwitchPaint(colors, in: theme.colors, isLight: isLight, isEnabled: around.isEnabled)
        let tag = around.tag("SwitchButton", tagKey)
        SelectionRow(
            component: "SwitchButton",
            words: SelectionWords(
                label: label,
                supportingText: supportingText,
                isInError: error,
                labelStyle: labelStyle ?? theme.typography.label,
                supportingStyle: theme.typography.footnote,
                controlPosition: controlPosition,
                accessibilityLabel: accessibilityLabel
            ),
            value: checked.wrappedValue ? theme.strings.on : theme.strings.off,
            tag: tag,
            press: isReadOnly ? nil : { turn(to: !checked.wrappedValue, tag: tag) }
        ) { state in
            SwitchTrack(
                isOn: checked.wrappedValue,
                isReadOnly: isReadOnly,
                paint: paint,
                style: resolved,
                state: state
            ) {
                turn(to: $0, tag: tag)
            }
        }
        .accessibilityAddTraits(isReadOnly ? [] : .isToggle)
        .checkContrast("SwitchButton") { [isEnabled = around.isEnabled] in
            guard isEnabled else { return [] }
            var pairs = [PantrixContrastPair("checkedTrack on its ground", paint.on, on: .clear, need: .mark)]
            // A thumb that is always white stands out from its track by its shadow, not by its colour.
            if !isLight {
                pairs.append(.init("uncheckedThumb on uncheckedTrack", paint.thumbOff, on: paint.off, need: .mark))
                pairs.append(.init("checkedThumb on checkedTrack", paint.thumbOn, on: paint.on, need: .mark))
            }
            if let edge = paint.edge { pairs.append(.init("border on its ground", edge, on: .clear, need: .mark)) }
            return pairs
        }
        .formField(field)
    }

    private func turn(to isOn: Bool, tag: String?) {
        around.theme.haptics.perform(isOn ? .toggleOn : .toggleOff)
        around.track("SwitchButton", "toggle", tag: tag, props: ["checked": "\(isOn)"])
        checked.wrappedValue = isOn
    }
}

/// A switch's track by itself, in the theme's colours, for a row of a list that is the switch as a whole: the row takes
/// the press and says what it is.
struct SwitchMark: View {
    private var around = Surroundings()
    private let isOn: Bool

    init(isOn: Bool) { self.isOn = isOn }

    var body: some View {
        let theme = around.theme
        let style = theme.style(PantrixSwitchStyle.self)
        let isLight = style.thumbAlwaysLight == true
        SwitchTrack(
            isOn: isOn,
            isReadOnly: true,
            paint: SwitchPaint(nil, in: theme.colors, isLight: isLight, isEnabled: around.isEnabled),
            style: style,
            state: PressState()
        ) { _ in }
    }
}

/// Where a switch's thumb is while a finger moves it, from 0 for off to 1 for on.
struct ThumbDrag: Equatable {
    private(set) var place: CGFloat
    private let start: CGFloat

    init(isOn: Bool) {
        start = isOn ? 1 : 0
        place = start
    }

    /// Follows a finger.
    ///
    /// - Parameters:
    ///   - distance: How far the finger is from where it began, towards the end of the line.
    ///   - travel: How far the thumb has to go from off to on.
    mutating func move(by distance: CGFloat, of travel: CGFloat) {
        guard travel > 0 else { return }
        place = min(1, max(0, start + distance / travel))
    }

    /// Whether the switch is on once the thumb is let go: it goes to the nearer end.
    var endsOn: Bool { place >= 0.5 }
}

private struct SwitchTrack: View {
    private var around = Surroundings()
    @Environment(\.layoutDirection) private var direction
    @State private var drag: ThumbDrag?
    private let isOn: Bool
    private let isReadOnly: Bool
    private let paint: SwitchPaint
    private let style: PantrixSwitchStyle
    private let state: PressState
    private let turn: (Bool) -> Void

    init(
        isOn: Bool,
        isReadOnly: Bool,
        paint: SwitchPaint,
        style: PantrixSwitchStyle,
        state: PressState,
        turn: @escaping (Bool) -> Void
    ) {
        self.isOn = isOn
        self.isReadOnly = isReadOnly
        self.paint = paint
        self.style = style
        self.state = state
        self.turn = turn
    }

    var body: some View {
        let theme = around.theme
        let (width, height) = (style.trackWidth ?? 0, style.trackHeight ?? 0)
        let place = drag?.place ?? (isOn ? 1 : 0)
        let thumb = style.thumbSize(isHeld: state.isPressed || drag != nil, isOn: isOn)
        Capsule().fill(paint.off)
            .overlay { Capsule().fill(paint.on).opacity(place) }
            .overlay {
                Color.clear.edge(paint.edge, width: style.strokeWidth ?? 0, in: .capsule).opacity(1 - place)
            }
            .overlay(alignment: .leading) {
                ZStack {
                    Circle().fill(paint.thumbOff)
                    Circle().fill(paint.thumbOn).opacity(place)
                }
                .frame(width: thumb, height: thumb)
                .background { shadow(of: thumb) }
                .frame(width: height, height: height)
                .padding(.leading, (width - height) * place)
            }
            .frame(width: width, height: height)
            .focusRing(state.isFocused, shape: .capsule, color: around.ring, width: theme.platform.focusRingWidth)
            .animation(theme.motion.animation(theme.motion.normal), value: isOn)
            .animation(theme.motion.animation(theme.motion.fast), value: thumb)
            .contentShape(.rect)
            .highPriorityGesture(dragging(over: width - height), isEnabled: around.isEnabled && !isReadOnly)
    }

    @ViewBuilder
    private func shadow(of thumb: CGFloat) -> some View {
        let elevation = style.thumbShadow ?? 0
        if elevation > 0, around.isEnabled {
            Circle().fill(PantrixSwitchStyle.shadow)
                .blur(radius: elevation * Self.shadowBlur)
                .offset(y: elevation / 2)
        }
    }

    private func dragging(over travel: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: Self.dragStarts)
            .onChanged { finger in
                var drag = drag ?? ThumbDrag(isOn: isOn)
                let distance = finger.translation.width
                drag.move(by: direction == .rightToLeft ? -distance : distance, of: travel)
                self.drag = drag
            }
            .onEnded { _ in
                guard let drag else { return }
                withAnimation(around.theme.motion.animation(around.theme.motion.fast)) { self.drag = nil }
                if drag.endsOn != isOn { turn(drag.endsOn) }
            }
    }

    /// How far a finger goes before it moves the thumb: less is a press.
    private static let dragStarts: CGFloat = 4
    private static let shadowBlur: CGFloat = 0.75
}
