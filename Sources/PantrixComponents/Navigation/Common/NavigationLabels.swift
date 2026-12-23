/// Which destinations of a navigation bar or a rail write their name under their icon.
///
/// A destination that does not write its name is still called by it: a screen reader says it, and a tooltip shows it
/// while a pointer rests on the icon and after a long press.
public enum PantrixNavigationLabels: CaseIterable, Hashable, Sendable {
    /// Every destination writes its name: what a bar along the bottom and a rail do unless told otherwise.
    case always
    /// Only the destination that is shown writes its name, which comes in as its icon moves up to make room for it.
    /// Every destination keeps the room of a name, so that nothing beside them moves.
    case selected
    /// No destination writes its name: the icons alone, as an upright bar has them unless told otherwise.
    case never

    /// Whether a destination writes its name.
    func writes(_ isCurrent: Bool) -> Bool { self == .always || (self == .selected && isCurrent) }
}
