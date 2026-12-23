import Foundation
import PantrixFoundation

/// How a time field reads and writes the digits of a time, by a clock of twenty-four hours or of twelve.
struct TimeDigits: Hashable {
    let is24Hour: Bool

    /// How many digits a whole time is: two for the hour and two for the minute.
    static let digitCount = 4

    /// What digits written as `0` to `9` make.
    ///
    /// - Parameters:
    ///   - digits: The digits.
    ///   - isAfterNoon: The half of the day they are of, by a clock of twelve hours.
    ///   - second: The second the time takes as its own.
    func read(_ digits: String, isAfterNoon: Bool, second: Int) -> Typed<PantrixTime> {
        guard !digits.isEmpty else { return .nothing }
        guard digits.count >= Self.digitCount, let hour = Int(digits.prefix(2)), let minute = Int(digits.suffix(2))
        else {
            return .part
        }
        guard (is24Hour ? 0...23 : 1...12).contains(hour), minute < 60 else { return .noSuch }
        return .whole(
            PantrixTime(
                hour: is24Hour ? hour : Self.hourOfDay(hour, isAfterNoon: isAfterNoon),
                minute: minute,
                second: second
            )
        )
    }

    private static func hourOfDay(_ hour: Int, isAfterNoon: Bool) -> Int { hour % 12 + (isAfterNoon ? 12 : 0) }

    /// The four digits a time is typed as.
    func digits(of time: PantrixTime) -> String {
        let hour = is24Hour ? time.hour : time.hour % 12 == 0 ? 12 : time.hour % 12
        return [hour, time.minute].map { ($0 < 10 ? "0" : "") + String($0) }.joined()
    }

    /// The digits of a text as they are typed: a first digit that cannot start an hour is an hour of one digit, so `9`
    /// is `09`.
    func typed(_ text: String) -> String {
        let typed = PantrixComponents.digits(of: text)
        guard typed.count == 1, let first = Int(typed), first > (is24Hour ? 2 : 1) else { return typed }
        return "0" + typed
    }

    /// A time written out, and whether it said its half of the day, as `2:30 PM` does and `14:30` does not.
    struct Written: Equatable {
        let time: PantrixTime
        let saysItsHalf: Bool
    }

    /// The time a text writes where it is a whole time written out, as one pastes it, or nil.
    ///
    /// It is an hour and its minute set apart by any mark, or written together, with a second after them that is let
    /// go, and a half of the day after or before them. With a half the hour is one of twelve, else one of 24.
    ///
    /// - Parameters:
    ///   - text: The text.
    ///   - halves: The words of the two halves of the day, before noon first: each the ways it is written.
    static func time(writtenAs text: String, halves: [[String]]) -> Written? {
        var rest = text
        var isAfterNoon: Bool?
        for (half, words) in halves.enumerated() {
            guard let word = words.first(where: { rest.range(of: $0, options: .caseInsensitive) != nil }) else {
                continue
            }
            isAfterNoon = half == 1
            rest = rest.replacingOccurrences(of: word, with: " ", options: .caseInsensitive)
        }
        guard !rest.contains(where: \.isLetter) else { return nil }
        let runs = digitRuns(in: rest)
        let isApart =
            (2...3).contains(runs.count) && runs[0].count <= 2 && runs.dropFirst().allSatisfy { $0.count == 2 }
        let isTogether = runs.count == 1 && (3...4).contains(runs[0].count)
        guard isApart || isTogether, let hour = Int(isApart ? runs[0][...] : runs[0].dropLast(2)),
            let minute = Int(isApart ? runs[1][...] : runs[0].suffix(2)), minute < 60,
            (isAfterNoon == nil ? 0...23 : 1...12).contains(hour)
        else { return nil }
        let ofDay = isAfterNoon.map { hourOfDay(hour, isAfterNoon: $0) } ?? hour
        return Written(time: PantrixTime(hour: ofDay, minute: minute), saysItsHalf: isAfterNoon != nil)
    }
}
