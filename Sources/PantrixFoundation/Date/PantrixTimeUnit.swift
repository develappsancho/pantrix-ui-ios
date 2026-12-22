/// A unit that time is counted in.
public enum PantrixTimeUnit: CaseIterable, Hashable, Sendable {
    /// Seconds: `s` in date math.
    case seconds
    /// Minutes: `m`.
    case minutes
    /// Hours: `h`.
    case hours
    /// Days: `d`. A day of the calendar, which is not always twenty-four hours.
    case days
    /// Weeks: `w`.
    case weeks
    /// Months: `M`.
    case months
    /// Years: `y`.
    case years

    /// The letter date math writes the unit by.
    var letter: Character {
        switch self {
        case .seconds: "s"
        case .minutes: "m"
        case .hours: "h"
        case .days: "d"
        case .weeks: "w"
        case .months: "M"
        case .years: "y"
        }
    }
}
