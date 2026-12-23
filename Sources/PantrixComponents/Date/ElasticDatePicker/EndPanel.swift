import PantrixFoundation
import SwiftUI

/// The tabs of an end: a moment on the calendar, an amount of time from now, and now.
enum EndTab: Int, CaseIterable {
    case absolute
    case relative
    case now

    /// The tab an end opens on: its own kind's.
    init(of point: PantrixTimePoint) {
        self =
            switch point {
            case .absolute: .absolute
            case .relative: .relative
            case .now: .now
            }
    }
}

/// An end's panel: its three tabs, the one of the end's own kind open first, and that tab's controls.
///
/// Moving to a tab makes the end what the tab shows: the moment it falls on now for the calendar's tab, and that
/// moment's distance from now for the relative one. An edit waits for Update, or for Apply here, which takes it and
/// closes the panel. Now's tab has a button of its own that does it all.
struct EndPanel: View {
    let model: ElasticModel
    let end: ElasticEnd
    @State private var tab: EndTab
    private var around = Surroundings()

    init(model: ElasticModel, end: ElasticEnd) {
        self.model = model
        self.end = end
        _tab = State(initialValue: EndTab(of: model.point(end)))
    }

    var body: some View {
        let theme = around.theme
        let strings = theme.strings
        TabRow(
            tabs: [
                PantrixTabItem(label: strings.absoluteTime, tagKey: "\(end.rawValue)_absolute"),
                PantrixTabItem(label: strings.relativeTime, tagKey: "\(end.rawValue)_relative"),
                PantrixTabItem(label: strings.nowTime, tagKey: "\(end.rawValue)_now")
            ],
            selectedIndex: Binding {
                tab.rawValue
            } set: {
                show(EndTab(rawValue: $0) ?? .now)
            },
            isScrollable: false,
            style: theme.style(PantrixTabsStyle.self),
            colors: nil,
            tag: around.tag("Tabs", model.key("\(end.rawValue)_tab")),
            touchTarget: 0
        ) {
            EmptyView()
        }
        switch tab {
        case .absolute: AbsoluteTab(model: model, end: end, apply: apply)
        case .relative: RelativeTab(model: model, end: end, apply: apply)
        case .now: NowTab(model: model, end: end)
        }
        if let zone = model.options.timeZoneName {
            PantrixText(
                "\(strings.timeZone): \(zone) (\(strings.utcName(model.offsetAt(model.now))))",
                style: theme.typography.footnote,
                color: theme.colors.textSecondary
            )
            .pantrixTestTag(model.tag(of: "Text", "\(end.rawValue)_time_zone"))
        }
    }

    private var apply: ApplyButton {
        ApplyButton(tagKey: model.key("\(end.rawValue)_apply"), canApply: !model.waits || model.resolved != nil) {
            model.update(inPanel: true)
        }
    }

    private func show(_ next: EndTab) {
        tab = next
        if let point = model.converted(end, to: next) { model.edit(end, point) }
    }
}

extension ElasticModel {
    /// What an end becomes on moving to a tab, or nil where it stays as it is: the moment it falls on now, to the
    /// second, for the calendar's tab; a moment's distance from now, in the unit that reads best, for the relative one.
    /// Now's tab changes nothing until its button is pressed.
    func converted(_ end: ElasticEnd, to tab: EndTab) -> PantrixTimePoint? {
        let moment = moment(end)
        switch (tab, point(end)) {
        case (.absolute, .now), (.absolute, .relative):
            return .absolute(Date(timeIntervalSince1970: moment.timeIntervalSince1970.rounded(.down)))
        case (.relative, .absolute):
            let seconds = Int(moment.timeIntervalSince(now))
            let distance = TimeDistance(seconds: abs(seconds))
            guard distance.count > 0 else { return nil }
            return .relative(seconds < 0 ? -distance.count : distance.count, distance.unit)
        default: return nil
        }
    }
}

/// The moment the end falls on now: a day on a calendar and a time of the day beside it, and under them the moment
/// written out, which can be typed. Choosing a day keeps the time, and a time keeps the day.
private struct AbsoluteTab: View {
    let model: ElasticModel
    let end: ElasticEnd
    let apply: ApplyButton
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let moment = model.moment(end)
        let offset = model.offsetAt(moment)
        let day = PantrixDate(moment, offset: offset)
        let time = PantrixTime(moment, offset: offset)
        BesideTheCalendar(gap: theme.spacing.sm) {
            PantrixDatePicker(
                selected: Binding {
                    day
                } set: {
                    if let day = $0 { model.edit(end, .absolute(day.at(time, offsetAt: model.offsetAt))) }
                },
                minDate: model.options.minDate,
                maxDate: model.options.maxDate,
                firstDayOfWeek: model.firstDayOfWeek,
                today: PantrixDate(model.now, offset: model.offsetAt(model.now)),
                tagKey: model.key("\(end.rawValue)_calendar")
            )
            // 8 under a finger's target, as a panel's controls are.
            TimeSlots(model: model, end: end, selected: time, row: theme.platform.minTouchTarget - 8) {
                model.edit(end, .absolute(day.at($0, offsetAt: model.offsetAt)))
            }
        }
        FieldWithApply(gap: theme.spacing.sm) {
            MomentField(model: model, end: end, moment: moment)
            apply
        }
    }
}

/// The calendar and the times beside it: the times as wide as they are and as tall as the calendar, the calendar the
/// rest of the width.
private struct BesideTheCalendar: Layout {
    let gap: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let month = month(in: proposal.width, subviews)
        return CGSize(width: month.width + gap + TimeSlots.width, height: month.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let month = month(in: bounds.width, subviews)
        subviews[0].place(at: bounds.origin, proposal: ProposedViewSize(month))
        subviews[1].place(
            at: CGPoint(x: bounds.maxX - TimeSlots.width, y: bounds.minY),
            proposal: ProposedViewSize(width: TimeSlots.width, height: month.height)
        )
    }

    private func month(in width: CGFloat?, _ subviews: Subviews) -> CGSize {
        subviews[0].sizeThatFits(
            ProposedViewSize(width: width.map { max(0, $0 - gap - TimeSlots.width) }, height: nil)
        )
    }
}

/// An end's moment field with Apply at its end, in one row: Apply in its word where the field has its own width beside
/// it, and its tick alone where it has not.
private struct FieldWithApply: Layout {
    let gap: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let (field, apply) = sizes(in: proposal.width, subviews)
        return CGSize(width: field.width + gap + apply.width, height: max(field.height, apply.height))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let (field, apply) = sizes(in: bounds.width, subviews)
        subviews[0].place(
            at: CGPoint(x: bounds.minX, y: bounds.midY),
            anchor: .leading,
            proposal: ProposedViewSize(field)
        )
        subviews[1].place(
            at: CGPoint(x: bounds.maxX, y: bounds.midY),
            anchor: .trailing,
            proposal: ProposedViewSize(apply)
        )
    }

    private func sizes(in width: CGFloat?, _ subviews: Subviews) -> (field: CGSize, apply: CGSize) {
        let words = subviews[1].sizeThatFits(.unspecified)
        let own = subviews[0].sizeThatFits(.unspecified).width
        let room = width ?? own + gap + words.width
        let apply = own + gap + words.width <= room ? words : subviews[1].sizeThatFits(.zero)
        let left = max(0, room - gap - apply.width)
        let height = subviews[0].sizeThatFits(ProposedViewSize(width: left, height: nil)).height
        return (CGSize(width: left, height: height), apply)
    }
}

/// An end's name at the start of a field that shows or takes its moment.
private struct EndName: View {
    let name: String
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixText(name, style: theme.typography.footnote, color: theme.colors.textSecondary, maxLines: 1)
            .fixedSize()
            // A slot has an icon in its middle, and words wider than that would start at the field's edge.
            .padding(.leading, theme.style(PantrixTextFieldStyle.self).horizontalPadding)
            .accessibilityHidden(true)
    }
}

/// The moment written out with the end's name before it. Typing another moment makes the end that moment. One that
/// cannot be read draws the field as wrong and changes nothing.
private struct MomentField: View {
    let model: ElasticModel
    let end: ElasticEnd
    let moment: Date
    @State private var typed: String?
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let moments = model.wording.moments
        let written = moments.written(moment)
        let name = end.name(in: theme.strings)
        PantrixTextField(
            text: Binding {
                typed ?? written
            } set: { text in
                typed = text
                if let read = moments.read(text), read != moment { model.edit(end, .absolute(read)) }
            },
            error: moments.read(typed ?? written) == nil,
            accessibilityLabel: name,
            tagKey: model.key("\(end.rawValue)_moment"),
            leadingIcon: { EndName(name: name) }
        )
        .onChange(of: written) { typed = nil }
    }
}

/// An amount and a unit before or after now; under them the moment the end falls on now, and a switch that rounds the
/// end to its unit. An end of another kind starts at 15 minutes ago, and is not changed until one of them is.
private struct RelativeTab: View {
    let model: ElasticModel
    let end: ElasticEnd
    let apply: ApplyButton
    @State private var typed: String?
    @Environment(\.pantrixTheme) private var theme

    private struct Direction: Hashable {
        let unit: PantrixTimeUnit
        let isPast: Bool
    }

    var body: some View {
        let strings = theme.strings
        let words = strings.timeWords
        let name = end.name(in: strings)
        let (count, unit, roundTo) = relative
        let direction = Direction(unit: unit, isPast: count <= 0)
        let amount = typed.map { Int($0) } ?? abs(count)
        WeightedRow(gap: theme.spacing.sm, weights: [1, 1.4]) {
            PantrixTextField(
                text: Binding {
                    typed ?? "\(abs(count))"
                } set: { text in
                    typed = String(digits(of: text).prefix(4))
                    if let amount = typed.flatMap({ Int($0) }) { edit(amount, direction, rounds: roundTo != nil) }
                },
                accessibilityLabel: "\(name), \(strings.timeValue)",
                tagKey: model.key("\(end.rawValue)_amount")
            )
            .numberKeyboard(withReturnKey: true)
            .submitLabel(.done)
            PantrixSelect(
                options: PantrixTimeUnit.allCases.flatMap { unit in
                    [
                        PantrixSelectOption(
                            value: Direction(unit: unit, isPast: true),
                            label: words.unitAgo(unit, count: amount ?? 0)
                        ),
                        PantrixSelectOption(
                            value: Direction(unit: unit, isPast: false),
                            label: words.unitFromNow(unit, count: amount ?? 0)
                        )
                    ]
                },
                selected: Binding {
                    direction
                } set: {
                    edit(amount ?? abs(count), $0, rounds: roundTo != nil)
                },
                accessibilityLabel: "\(name), \(strings.timeUnit)",
                tagKey: model.key("\(end.rawValue)_unit")
            )
        }
        FieldWithApply(gap: theme.spacing.sm) {
            // The moment it falls on now is shown, not typed.
            PantrixTextField(
                text: .constant(
                    model.wording.moments.written(
                        model.moment(end, of: .relative(count, unit, roundTo: roundTo))
                    )
                ),
                readOnly: true,
                accessibilityLabel: name,
                tagKey: model.key("\(end.rawValue)_falls"),
                leadingIcon: { EndName(name: name) }
            )
            apply
        }
        PantrixDivider()
        PantrixSwitchButton(
            checked: Binding {
                roundTo != nil
            } set: {
                edit(amount ?? abs(count), direction, rounds: $0)
            },
            label: words.roundTo(unit),
            tagKey: model.key("\(end.rawValue)_round")
        )
        .onChange(of: model.point(end)) { typed = nil }
    }

    private var relative: (count: Int, unit: PantrixTimeUnit, roundTo: PantrixTimeUnit?) {
        if case .relative(let count, let unit, let roundTo) = model.point(end) { return (count, unit, roundTo) }
        return (-15, .minutes, nil)
    }

    private func edit(_ amount: Int, _ direction: Direction, rounds: Bool) {
        model.edit(
            end,
            .relative(direction.isPast ? -amount : amount, direction.unit, roundTo: rounds ? direction.unit : nil)
        )
    }
}

/// What an end that is now is, and the button that makes the end now: it takes the edit and closes the panel. Where now
/// is after the other end the panel stays, and the field says so.
private struct NowTab: View {
    let model: ElasticModel
    let end: ElasticEnd
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let strings = theme.strings
        PantrixText(strings.nowTimeExplained, style: theme.typography.body)
        PanelButton(
            end == .start ? strings.setStartToNow : strings.setEndToNow,
            variant: .solid,
            fullWidth: true,
            tagKey: model.key("\(end.rawValue)_to_now")
        ) {
            model.setAndTake(end, .now)
        }
        .disabled(model.point(end) == .now)
    }
}
