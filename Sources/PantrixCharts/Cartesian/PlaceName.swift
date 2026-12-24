import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What is written at a place: its words, and where the axis says more of it, what they are written in and a line under
/// them.
struct PlaceName: Hashable, ExpressibleByStringLiteral {
    var text: String
    var secondLine: String?
    /// What it is written in, or nil for the axis' own colour.
    var color: Color?
    var weight: Font.Weight?

    init(_ text: String) { self.text = text }

    init(stringLiteral text: String) { self.text = text }

    init(_ label: PantrixChartPlaceLabel) {
        func line(_ text: String) -> String { text.replacingOccurrences(of: "\n", with: " ") }
        text = line(label.text)
        secondLine = label.secondLine.map(line)
        color = label.color
        weight = label.weight
    }

    var lines: [String] { [text] + [secondLine].compactMap(\.self) }

    /// This name on one line, where names are turned or stand beside a turned plot: the second follows the first.
    var onOneLine: PlaceName {
        var name = self
        name.text = lines.joined(separator: " ")
        name.secondLine = nil
        return name
    }

    /// This name cut short to a room, or nil where not one letter of it fits.
    func shortened(to room: CGFloat, width: (PlaceName) -> CGFloat) -> PlaceName? {
        func saying(_ text: String) -> PlaceName {
            var name = onOneLine
            name.text = text
            return name
        }
        if width(self) <= room { return self }
        return PantrixCharts.shortened(onOneLine.text, to: room) { width(saying($0)) }.map(saying)
    }
}

/// A piece of writing and where its box begins: its left and its top.
struct PlacedWords: Equatable {
    var name: PlaceName
    var x: CGFloat
    var y: CGFloat
    /// How far it is turned, by degrees clockwise, about the point: the middle of its end, where it is turned back from
    /// the left, and of its start where it is turned on from the right.
    var turn: CGFloat = 0

    init(_ name: PlaceName, x: CGFloat, y: CGFloat, turn: CGFloat = 0) {
        self.name = name
        self.x = x
        self.y = y
        self.turn = turn
    }

    /// Where the box of words of a size begins, before it is turned.
    func corner(of size: CGSize) -> CGPoint {
        if turn == 0 { return CGPoint(x: x, y: y) }
        return CGPoint(x: turn < 0 ? x - size.width : x, y: y - size.height / 2)
    }

    /// The box the words cover: their own, or, turned, the one around them as they are turned about their point.
    func box(of size: CGSize) -> CGRect {
        let own = CGRect(origin: corner(of: size), size: size)
        guard turn != 0 else { return own }
        let transform = CGAffineTransform(translationX: x, y: y).rotated(by: turn * .pi / 180)
            .translatedBy(x: -x, y: -y)
        return own.applying(transform)
    }
}
