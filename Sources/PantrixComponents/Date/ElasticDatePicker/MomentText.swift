import Foundation
import PantrixFoundation

/// Writes and reads moments by the clock on the wall, in a language's words.
struct MomentText {
    let strings: PantrixStrings
    let offsetAt: PantrixUTCOffset
    let is24Hour: Bool

    /// A moment as a day and a time: "Oct 17, 2026 14:15", with its seconds where it has any.
    func written(_ moment: Date) -> String {
        let offset = offsetAt(moment)
        let day = PantrixDate(moment, offset: offset)
        let time = PantrixTime(moment, offset: offset)
        let second = time.second == 0 ? nil : time.second
        let clock = strings.time(hour: time.hour, minute: time.minute, second: second, is24Hour: is24Hour)
        return "\(strings.date(day: day.day, month: day.month, year: day.year)) \(clock)"
    }

    /// The moment a text writes, or nil: as `written(_:)` writes one, with or without its seconds, by either clock, the
    /// month short or long and in any case; or as ISO 8601 writes one, with its offset from UTC, or without one on the
    /// clock on the wall.
    func read(_ text: String) -> Date? {
        // In the digits `0` to `9`, whatever the language's are.
        let plain = String(text.map { digit in digit.wholeNumberValue.flatMap { "\($0)".first } ?? digit })
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !plain.isEmpty else { return nil }
        return iso(plain) ?? isoOnTheWall(plain) ?? inWords(plain)
    }

    private func iso(_ text: String) -> Date? {
        (try? Date.ISO8601FormatStyle(includingFractionalSeconds: false).parse(text))
            ?? (try? Date.ISO8601FormatStyle(includingFractionalSeconds: true).parse(text))
    }

    private func isoOnTheWall(_ text: String) -> Date? {
        let pattern = /([0-9]{4}-[0-9]{2}-[0-9]{2})[T ]([0-9]{1,2}):([0-9]{2})(?::([0-9]{2}))?/
        guard let match = text.wholeMatch(of: pattern), let day = PantrixDate.parse(String(match.output.1)) else {
            return nil
        }
        return moment(day, Int(match.output.2), Int(match.output.3), match.output.4.map { Int($0) } ?? 0)
    }

    /// Reads a text as `written(_:)` writes a moment: the language's day by its template, then a time.
    private func inWords(_ text: String) -> Date? {
        let months = (1...12).flatMap { [($0, strings.month($0)), ($0, strings.longMonth($0))] }
        let places = ["{day}", "{month}", "{year}"]
            .compactMap { place in strings.dateTemplate.range(of: place).map { (place: place, at: $0.lowerBound) } }
            .sorted { $0.at < $1.at }.map(\.place)
        var day = NSRegularExpression.escapedPattern(for: strings.dateTemplate)
        for place in places {
            let group =
                switch place {
                case "{month}": months.map { NSRegularExpression.escapedPattern(for: $0.1) }.joined(separator: "|")
                case "{year}": "[0-9]{4}"
                default: "[0-9]{1,2}"
                }
            day = day.replacingOccurrences(of: NSRegularExpression.escapedPattern(for: place), with: "(\(group))")
        }
        let half = "(" + [strings.am, strings.pm].map(NSRegularExpression.escapedPattern).joined(separator: "|") + ")"
        let clock = "(?:\(half)\\s*)?([0-9]{1,2}):([0-9]{2})(?::([0-9]{2}))?(?:\\s*\(half))?"
        guard places.count == 3, let parts = text.groups(of: "\(day)\\s+\(clock)") else { return nil }

        func value(_ place: String) -> String? { places.firstIndex(of: place).flatMap { parts[$0] } }
        let written = value("{month}")
        let month = months.first { $0.1.compare(written ?? "", options: .caseInsensitive) == .orderedSame }?.0
        guard let year = value("{year}").flatMap({ Int($0) }), let month, let day = value("{day}").flatMap({ Int($0) }),
            (1...PantrixDate.daysInMonth(year: year, month: month)).contains(day),
            let hour = hour(parts[4].flatMap { Int($0) }, of: parts[3] ?? parts[7])
        else { return nil }
        return moment(
            PantrixDate(year: year, month: month, day: day),
            hour,
            parts[5].flatMap { Int($0) },
            parts[6].flatMap { Int($0) } ?? 0
        )
    }

    /// The hour of the day a written one is: itself by twenty-four, or by twelve one of 1 to 12 with its half.
    private func hour(_ hour: Int?, of half: String?) -> Int? {
        guard let hour, let half else { return hour }
        guard (1...12).contains(hour) else { return nil }
        return hour % 12 + (half.compare(strings.pm, options: .caseInsensitive) == .orderedSame ? 12 : 0)
    }

    private func moment(_ day: PantrixDate, _ hour: Int?, _ minute: Int?, _ second: Int?) -> Date? {
        guard let hour, let minute, let second, hour < 24, minute < 60, second < 60 else { return nil }
        return day.at(PantrixTime(hour: hour, minute: minute, second: second), offsetAt: offsetAt)
    }
}

extension String {
    /// What the groups of a pattern hold where the whole of the text is written by it, or nil.
    fileprivate func groups(of pattern: String) -> [String?]? {
        guard let regex = try? NSRegularExpression(pattern: "^\(pattern)$", options: .caseInsensitive),
            let match = regex.firstMatch(in: self, range: NSRange(startIndex..., in: self))
        else { return nil }
        return (1..<match.numberOfRanges).map { Range(match.range(at: $0), in: self).map { String(self[$0]) } }
    }
}
