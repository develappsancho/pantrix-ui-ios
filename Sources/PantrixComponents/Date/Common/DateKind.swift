import PantrixFoundation
import SwiftUI

/// A date field's kind: eight digits with the format's marks between the parts, and the calendar that opens from the
/// button at the box's end.
struct DateKind: PickerKind {
    /// The order of the parts and the mark between them, or nil for the language's.
    var format: PantrixDateFieldFormat?
    var calendar: CalendarOptions
    var presentation: PantrixDatePickerPresentation
    private var today = PantrixDate(epochDays: 0)

    let closesOnChoice = true
    let buttonPart = "Calendar"
    let buttonIcon = PantrixVector.calendar

    /// What the caller of a date field says of its calendar.
    init(
        minDate: PantrixDate?,
        maxDate: PantrixDate?,
        isDateEnabled: ((PantrixDate) -> Bool)?,
        firstDayOfWeek: Int?,
        today: PantrixDate?,
        format: PantrixDateFieldFormat?,
        presentation: PantrixDatePickerPresentation,
        style: PantrixDatePickerStyle?,
        colors: PantrixDatePickerColors?,
        tagKey: String?
    ) {
        self.format = format
        self.presentation = presentation
        calendar = CalendarOptions(
            bounds: DayBounds(first: minDate, last: maxDate, isEnabled: isDateEnabled),
            firstDayOfWeek: firstDayOfWeek,
            today: today,
            style: style,
            colors: colors,
            tagKey: tagKey
        )
        calendar.takesKeysAtOnce = true
    }

    func resolved(_ locale: PantrixLocale, _ clock: PantrixClock) -> DateKind {
        var kind = self
        kind.format = format ?? .of(locale)
        kind.today = calendar.today ?? clock.today()
        return kind
    }

    private var written: PantrixDateFieldFormat { format ?? .iso }

    func read(_ digits: String, isAfterNoon: Bool, beside value: PantrixDate?) -> Typed<PantrixDate> {
        written.read(digits)
    }

    func digits(of value: PantrixDate) -> String { written.digits(of: value) }

    func isAfterNoon(_ value: PantrixDate) -> Bool? { nil }

    func takes(_ value: PantrixDate) -> Bool { calendar.bounds.takes(value) }

    func problem(_ typed: Typed<PantrixDate>, isEngaged: Bool, in strings: PantrixStrings) -> String? {
        switch typed {
        case .nothing: nil
        case .part: isEngaged ? nil : strings.dateFormat(written.pattern(in: strings))
        case .noSuch: strings.noSuchDay
        case .whole(let day):
            calendar.bounds.reaches(day)
                ? (takes(day) ? nil : strings.dayNotAllowed) : outside(calendar.bounds, strings)
        }
    }

    private func outside(_ bounds: DayBounds, _ strings: PantrixStrings) -> String? {
        func words(_ day: PantrixDate) -> String { strings.date(day: day.day, month: day.month, year: day.year) }
        return switch (bounds.first, bounds.last) {
        case (let first?, let last?): strings.dateBetween(words(first), words(last))
        case (let first?, nil): strings.dateFrom(words(first))
        case (nil, let last?): strings.dateUntil(words(last))
        case (nil, nil): nil
        }
    }

    func rules(_ typing: PickerTyping, _ strings: PantrixStrings) -> FieldRules {
        let (format, today, language) = (written, today, Array(strings.digits))
        return FieldRules(
            maxLength: PantrixDateFieldFormat.digitCount,
            input: { PantrixComponents.digits(of: $0) },
            output: { format.shown($0, in: language) },
            written: { format.day(writtenAs: $0, today: today).map(format.digits) }
        )
    }

    func pattern(in strings: PantrixStrings) -> String { written.pattern(in: strings) }

    func partsSaid(in strings: PantrixStrings) -> String { written.partsSaid(in: strings) }

    func buttonName(in strings: PantrixStrings) -> String { strings.openCalendar }

    func picker(
        value: PantrixDate?,
        fills: Bool,
        tagKey: String?,
        choose: @escaping (PantrixDate) -> Void
    ) -> CalendarView {
        var options = calendar
        options.fills = fills
        return CalendarView(choosing: .day(value, choose: choose), options: options)
    }

    func beside(isAfterNoon: Bool, isReadOnly: Bool, tag: String?, turn: @escaping () -> Void) -> EmptyView {
        EmptyView()
    }
}
