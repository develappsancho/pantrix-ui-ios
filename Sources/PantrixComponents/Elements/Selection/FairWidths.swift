import CoreGraphics

/// How wide each of some parts side by side is in the room they share.
///
/// Parts that fit are as wide as they are. Where they do not, the narrow ones keep their width and the wide ones share
/// what is left, so that no short label is cut for the sake of a long one.
///
/// - Parameters:
///   - natural: How wide each is by itself.
///   - room: What they have together, or infinity for as much as they like.
///   - equal: Whether they share the room evenly, whatever they hold.
func fairWidths(_ natural: [CGFloat], room: CGFloat, equal: Bool) -> [CGFloat] {
    guard room < .infinity, !natural.isEmpty else { return natural }
    if equal { return natural.map { _ in room / CGFloat(natural.count) } }
    guard natural.reduce(0, +) > room else { return natural }
    var widths: [CGFloat?] = natural.map { _ in nil }
    var left = room
    while true {
        let open = widths.indices.filter { widths[$0] == nil }
        let share = open.isEmpty ? 0 : left / CGFloat(open.count)
        let fitting = open.filter { natural[$0] <= share }
        guard !fitting.isEmpty else { return widths.map { $0 ?? share } }
        for index in fitting {
            widths[index] = natural[index]
            left -= natural[index]
        }
    }
}
