import Foundation
import PantrixFoundation
import SwiftUI
import Testing

@testable import PantrixComponents

private func day(_ year: Int, _ month: Int, _ day: Int) -> PantrixDate {
    PantrixDate(year: year, month: month, day: day)
}

private func time(_ hour: Int, _ minute: Int, _ second: Int = 0) -> PantrixTime {
    PantrixTime(hour: hour, minute: minute, second: second)
}

/// What a calendar works out before it draws anything. What is expected is the Compose Multiplatform library's own
/// tests'.
struct CalendarMonthTests {
    private let october = CalendarMonth(of: day(2026, 10, 17))
    private let open = DayBounds(first: nil, last: nil, isEnabled: nil)

    @Test func `a month's days fall in six weeks from the day a week starts on`() {
        #expect(october.count == 2026 * 12 + 9 && october.firstDay == day(2026, 10, 1))
        #expect((CalendarMonth(of: day(0, 1, 1)) + -1).firstDay == day(-1, 12, 1))
        #expect((CalendarMonth(of: day(2026, 12, 5)) + 1).firstDay == day(2027, 1, 1))
        let fromMonday = october.places(from: 1)
        #expect(fromMonday.count == 42 && fromMonday.prefix(3).allSatisfy { $0 == nil })
        #expect(fromMonday[3] == day(2026, 10, 1) && fromMonday[33] == day(2026, 10, 31))
        #expect(fromMonday.dropFirst(34).allSatisfy { $0 == nil })
        for (first, place) in [(7, 4), (6, 5), (4, 0)] {
            #expect(october.places(from: first).firstIndex(of: day(2026, 10, 1)) == place)
        }
        // A long month that starts on the week's last day takes all six weeks.
        #expect(CalendarMonth(of: day(2026, 8, 1)).places(from: 7)[36] == day(2026, 8, 31))
        #expect(CalendarMonth(of: day(2024, 2, 1)).places(from: 1).compactMap(\.self).count == 29)
    }

    @Test func `a calendar reaches the days between its ends and takes the ones it is let`() {
        let weekdays = DayBounds(first: day(2026, 10, 5), last: day(2026, 10, 20)) { $0.dayOfWeek <= 5 }
        #expect(!weekdays.reaches(day(2026, 10, 4)) && weekdays.reaches(day(2026, 10, 5)))
        #expect(weekdays.reaches(day(2026, 10, 20)) && !weekdays.reaches(day(2026, 10, 21)))
        #expect(weekdays.reaches(day(2026, 10, 10)) && !weekdays.takes(day(2026, 10, 10)))
        #expect(weekdays.takes(day(2026, 10, 9)) && open.takes(day(-5000, 1, 1)))
        #expect(weekdays.nearest(to: day(2026, 9, 1)) == day(2026, 10, 5))
        #expect(weekdays.nearest(to: day(2027, 1, 1)) == day(2026, 10, 20))
        #expect(weekdays.nearest(to: day(2026, 10, 12)) == day(2026, 10, 12))
        #expect(open.nearest(to: day(2026, 9, 1)) == day(2026, 9, 1))
        let year = DayBounds(first: day(2026, 3, 15), last: day(2026, 11, 2), isEnabled: nil)
        #expect(year.nearest(to: CalendarMonth(of: day(2025, 1, 1))) == CalendarMonth(of: day(2026, 3, 1)))
        #expect(year.nearest(to: CalendarMonth(of: day(2027, 1, 1))) == CalendarMonth(of: day(2026, 11, 1)))
        #expect(year.nearest(to: october) == october)
    }

    @Test func `a key walks to its day`() {
        let saturday = day(2026, 10, 17)
        func walk(_ key: KeyEquivalent, shift: Bool = false, rtl: Bool = false, first: Int = 1) -> PantrixDate? {
            dayTarget(key, isShifted: shift, from: saturday, isRightToLeft: rtl, firstDayOfWeek: first)
        }
        #expect(walk(.rightArrow) == day(2026, 10, 18) && walk(.leftArrow) == day(2026, 10, 16))
        #expect(walk(.rightArrow, rtl: true) == day(2026, 10, 16) && walk(.leftArrow, rtl: true) == day(2026, 10, 18))
        #expect(walk(.downArrow) == day(2026, 10, 24) && walk(.upArrow) == day(2026, 10, 10))
        #expect(walk(.pageDown) == day(2026, 11, 17) && walk(.pageUp) == day(2026, 9, 17))
        #expect(walk(.pageDown, shift: true) == day(2027, 10, 17) && walk(.pageUp, shift: true) == day(2025, 10, 17))
        #expect(walk(.home) == day(2026, 10, 12) && walk(.end) == day(2026, 10, 18))
        #expect(walk(.home, first: 7) == day(2026, 10, 11) && walk(.end, first: 7) == saturday)
        #expect(walk(.home, first: 6) == saturday && walk(.end, first: 6) == day(2026, 10, 23))
        #expect(walk("a") == nil && walk(.return) == nil)
    }

    @Test func `the keys start on the day they were last on, the chosen one, today or the first`() {
        #expect(october.stop(in: open, wanted: [day(2026, 10, 9), day(2026, 10, 3)]) == day(2026, 10, 9))
        #expect(october.stop(in: open, wanted: [nil, day(2026, 10, 3), day(2026, 10, 17)]) == day(2026, 10, 3))
        #expect(october.stop(in: open, wanted: [day(2026, 9, 9), nil, day(2026, 10, 17)]) == day(2026, 10, 17))
        #expect(october.stop(in: open, wanted: [day(2026, 11, 1)]) == day(2026, 10, 1))
        let late = DayBounds(first: day(2026, 10, 10), last: nil) { $0.dayOfWeek <= 5 }
        #expect(october.stop(in: late, wanted: [day(2026, 10, 3)]) == day(2026, 10, 12))
        #expect(october.stop(in: late, wanted: [day(2026, 10, 10)]) == day(2026, 10, 10))
        let weekend = DayBounds(first: day(2026, 10, 3), last: day(2026, 10, 4)) { _ in false }
        #expect(october.stop(in: weekend, wanted: []) == day(2026, 10, 3))
        #expect((october + 1).stop(in: weekend, wanted: []) == nil)
    }

    @Test func `the years are the calendar's or a century either side of today`() {
        let today = day(2026, 10, 17)
        #expect(open.years(around: today, shown: 2026) == 1926...2126)
        #expect(open.years(around: today, shown: 1850) == 1850...2126)
        let decade = DayBounds(first: day(2020, 5, 1), last: day(2030, 1, 1), isEnabled: nil)
        #expect(decade.years(around: today, shown: 2026) == 2020...2030)
        let past = DayBounds(first: nil, last: today, isEnabled: nil)
        #expect(past.years(around: today, shown: 2026) == 1926...2026)
    }

    @Test func `two presses choose a stretch, and one before the first starts it again`() {
        let twelfth = day(2026, 10, 12)
        #expect(StretchPress(on: twelfth, first: nil) == .first(twelfth))
        #expect(StretchPress(on: day(2026, 10, 5), first: twelfth) == .first(day(2026, 10, 5)))
        let stay = PantrixDateRange(start: twelfth, end: day(2026, 10, 23))
        #expect(StretchPress(on: day(2026, 10, 23), first: twelfth) == .chosen(stay))
        #expect(StretchPress(on: twelfth, first: twelfth) == .chosen(PantrixDateRange(start: twelfth, end: twelfth)))
    }

    @Test func `a stretch is banded and said day by day`() {
        let range = PantrixDateRange(start: day(2026, 10, 30), end: day(2026, 11, 3))
        let stay = ChosenDays(.stretch(range) { _ in }, first: nil, pointed: nil)
        func marks(_ month: Int, _ of: Int, _ column: Int) -> DayMarks {
            stay.marks(of: day(2026, month, of), column: column)
        }
        #expect(
            marks(10, 30, 4) == DayMarks(isChosen: true, isBanded: true, runsAfter: true, places: [.start])
        )
        // The band stops at a month's last day and at a row's.
        #expect(marks(10, 31, 5) == DayMarks(isBanded: true, runsBefore: true, places: [.within]))
        #expect(marks(11, 1, 6) == DayMarks(isBanded: true, places: [.within]))
        #expect(marks(11, 2, 0) == DayMarks(isBanded: true, runsAfter: true, places: [.within]))
        #expect(marks(11, 3, 1) == DayMarks(isChosen: true, isBanded: true, runsBefore: true, places: [.end]))
        #expect(marks(11, 4, 2) == DayMarks())
        let one = PantrixDateRange(start: day(2026, 10, 12), end: day(2026, 10, 12))
        #expect(
            ChosenDays(.stretch(one) { _ in }, first: nil, pointed: nil).marks(of: one.start, column: 0)
                == DayMarks(isChosen: true, places: [.start, .end])
        )
    }

    @Test func `a stretch being chosen is banded lightly to the day under a pointer`() {
        let chosen = PantrixDateRange(start: day(2026, 9, 1), end: day(2026, 9, 3))
        let first = day(2026, 10, 12)
        let choosing = ChosenDays(.stretch(chosen) { _ in }, first: first, pointed: day(2026, 10, 14))
        #expect(
            choosing.marks(of: first, column: 0)
                == DayMarks(isChosen: true, isBanded: true, runsAfter: true, isPreview: true, places: [.start])
        )
        #expect(
            choosing.marks(of: day(2026, 10, 14), column: 2)
                == DayMarks(isBanded: true, runsBefore: true, isPreview: true)
        )
        // The stretch that is chosen is not drawn meanwhile, and there is no band to a day before the first.
        #expect(choosing.marks(of: day(2026, 9, 2), column: 2) == DayMarks())
        let before = ChosenDays(.stretch(nil) { _ in }, first: first, pointed: day(2026, 10, 10))
        #expect(!before.marks(of: day(2026, 10, 11), column: 6).isBanded)
        #expect(
            ChosenDays(.day(first) { _ in }, first: nil, pointed: nil).marks(of: first, column: 0)
                == DayMarks(isChosen: true)
        )
    }

    @Test func `a day is drawn by what it is`() {
        let theme = PantrixColors.light
        let paint = DatePickerPaint(nil, in: theme)
        typealias State = DatePickerPaint.State
        let today = paint.ink(of: DayMarks(), State(isToday: true))
        #expect(today.ring == theme.primary.color && today.number == theme.primary.color && today.fill == .clear)
        let chosen = paint.ink(of: DayMarks(isChosen: true), State(isToday: true, isHovered: true))
        #expect(chosen.fill == theme.primary.color && chosen.number == theme.primary.onColor && chosen.ring == .clear)
        #expect(paint.ink(of: DayMarks(), State(isHovered: true)).fill == paint.hover)
        #expect(paint.ink(of: DayMarks(), State(isChoosable: false, isHovered: true)).fill == .clear)
        #expect(paint.ink(of: DayMarks(), State(isChoosable: false)).number == theme.textDisabled)
        let within = paint.ink(of: DayMarks(isBanded: true), State())
        #expect(within.band == theme.primary.container && within.number == theme.primary.onContainer)
        let off = paint.ink(of: DayMarks(isChosen: true), State(isEnabled: false, isChoosable: false))
        #expect(off.fill == theme.disabledContainer && off.number == theme.textDisabled)
        // A fill that is a role's brings what the theme writes on it.
        let own = DatePickerPaint(PantrixDatePickerColors(selectedContainer: theme.danger.color), in: theme)
        #expect(own.selectedContent == theme.danger.onColor)
    }
}

/// How a date field's format is chosen, and how its digits make a day and a day its digits.
struct DateDigitsTests {
    private let today = day(2026, 10, 20)

    @Test func `a language and its region give the order and the mark`() {
        let formats: [(String, PantrixDateFieldFormat)] = [
            ("tr", .dayMonthYearDots), ("tr-TR", .dayMonthYearDots), ("de-DE", .dayMonthYearDots),
            ("en", .monthDayYearSlashes), ("en-US", .monthDayYearSlashes), ("en-us", .monthDayYearSlashes),
            ("en-Latn-US", .monthDayYearSlashes), ("en-GB", .dayMonthYearSlashes), ("en_IN", .dayMonthYearSlashes),
            ("en-001", .dayMonthYearSlashes), ("en-CA", .iso), ("ar", .dayMonthYearSlashes),
            ("nl", .init(order: .dayMonthYear, separator: "-")), ("ja", .init(order: .yearMonthDay, separator: "/")),
            ("ko", .init(order: .yearMonthDay, separator: ".")), ("sv", .iso), ("xx", .iso)
        ]
        for (tag, format) in formats {
            #expect(PantrixDateFieldFormat.of(PantrixLocale(tag)) == format, "\(tag)")
        }
    }

    @Test func `a day is its digits in each order, and they read back as the day`() {
        let march = day(2026, 3, 7)
        for (format, digits) in [
            (PantrixDateFieldFormat.dayMonthYearDots, "07032026"), (.monthDayYearSlashes, "03072026"),
            (.iso, "20260307")
        ] {
            #expect(format.digits(of: march) == digits && format.read(digits) == .whole(march))
        }
        #expect(PantrixDateFieldFormat.iso.digits(of: day(0, 1, 1)) == "00000101")
        #expect(PantrixDateFieldFormat.iso.digits(of: day(10_000, 1, 1)).isEmpty)
        let dots = PantrixDateFieldFormat.dayMonthYearDots
        #expect(dots.read("") == .nothing && dots.read("1810202") == .part)
        #expect(dots.read("29022028") == .whole(day(2028, 2, 29)))
        for digits in ["31022026", "29022026", "18132026", "00102026", "18002026"] {
            #expect(dots.read(digits) == .noSuch, "\(digits)")
        }
    }

    @Test func `the pattern is written in the language's letters`() {
        #expect(PantrixDateFieldFormat.dayMonthYearDots.pattern(in: .turkish) == "GG.AA.YYYY")
        #expect(PantrixDateFieldFormat.monthDayYearSlashes.pattern(in: .english) == "MM/DD/YYYY")
        #expect(PantrixDateFieldFormat.dayMonthYearDots.partsSaid(in: .turkish) == "Gün, Ay, Yıl")
        #expect(PantrixDateFieldFormat.iso.partsSaid(in: .english) == "Year, Month, Day")
    }

    @Test func `the marks come after each whole part, in the language's digits`() {
        let western = Array("0123456789")
        for (typed, shown) in ["": "", "1": "1", "18": "18.", "181": "18.1", "1810": "18.10.", "18102026": "18.10.2026"]
        {
            #expect(PantrixDateFieldFormat.dayMonthYearDots.shown(typed, in: western) == shown)
        }
        #expect(PantrixDateFieldFormat.iso.shown("202610", in: western) == "2026-10-")
        let arabic = Array(PantrixStrings.arabic.digits)
        #expect(PantrixDateFieldFormat.dayMonthYearSlashes.shown("18102026", in: arabic) == "١٨/١٠/٢٠٢٦")
    }

    @Test func `a day that is written out is read in the field's order, then with the year first`() {
        let october = day(2026, 10, 18)
        let read: [(String, PantrixDate?)] = [
            ("18.10.2026", october), ("2026-10-18", october), ("2026/10/18", october), ("18102026", october),
            ("20261018", october), (" 18 / 10 / 2026 ", october), ("١٨/١٠/٢٠٢٦", october),
            ("1.2.2026", day(2026, 2, 1)), ("18.10.26", october), ("26-10-18", day(2018, 10, 26)),
            ("10/18/2026", nil), ("31.02.2026", nil), ("18 Ekim 2026", nil), ("18.10", nil),
            ("(2026-10-18)", october), ("2026-10-18T10:00", nil), ("18.10.202", nil), ("2026-1-8", day(2026, 1, 8)),
            ("26-10-8", nil), ("123.10.2026", nil)
        ]
        for (text, expected) in read {
            #expect(
                PantrixDateFieldFormat.dayMonthYearDots.day(writtenAs: text, today: today) == expected,
                "\(text)"
            )
        }
        #expect(PantrixDateFieldFormat.monthDayYearSlashes.day(writtenAs: "18/10/2026", today: today) == nil)
        #expect(PantrixDateFieldFormat.iso.day(writtenAs: "26-10-18", today: today) == october)
        for (lastTwo, year) in [26: 2026, 45: 2045, 46: 1946, 99: 1999, 0: 2000] {
            #expect(PantrixDateFieldFormat.year(endingIn: lastTwo, near: 2026) == year)
        }
    }

    /// What a date field makes of an edit.
    private func edited(_ text: String, _ typed: String, _ language: PantrixStrings = .english) -> FieldEdit {
        let kind = DateKind(
            minDate: nil,
            maxDate: nil,
            isDateEnabled: nil,
            firstDayOfWeek: nil,
            today: today,
            format: .dayMonthYearDots,
            presentation: .adaptive,
            style: nil,
            colors: nil,
            tagKey: nil
        )
        let rules = kind.resolved(.english, .system).rules(PickerTyping(), language)
        return FieldEdit(of: text, typed: typed, rules: rules)
    }

    @Test func `what is typed in a date field keeps its digits`() {
        #expect(edited("1", "18").text == "18" && edited("18", "18.x").text == "18")
        #expect(edited("18102026", "18.10.20261").text == "18102026", "a ninth digit is turned down")
        #expect(edited("18", "18").text == "1" && edited("1810", "18.10").text == "181", "a mark takes its digit")
        #expect(edited("1802026", "188.02.026").text == "18802026")
        #expect(edited("1810", "١٨.١٠.٢", .arabic).text == "18102")
    }

    @Test func `a day that is pasted takes the field's place`() {
        #expect(edited("", "2026-10-18").text == "18102026")
        #expect(edited("0101", "2026-10-18").text == "18102026")
        // What is pasted over another day may end as that did.
        #expect(edited("18102026", "2026-10-26").text == "26102026")
        #expect(edited("1810", "18.10.26").text == "181026", "two digits in their place are no year yet")
    }
}

/// How a time field's digits read and are written, and how a pasted time is read.
struct TimeDigitsTests {
    private let day = TimeDigits(is24Hour: true)
    private let half = TimeDigits(is24Hour: false)

    @Test func `four digits are an hour and a minute`() {
        #expect(day.read("", isAfterNoon: false, second: 0) == .nothing)
        #expect(day.read("143", isAfterNoon: false, second: 0) == .part)
        #expect(day.read("1430", isAfterNoon: false, second: 15) == .whole(time(14, 30, 15)))
        #expect(day.read("2400", isAfterNoon: false, second: 0) == .noSuch)
        #expect(day.read("1260", isAfterNoon: false, second: 0) == .noSuch)
        #expect(half.read("0230", isAfterNoon: true, second: 0) == .whole(time(14, 30)))
        #expect(half.read("1215", isAfterNoon: false, second: 0) == .whole(time(0, 15)))
        #expect(half.read("1215", isAfterNoon: true, second: 0) == .whole(time(12, 15)))
        #expect(half.read("0000", isAfterNoon: false, second: 0) == .noSuch)
        #expect(half.read("1300", isAfterNoon: false, second: 0) == .noSuch)
        #expect(day.digits(of: time(9, 5)) == "0905" && half.digits(of: time(14, 30)) == "0230")
        #expect(half.digits(of: time(0, 0)) == "1200" && half.digits(of: time(12, 0)) == "1200")
        #expect(day.typed("9") == "09" && day.typed("2") == "2" && half.typed("2") == "02" && day.typed("93") == "93")
    }

    @Test func `a time that is written out is read as it is written`() {
        let halves = [["ÖÖ", "AM", "A.M."], ["ÖS", "PM", "P.M."]]
        let read: [(String, PantrixTime?)] = [
            ("14:30", time(14, 30)), ("14.30", time(14, 30)), ("9:05", time(9, 5)), ("1430", time(14, 30)),
            ("930", time(9, 30)), ("14:30:15", time(14, 30)), (" 14 : 30 ", time(14, 30)), ("2:30 PM", time(14, 30)),
            ("2:30 p.m.", time(14, 30)), ("12:00 AM", time(0, 0)), ("12:00 PM", time(12, 0)), ("ÖS 2:30", time(14, 30)),
            ("2:30 ÖÖ", time(2, 30)), ("١٤:٣٠", time(14, 30)), ("24:00", nil), ("14:60", nil), ("13:00 PM", nil),
            ("0:30 AM", nil), ("14", nil), ("12345", nil), ("14:3", nil), ("14:30:5", nil), ("saat 14:30", nil),
            ("14:30:15:01", nil), ("", nil)
        ]
        for (text, expected) in read {
            #expect(TimeDigits.time(writtenAs: text, halves: halves)?.time == expected, "\(text)")
        }
        #expect(TimeDigits.time(writtenAs: "2:30 PM", halves: halves)?.saysItsHalf == true)
        #expect(TimeDigits.time(writtenAs: "14:30", halves: halves)?.saysItsHalf == false)
    }
}

/// What a time picker's columns offer, and what a press, a key or typed digits make of the chosen time.
struct TimeColumnsTests {
    private func columns(
        _ selected: PantrixTime?,
        is24Hour: Bool = true,
        step: Int = 1,
        from first: PantrixTime? = nil,
        to last: PantrixTime? = nil,
        around: PantrixTime? = nil
    ) -> TimeColumns {
        TimeColumns(
            selected: selected,
            is24Hour: is24Hour,
            step: step,
            bounds: TimeBounds(first: first, last: last),
            around: around
        )
    }

    @Test func `the columns offer their clock's hours and the minutes a step apart`() {
        #expect(columns(nil).values(of: .hour) == Array(0..<24) && columns(nil).parts == [.hour, .minute])
        let twelve = columns(nil, is24Hour: false, step: 15)
        #expect(twelve.values(of: .hour) == Array(0..<12) && twelve.values(of: .minute) == [0, 15, 30, 45])
        #expect(twelve.values(of: .period) == [0, 1] && twelve.parts == TimePart.allCases)
        #expect(columns(nil, step: 45).values(of: .minute) == [0, 45])
        #expect(columns(time(9, 7), step: 15).values(of: .minute) == [0, 7, 15, 30, 45])
        #expect(TimePart.allCases.map(columns(time(14, 5), is24Hour: false).chosen) == [2, 5, 1])
        let around = columns(nil, is24Hour: false, step: 15, around: time(14, 37))
        #expect(TimePart.allCases.map(around.around) == [2, 30, 1])
    }

    @Test func `with nothing chosen a column is shown from the first value it takes`() {
        #expect(columns(nil).firstRow(of: .hour) == 2 && columns(nil).firstRow(of: .minute) == 2, "the top row")
        let nine = columns(nil, from: time(9, 0))
        #expect(nine.firstRow(of: .hour) == 11 && nine.firstRow(of: .minute) == 2)
        let late = columns(nil, from: time(22, 30))
        #expect(late.firstRow(of: .hour) == 23, "at the column's end")
        let afternoon = columns(nil, is24Hour: false, from: time(14, 0))
        #expect(TimePart.allCases.map(afternoon.firstRow) == [4, 2, 1])
        #expect(columns(time(16, 45), from: time(9, 0)).firstRow(of: .hour) == 16, "a chosen one in the middle")
    }

    @Test func `a picker stands around no time it cannot take`() {
        for is24Hour in [true, false] {
            let night = columns(
                nil,
                is24Hour: is24Hour,
                step: 15,
                from: time(9, 30),
                to: time(17, 0),
                around: time(3, 40)
            )
            #expect(night.parts.allSatisfy { night.around(in: $0) == nil })
        }
        let early = columns(nil, step: 15, from: time(9, 30), to: time(17, 0), around: time(9, 10))
        #expect(early.around(in: .hour) == 9 && early.around(in: .minute) == 0, "an hour it takes a part of")
    }

    @Test func `a press keeps the other columns`() {
        let chosen = columns(time(8, 30, 15))
        #expect(chosen.pressed(14, in: .hour) == time(14, 30, 15) && chosen.pressed(45, in: .minute) == time(8, 45, 15))
        let twelve = columns(time(20, 30), is24Hour: false)
        #expect(twelve.pressed(9, in: .hour) == time(21, 30) && twelve.pressed(0, in: .hour) == time(12, 30))
        #expect(twelve.pressed(0, in: .period) == time(8, 30) && twelve.pressed(1, in: .period) == time(20, 30))
    }

    @Test func `with nothing chosen a press takes the first it can`() {
        #expect(
            columns(nil).pressed(14, in: .hour) == time(14, 0) && columns(nil).pressed(45, in: .minute) == time(0, 45)
        )
        let working = columns(nil, step: 15, from: time(9, 20), to: time(17, 0))
        #expect(working.pressed(9, in: .hour) == time(9, 30) && working.pressed(15, in: .minute) == time(10, 15))
        let late = columns(nil, is24Hour: false, from: time(13, 0))
        #expect(late.pressed(2, in: .hour) == time(14, 0) && late.pressed(1, in: .period) == time(13, 0))
        #expect(late.pressed(0, in: .period) == nil)
    }

    @Test func `only the times between the ends are taken`() {
        let chosen = columns(time(9, 30, 59), step: 15, from: time(9, 15, 30), to: time(17, 30))
        #expect(!chosen.takes(8, in: .hour) && chosen.takes(9, in: .hour) && chosen.takes(17, in: .hour))
        #expect(!chosen.takes(18, in: .hour) && !chosen.takes(0, in: .minute) && chosen.takes(15, in: .minute))
        let late = columns(time(16, 45), step: 15, from: time(9, 15), to: time(17, 30))
        #expect(late.pressed(17, in: .hour) == time(17, 0) && late.pressed(9, in: .hour) == time(9, 45))
        let morning = TimeBounds(first: nil, last: time(12, 0))
        #expect(morning.takes(hour: 12, minute: 0) && !morning.takes(hour: 12, minute: 1))
    }

    @Test func `a night's hours stand together from its first`() {
        let bounds = TimeBounds(first: time(22, 0), last: time(6, 0))
        let isTaken = [(21, 59), (22, 0), (23, 59), (0, 0), (6, 0), (6, 1), (12, 0)].map(bounds.takes)
        #expect(isTaken == [false, true, true, true, true, false, false])
        let night = columns(time(23, 0), from: time(22, 30), to: time(6, 0))
        #expect(night.values(of: .hour).prefix(4) == [22, 23, 0, 1])
        #expect(night.walked(.downArrow, from: 23, in: .hour) == 0 && night.walked(.upArrow, from: 0, in: .hour) == 23)
        #expect(night.walked(.home, from: 2, in: .hour) == 22 && night.walked(.end, from: 2, in: .hour) == 6)
        #expect(night.walked(.pageDown, from: 22, in: .hour) == 4 && night.walked(.pageUp, from: 2, in: .hour) == 22)
        #expect(columns(nil, from: time(22, 0)).values(of: .hour) == Array(0..<24))
    }

    @Test func `the keys walk the values that are taken`() {
        let chosen = columns(time(10, 30), step: 15, from: time(9, 0), to: time(17, 30))
        func walk(_ key: KeyEquivalent, _ from: Int?, _ part: TimePart = .hour) -> Int? {
            chosen.walked(key, from: from, in: part)
        }
        #expect(walk(.downArrow, 10) == 11 && walk(.upArrow, 9) == 9 && walk(.downArrow, 17) == 17)
        #expect(walk(.home, 12) == 9 && walk(.end, 12) == 17 && walk(.pageDown, 10) == 16 && walk(.pageUp, 14) == 9)
        #expect(walk(.pageDown, 45, .minute) == 45 && walk(.pageUp, 30, .minute) == 15)
        #expect(walk(.return, 10) == nil && walk(.downArrow, nil) == 11)
        #expect(columns(nil).walked(.downArrow, from: nil, in: .hour) == 0)
    }

    @Test func `typed digits name a value`() {
        let day = columns(time(8, 0), step: 15)
        #expect(
            day.typed("14", in: .hour) == 14 && day.typed("05", in: .hour) == 5 && day.typed("25", in: .hour) == nil
        )
        #expect(day.typed("30", in: .minute) == 30 && day.typed("3", in: .minute) == nil)
        let twelve = columns(time(20, 0), is24Hour: false)
        #expect(twelve.typed("12", in: .hour) == 0 && twelve.typed("0", in: .hour) == nil)
        #expect(twelve.typed("13", in: .hour) == nil && twelve.typed("1", in: .period) == nil)
        #expect(columns(nil, from: time(9, 0)).typed("8", in: .hour) == nil)
    }

    @Test func `a value is written as its column writes it`() {
        let english = PantrixStrings.english
        #expect(english.written(9, in: .hour, is24Hour: true) == "09")
        #expect(english.written(0, in: .hour, is24Hour: false) == "12")
        #expect(english.written(9, in: .hour, is24Hour: false) == "9")
        #expect(english.written(1, in: .period, is24Hour: false) == "PM")
        #expect(english.said(5, in: .minute, is24Hour: true) == "5")
        #expect(
            english.said(0, in: .hour, is24Hour: true) == "0" && english.said(0, in: .hour, is24Hour: false) == "12"
        )
        #expect(PantrixStrings.arabic.written(9, in: .hour, is24Hour: true) == "٠٩")
        #expect(TimePart.allCases.map(PantrixStrings.turkish.name(of:)) == ["Saat", "Dakika", "ÖÖ/ÖS"])
    }
}

/// An elastic date picker's words and lists apart from its screen.
@MainActor
struct ElasticWordsTests {
    /// 14:25:30 and a quarter on the 17th of October 2026, three hours ahead of UTC.
    private let now = Date(timeIntervalSince1970: 1_792_236_330.25)
    private let named = PantrixQuickRange.commonlyUsed(.english)

    private func wording(
        rounds: Bool = true,
        is24Hour: Bool = true,
        _ strings: PantrixStrings = .english
    ) -> TimeWording {
        TimeWording(
            strings: strings,
            now: now,
            offsetAt: { _ in 10_800 },
            firstDayOfWeek: 1,
            roundsUnits: rounds,
            is24Hour: is24Hour
        )
    }

    private func range(_ start: PantrixTimePoint, _ end: PantrixTimePoint) -> PantrixTimeRange {
        PantrixTimeRange(start: start, end: end)
    }

    @Test func `a range is said by its name, as an amount, or by its ends`() {
        let words = wording()
        let today = PantrixTimePoint.relative(0, .days, roundTo: .days)
        #expect(words.range(range(today, today), named: named) == "Today")
        #expect(words.range(range(.relative(-15, .minutes), .now), named: named) == "Last 15 minutes")
        #expect(words.range(range(.now, .relative(2, .hours)), named: named) == "Next 2 hours")
        #expect(
            words.range(range(.relative(-15, .minutes, roundTo: .minutes), .now), named: named)
                == "Last 15 minutes, rounded to the minute"
        )
        #expect(
            words.range(range(.relative(-90, .minutes), .relative(-30, .minutes)), named: named)
                == "~ 2 hours ago to ~ 30 minutes ago"
        )
        #expect(words.range(range(.relative(2, .hours), .now), named: named) == "~ in 2 hours to now")
        #expect(words.range(range(today, today), named: []) == "~ 14 hours ago to ~ in 10 hours")
        #expect(words.name(of: range(.now, .now), among: named) == nil)
        #expect(words.name(of: range(today, .now), among: []) == nil)
    }

    @Test func `an end is a moment, now or a distance`() {
        let moment = PantrixTimePoint.absolute(Date(timeIntervalSince1970: 1_792_235_700))
        #expect(wording().end(moment, asEnd: false) == "Oct 17, 2026 14:15")
        #expect(wording(is24Hour: false).end(moment, asEnd: false) == "Oct 17, 2026 2:15 PM")
        #expect(
            wording().end(.now, asEnd: true) == "now" && wording().end(.relative(0, .seconds), asEnd: true) == "now"
        )
        #expect(wording().end(.relative(0, .days, roundTo: .days), asEnd: true) == "~ in 10 hours")
        #expect(wording(rounds: false, .turkish).end(.relative(-15, .minutes), asEnd: false) == "15 dakika önce")
        #expect(wording(rounds: false).end(.relative(-90, .minutes), asEnd: false) == "90 minutes ago")
        #expect(wording(rounds: false).end(.relative(-1, .days, roundTo: .days), asEnd: false) == "~ 2 days ago")
    }

    @Test func `a distance takes the unit that reads best`() {
        let distances: [(Int, Int, PantrixTimeUnit)] = [
            (0, 0, .seconds), (44, 44, .seconds), (45, 1, .minutes), (44 * 60 + 29, 44, .minutes),
            (44 * 60 + 30, 1, .hours), (21 * 3600 + 1799, 21, .hours), (21 * 3600 + 1800, 1, .days),
            (25 * 86_400 + 43_200, 1, .months), (10 * 30 * 86_400 + 15 * 86_400, 1, .years),
            (3 * 365 * 86_400, 3, .years)
        ]
        for (seconds, count, unit) in distances {
            let distance = TimeDistance(seconds: seconds)
            #expect(distance.count == count && distance.unit == unit, "\(seconds)")
        }
    }

    @Test func `a quick select starts at the range on show`() {
        #expect(QuickRange(of: range(.relative(-2, .hours), .now)) == QuickRange(isLast: true, amount: 2, unit: .hours))
        #expect(QuickRange(of: range(.now, .relative(3, .days))) == QuickRange(isLast: false, amount: 3, unit: .days))
        let others = [
            range(.relative(-2, .hours, roundTo: .hours), .now), range(.relative(2, .hours), .now),
            range(.relative(-2, .hours), .relative(-1, .hours))
        ]
        for other in others { #expect(QuickRange(of: other) == QuickRange(isLast: true, amount: 15, unit: .minutes)) }
        #expect(QuickRange(isLast: false, amount: 5, unit: .years).range == range(.now, .relative(5, .years)))
    }

    @Test func `the ranges offered by name are Elastic's eight`() {
        #expect(
            named.map(\.label) == [
                "Today", "This week", "This month", "This year", "Yesterday", "Week to date", "Month to date",
                "Year to date"
            ]
        )
        #expect(PantrixQuickRange.commonlyUsed(.turkish)[0].label == "Bugün")
        #expect(named[4].range == range(.relative(-1, .days, roundTo: .days), .relative(-1, .days, roundTo: .days)))
        #expect(named[5].range == range(.relative(0, .weeks, roundTo: .weeks), .now))
    }

    @Test func `ranges used lately keep the latest first`() {
        let lastHour = range(.relative(-1, .hours), .now)
        let recent = PantrixRecentRanges(initial: [lastHour, lastHour, named[0].range, named[1].range], max: 2)
        #expect(recent.ranges == [lastHour, named[0].range])
        recent.record(named[1].range)
        #expect(recent.ranges == [named[1].range, lastHour])
        recent.record(lastHour)
        #expect(recent.ranges == [lastHour, named[1].range])
        recent.clear()
        #expect(recent.ranges.isEmpty && PantrixRecentRanges().max == 10)
    }

    @Test func `a moment is written and read back`() {
        let quarterPast = Date(timeIntervalSince1970: 1_792_235_700)
        #expect(wording().moments.written(quarterPast + 30.9) == "Oct 17, 2026 14:15:30")
        let read: [(String, PantrixStrings)] = [
            ("Oct 17, 2026 14:15", .english), ("  oct 17, 2026 2:15 pm ", .english),
            ("October 17, 2026 14:15:00", .english), ("2026-10-17T14:15", .english), ("2026-10-17 14:15:00", .english),
            ("2026-10-17T11:15:00Z", .english), ("2026-10-17T13:15:00+02:00", .english),
            ("17 Eki 2026 14:15", .turkish), ("17 Ekim 2026 ÖS 2:15", .turkish), ("١٧ أكتوبر ٢٠٢٦ ١٤:١٥", .arabic)
        ]
        for (text, strings) in read { #expect(wording(strings).moments.read(text) == quarterPast, "\(text)") }
        #expect(wording().moments.read("Oct 17, 2026 12:15 AM") == quarterPast - 14 * 3600)
        #expect(wording().moments.read("Oct 17, 2026 12:15 PM") == quarterPast - 2 * 3600)
        let unread = [
            "", "the day after", "Oct 32, 2026 14:15", "Oct 17, 2026 25:00", "Oct 17, 2026 13:15 PM",
            "Oct 17, 2026 0:15 AM", "Oct 17 2026 14:15", "Foo 17, 2026 14:15", "Oct 17, 2026", "2026-13-01T10:00"
        ]
        for text in unread { #expect(wording().moments.read(text) == nil, "\(text)") }
    }

    @Test func `a refresh by itself is written short and in words, and starts at the picker's least`() {
        let refresh = PantrixAutoRefresh(every: 5, unit: .minutes, paused: false)
        #expect(refresh.interval == .seconds(300) && PantrixStrings.english.inWords(refresh) == "5 minutes")
        #expect(PantrixStrings.turkish.short(refresh) == "5 dk")
        #expect(PantrixAutoRefresh.starting(at: .zero) == PantrixAutoRefresh(every: 1))
        #expect(PantrixAutoRefresh.starting(at: .milliseconds(1500)) == PantrixAutoRefresh(every: 2))
        #expect(PantrixAutoRefresh.starting(at: .seconds(90)) == PantrixAutoRefresh(every: 2, unit: .minutes))
        #expect(PantrixAutoRefresh.starting(at: .seconds(7200)) == PantrixAutoRefresh(every: 2, unit: .hours))
        #expect(PantrixStrings.english.utcName(10_800) == "UTC+03:00")
        #expect(PantrixStrings.english.utcName(-19_800) == "UTC-05:30")
    }

    @Test func `the selects keep their words as the room shrinks`() {
        func shares(_ room: CGFloat, _ wants: [CGFloat], _ shown: (direction: CGFloat, unit: CGFloat)) -> [CGFloat] {
            QuickSelectRow.shares(of: room, wants: wants, shown: shown).map { $0.rounded(.down) }
        }
        #expect(shares(315, [185, 40, 130], (88, 112)) == [151, 40, 123])
        #expect(shares(200, [185, 40, 130], (88, 112)) == [48, 40, 112])
        #expect(shares(30, [185, 40, 130], (88, 112)) == [0, 30, 0])
        #expect(shares(200, [100, 40, 80], (150, 60)) == [100, 40, 60])
        #expect(shares(440, [100, 40, 80], (50, 60)) == [200, 80, 160])
    }
}
