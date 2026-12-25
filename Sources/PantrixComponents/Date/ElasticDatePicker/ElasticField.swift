import PantrixFoundation
import SwiftUI

/// The picker as it stands in a screen: the field, the button beside it, and the time window buttons where it has
/// them.
struct ElasticField: View {
    let model: ElasticModel
    @Environment(\.pantrixTheme) private var theme

    /// Narrower than this, the field's words and a button in words do not both fit: the button is its icon alone.
    private static let narrow: CGFloat = 400
    /// With less than this for the field and the button beside it, the time window buttons go under them.
    private static let least: CGFloat = 320

    var body: some View {
        let layout = model.options.layout
        let fills = layout == .full && model.fillsItsPlace
        let window = model.options.timeWindowButtons.flatMap { $0.isEmpty || layout == .autoRefreshOnly ? nil : $0 }
        ElasticRow(
            gap: model.style.gap ?? 0,
            narrow: Self.narrow,
            widest: model.style.maxWidth ?? .infinity,
            fills: fills,
            least: layout == .full && window != nil ? Self.least : nil
        ) {
            switch layout {
            case .full: FieldBox(model: model, showsRange: true)
            case .quickSelectOnly: FieldBox(model: model, showsRange: false)
            case .autoRefreshOnly: AutoRefreshField(model: model)
            }
            if layout != .autoRefreshOnly {
                if model.options.updateButton != .none { UpdateButton(model: model) }
                if let window { TimeWindowButtons(model: model, buttons: window) }
            }
        }
        .animation(theme.motion.animation(theme.motion.fast), value: model.ground)
        .accessibilityElement(children: .contain)
        .checkContrast("ElasticDatePicker") { [isEnabled = model.isEnabled, paint = model.paint] in
            isEnabled ? paint.pairs : []
        }
        .pantrixTestTag(model.tag)
        .onChange(of: model.waits) { if model.waits { announce(theme.strings.needsUpdating, isUrgent: false) } }
    }
}

/// The field, and after it what stands beside it. The first of those is told whether the row is narrow by the width it
/// is offered: none of its own, or all it asks for. The time window buttons go under the field where they would leave
/// it and the button after it too little.
private struct ElasticRow: Layout {
    let gap: CGFloat
    let narrow: CGFloat
    let widest: CGFloat
    /// Whether the field takes the width the others leave it.
    let fills: Bool
    /// What the last of them, the time window buttons, have to leave the others to stand beside them; nil where the
    /// last is none of those.
    let least: CGFloat?

    private struct Rows {
        var beside: [CGSize]
        var under: CGSize?
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = rows(in: proposal, subviews)
        let width = rows.beside.map(\.width).reduce(gap * CGFloat(max(0, rows.beside.count - 1)), +)
        let height = height(of: rows.beside)
        guard let under = rows.under else { return CGSize(width: width, height: height) }
        return CGSize(width: max(width, under.width), height: height + gap + under.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = rows(in: ProposedViewSize(bounds.size), subviews)
        let height = height(of: rows.beside)
        var left = bounds.minX
        for (subview, size) in zip(subviews, rows.beside) {
            subview.place(
                at: CGPoint(x: left, y: bounds.minY + height / 2),
                anchor: .leading,
                proposal: ProposedViewSize(size)
            )
            left += size.width + gap
        }
        guard let under = rows.under else { return }
        subviews.last?.place(
            at: CGPoint(x: bounds.minX, y: bounds.minY + height + gap),
            proposal: ProposedViewSize(under)
        )
    }

    private func height(of row: [CGSize]) -> CGFloat { row.map(\.height).max() ?? 0 }

    private func rows(in proposal: ProposedViewSize, _ subviews: Subviews) -> Rows {
        let room = min(proposal.width ?? .infinity, widest)
        guard let least, let last = subviews.last?.sizeThatFits(.unspecified), room - gap - last.width < least else {
            return Rows(beside: beside(in: room, subviews[...]))
        }
        return Rows(beside: beside(in: room, subviews.dropLast()), under: last)
    }

    private func beside(in room: CGFloat, _ subviews: Subviews.SubSequence) -> [CGSize] {
        guard let field = subviews.first else { return [] }
        let others = subviews.dropFirst().map { $0.sizeThatFits(room < narrow ? .zero : .unspecified) }
        let left = max(0, room - others.map { $0.width + gap }.reduce(0, +))
        let width = left == .infinity ? nil : fills ? left : min(left, field.sizeThatFits(.unspecified).width)
        let own = field.sizeThatFits(ProposedViewSize(width: width, height: nil))
        return [CGSize(width: width ?? own.width, height: own.height)] + others
    }
}

/// A part of the field that is pressed: as tall as the field, with its ring inside its edge.
struct ElasticButton<Label: View>: View {
    let model: ElasticModel
    let key: String
    /// The colour a pointer and a press are drawn in.
    let ink: Color
    var shape = PantrixShape.rectangle
    let action: () -> Void
    @ViewBuilder let label: () -> Label
    private var around = Surroundings()

    init(
        model: ElasticModel,
        key: String,
        ink: Color,
        shape: PantrixShape = .rectangle,
        action: @escaping () -> Void,
        @ViewBuilder label: @escaping () -> Label
    ) {
        self.model = model
        self.key = key
        self.ink = ink
        self.shape = shape
        self.action = action
        self.label = label
    }

    var body: some View {
        let theme = around.theme
        Button(action: action, label: label)
            .buttonStyle(
                PressStyle { label, state in
                    label
                        .frame(maxHeight: .infinity)
                        .overlay { PressCover(state: state, ink: ink, shape: shape) }
                        .focusRing(
                            state.isFocused,
                            shape: shape == .rectangle ? theme.shapes.sm : shape,
                            color: around.ring,
                            width: theme.platform.focusRingWidth,
                            inset: true
                        )
                        .contentShape(.rect)
                }
            )
            .pantrixTestTag(model.tag(of: "Button", key))
    }
}

/// The box of the field: the quick menu's button, a line, then the range's name where it has one, or its two ends; and
/// the refresh by itself at its end while it runs. Its ground says whether an edit waits.
private struct FieldBox: View {
    let model: ElasticModel
    let showsRange: Bool
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let shape = theme.shape(model.style.shape ?? .medium)
        let tint = model.isEnabled ? model.paint.icon : model.paint.disabled
        HStack(spacing: 0) {
            ElasticButton(model: model, key: "quick_menu", ink: tint, action: { model.open(.quickMenu) }) {
                HStack(spacing: 0) {
                    PantrixIcon(.calendar, size: 20, tint: tint)
                    PantrixIcon(.chevronDown, size: 16, tint: tint)
                }
                .padding(.horizontal, model.style.padding)
            }
            .accessibilityLabel(theme.strings.dateQuickSelect)
            .modifier(
                ElasticPanel(model: model, kind: .quickMenu, look: .quickMenu) { AnyView(QuickMenu(model: model)) }
            )
            if showsRange {
                model.edge.frame(width: hairline)
                Group {
                    if let words = model.options.disabledText, !model.isEnabled {
                        text(words, model.paint.disabled)
                            .pantrixTestTag(model.tag(of: "Text", "disabled"))
                    } else if let name = model.name {
                        let ink = model.ink(model.paint.content)
                        ElasticButton(model: model, key: "name", ink: ink, action: { model.open(.start) }) {
                            text(name, ink)
                        }
                        .accessibilityHint(theme.strings.showDates)
                    } else {
                        RangeEnds(model: model)
                    }
                }
                .frame(maxWidth: model.fillsItsPlace ? .infinity : nil, alignment: .leading)
            }
            if let refresh = model.options.autoRefresh, !refresh.paused, model.isEnabled {
                AutoRefreshBadge(model: model, refresh: refresh)
            }
        }
        .frame(height: model.style.height)
        .background(model.ground)
        .clipShape(shape)
        .edge(model.edge, width: hairline, in: shape)
    }

    private func text(_ words: String, _ ink: Color) -> some View {
        PantrixText(words, style: theme.typography.label, color: ink, textAlign: .leading, maxLines: 1)
            .padding(.horizontal, model.style.padding)
            .frame(maxWidth: model.fillsItsPlace ? .infinity : nil, maxHeight: .infinity, alignment: .leading)
    }
}

/// The range's two ends, each half of the room or as wide as its words, the arrow between them, and after them a tick
/// while an edit can be taken or a warning while the ends are out of order.
private struct RangeEnds: View {
    let model: ElasticModel
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        HStack(spacing: model.style.gap) {
            end(.start)
            PantrixIcon(.arrowForward, size: 16, tint: model.ink(model.paint.icon))
            end(.end)
            if model.isEnabled {
                if model.resolved == nil {
                    PantrixIcon(.warning, size: 18, tint: model.paint.invalidContent)
                } else if model.waits {
                    PantrixIcon(.success, size: 18, tint: model.paint.pendingContent)
                }
            }
        }
        .padding(.horizontal, model.style.padding)
    }

    private func end(_ end: ElasticEnd) -> some View {
        let strings = theme.strings
        let words = model.wording.end(model.point(end), asEnd: end == .end)
        let ink = model.ink(model.paint.content)
        let shape = theme.shapes.sm
        let problem =
            model.resolved == nil ? strings.invalidDate : model.isEdited(end) ? strings.needsUpdating : ""
        return ElasticButton(model: model, key: end.rawValue, ink: ink, shape: shape, action: { model.open(end.panel) })
        {
            PantrixText(words, style: theme.typography.label, color: ink, textAlign: .center, maxLines: 1)
                .padding(.horizontal, theme.spacing.xs)
                .frame(maxWidth: model.fillsItsPlace ? .infinity : nil, maxHeight: .infinity)
                .edge(model.panel == end.panel ? model.paint.active : nil, width: hairline, in: shape)
        }
        .padding(.vertical, theme.spacing.xs)
        .accessibilityLabel(strings.listed(end.name(in: strings), words))
        .accessibilityValue(problem)
        .modifier(
            ElasticPanel(model: model, kind: end.panel, look: .end(in: theme)) {
                AnyView(EndPanel(model: model, end: end))
            }
        )
    }
}

/// A field that sets the refresh by itself and nothing else: the refresh's mark and "Auto refresh", a line, and how
/// often or off. A press opens the menu that sets it.
private struct AutoRefreshField: View {
    let model: ElasticModel
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        let refresh = model.options.autoRefresh.flatMap { $0.paused ? nil : $0 }
        let often = refresh.map(strings.inWords) ?? strings.off
        let ink = model.isEnabled ? model.paint.content : model.paint.disabled
        let shape = theme.shape(model.style.shape ?? .medium)
        ElasticButton(model: model, key: "auto_refresh", ink: ink, shape: shape, action: { model.open(.quickMenu) }) {
            HStack(spacing: 0) {
                HStack(spacing: theme.spacing.xs) {
                    PantrixIcon(.refresh, size: 20, tint: model.isEnabled ? model.paint.icon : model.paint.disabled)
                    PantrixText(strings.autoRefresh, style: theme.typography.label, color: ink, maxLines: 1)
                }
                .padding(.horizontal, model.style.padding)
                model.edge.frame(width: hairline)
                PantrixText(often, style: theme.typography.label, color: ink, maxLines: 1)
                    .padding(.horizontal, model.style.padding)
            }
        }
        .frame(height: model.style.height)
        .background(model.isEnabled ? model.paint.container : model.paint.disabledContainer)
        .clipShape(shape)
        .edge(model.edge, width: hairline, in: shape)
        .accessibilityLabel(strings.listed(strings.autoRefresh, often))
        .modifier(ElasticPanel(model: model, kind: .quickMenu, look: .quickMenu) { AnyView(QuickMenu(model: model)) })
    }
}

/// The button beside the field: Refresh where no edit waits, Update in the success colour where one does, in words with
/// an icon or by the icon alone, and spinning while the range loads.
private struct UpdateButton: View {
    let model: ElasticModel
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        // The row offers a narrow one no width at all.
        ViewThatFits(in: .horizontal) {
            if model.options.updateButton == .text { inWords.fixedSize() }
            byItsIcon
        }
        .disabled(!canUpdate)
    }

    private var canUpdate: Bool { !model.waits || model.resolved != nil }
    private var words: String { model.waits ? theme.strings.update : theme.strings.refresh }
    private var icon: PantrixVector { model.waits ? .arrowForward : .refresh }

    private var colors: PantrixButtonColors {
        model.waits && canUpdate
            ? PantrixButtonColors(container: model.paint.pendingButton, content: model.paint.onPendingButton)
            : PantrixButtonVariant.solid.colors(in: theme.colors)
    }

    private var inWords: some View {
        PantrixButton(words, loading: model.isBusy, colors: colors, tagKey: model.key("update")) {
            model.update()
        } leadingIcon: {
            PantrixIcon(icon)
        }
    }

    private var byItsIcon: some View {
        PantrixIconButton(
            accessibilityLabel: words,
            variant: .solid,
            shape: theme.shape(model.style.shape ?? .medium),
            colors: colors,
            tagKey: model.key("update")
        ) {
            model.update()
        } content: {
            if model.isBusy {
                PantrixSpinner(size: 20, color: colors.content, accessibilityLabel: theme.strings.loading)
            } else {
                PantrixIcon(icon)
            }
        }
        .disabled(model.isBusy)
    }
}
