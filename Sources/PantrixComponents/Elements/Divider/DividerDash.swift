import CoreGraphics

/// How a line is broken into dashes: a length of line, then a length of nothing, from the line's start, as a form's
/// actions or a list's rows are set apart by a dashed rule: `PantrixDivider(dash: PantrixDividerDash(3))`.
///
/// The dashes start at the line's start, which is its right in a language read from the right, and the last one is cut
/// where the line ends. Neither length follows the density: a dash is a mark, not air.
public struct PantrixDividerDash: Hashable, Sendable {
    /// How long each dash is.
    public let dash: CGFloat
    /// How long the room after each dash is.
    public let gap: CGFloat

    /// - Parameters:
    ///   - dash: How long each dash is.
    ///   - gap: How long the room after each dash is: as long as the dash unless given.
    public init(_ dash: CGFloat, gap: CGFloat? = nil) {
        let gap = gap ?? dash
        precondition(dash > 0 && gap > 0, "A dash and its gap are lengths, more than nothing: \(dash) and \(gap)")
        self.dash = dash
        self.gap = gap
    }

    var pattern: [CGFloat] { [dash, gap] }
}
