import Foundation
import SwiftUI
import Testing
import UIKit

@testable import PantrixCharts
@testable import PantrixComponents
@testable import PantrixFoundation

/// What a chart counts before it draws anything.
struct ChartLogicTests {
    struct Row {
        let name: String
        let one: Double?
        let other: Double?
    }

    static let rows = [
        Row(name: "a", one: 10, other: 5), Row(name: "b", one: nil, other: 20), Row(name: "c", one: -4, other: 6)
    ]

    private func close(_ one: Double, _ other: Double, within: Double = 1e-6) -> Bool { abs(one - other) < within }

    // MARK: The part in view

    @Test func `a closer look keeps the place it is about where it is`() {
        let part = ClosedRange<Double>.whole.zoomed(by: 2, at: 0.25)
        #expect(close(part.share, 0.5))
        #expect(close((0.25 - part.lowerBound) / part.share, 0.25))
        #expect(part.zoomed(by: 0.1, at: 0.5) == .whole)
        #expect(ClosedRange<Double>.whole.zoomed(by: 1e9, at: 0.5, least: 0.1).share >= 0.1 - 1e-9)
    }

    @Test func `a part in view stays within the whole`() {
        let part = ClosedRange<Double>.window(0.2, 0.4)
        #expect(close(part.moved(by: -1).lowerBound, 0))
        #expect(close(part.moved(by: 9).upperBound, 1))
        #expect(close(part.moved(by: 9).share, 0.2))
        #expect(part.showing(0.3...0.35) == part)
        #expect(close(part.showing(0.6...0.7).upperBound, 0.7))
        #expect(close(part.centered(at: 0.5).middle, 0.5))
        #expect(part.startMoved(by: 0.5).share > 0)
        #expect(close(part.endMoved(by: 0.1).upperBound, 0.5))
    }

    // MARK: The axis

    @Test func `an axis ends at round values past what it shows`() {
        let scale = ValueScale.fitted(to: Extent([3, 187]), nil, steps: 4, fromNought: true)
        #expect(scale.least == 0 && scale.most == 200 && scale.step == 50)
        #expect(scale.marks == [0, 50, 100, 150, 200])
        #expect(scale.digits == 0)
        let small = ValueScale.fitted(to: Extent([0.12, 0.31]), nil, steps: 4, fromNought: false)
        #expect(small.digits == 2 && small.least <= 0.12 && small.most >= 0.31)
    }

    @Test func `an axis goes from the ends it is given and marks the values it is given`() {
        let ended = ValueScale.fitted(
            to: Extent([3, 8]),
            PantrixChartAxis(min: 0, max: 10),
            steps: 5,
            fromNought: false
        )
        #expect(ended.least == 0 && ended.most == 10)
        let own = ValueScale.fitted(
            to: Extent([3, 8]),
            PantrixChartAxis(values: [0, 5, 9]),
            steps: 5,
            fromNought: false
        )
        #expect(own.marks == [0, 5, 9])
        let none = ValueScale.fitted(to: nil, nil, steps: 4, fromNought: true)
        #expect(none.least == 0 && none.most == 1)
        let one = ValueScale.fitted(to: Extent([7]), nil, steps: 4, fromNought: false)
        #expect(one.least < 7 && one.most > 7)
    }

    @Test func `a second axis shares the lines of the first`() {
        let first = ValueScale.fitted(to: Extent([0, 300]), nil, steps: 3, fromNought: true)
        let second = first.beside(Extent([0.2, 0.5]), nil, fromNought: false)
        #expect(second.marks.count == first.marks.count)
        for (one, other) in zip(first.marks, second.marks) { #expect(close(first.share(one), second.share(other))) }
    }

    @Test func `a part of an axis is marked anew`() {
        let part = ValueScale.fitted(to: Extent([0, 100]), nil, steps: 4, fromNought: true).windowed(
            0.1...0.2,
            steps: 4
        )
        #expect(close(part.least, 10) && close(part.most, 20))
        #expect(part.marks.allSatisfy { $0 >= 10 && $0 <= 20 } && part.marks.count > 2)
    }

    // MARK: Time

    @Test func `the days of an axis start at the clock's midnights`() {
        let clock = ChartClock(offset: { _ in 3 * 3600 })
        let from = Double(PantrixDate(year: 2026, month: 6, day: 1).epochDays * 86_400 - 3 * 3600)
        let words = TimeWords(clock: clock, strings: .english, format: nil)
        let marks = words.marks(from: from, to: from + 4 * 86_400, places: .day) { $0.count <= 5 }
        #expect(marks.map(\.text) == ["Jun 1", "Jun 2", "Jun 3", "Jun 4", "Jun 5"])
        #expect(words.unit(of: marks.map(\.at)) == .day)
        // The sixth of June 2026 is a Saturday.
        let weekends = clock.weekends(from: from, to: from + 9 * 86_400)
        #expect(weekends == [(from + 5 * 86_400)...(from + 7 * 86_400)])
    }

    @Test func `moments are told by the finest unit they differ in`() {
        let words = TimeWords(clock: ChartClock(offset: { _ in 0 }), strings: .english, format: nil)
        #expect(words.unit(of: [0]) == .year)
        #expect(words.unit(of: [0, 86_400 * 31]) == .month)
        #expect(words.unit(of: [0, 3600]) == .minute)
        #expect(words.unit(of: [0, 1]) == .second)
        #expect(words.place(0, .day).contains("1970"))
        #expect(words.mark(3600, .hour) == "01:00")
    }

    // MARK: Series

    private func line(_ y: @escaping (Row) -> Double?) -> PantrixLineSeries<Row> {
        PantrixLineSeries(key: "line", name: "Line", data: Self.rows, x: { $0.name }, y: y)
    }

    private var stack: [any PantrixChartSeries] { [bar("one", \.one), bar("other", \.other)] }

    private func bar(_ key: String, _ y: @escaping (Row) -> Double?) -> PantrixBarSeries<Row> {
        PantrixBarSeries(key: key, name: key, data: Self.rows, x: { $0.name }, y: y, stack: "all")
    }

    @Test func `series of a stack stand on one another, each side of nought by itself`() {
        let model = CartesianModel(stack)
        let stand = Stand(model.runs)
        #expect(stand.levels[1].from == [10, 0, 0])
        #expect(stand.levels[1].to == [15, 20, 6])
        #expect(stand.levels[0].to == [10, nil, -4])
        #expect(stand.slots.count == 1)
        let shares = Stand(model.runs, isPercent: true)
        #expect(close(shares.levels[1].to[0] ?? 0, 1))
        #expect(Extent(model.runs) == Extent([-4, 20]))
    }

    @Test func `places are those the series name, in the order they are first named`() {
        let model = CartesianModel([line(\.one), bar("other", \.other)] as [any PantrixChartSeries])
        #expect(model.places == ["a", "b", "c"])
        #expect(model.index(of: "c") == 2 && model.index(of: "z") == nil)
        #expect(model.runs[0].values == [10, nil, -4])
        let row = PantrixLineSeries(
            key: "n",
            name: "N",
            data: [3, 1, 2],
            x: { (number: Int) in number },
            y: { (number: Int) in Double(number) }
        )
        let numbers = CartesianModel([row], isNumeric: true)
        #expect(numbers.numbers == [1, 2, 3])
    }

    @Test func `a long line is thinned and keeps its ends and its peaks`() {
        let points: [CGPoint] = (0..<10_000).map { index in
            let y: Double = index == 5_000 ? 900 : Double(index % 7)
            return CGPoint(x: Double(index) / 100, y: y)
        }
        let columns = PantrixChartDecimation.byColumns(points) { (point: CGPoint) in point }
        #expect(columns.count < 1_000 && columns.contains(points[5_000]))
        #expect(columns.first == points.first && columns.last == points.last)
        let triangles = PantrixChartDecimation.largestTriangles(points, keep: 200) { (point: CGPoint) in point }
        #expect(triangles.count == 200 && triangles.contains(points[5_000]))
    }

    @Test func `textures, dashes and marks are taken in turn where a chart draws patterns`() {
        #expect(PantrixChartPattern.at(0, own: nil, isOn: true) == .none)
        #expect(PantrixChartPattern.at(1, own: nil, isOn: true) == .diagonal)
        #expect(PantrixChartPattern.at(1, own: nil, isOn: false) == .none)
        #expect(PantrixChartPattern.at(0, own: .grid, isOn: false) == .grid)
        #expect(PantrixChartDash.at(1, own: nil, isOn: true) == .dashed)
        #expect(PantrixChartMarker.at(3, own: .none, isOn: true) == .circle)
        #expect(PantrixChartMarker.at(0, own: .none, isOn: true) == .none)
    }

    // MARK: Values on their way

    @Test func `values go from what is drawn to what they are`() {
        let motion = ValuesInMotion()
        #expect(!motion.move(to: ["a": [10]], at: ["x"]))
        #expect(motion.values("a", [10]) == [10])
        #expect(motion.move(to: ["a": [20]], at: ["x"]))
        #expect(motion.values("a", [20]) == [10])
        motion.draw(at: 0.5)
        #expect(motion.values("a", [20]) == [15])
        #expect(motion.move(to: ["a": [30]], at: ["x"]))
        #expect(motion.values("a", [30]) == [15])
        // A chart of other places is drawn as it is.
        #expect(!motion.move(to: ["a": [1]], at: ["y"]))
        #expect(motion.values("a", [1]) == [1])
    }

    @Test func `words go along with what they are about`() {
        var words = GlidingWords()
        let start = CGPoint(x: 0, y: 0)
        #expect(words.places([1: start], at: 0)[1] == start)
        #expect(words.places([1: CGPoint(x: 10, y: 20)], at: 0.5)[1] == CGPoint(x: 5, y: 10))
        #expect(words.places([1: CGPoint(x: 10, y: 20)], at: 1)[1] == CGPoint(x: 10, y: 20))
    }

    @Test func `a sign stands where the language has it`() {
        let font = UIFont.systemFont(ofSize: 40)
        func ink(_ isRightToLeft: Bool) -> [Int] {
            let words = Words("+١١١١", font: font, tracking: 0, height: 60, isRightToLeft: isRightToLeft)
            let sheet = Sheet(size: words.size)
            sheet.write(words, at: .zero, Tint(red: 0, green: 0, blue: 0))
            let image = UIImage(data: sheet.png(scale: 1))?.cgImage
            var bytes = [UInt8](repeating: 0, count: Int(words.size.width) * 60)
            let context = CGContext(
                data: &bytes,
                width: Int(words.size.width),
                height: 60,
                bitsPerComponent: 8,
                bytesPerRow: Int(words.size.width),
                space: CGColorSpaceCreateDeviceGray(),
                bitmapInfo: CGImageAlphaInfo.none.rawValue
            )
            context?.setFillColor(gray: 1, alpha: 1)
            context?.fill(CGRect(origin: .zero, size: words.size))
            if let image { context?.draw(image, in: CGRect(origin: .zero, size: words.size)) }
            // How many columns of each half have a level stroke: a plus has one, and an Arabic one has none.
            let wide = Int(words.size.width)
            return [0..<wide / 2, wide / 2..<wide].map { half in
                (0..<60).map { row in half.count { bytes[row * wide + $0] < 128 } }.max() ?? 0
            }
        }
        #expect(ink(false)[0] > ink(false)[1] && ink(true)[1] > ink(true)[0])
    }

    // MARK: Shades

    @Test func `a value is as far along a scale as its range among the steps`() {
        #expect(Shades.share(of: 50, from: 0, to: 100, steps: 0) == 0.5)
        #expect(Shades.share(of: 19, from: 0, to: 100, steps: 5) == 0)
        #expect(Shades.share(of: 100, from: 0, to: 100, steps: 5) == 1)
        #expect(Shades.share(of: 50, from: 0, to: 100, steps: 5) == 0.5)
        #expect(Shades.share(of: 7, from: 7, to: 7, steps: 0) == 1)
        #expect(Shades.share(of: -20, from: 0, to: 100, steps: 0) == 0)
    }

    @Test func `two colours are mixed as the eye sees them`() {
        let (white, black) = (Tint(red: 1, green: 1, blue: 1), Tint(red: 0, green: 0, blue: 0))
        let grey = white.mixed(with: black, 0.5)
        #expect(close(grey.red, 0.388, within: 0.01) && close(grey.red, grey.blue, within: 0.001))
        #expect(close(white.mixed(with: black, 0).red, 1, within: 0.001))
        #expect(white.ink == Tint(red: 0, green: 0, blue: 0) && black.ink == Tint(red: 1, green: 1, blue: 1))
    }
}
