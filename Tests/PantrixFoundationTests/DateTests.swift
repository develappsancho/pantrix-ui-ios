import Foundation
import Testing

@testable import PantrixFoundation

struct DateTests {
    private func day(_ year: Int, _ month: Int, _ day: Int) -> PantrixDate {
        PantrixDate(year: year, month: month, day: day)
    }

    @Test func `a month has its own number of days`() {
        let days = (1...12).map { PantrixDate.daysInMonth(year: 2026, month: $0) }
        #expect(days == [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31])
        #expect(PantrixDate.daysInMonth(year: 2028, month: 2) == 29)
        #expect([2024, 2000, -4].allSatisfy(PantrixDate.isLeapYear))
        #expect(![1900, 2026].contains(where: PantrixDate.isLeapYear))
    }

    @Test func `a day falls on its day of the week`() {
        #expect(day(1970, 1, 1).dayOfWeek == 4)
        #expect(day(1969, 12, 31).dayOfWeek == 3)
        #expect(day(2026, 10, 18).dayOfWeek == 7)
        #expect(day(2000, 1, 1).dayOfWeek == 6)
        #expect(day(1, 1, 1).dayOfWeek == 1)
        #expect((0..<7).map { day(2026, 10, 12).adding(days: $0).dayOfWeek } == [1, 2, 3, 4, 5, 6, 7])
    }

    @Test func `a day is counted from 1970 and back`() {
        #expect(day(1970, 1, 1).epochDays == 0)
        #expect(day(1969, 12, 31).epochDays == -1)
        #expect(day(2000, 3, 1).epochDays == 11_017)
        #expect(day(2026, 10, 17).epochDays == 20_743)
        #expect(day(2400, 1, 1).epochDays - day(2000, 1, 1).epochDays == 146_097)
        var before = PantrixDate(epochDays: -800_000)
        for days in stride(from: -799_999, through: 800_000, by: 997) {
            let date = PantrixDate(epochDays: days)
            #expect(date.epochDays == days)
            #expect(date > before)
            before = date
        }
    }

    @Test func `days on cross months and years`() {
        #expect(day(2026, 10, 31).adding(days: 1) == day(2026, 11, 1))
        #expect(day(2026, 12, 31).adding(days: 1) == day(2027, 1, 1))
        #expect(day(2024, 3, 1).adding(days: -1) == day(2024, 2, 29))
        #expect(day(2026, 10, 17).adding(days: 365) == day(2027, 10, 17))
    }

    @Test func `a month on lands on the same day or on the month's last`() {
        #expect(day(2026, 10, 17).adding(months: 1) == day(2026, 11, 17))
        #expect(day(2026, 1, 31).adding(months: 1) == day(2026, 2, 28))
        #expect(day(2024, 1, 31).adding(months: 1) == day(2024, 2, 29))
        #expect(day(2026, 3, 31).adding(months: -1) == day(2026, 2, 28))
        #expect(day(2026, 10, 17).adding(months: -13) == day(2025, 9, 17))
        #expect(day(0, 1, 1).adding(months: -1) == day(-1, 12, 1))
        #expect(day(2024, 2, 29).adding(years: 1) == day(2025, 2, 28))
        #expect(day(2024, 2, 29).adding(years: 4) == day(2028, 2, 29))
        #expect(day(2026, 10, 17).adding(years: -10) == day(2016, 10, 17))
    }

    @Test func `days are in the calendar's order`() {
        let ordered = [day(-5, 6, 1), day(2026, 9, 30), day(2026, 10, 2), day(2026, 10, 17), day(2027, 1, 1)]
        #expect([ordered[3], ordered[0], ordered[1], ordered[4], ordered[2]].sorted() == ordered)
    }

    @Test func `a day is written and read as ISO 8601 writes it`() {
        let written = [
            "2026-10-17": day(2026, 10, 17), "0099-01-05": day(99, 1, 5), "-0001-03-04": day(-1, 3, 4),
            "0000-01-01": day(0, 1, 1), "12026-12-31": day(12_026, 12, 31)
        ]
        for (text, date) in written {
            #expect(date.description == text)
            #expect(PantrixDate.parse(text) == date)
        }
    }

    @Test(
        arguments: [
            "2026-1-7", "17.10.2026", "2026-10-17T10:00", " 2026-10-17", "26-10-17", "", "2026-02-30", "2026-13-01",
            "99999999999999999999-01-01", "٢٠٢٦-١٠-١٧"
        ]
    )
    func `what is no day is not read as one`(_ text: String) { #expect(PantrixDate.parse(text) == nil) }

    @Test func `a moment is the day its clock shows`() {
        let evening = moment("2026-10-16T22:30:00Z")
        #expect(PantrixDate(evening, offset: 0) == day(2026, 10, 16))
        #expect(PantrixDate(evening, offset: 3 * hour) == day(2026, 10, 17))
        #expect(PantrixDate(evening, offset: 1.5 * hour - 60) == day(2026, 10, 16))
        #expect(PantrixDate(evening, offset: 1.5 * hour) == day(2026, 10, 17))
        #expect(PantrixDate(moment("2026-10-17T03:00:00Z"), offset: -4 * hour) == day(2026, 10, 16))
        #expect(PantrixDate(moment("1969-12-31T23:59:59Z"), offset: 0) == day(1969, 12, 31))
    }

    @Test func `a stretch of days holds its ends and what is between`() {
        let stay = PantrixDateRange(start: day(2026, 10, 17), end: day(2026, 10, 21))
        #expect([17, 19, 21].allSatisfy { stay.contains(day(2026, 10, $0)) })
        #expect(![16, 22].contains { stay.contains(day(2026, 10, $0)) })
        #expect(stay.description == "2026-10-17/2026-10-21")
        #expect(PantrixDateRange(start: stay.start, end: stay.start).contains(stay.start))
    }

    @Test func `a time is written and read as ISO 8601 writes it`() {
        let written = [
            "14:05": PantrixTime(hour: 14, minute: 5), "09:05:07": PantrixTime(hour: 9, minute: 5, second: 7),
            "00:00": PantrixTime(hour: 0, minute: 0), "23:59:59": PantrixTime(hour: 23, minute: 59, second: 59)
        ]
        for (text, time) in written {
            #expect(time.description == text)
            #expect(PantrixTime.parse(text) == time)
        }
        #expect(PantrixTime.parse("14:05:00") == PantrixTime(hour: 14, minute: 5))
        for text in ["14:5", "2:05 PM", "14.05", "1405", "14:05:", "24:00", "14:60", ""] {
            #expect(PantrixTime.parse(text) == nil, "\(text)")
        }
    }

    @Test func `times are ordered by their seconds from midnight`() {
        for seconds in [0, 1, 59, 60, 3_599, 3_600, 50_730, 86_399] {
            #expect(PantrixTime(secondOfDay: seconds).secondOfDay == seconds)
        }
        #expect(PantrixTime(secondOfDay: 50_730) == PantrixTime(hour: 14, minute: 5, second: 30))
        #expect(PantrixTime(hour: 9, minute: 59, second: 59) < PantrixTime(hour: 10, minute: 0))
    }

    @Test func `a moment is the time a clock shows at it`() {
        let noon = moment("2026-10-17T11:25:30Z")
        #expect(PantrixTime(noon, offset: 0).description == "11:25:30")
        #expect(PantrixTime(noon, offset: 3 * hour).description == "14:25:30")
        #expect(PantrixTime(noon, offset: -10 * hour).description == "01:25:30")
        #expect(PantrixTime(moment("1969-12-31T23:59:59Z"), offset: 0).description == "23:59:59")
    }

    @Test func `a day at a time is the moment a clock shows them`() {
        let date = day(2026, 10, 17)
        #expect(date.at(.init(hour: 14, minute: 25, second: 30)) { _ in 3 * hour } == moment("2026-10-17T11:25:30Z"))
        #expect(date.at(.init(hour: 23, minute: 59)) { _ in -10 * hour } == moment("2026-10-18T09:59:00Z"))
        let own = date.at(.init(hour: 8, minute: 45))
        #expect(PantrixDate(own) == date)
        #expect(PantrixTime(own) == PantrixTime(hour: 8, minute: 45))
    }

    @Test func `a time a clock skips or shows twice is one moment`() {
        // Central European: an hour ahead in winter and two in summer, as in 2026.
        let forward = moment("2026-03-29T01:00:00Z")
        let back = moment("2026-10-25T01:00:00Z")
        let offset: PantrixUTCOffset = { $0 >= forward && $0 < back ? 2 * hour : hour }
        func at(_ date: PantrixDate, _ hours: Int, _ minutes: Int) -> Date {
            date.at(.init(hour: hours, minute: minutes), offsetAt: offset)
        }
        let spring = day(2026, 3, 29)
        let autumn = day(2026, 10, 25)
        #expect(at(spring, 1, 59) == moment("2026-03-29T00:59:00Z"))
        #expect(at(spring, 2, 30) == moment("2026-03-29T01:30:00Z"), "skipped")
        #expect(at(spring, 3, 0) == moment("2026-03-29T01:00:00Z"))
        #expect(at(autumn, 2, 30) == moment("2026-10-25T00:30:00Z"), "the first of the two")
        #expect(at(autumn, 3, 0) == moment("2026-10-25T02:00:00Z"))
        #expect(at(day(2026, 7, 1), 8, 15) == moment("2026-07-01T06:15:00Z"))
        #expect(at(day(2026, 1, 10), 23, 50) == moment("2026-01-10T22:50:00Z"))
    }

    @Test func `the wait for tomorrow is until the clock's midnight`() {
        func wait(_ text: String, _ offset: TimeInterval) -> TimeInterval {
            let now = moment(text)
            return PantrixClock(now: { now }, utcOffset: { _ in offset }).untilTomorrow()
        }
        #expect(wait("2026-10-17T20:59:59Z", 3 * hour) == 1)
        #expect(wait("2026-10-17T20:59:59Z", 0) == 3 * hour + 1)
        #expect(wait("2026-10-17T21:00:00Z", 3 * hour) == 24 * hour)
        #expect(wait("2026-10-17T20:59:59.600Z", 3 * hour) == 1, "never less than a second")
        #expect(wait("1969-12-31T23:00:00Z", 0) == hour)
    }

    @Test func `a clock shows the day and the time of its offset`() {
        let now = moment("2026-10-23T21:30:15Z")
        let istanbul = PantrixClock(now: { now }, utcOffset: { _ in 3 * hour })
        #expect(istanbul.today() == day(2026, 10, 24))
        #expect(istanbul.time().description == "00:30:15")
        let newYork = PantrixClock(now: { now }, utcOffset: { _ in -4 * hour })
        #expect(newYork.today() == day(2026, 10, 23))
        #expect(newYork.time().description == "17:30:15")
    }
}
