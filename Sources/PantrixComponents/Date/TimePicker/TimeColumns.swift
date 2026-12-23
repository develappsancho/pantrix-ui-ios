import PantrixFoundation
import SwiftUI

/// A column of a time picker: its hours, its minutes, or the two halves of the day of a clock of twelve hours.
enum TimePart: String, CaseIterable {
    case hour
    case minute
    case period

    /// The part's name in its values' tags: `Hour_14`, `Period_pm`.
    var tagPart: String { rawValue.capitalized }
}

/// The minutes of the day a picker takes, from its first's to its last's, both of them taken. Where the last comes
/// before the first they run past midnight, as a night's do. Seconds are not looked at.
struct TimeBounds: Hashable {
    private let first: Int?
    private let last: Int?

    init(first: PantrixTime?, last: PantrixTime?) {
        self.first = first.map { $0.hour * 60 + $0.minute }
        self.last = last.map { $0.hour * 60 + $0.minute }
    }

    /// The hour the picker's day starts at: a night's first, so that its hours stand together.
    var firstHour: Int { if let first, let last, last < first { first / 60 } else { 0 } }

    func takes(hour: Int, minute: Int) -> Bool {
        let at = hour * 60 + minute
        return switch (first, last) {
        case (let first?, let last?): first <= last ? (first...last).contains(at) : at >= first || at <= last
        default: at >= first ?? at && at <= last ?? at
        }
    }
}

/// What a picker's columns offer for the chosen time, and what a press on each of their values makes of it.
///
/// The hours are the day's twenty-four, from the first of a night where the times run past midnight, or by a clock of
/// twelve hours the twelve of a half of the day, counted from nought, the one written 12. The minutes are a step apart
/// from the hour's first, and the chosen one wherever it falls. The halves are 0 for the one before noon and 1 for the
/// one after it.
struct TimeColumns {
    let selected: PantrixTime?
    let is24Hour: Bool
    let bounds: TimeBounds
    /// The time the columns stand at while nothing is chosen, or nil.
    let around: PantrixTime?
    private let hours: [Int]
    private let minutes: [Int]

    init(selected: PantrixTime?, is24Hour: Bool, step: Int, bounds: TimeBounds, around: PantrixTime? = nil) {
        self.selected = selected
        self.is24Hour = is24Hour
        self.bounds = bounds
        self.around = around
        hours = is24Hour ? Self.day(from: bounds.firstHour) : Array(0..<12)
        minutes = Set(stride(from: 0, to: 60, by: step)).union(selected.map { [$0.minute] } ?? []).sorted()
    }

    /// The columns the picker shows, in their order.
    var parts: [TimePart] { is24Hour ? [.hour, .minute] : TimePart.allCases }

    /// The values of a column, from its first row.
    func values(of part: TimePart) -> [Int] {
        switch part {
        case .hour: hours
        case .minute: minutes
        case .period: is24Hour ? [] : [0, 1]
        }
    }

    /// The value of a column that the chosen time is, or nil while none is chosen.
    func chosen(in part: TimePart) -> Int? { selected.map { value(of: part, in: $0, minute: $0.minute) } }

    /// The value a column stands at while nothing is chosen, or nil: there is none for a time in an hour the picker
    /// takes no minute of.
    func around(in part: TimePart) -> Int? {
        guard let around, minutes.contains(where: { bounds.takes(hour: around.hour, minute: $0) }) else { return nil }
        return value(of: part, in: around, minute: minutes.last { $0 <= around.minute } ?? 0)
    }

    /// The row a column stands at as it is shown, counted from the one that has its first value in the middle: the
    /// chosen value's, or the one of the time it stands around. With neither, the first value that can be chosen is in
    /// the top row, or as near it as the column's end lets it.
    func firstRow(of part: TimePart) -> Int {
        let values = values(of: part)
        if let place = (chosen(in: part) ?? around(in: part)).flatMap(values.firstIndex) { return place }
        return min((values.firstIndex { takes($0, in: part) } ?? 0) + 2, values.count - 1)
    }

    private func value(of part: TimePart, in time: PantrixTime, minute: Int) -> Int {
        switch part {
        case .hour: is24Hour ? time.hour : time.hour % 12
        case .minute: minute
        case .period: time.hour / 12
        }
    }

    /// The time a press on a value of a column chooses, or nil where the picker takes none for it.
    ///
    /// The other columns keep what they show where the picker takes it. An hour with a minute it does not take is at
    /// its first minute it takes; a half of the day with an hour it does not take is at its first hour it takes. With
    /// nothing chosen an hour is at its first minute and a minute at the first hour it takes.
    func pressed(_ value: Int, in part: TimePart) -> PantrixTime? {
        switch part {
        case .hour: hoursOfDay(value).lazy.compactMap { at($0, selected?.minute) }.first
        case .minute: minuteChosen(value)
        case .period: halfChosen(value)
        }
    }

    func takes(_ value: Int, in part: TimePart) -> Bool { pressed(value, in: part) != nil }

    /// The hours of the day a press on an hour can be: by a clock of twelve hours, in the half on show.
    private func hoursOfDay(_ value: Int) -> [Int] {
        is24Hour ? [value] : selected.map { [value + $0.hour / 12 * 12] } ?? [value, value + 12]
    }

    private func minuteChosen(_ value: Int) -> PantrixTime? {
        if let selected {
            guard bounds.takes(hour: selected.hour, minute: value) else { return nil }
            return PantrixTime(hour: selected.hour, minute: value, second: selected.second)
        }
        return Self.day(from: bounds.firstHour).first { bounds.takes(hour: $0, minute: value) }
            .map { PantrixTime(hour: $0, minute: value) }
    }

    private func halfChosen(_ value: Int) -> PantrixTime? {
        at((selected?.hour ?? 0) % 12 + value * 12, selected?.minute)
            ?? hours.lazy.compactMap { at($0 % 12 + value * 12, nil) }.first
    }

    /// The time at an hour and a minute where the picker takes it, or at the hour's first minute it takes.
    private func at(_ hour: Int, _ minute: Int?) -> PantrixTime? {
        let kept = minute.flatMap { bounds.takes(hour: hour, minute: $0) ? $0 : nil }
        guard let chosen = kept ?? minutes.first(where: { bounds.takes(hour: hour, minute: $0) }) else { return nil }
        return PantrixTime(hour: hour, minute: chosen, second: selected?.second ?? 0)
    }

    /// The value of a column that a key walks to, or nil for a key that does not walk one: the values below and above
    /// with the arrows, the first and the last with Home and End, and six hours, fifteen minutes or a half of the day
    /// on with Page Down and Page Up. A walk passes over the values the picker takes no time for.
    func walked(_ key: KeyEquivalent, from start: Int?, in part: TimePart) -> Int? {
        guard [.downArrow, .upArrow, .home, .end, .pageDown, .pageUp].contains(key) else { return nil }
        let column = values(of: part)
        let open = column.filter { takes($0, in: part) }
        guard let first = open.first, let last = open.last else { return nil }
        guard let start = start ?? chosen(in: part) else { return first }
        // An hour is walked by its row: a night's hours are not in the order of their numbers.
        func place(_ value: Int) -> Int { part == .hour ? column.firstIndex(of: value) ?? 0 : value }
        let (at, page) = (place(start), part == .hour ? 6 : part == .minute ? 15 : 1)
        return switch key {
        case .downArrow: open.first { place($0) > at } ?? last
        case .upArrow: open.last { place($0) < at } ?? first
        case .home: first
        case .end: last
        case .pageDown: open.first { place($0) >= at + page } ?? last
        default: open.last { place($0) <= at - page } ?? first
        }
    }

    /// The value of a column that digits name as the column writes its values, where the picker takes a time for it.
    /// The halves of the day are not typed.
    func typed(_ digits: String, in part: TimePart) -> Int? {
        guard part != .period, let number = Int(digits) else { return nil }
        let isOne = part == .hour && !is24Hour ? (1...12).contains(number) : values(of: part).contains(number)
        let value = part == .hour && !is24Hour ? number % 12 : number
        return isOne && takes(value, in: part) ? value : nil
    }

    /// The day's hours from one of them on, past midnight to the one before it.
    private static func day(from first: Int) -> [Int] { (0..<24).map { (first + $0) % 24 } }
}

extension PantrixStrings {
    /// How a value is written in its column: `09`, `9` by a clock of twelve hours, `05`, `PM`.
    func written(_ value: Int, in part: TimePart, is24Hour: Bool) -> String {
        switch part {
        case .hour: is24Hour ? inTwoDigits(value) : number(value == 0 ? 12 : value)
        case .minute: inTwoDigits(value)
        case .period: value == 0 ? self.am : self.pm
        }
    }

    /// How a screen reader is told a value: the number as it is said, or the half.
    func said(_ value: Int, in part: TimePart, is24Hour: Bool) -> String {
        switch part {
        case .hour: number(is24Hour || value > 0 ? value : 12)
        case .minute: number(value)
        case .period: value == 0 ? self.am : self.pm
        }
    }

    /// What a column is called.
    func name(of part: TimePart) -> String {
        switch part {
        case .hour: self.hour
        case .minute: self.minute
        case .period: self.period
        }
    }

    /// A number under a hundred in two of the language's digits.
    func inTwoDigits(_ value: Int) -> String { (value < 10 ? number(0) : "") + number(value) }
}
