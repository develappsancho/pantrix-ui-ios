import SwiftUI
import UIKit

/// The time a screen reads: its today, the hour a time picker opens at, a chart's moments.
///
/// It is the device's own unless a test or a preview gives another, which makes a screen the same on every day it is
/// drawn.
public struct PantrixClock: Sendable {
    /// Gives the moment that is now.
    public var now: @Sendable () -> Date
    /// How far the clock on the wall is ahead of UTC at a moment, in seconds.
    public var utcOffset: PantrixUTCOffset

    /// - Parameters:
    ///   - now: Gives the moment that is now.
    ///   - utcOffset: How far the clock on the wall is ahead of UTC at a moment, in seconds: the device's own unless
    ///     given.
    public init(
        now: @escaping @Sendable () -> Date,
        utcOffset: @escaping PantrixUTCOffset = PantrixClock.systemUTCOffset
    ) {
        self.now = now
        self.utcOffset = utcOffset
    }

    /// The device's own clock, in its own time zone.
    public static let system = PantrixClock { Date() }

    /// How far the device's clock is ahead of UTC at a moment, in seconds. It follows the time zone the device is in,
    /// and the days its clock is put back and forward.
    public static let systemUTCOffset: PantrixUTCOffset = {
        TimeInterval(TimeZone.autoupdatingCurrent.secondsFromGMT(for: $0))
    }

    /// The day it is.
    public func today() -> PantrixDate {
        let now = now()
        return PantrixDate(now, offset: utcOffset(now))
    }

    /// The time it is.
    public func time() -> PantrixTime {
        let now = now()
        return PantrixTime(now, offset: utcOffset(now))
    }

    /// How long it is until the next day starts: a second at the least, so that a clock that stands still is not asked
    /// without end.
    func untilTomorrow() -> TimeInterval {
        let now = now()
        let offset = utcOffset(now)
        let tomorrow = PantrixDate(now, offset: offset).epochDays + 1
        return max(1, TimeInterval(tomorrow) * 86_400 - offset - now.timeIntervalSince1970)
    }
}

extension EnvironmentValues {
    /// The time the components inside read.
    @Entry public var pantrixClock = PantrixClock.system
}

/// Gives its content the day it is, and gives it the next one when midnight comes.
///
/// It gives the right one too when the person sets the clock of the device or travels to another time zone.
public struct PantrixToday<Content: View>: View {
    @Environment(\.pantrixClock) private var clock
    /// How often the day was looked at again.
    @State private var looks = 0
    private let content: (PantrixDate) -> Content

    /// - Parameter content: Draws what depends on the day.
    public init(@ViewBuilder content: @escaping (_ today: PantrixDate) -> Content) { self.content = content }

    public var body: some View {
        let _ = looks
        let today = clock.today()
        content(today)
            .task(id: today) {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(clock.untilTomorrow()))
                    looks += 1
                }
            }
            .task {
                let changes = NotificationCenter.default.notifications(
                    named: UIApplication.significantTimeChangeNotification
                )
                for await _ in changes.map({ _ in true }) { looks += 1 }
            }
    }
}
