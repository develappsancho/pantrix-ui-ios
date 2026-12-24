import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// How the names of places are written under a plot: flat side by side, or turned back an eighth where more of them
/// have room so.
extension PlotLayout {
    private static let rootOfTwo = CGFloat(2).squareRoot()
    /// How far a name is turned, in degrees.
    private static let eighth: CGFloat = 45

    /// How far apart along the plot two turned names stand at the least: a line and a gap, across their slant.
    private var apart: CGFloat { (line + metrics.labelGap) * Self.rootOfTwo }

    /// The longest a turned name is written: one that would reach down further than a third of the box is cut short.
    private var longestTurned: CGFloat { max(size.height / 3 * Self.rootOfTwo - line, line) }

    /// How wide the widest of some names is written. Of a few, each is measured. Of more, the longest by their letters
    /// are, some different ones of them, and as many of those a letter shorter: a chart of a hundred thousand places
    /// does not lay out a hundred thousand names to learn how far apart to write a dozen.
    func widest(of names: [PlaceName]) -> CGFloat {
        if names.count <= 256 { return names.map(width).max() ?? 0 }
        func letters(_ name: PlaceName) -> Int { name.lines.map(\.utf16.count).max() ?? 0 }
        let longest = names.map(letters).max() ?? 0
        var measured: [Int: Set<PlaceName>] = [:]
        for name in names {
            let own = letters(name)
            if own >= longest - 1, measured[own, default: []].count < 16 { measured[own, default: []].insert(name) }
        }
        return measured.values.joined().map(width).max() ?? 0
    }

    /// How wide the widest name of the places is written, where they are names that are written.
    func widestPlace(_ words: PlotWords) -> CGFloat? {
        words.writesPlaces && words.along == nil && !words.places.isEmpty ? widest(of: words.places) : nil
    }

    /// Whether the names of the places are turned: where more of them have room turned than flat. Names alone are:
    /// moments and numbers are marked at round values that have room, and one place has all the room there is.
    func turnsPlaces(_ words: PlotWords, _ widest: CGFloat?) -> Bool {
        let count = words.places.count
        guard let widest, count >= 2 else { return false }
        let way = size.width / words.window.share / CGFloat(words.isBanded ? count : count - 1)
        return (apart / way).rounded(.up) < ((widest + metrics.labelGap) / way).rounded(.up)
    }

    /// How far the names of the places reach down from the plot's foot, the gap under the plot not counted: a line, or
    /// the tallest of them where a name has a second line under it; or, turned, as far as the widest of them does, each
    /// on one line.
    func placesHeight(_ words: PlotWords, _ widest: CGFloat?, turned: Bool) -> CGFloat {
        guard let widest else { return line }
        let isStacked = words.places.contains { $0.secondLine != nil }
        if turned {
            let longest = isStacked ? self.widest(of: words.places.map(\.onOneLine)) : widest
            return (min(longest, longestTurned) + line) / Self.rootOfTwo
        }
        return isStacked ? max(line, words.places.map { measure($0).height }.max() ?? 0) : line
    }

    /// The places that are written under the plot. Each has its middle under where it stands, moved in where it would
    /// stand out of the box; or, turned, it is turned back to end under where it stands, or from the right on to begin
    /// there. Where the widest of them, with room after it, is wider than the way from one place to the next, every
    /// second is written, or every third, and so on from the first.
    ///
    /// The first place and the last are written where they are in view, and one of those between that would stand on
    /// either of them is left out.
    func placeLabels(_ places: [PlaceName], _ xs: PlacesOnTheWay, _ plot: CGRect, turned: Bool) -> [PlacedWords] {
        guard !places.isEmpty else { return [] }
        let way = xs.count > 1 ? abs(xs[1] - xs[0]) : plot.width
        let needed = turned ? apart : widest(of: places) + metrics.labelGap
        let every = way <= 0 ? places.count : Int((needed / way).rounded(.up)).clamped(to: 1...places.count)
        func along(_ index: Int) -> CGFloat { isRightToLeft ? -xs[index] : xs[index] }
        let from = isRightToLeft ? -(plot.maxX + 0.5) : plot.minX - 0.5
        let to = isRightToLeft ? -(plot.minX - 0.5) : plot.maxX + 0.5
        let first = xs.indices.lowest { along($0) >= from }
        let end = xs.indices.lowest { along($0) > to }
        guard first < end else { return [] }
        let ends = Set([0, places.count - 1].filter { (first..<end).contains($0) })
        // Of every so many, those that are in view: the same ones are written wherever the view is moved to.
        let start = (first + every - 1) / every * every
        let chosen = Set(stride(from: start, to: end, by: every)).union(ends).sorted().compactMap { index in
            let name = places[index]
            let placed =
                turned
                ? self.turned(name.onOneLine, xs[index], plot, isEnd: ends.contains(index))
                : flat(name, xs[index], plot)
            return placed.map { (index, $0) }
        }
        return keptApart(chosen, ends, turned: turned)
    }

    private func flat(_ name: PlaceName, _ x: CGFloat, _ plot: CGRect) -> PlacedWords {
        let width = width(name)
        return PlacedWords(name, x: inside(x - width / 2, width: width), y: plot.maxY + metrics.labelGap)
    }

    /// A turned name, cut short where it is too long. One that would reach out of the box at the side it reaches down
    /// to is cut short to stay in it where it is of an end, and moved in where not one letter of it has room; any other
    /// is not written.
    private func turned(_ name: PlaceName, _ x: CGFloat, _ plot: CGRect, isEnd: Bool) -> PlacedWords? {
        // How far the words reach past where they are turned about.
        let past = line / 2 / Self.rootOfTwo
        let inside = isRightToLeft ? max(x, past) : min(x, size.width - past)
        let room = (isRightToLeft ? size.width - inside : inside) * Self.rootOfTwo - line / 2
        let longest = min(longestTurned, room)
        let whole = width(name)
        func placed(_ name: PlaceName, _ x: CGFloat) -> PlacedWords {
            PlacedWords(
                name,
                x: x,
                y: plot.maxY + metrics.labelGap + past,
                turn: isRightToLeft ? Self.eighth : -Self.eighth
            )
        }
        if whole <= longest { return placed(name, inside) }
        if isEnd || whole > longestTurned, let short = name.shortened(to: longest, width: width) {
            return placed(short, inside)
        }
        guard isEnd, let short = name.shortened(to: longestTurned, width: width) else { return nil }
        let reach = (width(short) + line / 2) / Self.rootOfTwo
        return placed(short, isRightToLeft ? size.width - reach : reach)
    }

    /// Of names, each with its place, those that stand on none before them, from the left: and the ends, the first
    /// place and the last, always, for which one before them that they would stand on gives way. Two that only touch,
    /// to half a point, stand on neither.
    private func keptApart(_ placed: [(Int, PlacedWords)], _ ends: Set<Int>, turned: Bool) -> [PlacedWords] {
        func clash(_ one: PlacedWords, _ next: PlacedWords) -> Bool {
            turned ? next.x - one.x < apart - 0.5 : one.x + width(one.name) + metrics.labelGap > next.x + 0.5
        }
        var kept: [(Int, PlacedWords)] = []
        for next in placed.sorted(by: { $0.1.x < $1.1.x }) {
            if ends.contains(next.0) {
                while let last = kept.last, !ends.contains(last.0), clash(last.1, next.1) { kept.removeLast() }
            }
            if kept.last.map({ !clash($0.1, next.1) }) ?? true { kept.append(next) }
        }
        return kept.sorted { $0.0 < $1.0 }.map(\.1)
    }
}
