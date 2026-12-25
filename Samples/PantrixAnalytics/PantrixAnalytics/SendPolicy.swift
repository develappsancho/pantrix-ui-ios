/// When `ProductAnalytics` sends, how many events it keeps while it cannot, and how long it waits after a failure.
struct SendPolicy {
    /// How many events go in one send, and how many wait before they are sent without the timer.
    let batch: Int
    /// The longest an event waits before it is sent with what waits beside it.
    let every: Duration
    /// How many events are kept while they cannot be sent. Past it the oldest is dropped, and logged.
    let capacity: Int
    /// How long the first try again waits after a send that failed. Each failure after it doubles the wait.
    let firstRetry: Duration
    /// The longest a try again waits.
    let longestRetry: Duration

    /// Makes a policy. One that could never send, or would try again without a pause, stops the app where it is
    /// written: it is a mistake in the code, and not something that happens to a user.
    init(
        batch: Int = 20,
        every: Duration = .seconds(30),
        capacity: Int = 500,
        firstRetry: Duration = .seconds(1),
        longestRetry: Duration = .seconds(300)
    ) {
        precondition(batch > 0, "A batch holds at least one event: \(batch)")
        precondition(capacity >= batch, "The queue holds at least a batch: \(capacity) < \(batch)")
        precondition(every > .zero && firstRetry > .zero, "The timer and the first try again wait at all")
        precondition(longestRetry >= firstRetry, "The longest try again is no shorter than the first")
        self.batch = batch
        self.every = every
        self.capacity = capacity
        self.firstRetry = firstRetry
        self.longestRetry = longestRetry
    }

    /// How long the try again waits after so many failed sends in a row: `firstRetry`, doubled for each failure after
    /// the first, and `longestRetry` at most.
    func retry(after failures: Int) -> Duration {
        var wait = firstRetry
        // It stops at the longest: doubled on through a night without a network, the wait would overflow.
        for _ in 1..<max(failures, 1) where wait < longestRetry { wait *= 2 }
        return min(wait, longestRetry)
    }
}
