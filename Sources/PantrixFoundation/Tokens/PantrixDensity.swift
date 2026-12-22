import CoreGraphics

/// How much air the interface has: `comfortable` unless the app gives its theme another.
///
/// It multiplies a style's heights, paddings, gaps and margins. Strokes, borders, icon sizes and type stay as they are.
public enum PantrixDensity: CaseIterable, Hashable, Sendable {
    /// Less air, 0.85 of it: for a pointer, which hits smaller targets. A touch target never shrinks below the
    /// system's.
    case compact
    /// The default: every style as it is.
    case comfortable
    /// More air, 1.15 of it, and touch targets as much larger.
    case spacious

    /// What the density multiplies a style's air by.
    public var scale: CGFloat {
        switch self {
        case .compact: 0.85
        case .comfortable: 1
        case .spacious: 1.15
        }
    }
}
