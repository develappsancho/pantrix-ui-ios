/// What joins the last of a list's names to the ones before it.
public enum PantrixListConjunction: CaseIterable, Hashable, Sendable {
    /// All of them are meant: `a, b, and c`.
    case and
    /// One of them is meant: `a, b, or c`.
    case or
}
