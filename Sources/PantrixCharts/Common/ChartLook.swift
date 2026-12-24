import CoreGraphics
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// How a line goes from one point to the next.
public enum PantrixChartCurve: Hashable, Sendable, CaseIterable {
    /// Straight from point to point.
    case linear
    /// Rounded through the points, and never past them: between two points the line stays between their values, so it
    /// shows no peak and no dip that the values do not have.
    case smooth
    /// Level at each point's value, and stepping to the next halfway between the two.
    case step
    /// Stepping to a point's value at the point before it: level before each point.
    case stepBefore
    /// Level after each point, until the next: a value that holds until it changes.
    case stepAfter
}

/// What the room between a line and nought is filled with.
public enum PantrixChartFill: Hashable, Sendable, CaseIterable {
    /// Nothing: a line.
    case none
    /// A soft tint of the series' colour, the same from the line down.
    case solid
    /// The series' colour, fading from the line down to nothing at nought.
    case gradient
}

/// Whether a line is drawn whole or broken.
public enum PantrixChartDash: Hashable, Sendable, CaseIterable {
    /// A whole line.
    case solid
    /// A line of dashes.
    case dashed
    /// A line of dots.
    case dotted

    /// How long a dash is and how much room comes after it, for a line of a width that is drawn with round ends: a dash
    /// is as long as two of the line's widths between the rounds of its ends, and a dot is the two rounds alone. None
    /// for a line that is drawn whole.
    func lengths(for width: CGFloat) -> [CGFloat] {
        switch self {
        case .solid: []
        case .dashed: [width * 2, width * 3]
        case .dotted: [0.01, width * 2.5]
        }
    }
}

/// What marks a point of a line. Shapes tell series apart where colours alone would not.
public enum PantrixChartMarker: Hashable, Sendable, CaseIterable {
    /// No mark, but for a point that stands alone.
    case none
    /// A round mark.
    case circle
    /// A square mark.
    case square
    /// A square mark stood on one of its corners.
    case diamond
    /// A triangular mark.
    case triangle

    /// This mark about a point, as large as a circle that is `size` across: the shapes cover the same area, so that
    /// none of them weighs more on the eye than another. No mark is a point that stands alone, and a circle.
    func path(about center: CGPoint, size: CGFloat) -> CGPath {
        switch self {
        case .none, .circle:
            return CGPath(ellipseIn: CGRect(about: center, size: CGSize(width: size, height: size)), transform: nil)
        case .square:
            let side = size * 0.886
            return CGPath(rect: CGRect(about: center, size: CGSize(width: side, height: side)), transform: nil)
        case .diamond:
            let reach = size * 0.627
            return .polygon([
                CGPoint(x: center.x, y: center.y - reach), CGPoint(x: center.x + reach, y: center.y),
                CGPoint(x: center.x, y: center.y + reach), CGPoint(x: center.x - reach, y: center.y)
            ])
        case .triangle:
            let half = size * 1.347 / 2
            return .polygon([
                CGPoint(x: center.x, y: center.y - size * 0.778),
                CGPoint(x: center.x + half, y: center.y + size * 0.389),
                CGPoint(x: center.x - half, y: center.y + size * 0.389)
            ])
        }
    }
}

/// What a line does at a row that has no value.
public enum PantrixChartMissing: Hashable, Sendable, CaseIterable {
    /// The line stops before it and starts again after it.
    case gap
    /// The line goes on from the point before it to the point after it.
    case connect
    /// The row is taken to have the value nought.
    case zero
}

/// How the rings of a round chart are drawn, a `PantrixRadarChart`'s or a `PantrixPolarChart`'s: the lines that mark
/// its values about its middle.
public enum PantrixRadialGrid: Hashable, Sendable, CaseIterable {
    /// Straight from one spoke to the next: a web.
    case polygon
    /// Round.
    case circle
}

extension CGRect {
    init(about center: CGPoint, size: CGSize) {
        self.init(
            x: center.x - size.width / 2,
            y: center.y - size.height / 2,
            width: size.width,
            height: size.height
        )
    }

    init(left: CGFloat, top: CGFloat, right: CGFloat, bottom: CGFloat) {
        self.init(x: left, y: top, width: right - left, height: bottom - top)
    }

    var center: CGPoint { CGPoint(x: midX, y: midY) }
}

extension CGPath {
    static func polygon(_ corners: [CGPoint]) -> CGPath {
        let path = CGMutablePath()
        path.addLines(between: corners)
        path.closeSubpath()
        return path
    }
}
