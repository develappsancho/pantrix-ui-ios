import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing

@testable import PantrixComponents

private func day(_ year: Int, _ month: Int, _ day: Int) -> PantrixDate {
    PantrixDate(year: year, month: month, day: day)
}

private func time(_ hour: Int, _ minute: Int, _ second: Int = 0) -> PantrixTime {
    PantrixTime(hour: hour, minute: minute, second: second)
}

/// 14:25:30 on Saturday, the 17th of October 2026, three hours ahead of UTC.
private let clock = PantrixClock(now: { Date(timeIntervalSince1970: 1_792_236_330) }, utcOffset: { _ in 10_800 })

extension Stage {
    /// Types into one of the fields, letter by letter.
    fileprivate func type(_ text: String, at place: Int = 0) async throws {
        let input = try #require(place < view.inputs.count ? view.inputs[place] : nil)
        _ = input.becomeFirstResponder()
        await view.settle()
        for letter in text {
            input.insertText(String(letter))
            await view.settle()
        }
    }

    /// Puts a whole text into the first field at once, as a paste does.
    fileprivate func paste(_ text: String) async throws {
        let input = try #require(view.inputs.first)
        _ = input.becomeFirstResponder()
        await view.settle()
        input.insertText(text)
        await view.settle()
    }

    fileprivate var typed: String { view.inputs.first?.typedText ?? "" }

    fileprivate func wait(for tag: String) async throws { try await view.settle { self.has(tag) } }

    fileprivate func waitWithout(_ tag: String) async throws { try await view.settle { !self.has(tag) } }
}

/// The calendar and the time picker on a screen.
struct DatePickerTests {
    @Test func `a press shows the ring where the platform shows it to everybody`() async throws {
        for isForEveryone in [false, true] {
            var keys = KeysHeld(isByPress: true)
            let platform = PantrixPlatform(showFocusRingOnlyForKeyboard: !isForEveryone)
            _ = try await HostedView {
                PantrixTheme(platform: platform) {
                    Color.clear.showsKeys(Binding(get: { keys }, set: { keys = $0 }), while: true)
                }
            }
            #expect(keys.isShown == isForEveryone)
        }
    }

    @Test func `a day that is pressed is chosen, and the ones a calendar cannot take are not`() async throws {
        let chosen = Box<PantrixDate?>(nil)
        let stage = try await Stage {
            PantrixDatePicker(
                selected: Bindable(chosen).value,
                minDate: day(2026, 10, 5),
                maxDate: day(2026, 11, 20),
                isDateEnabled: { $0.dayOfWeek <= 5 },
                tagKey: "due"
            )
            .environment(\.pantrixClock, clock)
        }
        let picker = "DatePicker_due"
        #expect(stage.said.contains("October 2026"))
        #expect(try stage.element("\(picker).Day_2026_10_17").value == "Today")
        #expect(try stage.element("\(picker).Day_2026_10_16").label == "Friday, October 16, 2026")
        #expect(try !stage.element("\(picker).Day_2026_10_02").isEnabled, "before the first day")
        #expect(try !stage.element("\(picker).Day_2026_10_10").isEnabled, "a Saturday")
        #expect(try !stage.element("\(picker).IconButton_previous").isEnabled, "nothing to turn back to")
        try await stage.activate("\(picker).Day_2026_10_16")
        #expect(chosen.value == day(2026, 10, 16))
        #expect(try stage.element("\(picker).Day_2026_10_16").traits.contains(.selected))
        #expect(stage.told == ["DatePicker.select(DatePicker_due)"] && stage.haptics.played == [.selection])
        try await stage.activate("\(picker).IconButton_next")
        #expect(stage.said.contains("November 2026") && !stage.has("\(picker).Day_2026_10_16"))
        #expect(try !stage.element("\(picker).IconButton_next").isEnabled)
        // A day that is chosen elsewhere turns the calendar to its month.
        chosen.value = day(2026, 10, 7)
        await stage.view.settle()
        #expect(stage.has("\(picker).Day_2026_10_07"))
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `two presses choose a stretch, which is said day by day`() async throws {
        let stay = Box<PantrixDateRange?>(nil)
        let stage = try await Stage {
            PantrixDatePicker(selectedRange: Bindable(stay).value, today: day(2026, 10, 17), tagKey: "stay")
        }
        func pressed(_ date: String) async throws { try await stage.activate("DatePicker_stay.Day_2026_10_\(date)") }
        try await pressed("12")
        #expect(stay.value == nil)
        #expect(try stage.element("DatePicker_stay.Day_2026_10_12").value == "Range start")
        try await pressed("14")
        #expect(stay.value == PantrixDateRange(start: day(2026, 10, 12), end: day(2026, 10, 14)))
        #expect(try stage.element("DatePicker_stay.Day_2026_10_13").value == "In range")
        #expect(try stage.element("DatePicker_stay.Day_2026_10_14").value == "Range end")
        // The next press starts another, and one before that starts it there.
        try await pressed("20")
        try await pressed("08")
        try await pressed("08")
        #expect(stay.value == PantrixDateRange(start: day(2026, 10, 8), end: day(2026, 10, 8)))
        #expect(stage.analytics.events.map { $0.props["part"] } == ["start", "end", "start", "start", "end"])
    }

    @Test func `the title shows the years, and choosing one turns the calendar there`() async throws {
        let chosen = Box<PantrixDate?>(day(2026, 10, 7))
        let stage = try await Stage {
            PantrixDatePicker(
                selected: Bindable(chosen).value,
                minDate: day(2024, 11, 5),
                today: day(2026, 10, 17),
                tagKey: "due"
            )
        }
        let title = "DatePicker_due.Button_years"
        #expect(try stage.element(title).value == "Collapsed")
        try await stage.activate(title)
        #expect(try stage.element(title).value == "Expanded" && !stage.has("DatePicker_due.Day_2026_10_07"))
        #expect(try stage.element("DatePicker_due.Year_2026").traits.contains(.selected))
        #expect(!stage.has("DatePicker_due.Year_2023"))
        // October 2024 is before the first day: the nearest month the calendar takes.
        try await stage.activate("DatePicker_due.Year_2024")
        #expect(stage.said.contains("November 2024") && chosen.value == day(2026, 10, 7))
        #expect(stage.told.contains("DatePicker.years(DatePicker_due)"))
    }

    @Test func `a calendar is as wide as its place, and by itself seven days`() async throws {
        let sizes = Box<[CGSize]>([])
        _ = try await Stage {
            PantrixDatePicker(selected: .constant(nil)).sized { sizes.value.append($0) }
        }
        #expect(sizes.value.last?.width == 402 && sizes.value.last?.height == 44 * 7.75 + 28)
        for (width, own) in [(1000.0, 66.0 * 7 + 24), (290, 290)] {
            let size = Box(CGSize.zero)
            _ = try await Stage(size: CGSize(width: width, height: 874)) {
                PantrixDatePicker(selected: .constant(nil)).sized { size.value = $0 }
            }
            #expect(abs(size.value.width - own) < 0.5)
        }
        let own = Box(CGSize.zero)
        _ = try await Stage {
            PantrixDatePicker(selected: .constant(nil)).fixedSize(horizontal: true, vertical: false).sized {
                own.value = $0
            }
        }
        #expect(abs(own.value.width - 332) < 0.5)
    }

    @Test func `the pickers speak and run in the theme's language`() async throws {
        let stage = try await Stage(locale: .arabic) {
            PantrixDatePicker(selected: .constant(nil), today: day(2026, 10, 17), tagKey: "due")
            PantrixTimePicker(selected: .constant(time(21, 5)), is24Hour: false, tagKey: "at")
        }
        // The week starts on Saturday, and the first day of a row is on the right.
        let (saturday, sunday) = try (
            stage.element("DatePicker_due.Day_2026_10_17"), stage.element("DatePicker_due.Day_2026_10_18")
        )
        #expect(saturday.frame.minX > sunday.frame.minX && saturday.frame.minY == sunday.frame.minY)
        // A time runs from the left in every language, and its half comes after it in the language's own direction.
        let (hour, minute) = try (stage.element("TimePicker_at.Hour_9"), stage.element("TimePicker_at.Minute_5"))
        #expect(hour.frame.minX < minute.frame.minX)
        #expect(try stage.element("TimePicker_at.Period_pm").frame.maxX < hour.frame.minX)
    }

    @Test func `a time is chosen value by value`() async throws {
        let chosen = Box<PantrixTime?>(nil)
        let stage = try await Stage {
            PantrixTimePicker(
                selected: Bindable(chosen).value,
                minTime: time(9, 10),
                maxTime: time(17, 45),
                minuteStep: 15,
                tagKey: "at"
            )
        }
        #expect(try !stage.element("TimePicker_at.Hour_8").isEnabled)
        try await stage.activate("TimePicker_at.Hour_9")
        #expect(chosen.value == time(9, 15))
        try await stage.activate("TimePicker_at.Minute_45")
        #expect(chosen.value == time(9, 45))
        #expect(try stage.element("TimePicker_at.Minute_45").traits.contains(.selected))
        #expect(try !stage.element("TimePicker_at.Minute_0").isEnabled, "09:00 is before 09:10")
        #expect(stage.told.count == 2 && stage.analytics.events.last?.props["part"] == "minute")
        // The chosen hour stands in the middle row.
        let (hour, name) = try (stage.element("TimePicker_at.Hour_9"), stage.view.elements.first { $0.label == "Hour" })
        #expect(abs(hour.frame.midY - ((name?.frame.midY ?? 0) + 16.5 + 4 + 2.5 * 44)) < 2)
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a time picker opens at the first time it takes`() async throws {
        let stage = try await Stage {
            PantrixTimePicker(selected: .constant(nil), minTime: time(9, 0), tagKey: "nine")
            PantrixTimePicker(selected: .constant(nil), minTime: time(22, 30), tagKey: "late")
        }
        await stage.view.settle()
        func top(_ tag: String) throws -> CGFloat { try stage.element("TimePicker_\(tag)").frame.minY.rounded() }
        let row = try stage.element("TimePicker_nine.Hour_9").frame.height
        #expect(try top("nine.Hour_9") == top("nine.Minute_0"), "both in the top row")
        #expect(
            try abs(top("late.Hour_23") - top("late.Minute_0") - 2 * row) < 1,
            "in the middle: the column is at its end"
        )
    }

    @Test func `pickers that take no choice, and ones in their own colours, read in both themes`() async throws {
        for dark in [false, true] {
            let stage = try await Stage(dark: dark) {
                PantrixDatePicker(selected: .constant(day(2026, 10, 7)), today: day(2026, 10, 17), tagKey: "off")
                    .disabled(true)
                PantrixTimePicker(selected: .constant(time(9, 5)), is24Hour: false, tagKey: "off").disabled(true)
                PantrixTimePicker(
                    selected: .constant(time(9, 5)),
                    colors: PantrixTimePickerColors(
                        selectedContainer: dark ? .white : .black,
                        selectedContent: dark ? .black : .white
                    )
                )
            }
            #expect(try !stage.element("DatePicker_off.Day_2026_10_08").isEnabled)
            #expect(try !stage.element("TimePicker_off.Hour_9").isEnabled)
            #expect(await stage.findings.settled().isEmpty)
        }
    }
}

/// The date fields and the time fields on a screen.
struct DateFieldTests {
    @Test func `a day is typed in digits, and the marks come by themselves`() async throws {
        let birthday = Box<PantrixDate?>(nil)
        let stage = try await Stage(locale: .turkish) {
            PantrixDateTextField(value: Bindable(birthday).value, label: "Doğum günü", tagKey: "birthday")
                .environment(\.pantrixClock, clock)
        }
        #expect(stage.view.elements.contains { $0.label == "Doğum günü" })
        try await stage.type("18102")
        #expect(stage.typed == "18.10.2" && birthday.value == nil)
        try await stage.type("0269")
        #expect(stage.typed == "18.10.2026" && birthday.value == day(2026, 10, 18), "a ninth digit is turned down")
        stage.view.inputs.first?.deleteBackward()
        await stage.view.settle()
        #expect(stage.typed == "18.10.202" && birthday.value == nil, "half typed, it holds no day and stays")
        birthday.value = day(2027, 1, 5)
        await stage.view.settle()
        #expect(stage.typed == "05.01.2027")
        birthday.value = nil
        await stage.view.settle()
        #expect(stage.typed.isEmpty)
        #expect(stage.told == ["DateTextField.focus(DateTextField_birthday)"])
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a day that is pasted is read as it is written`() async throws {
        let start = PantrixDateTextFieldState()
        let stage = try await Stage {
            PantrixDateTextField(state: start, label: "Start", format: .dayMonthYearSlashes, tagKey: "start")
                .environment(\.pantrixClock, clock)
        }
        try await stage.paste("2026-10-18")
        #expect(stage.typed == "18/10/2026" && start.date == day(2026, 10, 18) && start.text == "18102026")
        start.clear()
        await stage.view.settle()
        #expect(stage.typed.isEmpty && start.text.isEmpty)
        start.date = day(2026, 12, 1)
        await stage.view.settle()
        #expect(stage.typed == "01/12/2026" && start.text == "01122026")
    }

    @Test func `a field says what is wrong with the day`() async throws {
        let value = Box<PantrixDate?>(day(2026, 11, 2))
        let stage = try await Stage {
            PantrixDateTextField(
                value: Bindable(value).value,
                label: "Check-out",
                supportingText: "By noon",
                minDate: day(2026, 10, 1),
                maxDate: day(2026, 10, 31),
                isDateEnabled: { $0.dayOfWeek <= 5 },
                format: .iso,
                tagKey: "out"
            )
            PantrixTextField(text: .constant(""), label: "Name", tagKey: "name")
        }
        func says(_ message: String) -> Bool { stage.said.contains("Check-out, \(message)") }
        // One the field does not take leaves it with no value, and with what is wrong with it.
        #expect(says("Choose a day from Oct 1, 2026 to Oct 31, 2026") && value.value == nil)
        #expect(stage.typed == "2026-11-02")
        try await stage.type("")
        for _ in 0..<2 { stage.view.inputs.first?.deleteBackward() }
        try await stage.type("31")
        #expect(says("There is no such day"))
        for _ in 0..<4 { stage.view.inputs.first?.deleteBackward() }
        try await stage.type("101")
        #expect(!stage.said.contains { $0.hasPrefix("Check-out, ") }, "nothing is said of a part while it is typed")
        try await stage.type("", at: 1)
        await stage.view.settle()
        #expect(says("Enter the date as YYYY-MM-DD"))
        try await stage.type("7")
        #expect(says("This day cannot be chosen") && value.value == nil, "a Saturday")
    }

    @Test func `a day is chosen from the calendar, which closes`() async throws {
        let value = Box<PantrixDate?>(nil)
        let presentation = Box(PantrixDatePickerPresentation.adaptive)
        let stage = try await Stage {
            PantrixDateFilledTextField(
                value: Bindable(value).value,
                label: "Delivery",
                presentation: presentation.value,
                tagKey: "delivery"
            )
            .environment(\.pantrixClock, clock)
        }
        let ways: [(PantrixDatePickerPresentation, String)] = [
            (.adaptive, "Sheet_delivery"), (.popover, "Popover_delivery"), (.dialog, "Dialog_delivery")
        ]
        for (index, (way, tag)) in ways.enumerated() {
            presentation.value = way
            await stage.view.settle()
            try await stage.activate("DateFilledTextFieldCalendar_delivery")
            try await stage.wait(for: tag)
            try await stage.activate("DatePicker_delivery.Day_2026_10_2\(index)")
            #expect(value.value == day(2026, 10, 20 + index) && stage.typed == "10/2\(index)/2026")
            try await stage.waitWithout(tag)
        }
        #expect(stage.told.contains("DateFilledTextField.open(DateFilledTextField_delivery)"))
        #expect(stage.told.contains("DateFilledTextField.select(DateFilledTextField_delivery)"))
        #expect(!stage.analytics.events.contains { $0.props.values.contains { $0.contains("2026") } }, "no day is told")
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a read-only field takes a day from the calendar alone, and a disabled one none`() async throws {
        let value = Box<PantrixDate?>(day(2026, 10, 20))
        let stage = try await Stage {
            PantrixDateTextField(value: Bindable(value).value, readOnly: true, label: "Check-in", tagKey: "in")
            PantrixDateTextField(value: .constant(day(2026, 10, 1)), label: "Contract", tagKey: "contract").disabled(
                true
            )
        }
        #expect(stage.view.inputs.count == 1, "the disabled one is the system's field still")
        #expect(try stage.element("DateTextField_in").value == "10/20/2026")
        #expect(try !stage.element("DateTextFieldCalendar_contract").isEnabled)
        try await stage.activate("DateTextFieldCalendar_in")
        try await stage.wait(for: "DatePicker_in.Day_2026_10_21")
        try await stage.activate("DatePicker_in.Day_2026_10_21")
        #expect(value.value == day(2026, 10, 21))
        try await stage.waitWithout("DatePicker_in.Day_2026_10_21")
        // The whole field is the button for a screen reader, and an empty one says what is asked for.
        #expect(try stage.element("DateTextField_in").traits.contains(.button))
        value.value = nil
        await stage.view.settle()
        #expect(try !stage.element("DateTextField_in").value.isEmpty)
        try await stage.activate("DateTextField_in")
        try await stage.wait(for: "DatePicker_in")
    }

    @Test func `a time is typed, and its half of the day is turned`() async throws {
        let value = Box<PantrixTime?>(time(9, 5, 30))
        let stage = try await Stage {
            PantrixTimeTextField(value: Bindable(value).value, label: "Alarm", is24Hour: false, tagKey: "alarm")
        }
        #expect(stage.typed == "09:05")
        #expect(try stage.element("TimeTextFieldPeriod_alarm").value == "AM")
        try await stage.activate("TimeTextFieldPeriod_alarm")
        #expect(value.value == time(21, 5, 30), "its second is kept")
        #expect(try stage.element("TimeTextFieldPeriod_alarm").value == "PM")
        try await stage.type("a")
        #expect(value.value == time(9, 5, 30) && stage.typed == "09:05", "an A turns it too")
        for _ in 0..<4 { stage.view.inputs.first?.deleteBackward() }
        await stage.view.settle()
        #expect(stage.typed.isEmpty && value.value == nil)
        try await stage.type("730")
        #expect(stage.typed == "07:30" && value.value == time(7, 30))
        value.value = time(0, 15)
        await stage.view.settle()
        #expect(stage.typed == "12:15")
        #expect(try stage.element("TimeTextFieldPeriod_alarm").value == "AM")
    }

    @Test func `a time that is pasted is read with its half of the day`() async throws {
        for (is24Hour, shown) in [(true, "14:30"), (false, "02:30")] {
            let state = PantrixTimeTextFieldState()
            let stage = try await Stage {
                PantrixTimeFilledTextField(state: state, label: "Start", is24Hour: is24Hour, tagKey: "start")
            }
            try await stage.paste("2:30 PM")
            #expect(stage.typed == shown && state.time == time(14, 30) && state.text == (is24Hour ? "1430" : "0230"))
        }
    }

    @Test func `a time is chosen value by value, and the picker stays`() async throws {
        let value = Box<PantrixTime?>(nil)
        let stage = try await Stage {
            PantrixTimeTextField(
                value: Bindable(value).value,
                label: "Call",
                minTime: time(9, 0),
                maxTime: time(18, 0),
                tagKey: "call"
            )
            .environment(\.pantrixClock, clock)
        }
        try await stage.activate("TimeTextFieldClock_call")
        try await stage.wait(for: "TimePicker_call.Hour_16")
        try await stage.activate("TimePicker_call.Hour_16")
        #expect(value.value == time(16, 0) && stage.has("TimePicker_call"))
        try await stage.activate("TimePicker_call.Minute_45")
        #expect(value.value == time(16, 45) && stage.typed == "16:45")
        value.value = time(19, 0)
        await stage.view.settle()
        #expect(value.value == nil && stage.said.contains("Call, Choose a time from 09:00 to 18:00"))
    }

    @Test func `at an hour a time field does not take, its picker opens at the first it does`() async throws {
        let clock = PantrixClock(now: { Date(timeIntervalSince1970: 1_792_713_900) }, utcOffset: { _ in 3 * 3600 })
        let stage = try await Stage {
            PantrixTimeTextField(
                value: .constant(nil),
                label: "Call",
                minTime: time(9, 0),
                maxTime: time(17, 0),
                tagKey: "call"
            )
            .environment(\.pantrixClock, clock)
        }
        try await stage.activate("TimeTextFieldClock_call")
        try await stage.wait(for: "TimePicker_call.Hour_9")
        let (hour, minute) = (
            try stage.element("TimePicker_call.Hour_9").frame, try stage.element("TimePicker_call.Minute_0").frame
        )
        #expect(abs(hour.minY - minute.minY) < 1, "both in the top row: \(hour) \(minute)")
    }

    @Test func `half a date keeps its form from being sent, though the field may stay empty`() async throws {
        let form = PantrixFormState()
        let stage = try await Stage {
            PantrixDateTextField(field: form.field("due", PantrixDate?.none), form: form, label: "Due")
        }
        var sent = 0
        await form.submit { sent += 1 }
        #expect(sent == 1, "an empty field with no rule passes")
        let input = try #require(stage.view.inputs.first)
        _ = input.becomeFirstResponder()
        await stage.view.settle()
        input.insertText("1012")
        await stage.view.settle()
        await form.submit { sent += 1 }
        #expect(sent == 1)
        let due = form.field("due", PantrixDate?.none)
        #expect(due.value == nil && due.error != nil)
        input.insertText("2026")
        await stage.view.settle()
        #expect(due.value == PantrixDate(year: 2026, month: 10, day: 12) && due.error == nil)
        await form.submit { sent += 1 }
        #expect(sent == 2)
    }

    @Test func `a form that is reset takes away half a date and half a time`() async throws {
        let form = PantrixFormState()
        let stage = try await Stage {
            PantrixDateTextField(field: form.field("due", PantrixDate?.none), form: form, label: "Due")
            PantrixTimeFilledTextField(field: form.field("at", PantrixTime?.none), form: form, label: "At")
        }
        try await stage.type("1012")
        try await stage.type("09", at: 1)
        #expect(stage.view.inputs.map(\.typedText) == ["10/12/", "09:"])
        #expect(!form.validateAll())
        form.reset()
        #expect(form.isValid, "at once, and not only as the fields are drawn again")
        await stage.view.settle()
        #expect(stage.view.inputs.map(\.typedText) == ["", ""])
        #expect(form.isValid && form.field("due", PantrixDate?.none).error == nil)
        try await stage.type("1012")
        #expect(!form.isValid, "what is typed from then on counts")
    }

    @Test func `a form that is reset has the day it began with in place of half of another`() async throws {
        let form = PantrixFormState()
        let first = day(2026, 10, 1)
        let stage = try await Stage {
            PantrixDateTextField(field: form.field("due", PantrixDate?.some(first)), form: form, label: "Due")
        }
        let input = try #require(stage.view.inputs.first)
        _ = input.becomeFirstResponder()
        await stage.view.settle()
        input.deleteBackward()
        await stage.view.settle()
        #expect(form.field("due", PantrixDate?.none).value == nil && !form.isValid)
        form.reset()
        await stage.view.settle()
        #expect(stage.typed == "10/01/2026" && form.isValid)
    }

    @Test func `a disabled date field holds no form with what nobody can put right`() async throws {
        let form = PantrixFormState()
        let isOff = Box(false)
        let stage = try await Stage {
            PantrixDateTextField(field: form.field("due", PantrixDate?.none), form: form, label: "Due")
                .disabled(isOff.value)
            PantrixButton("Send", tagKey: "send") {}.disabled(!form.isValid)
        }
        try await stage.type("1012")
        let due = form.field("due", PantrixDate?.none)
        #expect(!form.validateAll() && due.error != nil)
        #expect(try !stage.element("Button_send").isEnabled, "a button that asks the form is told")
        isOff.value = true
        await stage.view.settle()
        #expect(form.isValid && due.error == nil)
        #expect(try stage.element("Button_send").isEnabled)
        isOff.value = false
        await stage.view.settle()
        #expect(!form.isValid)
    }

    @Test func `an error that is shown is the one of what is typed now`() async throws {
        let form = PantrixFormState()
        let stage = try await Stage {
            PantrixDateTextField(
                field: form.field("due", PantrixDate?.none),
                form: form,
                label: "Due",
                maxDate: day(2026, 12, 31)
            )
        }
        try await stage.type("1012")
        form.validateAll()
        let due = form.field("due", PantrixDate?.none)
        let half = try #require(due.error)
        try await stage.type("2030")
        #expect(due.value == nil)
        #expect(try #require(due.error) != half)
    }

    @Test func `a form's date field is checked as it is left, and its calendar is no leaving it`() async throws {
        let form = PantrixFormState()
        let sent = Box(0)
        let stage = try await Stage {
            let due = form.field("due", PantrixDate?.none, .required("Choose a day"))
            let at = form.field("at", PantrixTime?.none, .required("Choose a time"))
            PantrixDateTextField(field: due, form: form, label: "Due")
            PantrixTimeTextField(field: at, form: form, label: "At")
            PantrixButton("Send", form: form, tagKey: "send") { sent.value += 1 }
        }
        try await stage.type("1")
        try await stage.activate("DateTextFieldCalendar_due")
        try await stage.wait(for: "DatePicker_due")
        #expect(!stage.said.contains("Due, Choose a day"))
        try await stage.view.escape()
        try await stage.waitWithout("DatePicker_due")
        #expect(stage.said.contains("Due, Choose a day"), "and closing it is")
        try await stage.activate("Button_send")
        #expect(sent.value == 0 && stage.said.contains("At, Choose a time"))
        form.field("due", PantrixDate?.none).value = day(2026, 10, 20)
        form.field("at", PantrixTime?.none).value = time(9, 0)
        await stage.view.settle()
        #expect(stage.typed == "10/20/2026")
        try await stage.activate("Button_send")
        #expect(sent.value == 1)
    }

    @Test func `the fields read in both themes`() async throws {
        for dark in [false, true] {
            let stage = try await Stage(dark: dark) {
                PantrixDateTextField(value: .constant(day(2026, 10, 1)), label: "Day", showClearButton: true)
                PantrixDateFilledTextField(value: .constant(nil), label: "Day", error: true)
                PantrixTimeTextField(value: .constant(time(9, 5)), label: "Time", is24Hour: false)
                PantrixTimeFilledTextField(value: .constant(time(9, 5)), label: "Time").disabled(true)
            }
            #expect(await stage.findings.settled().isEmpty)
        }
    }
}

/// The elastic date picker on a screen.
struct ElasticDatePickerTests {
    private let quarter = PantrixTimeRange(start: .relative(-15, .minutes), end: .now)
    private let picker = "ElasticDatePicker_logs"

    @Test func `a range is chosen from the quick menu at once, and recorded`() async throws {
        let range = Box(quarter)
        let recent = PantrixRecentRanges()
        let stage = try await Stage {
            PantrixElasticDatePicker(range: Bindable(range).value, recentlyUsed: recent, tagKey: "logs")
                .environment(\.pantrixClock, clock)
        }
        #expect(try stage.element("\(picker).Button_name").label == "Last 15 minutes")
        try await stage.activate("\(picker).Button_quick_menu")
        try await stage.wait(for: "Sheet_logs_quick_menu")
        #expect(stage.said.contains("Commonly used") && !stage.said.contains("Recently used"))
        try await stage.activate("Link_logs_commonly_used_0")
        let today = PantrixTimePoint.relative(0, .days, roundTo: .days)
        #expect(range.value == PantrixTimeRange(start: today, end: today) && recent.ranges == [range.value])
        try await stage.waitWithout("Sheet_logs_quick_menu")
        #expect(try stage.element("\(picker).Button_name").label == "Today")
        // The window before today is yesterday, as moments, and the menu stays.
        try await stage.activate("\(picker).Button_quick_menu")
        try await stage.wait(for: "IconButton_logs_previous")
        #expect(stage.said.contains("Recently used"))
        try await stage.activate("IconButton_logs_previous")
        #expect(range.value.start == .absolute(day(2026, 10, 16).at(time(0, 0), offsetAt: clock.utcOffset)))
        #expect(stage.has("IconButton_logs_previous"))
        try await stage.activate("Button_logs_quick_apply")
        #expect(range.value == quarter, "a range that is no last amount starts the quick select at 15 minutes")
        #expect(stage.told.contains("ElasticDatePicker.open(\(picker))"))
        #expect(stage.told.contains("ElasticDatePicker.select(\(picker))"))
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `an edit of an end waits for Update`() async throws {
        let range = Box(quarter)
        let stage = try await Stage {
            PantrixElasticDatePicker(
                range: Bindable(range).value,
                presentation: .popover,
                timeZoneName: "Istanbul",
                tagKey: "logs"
            )
            .environment(\.pantrixClock, clock)
        }
        try await stage.activate("\(picker).Button_name")
        try await stage.wait(for: "Popover_logs_start")
        #expect(try stage.element("\(picker).Button_start").label == "Start date, ~ 15 minutes ago")
        #expect(stage.said.contains("Time zone: Istanbul (UTC+03:00)"))
        // The calendar's tab makes the end the moment it falls on.
        try await stage.activate("Tabs_logs_start_tab.Tab_start_absolute")
        #expect(try stage.element("\(picker).Button_start").label == "Start date, Oct 17, 2026 14:10:30")
        #expect(try stage.element("\(picker).Button_start").value == "Needs updating" && range.value == quarter)
        try await stage.activate("DatePicker_logs_start_calendar.Day_2026_10_15")
        try await stage.activate("\(picker).Time_start_14_0")
        #expect(try stage.element("\(picker).Button_start").label == "Start date, Oct 15, 2026 14:00")
        #expect(range.value == quarter && stage.said.contains("Update"))
        try await stage.activate("Button_logs_update")
        let start = day(2026, 10, 15).at(time(14, 0), offsetAt: clock.utcOffset)
        #expect(range.value == PantrixTimeRange(start: .absolute(start), end: .now))
        try await stage.waitWithout("Popover_logs_start")
        #expect(!stage.has("\(picker).Button_name") && stage.said.contains("Refresh"))
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `an amount is written in the language's digits, whichever are typed`() async throws {
        let quarter = PantrixTimeRange(start: .relative(-15, .minutes), end: .now)
        let (range, refresh) = (Box(quarter), Box(PantrixAutoRefresh(every: 5, unit: .minutes)))
        let stage = try await Stage(locale: .arabic) {
            PantrixElasticDatePicker(
                range: Bindable(range).value,
                autoRefresh: refresh.value,
                onAutoRefreshChange: { refresh.value = $0 },
                tagKey: "logs"
            )
        }
        try await stage.activate("\(picker).Button_quick_menu")
        try await stage.wait(for: "Sheet_logs_quick_menu")
        #expect(try stage.element("TextField_logs_amount").value == "\u{0661}\u{0665}")
        #expect(try stage.element("TextField_logs_auto_refresh_amount").value == "\u{0665}")
        for (strings, typed, written) in [
            (PantrixStrings.english, "4x5", "45"), (.turkish, "\u{0664}\u{0665}", "45"), (.english, "-12345", "1234"),
            (.arabic, "45", "\u{0664}\u{0665}"), (.arabic, "\u{0660}7", "\u{0660}\u{0667}"), (.arabic, "\u{0633}", "")
        ] { #expect(strings.amount(typed: typed) == written) }
    }

    @Test(arguments: [PantrixLocale.english, .arabic])
    func `an amount takes every digit, however fast it is typed`(_ locale: PantrixLocale) async throws {
        let typed = Box<String?>(nil)
        let stage = try await Stage(locale: locale) {
            AmountField(amount: 15, typed: Bindable(typed).value, name: "Amount", tagKey: "amount")
        }
        let input = try #require(stage.view.fields.first)
        _ = input.becomeFirstResponder()
        await stage.view.settle()
        for _ in 0..<2 { input.deleteBackward() }
        for letter in "4x57" { input.insertText(String(letter)) }
        await stage.view.settle()
        let strings = PantrixStrings.forLocale(locale)
        #expect(typed.value == "457" && input.text == strings.amount(typed: "457"), "\(input.text ?? "")")
        for _ in 0..<3 { input.deleteBackward() }
        await stage.view.settle()
        #expect(typed.value?.isEmpty == true && input.text?.isEmpty == true)
    }

    @Test func `an end before the start cannot be taken`() async throws {
        let range = Box(quarter)
        let stage = try await Stage {
            PantrixElasticDatePicker(range: Bindable(range).value, presentation: .popover, tagKey: "logs")
                .environment(\.pantrixClock, clock)
        }
        try await stage.activate("\(picker).Button_name")
        try await stage.wait(for: "Popover_logs_start")
        try await stage.activate("Tabs_logs_start_tab.Tab_start_now")
        try await stage.activate("Button_logs_start_to_now")
        #expect(range.value == PantrixTimeRange(start: .now, end: .now), "now to now is a range of no length")
        try await stage.waitWithout("Popover_logs_start")
        range.value = PantrixTimeRange(start: .absolute(clock.now() + 60), end: .now)
        await stage.view.settle()
        #expect(try stage.element("\(picker).Button_end").value == "Invalid date")
        #expect(try stage.element("Button_logs_update").isEnabled, "it refreshes, and takes no edit")
    }

    @Test func `with no button beside it each edit is set at once`() async throws {
        let range = Box(quarter)
        let stage = try await Stage {
            PantrixElasticDatePicker(
                range: Bindable(range).value,
                updateButton: .none,
                presentation: .dialog,
                tagKey: "logs"
            )
            .environment(\.pantrixClock, clock)
        }
        #expect(!stage.has("Button_logs_update"))
        try await stage.activate("\(picker).Button_name")
        try await stage.wait(for: "Dialog_logs_start")
        try await stage.activate("SwitchButton_logs_start_round")
        #expect(range.value.start == .relative(-15, .minutes, roundTo: .minutes))
        #expect(stage.has("Dialog_logs_start"), "and the panel stays")
        try await stage.activate("Button_logs_start_apply")
        try await stage.waitWithout("Dialog_logs_start")
    }

    @Test func `Refresh runs what it is given, and a refresh by itself that fails is paused`() async throws {
        struct Failure: Error {}
        let runs = Box(0)
        let refresh = Box(PantrixAutoRefresh(every: 1, paused: true))
        let fails = Box(false)
        let stage = try await Stage {
            PantrixElasticDatePicker(
                range: .constant(quarter),
                onRefresh: {
                    runs.value += 1
                    if fails.value { throw Failure() }
                },
                autoRefresh: refresh.value,
                onAutoRefreshChange: { refresh.value = $0 },
                tagKey: "logs"
            )
        }
        try await stage.activate("Button_logs_update")
        try await stage.view.settle { runs.value == 1 }
        #expect(
            stage.told.contains("ElasticDatePicker.refresh(\(picker))") && !stage.has("\(picker).Button_auto_refresh")
        )
        refresh.value.paused = false
        await stage.view.settle()
        #expect(try stage.element("\(picker).Button_auto_refresh").label == "Auto refresh, 1 second")
        try await stage.view.settle { runs.value == 2 }
        fails.value = true
        try await stage.view.settle { refresh.value.paused }
        #expect(runs.value == 3)
        // It is turned on again in the menu.
        try await stage.activate("\(picker).Button_quick_menu")
        try await stage.wait(for: "SwitchButton_logs_auto_refresh")
        try await stage.activate("SwitchButton_logs_auto_refresh")
        #expect(!refresh.value.paused)
    }

    @Test func `the time window buttons move the range and zoom it`() async throws {
        let range = Box(PantrixTimeRange(start: .absolute(clock.now() - 100), end: .now))
        let stage = try await Stage {
            PantrixElasticDatePicker(
                range: Bindable(range).value,
                layout: .quickSelectOnly,
                timeWindowButtons: PantrixElasticTimeWindowButtons(zoomIn: true),
                tagKey: "logs"
            )
            .environment(\.pantrixClock, clock)
        }
        func ends() throws -> [TimeInterval] {
            let resolved = try #require(range.value.resolve(now: clock.now(), offsetAt: clock.utcOffset))
            return [resolved.lowerBound, resolved.upperBound].map { $0.timeIntervalSince(clock.now()) }
        }
        #expect(!stage.has("\(picker).Button_name"))
        try await stage.activate("\(picker).Button_window_previous")
        #expect(try ends() == [-200, -100])
        try await stage.activate("\(picker).Button_window_zoom_out")
        #expect(try ends() == [-225, -75])
        try await stage.activate("\(picker).Button_window_zoom_in")
        #expect(try ends() == [-187.5, -112.5])
        try await stage.activate("\(picker).Button_window_next")
        #expect(try ends() == [-112.5, -37.5])
        range.value = PantrixTimeRange(start: .now, end: .now)
        await stage.view.settle()
        #expect(try !stage.element("\(picker).Button_window_next").isEnabled, "a range of no length does not move")
        try await stage.activate("\(picker).Button_window_zoom_out")
        #expect(try ends() == [-0.5, 0.5])
    }

    @Test func `the time window buttons go under a field they would leave no room`() async throws {
        func parts(
            _ width: CGFloat,
            _ layout: PantrixElasticDatePickerLayout = .full,
            zoomsIn: Bool = false
        ) async throws -> [CGRect] {
            let stage = try await Stage {
                PantrixElasticDatePicker(
                    range: .constant(PantrixTimeRange(start: .relative(-1, .hours), end: .now)),
                    layout: layout,
                    timeWindowButtons: PantrixElasticTimeWindowButtons(zoomIn: zoomsIn),
                    tagKey: "logs"
                )
                .environment(\.pantrixClock, clock)
                .frame(width: width)
            }
            // In a narrow row the button is its icon alone.
            let update = width < 400 ? "IconButton_logs_update" : "Button_logs_update"
            return try ["\(picker).Button_quick_menu", update, "\(picker).Button_window_previous"].map {
                try stage.element($0).frame
            }
        }
        let narrow = try await parts(320)
        #expect(narrow[2].minY > narrow[0].maxY, "under the field")
        #expect(abs(narrow[2].minX - narrow[0].minX) <= 1, "from where it starts")
        #expect(narrow[1].minX - narrow[0].maxX > 150, "the range has the room they had")
        let wide = try await parts(700)
        #expect(abs(wide[2].midY - wide[0].midY) <= 1 && wide[2].minX > wide[1].maxX, "beside it")
        // A picker is no wider than its style says, 560 points.
        let widest = try await parts(700, zoomsIn: true)
        #expect(abs(widest[2].midY - widest[0].midY) <= 1, "all four beside it")
        let small = try await parts(320, .quickSelectOnly)
        #expect(abs(small[2].midY - small[0].midY) <= 1, "a field without its range leaves room enough")
    }

    @Test func `an app puts the quick menu in an order of its own`() async throws {
        let stage = try await Stage {
            PantrixElasticDatePicker(
                range: .constant(quarter),
                customQuickPanels: [PantrixElasticQuickPanel(title: "Shifts") { PantrixText("Night") }],
                tagKey: "own"
            ) { menu in
                menu.recentlyUsed
                menu.customPanels
                menu.panel("Releases") { PantrixText("Last release") }
                menu.commonlyUsed
            }
            PantrixElasticDatePicker(range: .constant(quarter), layout: .autoRefreshOnly, tagKey: "refresh")
            PantrixElasticDatePicker(range: .constant(quarter), disabledText: "No range", tagKey: "off").disabled(true)
        }
        #expect(try stage.element("ElasticDatePicker_refresh.Button_auto_refresh").label == "Auto refresh, Off")
        #expect(try stage.element("ElasticDatePicker_off.Text_disabled").label == "No range")
        try await stage.activate("ElasticDatePicker_own.Button_quick_menu")
        try await stage.wait(for: "Sheet_own_quick_menu")
        let headings = stage.said.filter { ["Shifts", "Releases", "Commonly used", "Quick select"].contains($0) }
        // The first is the sheet's own name.
        #expect(headings == ["Quick select", "Shifts", "Releases", "Commonly used"])
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `the field is as wide as its place, or as what it shows`() async throws {
        let sizes = Box<[String: CGFloat]>([:])
        _ = try await Stage(size: CGSize(width: 800, height: 874)) {
            PantrixElasticDatePicker(range: .constant(quarter)).sized { sizes.value["fills"] = $0.width }
            PantrixElasticDatePicker(range: .constant(quarter), style: .init(fillsWidth: false))
                .sized { sizes.value["hugs"] = $0.width }
            PantrixElasticDatePicker(range: .constant(quarter)).frame(width: 300)
                .sized { sizes.value["narrow"] = $0.width }
        }
        #expect(sizes.value["fills"] == 560 && sizes.value["narrow"] == 300)
        #expect((200...420).contains(sizes.value["hugs"] ?? 0), "\(sizes.value["hugs"] ?? 0)")
    }
}
