import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// A texture a chart's fill is drawn with besides its colour: what tells two series apart for a reader who cannot tell
/// their colours apart, on a screen, in the legend, in the tooltip and in a file the chart is exported as.
///
/// The texture is cut into the fill in the colour of what the chart stands on, as grooves are: a bar stays its colour,
/// with lines or dots across it.
///
/// Where a chart's style turns patterns on (`PantrixChartStyle.patterns`), each series, slice or tile that names none
/// takes one in turn: the first none, and the next ones in the order these are declared, from `diagonal`. One that
/// names a pattern has it, whether the chart's patterns are on or off; `none` keeps a fill plain.
public enum PantrixChartPattern: Hashable, Sendable, CaseIterable {
    /// No texture: the fill is its colour alone.
    case none
    /// Lines that rise from the left, a slash's way.
    case diagonal
    /// Dots in rows, every other row set half a step along.
    case dots
    /// Lines across.
    case horizontalLines
    /// Lines that rise from the left and lines that fall, crossing.
    case crosshatch
    /// Lines that fall from the left, a backslash's way.
    case diagonalReverse
    /// Lines up and down.
    case verticalLines
    /// Lines across and lines up and down.
    case grid
    /// Rows of zigzags.
    case zigzag

    /// The textures a series takes in turn, after the first's none.
    private static let inTurn = Array(allCases.dropFirst())

    /// The pattern of what stands at a place among its chart's series, slices or tiles.
    ///
    /// - Parameters:
    ///   - place: Its place, counted from nought. The first has none.
    ///   - own: The pattern it names, or nil.
    ///   - isOn: Whether the chart draws patterns.
    static func at(_ place: Int, own: PantrixChartPattern?, isOn: Bool) -> PantrixChartPattern {
        own ?? (isOn && place > 0 ? inTurn[(place - 1) % inTurn.count] : .none)
    }
}

extension PantrixChartDash {
    /// The dashes of the line at a place among its chart's lines: its own, and where it names none, its turn where the
    /// chart draws patterns, whole, dashed and dotted, and from the first again after the third.
    static func at(_ place: Int, own: PantrixChartDash?, isOn: Bool) -> PantrixChartDash {
        own ?? (isOn ? allCases[place % allCases.count] : .solid)
    }
}

extension PantrixChartMarker {
    /// The mark on the points of the line at a place among its chart's lines: its own where it has one, and where the
    /// chart draws patterns and the dashes have gone round once, a mark in turn: from the fourth line on, a circle on
    /// the fourth to the sixth, a square on the next three, and so on.
    static func at(_ place: Int, own: PantrixChartMarker, isOn: Bool) -> PantrixChartMarker {
        let round = place / PantrixChartDash.allCases.count
        guard own == .none, isOn, round > 0 else { return own }
        return allCases[1 + (round - 1) % (allCases.count - 1)]
    }
}

/// What the fills of a series are cut with: the texture of the fill at each place, and the colour of what the chart
/// stands on.
struct Texture {
    let ink: Tint
    let at: (_ place: Int) -> PantrixChartPattern

    static var none: Texture { Texture(ink: .clear) { _ in .none } }

    static func all(_ pattern: PantrixChartPattern, in ink: Tint) -> Texture { Texture(ink: ink) { _ in pattern } }
}

extension Sheet {
    /// Draws a pattern over a shape that is filled already.
    ///
    /// The texture is laid from the sheet's top left, so that two shapes of one series side by side have their lines
    /// and dots in step.
    ///
    /// - Parameters:
    ///   - pattern: The pattern. `none` draws nothing.
    ///   - shape: The shape.
    ///   - ink: The colour of what the chart stands on, cut into the fill as grooves are.
    func pattern(_ pattern: PantrixChartPattern, over shape: CGPath, in ink: Tint) {
        let room = shape.boundingBoxOfPath
        guard pattern != .none, room.width > 0, room.height > 0 else { return }
        clipped(to: shape) {
            let weave = Weave(room: room, ink: ink, sheet: self)
            switch pattern {
            case .none: break
            case .diagonal: weave.slanted(isRising: true)
            case .dots: weave.dots()
            case .horizontalLines: weave.across()
            case .crosshatch:
                weave.slanted(isRising: true)
                weave.slanted(isRising: false)
            case .diagonalReverse: weave.slanted(isRising: false)
            case .verticalLines: weave.down()
            case .grid:
                weave.across()
                weave.down()
            case .zigzag: weave.zigzags()
            }
        }
    }

    func pattern(_ pattern: PantrixChartPattern, over room: CGRect, in ink: Tint) {
        if pattern != .none { self.pattern(pattern, over: CGPath(rect: room, transform: nil), in: ink) }
    }
}

/// The lines, the dots and the zigzags of the patterns, over all of a room as far as they reach into it.
///
/// Each line stands at a whole number of steps and a half from the sheet's top left, and runs a little past the room,
/// which cuts it.
private struct Weave {
    let room: CGRect
    let ink: Tint
    let sheet: Sheet

    /// How far apart the lines and the dots are, how wide a line is, and how far round a dot.
    private static let step: CGFloat = 6
    private static let width: CGFloat = 1.25

    private func places(from first: CGFloat, to last: CGFloat, apart: CGFloat) -> [CGFloat] {
        let from = Int(((first - Self.width) / apart - 0.5).rounded(.up))
        let to = Int(((last + Self.width) / apart - 0.5).rounded(.down))
        return from > to ? [] : (from...to).map { (CGFloat($0) + 0.5) * apart }
    }

    private func draw(_ lines: [(CGPoint, CGPoint)]) {
        let path = CGMutablePath()
        for (start, end) in lines {
            path.move(to: start)
            path.addLine(to: end)
        }
        sheet.stroke(path, ink, width: Self.width, cap: .butt)
    }

    func across() {
        draw(
            places(from: room.minY, to: room.maxY, apart: Self.step).map {
                (CGPoint(x: room.minX, y: $0), CGPoint(x: room.maxX, y: $0))
            }
        )
    }

    func down() {
        draw(
            places(from: room.minX, to: room.maxX, apart: Self.step).map {
                (CGPoint(x: $0, y: room.minY), CGPoint(x: $0, y: room.maxY))
            }
        )
    }

    /// Lines that lean an eighth of a turn. They run a line's width past the room's top and bottom: an end square to a
    /// slanted line would leave a corner of it out at the room's edge.
    func slanted(isRising: Bool) {
        let apart = Self.step * 2.0.squareRoot()
        let (top, bottom) = (room.minY - Self.width, room.maxY + Self.width)
        if isRising {
            draw(
                places(from: room.minX + room.minY, to: room.maxX + room.maxY, apart: apart).map {
                    (CGPoint(x: $0 - bottom, y: bottom), CGPoint(x: $0 - top, y: top))
                }
            )
        } else {
            draw(
                places(from: room.minX - room.maxY, to: room.maxX - room.minY, apart: apart).map {
                    (CGPoint(x: $0 + top, y: top), CGPoint(x: $0 + bottom, y: bottom))
                }
            )
        }
    }

    func dots() {
        let (step, radius) = (Self.step, Self.width)
        let path = CGMutablePath()
        for row in Int(((room.minY - radius) / step).rounded(.down))...Int(((room.maxY + radius) / step).rounded(.up)) {
            let shift = row.isMultiple(of: 2) ? 0 : step / 2
            let first = Int(((room.minX - radius - shift) / step).rounded(.down))
            let last = Int(((room.maxX + radius) / step).rounded(.up))
            for column in first...last {
                let center = CGPoint(x: CGFloat(column) * step + shift, y: CGFloat(row) * step)
                path.addEllipse(in: CGRect(about: center, size: CGSize(width: radius * 2, height: radius * 2)))
            }
        }
        sheet.fill(path, ink)
    }

    /// Rows that go down half a step and up again every half step along, from a half step before the room to one after
    /// it: a row that ended at the room's edge would end askew.
    func zigzags() {
        let (step, half) = (Self.step, Self.step / 2)
        let first = Int((room.minX / step).rounded(.down)) * 2 - 1
        let last = Int((room.maxX / step).rounded(.up)) * 2 + 1
        let path = CGMutablePath()
        for row in Int(((room.minY - half) / step).rounded(.down))...Int((room.maxY / step).rounded(.up)) {
            path.addLines(
                between: (first...last).map { turn in
                    CGPoint(x: CGFloat(turn) * half, y: CGFloat(row) * step + (turn.isMultiple(of: 2) ? 0 : half))
                }
            )
        }
        sheet.stroke(path, ink, width: Self.width, cap: .butt, join: .miter)
    }
}
