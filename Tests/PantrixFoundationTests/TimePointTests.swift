import Foundation
import Testing

@testable import PantrixFoundation

struct TimePointTests {
    private let now = moment("2026-10-17T11:25:30.250Z")
    private let istanbul: PantrixUTCOffset = { _ in 3 * hour }

    private func at(
        _ point: PantrixTimePoint,
        asEnd: Bool = false,
        firstDayOfWeek: Int = 1
    ) -> String {
        let moment = point.resolve(now: now, asEnd: asEnd, firstDayOfWeek: firstDayOfWeek, offsetAt: istanbul)
        return "\(PantrixDate(moment, offset: 3 * hour)) \(PantrixTime(moment, offset: 3 * hour))"
    }

    @Test func `a relative point moves by its unit`() {
        #expect(at(.relative(-30, .seconds)) == "2026-10-17 14:25")
        #expect(at(.relative(-15, .minutes)) == "2026-10-17 14:10:30")
        #expect(at(.relative(2, .hours)) == "2026-10-17 16:25:30")
        #expect(at(.relative(-1, .days)) == "2026-10-16 14:25:30")
        #expect(at(.relative(-2, .weeks)) == "2026-10-03 14:25:30")
        #expect(at(.relative(3, .months)) == "2027-01-17 14:25:30")
        #expect(at(.relative(-5, .years)) == "2021-10-17 14:25:30")
        #expect(PantrixTimePoint.now.resolve(now: now, offsetAt: istanbul) == now)
        #expect(PantrixTimePoint.absolute(.distantPast).resolve(now: now, asEnd: true) == .distantPast)
    }

    @Test func `a rounded point is at its unit's start or its last millisecond`() {
        #expect(at(.relative(0, .days, roundTo: .days)) == "2026-10-17 00:00")
        let endOfToday = PantrixTimePoint.relative(0, .days, roundTo: .days)
            .resolve(now: now, asEnd: true, offsetAt: istanbul)
        #expect(abs(endOfToday.timeIntervalSince(moment("2026-10-17T20:59:59.999Z"))) < 0.000_1)
        #expect(at(.relative(-1, .days, roundTo: .days)) == "2026-10-16 00:00")
        #expect(at(.relative(0, .minutes, roundTo: .minutes)) == "2026-10-17 14:25")
        #expect(at(.relative(0, .minutes, roundTo: .minutes), asEnd: true) == "2026-10-17 14:25:59")
        #expect(at(.relative(0, .hours, roundTo: .hours)) == "2026-10-17 14:00")
        #expect(at(.relative(0, .months, roundTo: .months)) == "2026-10-01 00:00")
        #expect(at(.relative(0, .months, roundTo: .months), asEnd: true) == "2026-10-31 23:59:59")
        #expect(at(.relative(0, .years, roundTo: .years)) == "2026-01-01 00:00")
        #expect(at(.relative(-15, .minutes, roundTo: .hours)) == "2026-10-17 14:00", "moved first, then rounded")
    }

    @Test func `a week starts on the day asked for`() {
        let week = PantrixTimePoint.relative(0, .weeks, roundTo: .weeks)
        #expect(at(week) == "2026-10-12 00:00")
        #expect(at(week, asEnd: true) == "2026-10-18 23:59:59")
        #expect(at(week, firstDayOfWeek: 7) == "2026-10-11 00:00")
        #expect(at(week, firstDayOfWeek: 6) == "2026-10-17 00:00")
        #expect(at(week, asEnd: true, firstDayOfWeek: 6) == "2026-10-23 23:59:59")
    }

    @Test func `a day on the calendar keeps its time across a change of the clock`() {
        let forward = moment("2026-03-29T01:00:00Z")
        let offset: PantrixUTCOffset = { $0 >= forward ? 2 * hour : hour }
        let noon = moment("2026-03-29T10:00:00Z")
        let back = PantrixTimePoint.relative(-1, .days).resolve(now: noon, offsetAt: offset)
        #expect(back == moment("2026-03-28T11:00:00Z"), "noon the day before, by the winter clock")
        let today = PantrixTimePoint.relative(0, .days, roundTo: .days)
        #expect(today.resolve(now: noon, offsetAt: offset) == moment("2026-03-28T23:00:00Z"))
    }

    @Test func `a range is read between its ends`() throws {
        let today = PantrixTimeRange(
            start: .relative(0, .days, roundTo: .days),
            end: .relative(0, .days, roundTo: .days)
        )
        let read = try #require(today.resolve(now: now, offsetAt: istanbul))
        #expect(read.lowerBound == moment("2026-10-16T21:00:00Z"))
        #expect(abs(read.upperBound.timeIntervalSince(moment("2026-10-17T20:59:59.999Z"))) < 0.000_1)
        let backwards = PantrixTimeRange(start: .now, end: .relative(-15, .minutes))
        #expect(backwards.resolve(now: now, offsetAt: istanbul) == nil)
        #expect(today.toDateMath(offsetAt: istanbul) == ("now/d", "now/d"))
    }

    @Test func `a point is written as date math and read back`() {
        let written: [(PantrixTimePoint, String)] = [
            (.now, "now"),
            (.relative(-15, .minutes), "now-15m"),
            (.relative(2, .hours), "now+2h"),
            (.relative(-15, .minutes, roundTo: .minutes), "now-15m/m"),
            (.relative(0, .days, roundTo: .days), "now/d"),
            (.relative(-1, .days, roundTo: .days), "now-1d/d"),
            (.relative(3, .weeks, roundTo: .months), "now+3w/M"),
            (.relative(-1, .months), "now-1M"),
            (.absolute(moment("2026-10-17T11:15:00Z")), "2026-10-17T14:15:00+03:00")
        ]
        for (point, text) in written {
            #expect(point.toDateMath(offsetAt: istanbul) == text)
            #expect(PantrixTimePoint.parseDateMath(text) == point)
        }
        #expect(PantrixTimePoint.relative(0, .hours, roundTo: .weeks).toDateMath(offsetAt: istanbul) == "now/w")
        #expect(PantrixTimePoint.relative(0, .hours).toDateMath(offsetAt: istanbul) == "now")
        let moment = PantrixTimePoint.absolute(moment("2026-10-17T11:15:00Z"))
        #expect(moment.toDateMath { _ in 0 } == "2026-10-17T11:15:00+00:00")
        #expect(moment.toDateMath { _ in -5.5 * hour } == "2026-10-17T05:45:00-05:30")
        #expect(PantrixTimePoint.parseDateMath("now-d") == .relative(-1, .days))
        #expect(PantrixTimePoint.parseDateMath("now-2H") == .relative(-2, .hours))
        #expect(PantrixTimePoint.parseDateMath("now/1d") == .relative(0, .days, roundTo: .days))
        #expect(PantrixTimePoint.parseDateMath("2026-10-17T11:15:00Z") == moment)
    }

    @Test(
        arguments: [
            ("2026-10-17", "2026-10-16T21:00:00Z"), ("2026-10-17T14:15", "2026-10-17T11:15:00Z"),
            ("2026-10-17T14:15:30", "2026-10-17T11:15:30Z"), ("2026-10-17T14:15:30.5", "2026-10-17T11:15:30.5Z")
        ]
    )
    func `a day and a time with no offset are those of the clock on the wall`(_ text: String, _ wanted: String) throws {
        guard case .absolute(let read)? = PantrixTimePoint.parseDateMath(text, offsetAt: istanbul) else {
            Issue.record("\(text) is not read")
            return
        }
        #expect(abs(read.timeIntervalSince(moment(wanted))) < 0.000_001)
    }

    @Test(arguments: ["2026-10-17T11:15:00.250Z", "2026-10-17T11:15:00.5Z"])
    func `a fraction of a second is kept`(_ text: String) throws {
        let point = PantrixTimePoint.absolute(moment(text))
        let written = point.toDateMath(offsetAt: istanbul)
        #expect(written.contains("14:15:00."))
        guard case .absolute(let read)? = PantrixTimePoint.parseDateMath(written) else {
            Issue.record("\(written) is not read")
            return
        }
        #expect(abs(read.timeIntervalSince(moment(text))) < 0.000_001)
    }

    @Test(
        arguments: [
            "now-1d/d+8h", "now-1d-2h", "2026-09-01||+1M/d", "now-15ms", "now-99999999999999999999m", "now/2d",
            "now-1x", "Now", "yesterday", "", "2026-10", "2026-02-30", "2026-10-17T", "2026-10-17T11",
            "2026-10-17T11:15.5", "2026-10-17T25:00", "2026-10-17 11:15"
        ]
    )
    func `date math these points do not hold is not read`(_ text: String) {
        #expect(PantrixTimePoint.parseDateMath(text) == nil)
    }
}
