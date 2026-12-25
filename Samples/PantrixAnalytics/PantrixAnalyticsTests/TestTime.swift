import Synchronization
import Testing

/// Time that stands still until a test moves it: what sleeps by it wakes once its moment has come.
///
/// A test sees the waits that are on their way, and need not let time pass to know that nothing goes too soon.
nonisolated final class TestTime: Clock {
    struct Instant: InstantProtocol {
        var sinceStart = Duration.zero

        func advanced(by duration: Duration) -> Instant { Instant(sinceStart: sinceStart + duration) }

        func duration(to other: Instant) -> Duration { other.sinceStart - sinceStart }

        static func < (first: Instant, second: Instant) -> Bool { first.sinceStart < second.sinceStart }
    }

    private struct Sleeper {
        let deadline: Instant
        let wake: CheckedContinuation<Void, any Error>
    }

    private struct State {
        var now = Instant()
        var sleepers: [Int: Sleeper] = [:]
        var count = 0
    }

    private let state = Mutex(State())

    var now: Instant { state.withLock { $0.now } }

    var minimumResolution: Duration { .zero }

    /// How long each of the waits on their way still takes, the shortest first.
    var waits: [Duration] {
        state.withLock { state in state.sleepers.values.map { state.now.duration(to: $0.deadline) }.sorted() }
    }

    /// Moves time on, and wakes what has waited long enough.
    func advance(by duration: Duration) {
        let due = state.withLock { state in
            state.now = state.now.advanced(by: duration)
            let due = state.sleepers.filter { $0.value.deadline <= state.now }
            for id in due.keys { state.sleepers[id] = nil }
            return due.values.sorted { $0.deadline < $1.deadline }
        }
        for sleeper in due { sleeper.wake.resume() }
    }

    func sleep(until deadline: Instant, tolerance: Duration?) async throws {
        let id = state.withLock { state in
            state.count += 1
            return state.count
        }
        try await withTaskCancellationHandler {
            try await withCheckedThrowingContinuation { continuation in
                let answer: Result<Void, any Error>? = state.withLock { state in
                    // A cancellation that came first has found nobody to wake.
                    if Task.isCancelled { return .failure(CancellationError()) }
                    if deadline <= state.now { return .success(()) }
                    state.sleepers[id] = Sleeper(deadline: deadline, wake: continuation)
                    return nil
                }
                if let answer { continuation.resume(with: answer) }
            }
        } onCancel: {
            state.withLock { $0.sleepers.removeValue(forKey: id) }?.wake.resume(throwing: CancellationError())
        }
    }
}

/// Lets the connector work until something holds. A send leaves the main actor and comes back to it, so a test waits
/// for what it expects and not for a number of turns: ten seconds at the most, and then it fails.
func until(
    _ expected: Comment,
    at place: SourceLocation = #_sourceLocation,
    _ holds: () -> Bool
) async throws {
    let end = ContinuousClock.now + .seconds(10)
    while !holds(), ContinuousClock.now < end { try await Task.sleep(for: .milliseconds(1)) }
    try #require(holds(), expected, sourceLocation: place)
}

/// Gives what should not happen the time to happen.
func settle() async throws {
    for _ in 0..<5 {
        await Task.yield()
        try await Task.sleep(for: .milliseconds(5))
    }
}
