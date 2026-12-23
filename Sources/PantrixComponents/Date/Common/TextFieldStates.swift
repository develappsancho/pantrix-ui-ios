import PantrixFoundation
import Observation

/// What a date field holds, for a caller that keeps it itself: the digits typed into it so far, and the day they make.
///
/// ```swift
/// @State private var start = PantrixDateTextFieldState()
///
/// PantrixDateTextField(state: start, label: String(localized: "Start date"))
/// ```
@Observable
@MainActor
public final class PantrixDateTextFieldState {
    /// The day the field takes: nil while it is empty, while what is typed is no whole day, names no day of the
    /// calendar, or is a day the field does not take. Setting it writes the day into the field, and nil empties it.
    public var date: PantrixDate?

    let typing = PickerTyping()

    /// - Parameter initial: The day the field starts with, or nil for an empty one.
    public init(initial: PantrixDate? = nil) { date = initial }

    /// The digits typed so far, without the marks the field shows between the parts: `1810` for `18.10.`. It tells a
    /// field that is half typed from an empty one, where `date` is nil for both.
    public var text: String { typing.digits }

    /// Empties the field: no digit is left, and no day.
    public func clear() {
        typing.digits = ""
        date = nil
    }
}

/// What a time field holds, for a caller that keeps it itself: the digits typed into it so far, and the time they
/// make.
///
/// ```swift
/// @State private var opens = PantrixTimeTextFieldState()
///
/// PantrixTimeTextField(state: opens, label: String(localized: "Opens at"))
/// ```
@Observable
@MainActor
public final class PantrixTimeTextFieldState {
    /// The time the field takes: nil while it is empty, while what is typed is no whole time, names no time of the
    /// clock, or is a time the field does not take. Setting it writes the time into the field, and nil empties it. Its
    /// second is kept while its hour and minute are not typed over.
    public var time: PantrixTime?

    let typing = PickerTyping()

    /// - Parameter initial: The time the field starts with, or nil for an empty one.
    public init(initial: PantrixTime? = nil) { time = initial }

    /// The digits typed so far, without the mark the field shows between the hour and the minute: `143` for `14:3`. It
    /// tells a field that is half typed from an empty one, where `time` is nil for both.
    public var text: String { typing.digits }

    /// Empties the field: no digit is left, and no time.
    public func clear() {
        typing.digits = ""
        time = nil
    }
}
