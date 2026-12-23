import PantrixFoundation
import SwiftUI

/// The years to choose from, in place of the days and as tall as they are, three to a row: the year on show chosen,
/// and scrolled to. Choosing one turns the calendar to the same month of that year, or to the nearest the calendar
/// takes, and shows the days again.
struct CalendarYears: View {
    let look: CalendarLook
    let walk: CalendarWalk
    let month: CalendarMonth
    let bounds: DayBounds
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    @FocusState private var holdsKeys: Bool
    @State private var keys = KeysHeld()

    private static let columns = 3
    /// Where the year on show stands in the part that is seen: under two rows of others.
    private static let place = UnitPoint(x: 0.5, y: 0.35)

    var body: some View {
        let shown = month.firstDay.year
        let years = bounds.years(around: look.today, shown: shown)
        let cell = look.style.cellSize ?? 0
        CalendarRows(cell: cell, share: CalendarWeekdays.share + 6) {
            ScrollViewReader { reader in
                ScrollView {
                    LazyVGrid(
                        columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: Self.columns),
                        spacing: 0
                    ) {
                        ForEach(years, id: \.self) { year in
                            YearCell(
                                year: year,
                                isShown: year == shown,
                                isWalked: keys.isShown && year == walk.year ?? shown,
                                look: look
                            ) { choose(year) }
                        }
                    }
                }
                .onAppear { reader.scrollTo(shown, anchor: Self.place) }
                .onChange(of: walk.year) { _, year in if let year { reader.scrollTo(year) } }
            }
        }
        .takesKeys(isEnabled, holds: $holdsKeys, keys: $keys) { walked($0, from: walk.year ?? shown, among: years) }
        .onLayerEscape { walk.showsYears = false }
    }

    private func choose(_ year: Int) {
        let chosen = CalendarMonth(count: year * 12 + month.firstDay.month - 1)
        walk.turn(to: bounds.nearest(to: chosen), theme.strings)
        walk.showsYears = false
    }

    private func walked(_ key: KeyPress, from year: Int, among years: ClosedRange<Int>) -> Bool {
        let step: Int
        switch key.key {
        case .rightArrow: step = look.isRightToLeft ? -1 : 1
        case .leftArrow: step = look.isRightToLeft ? 1 : -1
        case .downArrow: step = Self.columns
        case .upArrow: step = -Self.columns
        case .return, .space:
            choose(year)
            return true
        case .escape:
            walk.showsYears = false
            return true
        default: return false
        }
        walk.year = min(max(year + step, years.lowerBound), years.upperBound)
        return true
    }
}

/// One year: its room, which a press anywhere in chooses it, and the pill in the middle of it.
private struct YearCell: View {
    let year: Int
    /// Whether it is the year on show.
    let isShown: Bool
    let isWalked: Bool
    let look: CalendarLook
    let press: () -> Void
    @State private var isHovered = false
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    /// How much of a year's room its pill is wide.
    private static let share: CGFloat = 0.8

    var body: some View {
        let cell = look.style.cellSize ?? 0
        let days = CGFloat(7) / 3
        let ink = look.paint.ink(
            of: DayMarks(isChosen: isShown),
            .init(isEnabled: isEnabled, isToday: year == look.today.year && isEnabled, isHovered: isHovered)
        )
        CalendarRows(days: days, cell: cell) {
            Button(action: press) { Color.clear }
                .buttonStyle(
                    PressStyle { room, state in
                        room
                            .overlay {
                                // In a calendar that is given more width it keeps the width it has at the calendar's
                                // own.
                                MarkInItsRoom(
                                    height: look.style.share,
                                    width: (Self.share, cell * days * Self.share)
                                ) {
                                    MarkFill(ink: ink, state: state, isWalked: isWalked, shape: theme.shapes.full)
                                }
                            }
                            .overlay {
                                PantrixText(
                                    theme.strings.number(year),
                                    style: theme.typography.label,
                                    color: ink.number,
                                    maxLines: 1,
                                    role: .label
                                )
                            }
                            .contentShape(.rect)
                    }
                )
        }
        .onHover { isHovered = $0 }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isShown ? .isSelected : [])
        .pantrixTestTag(look.tag.map { "\($0).Year_\(year)" })
    }
}
