/// What the user said of analytics: nothing is collected until they say yes.
enum Consent {
    /// Not asked yet: nothing is collected.
    case unknown
    /// Yes: the screen's events are collected and sent.
    case granted
    /// No: nothing is collected, and what waited was dropped when they said it.
    case denied
}
