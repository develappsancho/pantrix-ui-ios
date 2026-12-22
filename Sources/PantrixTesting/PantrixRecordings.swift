import PantrixFoundation

/// Keeps what the components tell the analytics, for a test to read.
public final class PantrixRecordingAnalytics: PantrixAnalytics {
    /// Everything that was told, the first first.
    public private(set) var events: [PantrixUIEvent] = []

    /// It starts with nothing told.
    nonisolated public init() {}

    /// What the components of one kind told.
    ///
    /// - Parameter component: The component's name without `Pantrix`, such as `Button`.
    public func events(of component: String) -> [PantrixUIEvent] { events.filter { $0.component == component } }

    /// Forgets what was told so far.
    public func clear() { events = [] }

    /// Keeps an event.
    ///
    /// - Parameter event: What a person did.
    public func track(_ event: PantrixUIEvent) { events.append(event) }
}

/// Keeps the haptics the components play, for a test to read.
public final class PantrixRecordingHaptics: PantrixHaptics {
    /// Everything that was played, the first first.
    public private(set) var played: [PantrixHapticType] = []

    /// It starts with nothing played.
    nonisolated public init() {}

    /// Forgets what was played so far.
    public func clear() { played = [] }

    /// Keeps a haptic and plays none.
    ///
    /// - Parameter type: What the haptic says.
    public func perform(_ type: PantrixHapticType) { played.append(type) }
}
