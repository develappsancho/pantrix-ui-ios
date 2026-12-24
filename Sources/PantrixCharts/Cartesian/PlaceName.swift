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

/// The names of a chart's places, and what laying them out asks of all of them, which is looked for once: a chart of a
/// hundred thousand places is laid out again for each frame it is looked at closer in.
struct PlaceNames {
    let all: [PlaceName]
    /// The names one of which is the widest.
    let widest: [PlaceName]
    /// The same of the names on one line each, where some have a second line, and otherwise the same names.
    let widestOnOneLine: [PlaceName]
    /// One that has a second line under it, and is as tall as any, or nil where none has.
    let stacked: PlaceName?

    init(_ all: [PlaceName]) {
        self.all = all
        widest = Self.widest(among: all)
        stacked = all.first { $0.secondLine != nil }
        widestOnOneLine = stacked == nil ? widest : Self.widest(among: all.map(\.onOneLine))
    }

    /// The names of some that the widest is among. Of a few, it is any of them. Of more, the longest by their letters
    /// are, some different ones of them, and as many of those a letter shorter: a hundred thousand names are not laid
    /// out to learn how far apart to write a dozen.
    static func widest(among names: [PlaceName]) -> [PlaceName] {
        if names.count <= 256 { return names }
        func letters(_ name: PlaceName) -> Int { name.lines.map(\.utf16.count).max() ?? 0 }
        let longest = names.map(letters).max() ?? 0
        var kept: [Int: Set<PlaceName>] = [:]
        for name in names {
            let own = letters(name)
            if own >= longest - 1, kept[own, default: []].count < 16 { kept[own, default: []].insert(name) }
        }
        return Array(kept.values.joined())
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
