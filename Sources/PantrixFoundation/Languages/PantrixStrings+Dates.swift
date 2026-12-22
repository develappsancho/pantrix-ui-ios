import Foundation

extension PantrixStrings {
    private func filled(_ template: String, _ values: KeyValuePairs<String, String>) -> String {
        values.reduce(template) { $0.replacing("{\($1.key)}", with: $1.value) }
    }

    /// A month's short name.
    ///
    /// - Parameter month: The month, 1 for January.
    public func month(_ month: Int) -> String { self.monthNames[min(max(month - 1, 0), 11)] }

    /// A month's full name.
    ///
    /// - Parameter month: The month, 1 for January.
    public func longMonth(_ month: Int) -> String { self.longMonthNames[min(max(month - 1, 0), 11)] }

    /// A day of the week by its full name.
    ///
    /// - Parameter dayOfWeek: The day, 1 for Monday to 7 for Sunday.
    public func weekday(_ dayOfWeek: Int) -> String { self.weekdayNames[Self.place(ofDay: dayOfWeek)] }

    /// A day of the week by the short name a calendar writes over its columns.
    ///
    /// - Parameter dayOfWeek: The day, 1 for Monday to 7 for Sunday.
    public func shortWeekday(_ dayOfWeek: Int) -> String { self.shortWeekdayNames[Self.place(ofDay: dayOfWeek)] }

    private static func place(ofDay day: Int) -> Int { (((day - 1) % 7) + 7) % 7 }

    /// A day of a year without its year: `Oct 13`, and `13 Eki` in Turkish.
    ///
    /// - Parameters:
    ///   - day: The day of the month.
    ///   - month: The month, 1 for January.
    public func dayMonth(day: Int, month: Int) -> String {
        filled(self.dayMonthTemplate, ["day": number(day), "month": self.month(month)])
    }

    /// A month of a year: `Oct 2026`.
    ///
    /// - Parameters:
    ///   - month: The month, 1 for January.
    ///   - year: The year.
    public func monthYear(month: Int, year: Int) -> String {
        filled(self.monthYearTemplate, ["month": self.month(month), "year": number(year)])
    }

    /// A day: `Oct 13, 2026`, and `13 Eki 2026` in Turkish.
    ///
    /// - Parameters:
    ///   - day: The day of the month.
    ///   - month: The month, 1 for January.
    ///   - year: The year.
    public func date(day: Int, month: Int, year: Int) -> String {
        filled(self.dateTemplate, ["day": number(day), "month": self.month(month), "year": number(year)])
    }

    /// A month of a year by its full name: a calendar's title.
    ///
    /// - Parameters:
    ///   - month: The month, 1 for January.
    ///   - year: The year.
    public func longMonthYear(month: Int, year: Int) -> String {
        filled(self.longMonthYearTemplate, ["month": longMonth(month), "year": number(year)])
    }

    /// A day said in full, with its day of the week: what a screen reader hears a calendar's day as.
    ///
    /// - Parameters:
    ///   - day: The day of the month.
    ///   - month: The month, 1 for January.
    ///   - year: The year.
    public func longDate(day: Int, month: Int, year: Int) -> String {
        let weekday = weekday(PantrixDate(year: year, month: month, day: day).dayOfWeek)
        return filled(
            self.longDateTemplate,
            ["weekday": weekday, "day": number(day), "month": longMonth(month), "year": number(year)]
        )
    }

    /// A day with its month's full name and no day of the week: a date a title shows.
    ///
    /// - Parameters:
    ///   - day: The day of the month.
    ///   - month: The month, 1 for January.
    ///   - year: The year.
    public func fullDate(day: Int, month: Int, year: Int) -> String {
        filled(self.fullDateTemplate, ["day": number(day), "month": longMonth(month), "year": number(year)])
    }

    /// A time by a clock of twenty-four hours: `14:05`.
    ///
    /// - Parameters:
    ///   - hour: The hour, 0 to 23.
    ///   - minute: The minute.
    ///   - second: The second, or nil to leave it out.
    public func clock(hour: Int, minute: Int, second: Int? = nil) -> String {
        [hour, minute, second].compactMap { $0 }.map(twoDigits).joined(separator: ":")
    }

    /// A time by the clock the reader has: `14:05`, or `2:05 PM` by one of twelve hours.
    ///
    /// - Parameters:
    ///   - hour: The hour, 0 to 23.
    ///   - minute: The minute.
    ///   - second: The second, or nil to leave it out.
    ///   - is24Hour: Whether the clock has twenty-four hours.
    public func time(hour: Int, minute: Int, second: Int? = nil, is24Hour: Bool) -> String {
        if is24Hour { return clock(hour: hour, minute: minute, second: second) }
        let ofDay = ((hour % 24) + 24) % 24
        let ofHalf = ofDay % 12 == 0 ? 12 : ofDay % 12
        let rest = [minute, second].compactMap { $0 }.map { ":" + twoDigits($0) }.joined()
        return filled(
            self.twelveHourTemplate,
            ["time": number(ofHalf) + rest, "period": ofDay < 12 ? self.am : self.pm]
        )
    }

    private func twoDigits(_ value: Int) -> String {
        let written = number(value)
        return written.count < 2 ? number(0) + written : written
    }
}
