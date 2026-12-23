import PantrixFoundation
import SwiftUI

/// The times of a day by the half hour, beside an end's calendar: in a box of their own, as tall as it is given and
/// scrolling through the rest, the one the end falls in filled, and in view as the list opens.
struct TimeSlots: View {
    let model: ElasticModel
    let end: ElasticEnd
    let selected: PantrixTime
    /// How tall a time is.
    let row: CGFloat
    let choose: (PantrixTime) -> Void
    @State private var scroll: ScrollPosition
    private var around = Surroundings()

    nonisolated static let width: CGFloat = 80
    /// How many times stand over the one the end falls in as the list opens.
    private static let above = 3

    init(
        model: ElasticModel,
        end: ElasticEnd,
        selected: PantrixTime,
        row: CGFloat,
        choose: @escaping (PantrixTime) -> Void
    ) {
        self.model = model
        self.end = end
        self.selected = selected
        self.row = row
        self.choose = choose
        _scroll = State(initialValue: ScrollPosition(y: row * CGFloat(max(0, Self.slot(of: selected) - Self.above))))
    }

    private static func slot(of time: PantrixTime) -> Int { time.hour * 2 + time.minute / 30 }

    var body: some View {
        let theme = around.theme
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 0) {
                ForEach(0..<48) { slot in
                    let time = PantrixTime(hour: slot / 2, minute: slot % 2 * 30)
                    cell(time, isChosen: slot == Self.slot(of: selected))
                }
            }
            .padding(.vertical, theme.spacing.xs)
        }
        .scrollPosition($scroll)
        .frame(width: Self.width)
        .background(theme.colors.background)
        .clipShape(theme.shapes.md)
        .pantrixTestTag(model.tag(of: "Times", end.rawValue))
    }

    private func cell(_ time: PantrixTime, isChosen: Bool) -> some View {
        let theme = around.theme
        let colors = theme.colors
        let ink =
            !around.isEnabled ? colors.textDisabled : isChosen ? colors.primary.onContainer : colors.textPrimary
        let shape = theme.shapes.sm
        return Button {
            choose(time)
        } label: {
            PantrixText(
                theme.strings.time(hour: time.hour, minute: time.minute, is24Hour: model.options.is24Hour),
                style: theme.typography.label,
                color: ink,
                maxLines: 1
            )
        }
        .buttonStyle(
            PressStyle { label, state in
                label
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background { if isChosen, around.isEnabled { shape.fill(colors.primary.container) } }
                    .overlay { PressCover(state: state, ink: ink, shape: shape) }
                    .focusRing(
                        state.isFocused,
                        shape: shape,
                        color: around.ring,
                        width: theme.platform.focusRingWidth,
                        inset: true
                    )
                    .padding(.horizontal, theme.spacing.xs)
                    .padding(.vertical, theme.spacing.xs / 2)
                    .frame(height: row)
                    .contentShape(.rect)
            }
        )
        .accessibilityAddTraits(isChosen ? .isSelected : [])
        .pantrixTestTag(model.tag(of: "Time", "\(end.rawValue)_\(time.hour)_\(time.minute)"))
    }
}
