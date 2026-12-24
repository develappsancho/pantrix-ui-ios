import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A calendar that stands on the 15th of June 2026.
struct CalendarScene: View {
    @State private var day: PantrixDate? = PantrixDate(year: 2026, month: 6, day: 15)

    var body: some View {
        SceneFrame(day?.description ?? "none") {
            PantrixDatePicker(selected: $day, tagKey: "day")
        }
    }
}

/// A clock that stands on five past nine in the evening.
struct ClockScene: View {
    @State private var time: PantrixTime? = PantrixTime(hour: 21, minute: 5)

    var body: some View {
        SceneFrame(time?.description ?? "none") {
            PantrixTimePicker(selected: $time, tagKey: "time")
        }
    }
}
