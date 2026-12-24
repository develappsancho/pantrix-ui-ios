import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// A plot whose places go down its side and whose values go along its foot, as it stands on the screen, turned onto it
/// from a frame of its own, with what is written around it upright.
///
/// Beside the plot, at the side lines start at, go the places' names, each in the middle of its place, in a column as
/// wide as the widest of what is written and no wider than a third of the box; and at the box's edge their title,
/// turned to read up the side. Every place has its name where a line has room for each; where not, every second, or
/// third, and so on from the first, and the last always.
///
/// Under the plot go the marked values, each with its middle under its mark, as many as have room side by side, and
/// their title; over it the second axis' values and its title, where the chart has one.
extension PlotLayout {
    func turnedGeometry(_ words: PlotWords, _ scales: PlotScales) -> PlotGeometry {
        let sides = turnedSides(words, hasSecond: scales.second != nil)
        let values = valuesAcross(size.width - sides.near - metrics.reach, words, scales)
        let marked = words.writesValues ? values.marks.map { scales.write(values, $0) } : []
        let second = scales.second?(values)
        let markedSecond =
            words.writesSecond ? second.map { axis in axis.marks.map { scales.writeSecond(axis, $0) } } ?? [] : []
        // At the far side, what reaches past the last value: its mark, or half of what is written under it; and where
        // the values are written at their marks, room for the widest of what may be written past a mark's end.
        let widest = (marked + markedSecond).map(width).max() ?? 0
        let written = words.past.isEmpty ? 0 : self.widest(of: words.past.map { PlaceName($0) }) + metrics.labelGap
        let far = max(metrics.reach, widest / 2, written)
        let left = metrics.whole(isRightToLeft ? far : sides.near)
        let right = max(metrics.whole(size.width - (isRightToLeft ? sides.near : far)), left)
        let top = metrics.whole(sides.over)
        let bottom = max(metrics.whole(size.height - sides.under), top)
        let turn = PlotTurn(
            screen: CGRect(left: left, top: top, right: right, bottom: bottom),
            isRightToLeft: isRightToLeft
        )
        let whole = turn.plot.stretched(for: words.window, isRightToLeft: false)
        let places = turnedPlaces(words, turn.plot, whole)
        return PlotGeometry(
            plot: turn.plot,
            xs: places.xs,
            scale: values,
            valueLabels: marks(of: values, marked, turn.screen, y: turn.screen.maxY + metrics.labelGap),
            placeLabels: sideNames(words, places, turn.screen, width: sides.names),
            // Flat under the plot is the values' title; turned up the side, the places'.
            placeTitle: words.valueTitle.map { placeTitle($0, turn.screen) },
            valueTitle: words.placeTitle.map { sideTitle($0, turn.screen, isFar: false) },
            isRightToLeft: false,
            metrics: metrics,
            isBanded: words.isBanded,
            second: second,
            secondLabels: (second.map { marks(of: $0, markedSecond, turn.screen, y: top - metrics.labelGap - line) }
                ?? [])
                + [second == nil ? nil : words.secondTitle.map { titleOver($0, turn.screen) }].compactMap(\.self),
            secondTitle: nil,
            along: places.along,
            whole: whole,
            overall: scales.overall?.first ?? values,
            overallSecond: scales.overall?.second ?? second,
            turn: turn
        )
    }

    /// The room a turned plot keeps around it: the column of the names, at the side lines start at, over the plot and
    /// under it.
    private struct Sides {
        var names: CGFloat = 0
        var near: CGFloat
        var over: CGFloat
        var under: CGFloat
    }

    private func turnedSides(_ words: PlotWords, hasSecond: Bool) -> Sides {
        let gap = metrics.labelGap
        let isNamed = words.writesPlaces && !words.places.all.isEmpty
        func title(_ said: String?) -> CGFloat { said == nil ? 0 : line + gap }
        var sides = Sides(
            near: metrics.reach + title(words.placeTitle),
            over: max(
                metrics.reach,
                isNamed ? line / 2 : 0,
                (hasSecond && words.writesSecond ? line + gap : 0) + title(words.secondTitle)
            ),
            under: (words.writesValues ? line + gap : metrics.reach) + title(words.valueTitle)
        )
        if isNamed { sides.names = min(widest(of: besidePlaces(words, sides)), size.width / 3) }
        if sides.names > 0 { sides.near = sides.names + gap + title(words.placeTitle) }
        return sides
    }

    /// What is written beside the places: the widest of their names, or, where they stand by their values, what is
    /// written at their marks. Which marks have room goes by how tall the plot is, and not by how wide, which the
    /// column of what is written is still to say.
    private func besidePlaces(_ words: PlotWords, _ sides: Sides) -> [PlaceName] {
        guard words.along != nil else { return words.places.widestOnOneLine.map(\.onOneLine) }
        let bottom = max(size.height - sides.under, sides.over)
        let screen = CGRect(
            left: 0,
            top: metrics.whole(sides.over),
            right: size.width,
            bottom: metrics.whole(bottom)
        )
        let plot = PlotTurn(screen: screen, isRightToLeft: isRightToLeft).plot
        return turnedPlaces(words, plot, plot.stretched(for: words.window, isRightToLeft: false)).labels.map(\.name)
    }

    /// The axis of values for a plot about so wide: marked as the words say, or in as many steps as have room for the
    /// marked values written side by side under it. An axis marked at round values may have more marks than it is asked
    /// for: it is asked for fewer until they have room, and for two at the fewest.
    private func valuesAcross(_ width: CGFloat, _ words: PlotWords, _ scales: PlotScales) -> ValueScale {
        if words.marks > 0 { return scales.first(words.marks) }
        func apart(_ values: ValueScale) -> CGFloat {
            (values.marks.map { self.width(scales.write(values, $0)) }.max() ?? 0) + metrics.labelGap * 2
        }
        var steps = ValueScale.steps(along: width, apart: metrics.tickSpacing)
        var values = scales.first(steps)
        while apart(values) * CGFloat(max(values.marks.count - 1, 1)) > width, steps > 2 {
            steps = min(steps - 1, ValueScale.steps(along: width, apart: apart(values)))
            values = scales.first(steps)
        }
        return values
    }

    /// Where the places stand along their way in the turned plot's frame, where they go from its left whichever way
    /// lines go; and, for places that stand by their values, what is written at the round values they are marked at:
    /// one under another on the screen, across the frame, in it as wide as a line is tall.
    private func turnedPlaces(_ words: PlotWords, _ plot: CGRect, _ whole: CGRect) -> LaidPlaces {
        if let along = words.along, !along.at.isEmpty {
            let frame = PlotLayout(size: plot.size, metrics: metrics, isRightToLeft: false) { [measure] name in
                let size = measure(name)
                return CGSize(width: size.height, height: size.width)
            }
            return frame.along(along, whole, plot, isBanded: words.isBanded)
        }
        return LaidPlaces(
            xs: .even(whole, count: words.places.all.count, isRightToLeft: false, isBanded: words.isBanded),
            labels: []
        )
    }

    /// The names of the places in view, in a column beside the plot, each with its middle where its place is on the
    /// screen and its end against the plot: every one where each place is as tall as a line, and otherwise every so
    /// many from the first, with the last where it is in view.
    private func sideNames(_ words: PlotWords, _ places: LaidPlaces, _ screen: CGRect, width: CGFloat) -> [PlacedWords]
    {
        guard width > 0 else { return [] }
        var named: [(PlaceName, CGFloat)] = []
        if places.along != nil {
            named = places.labels.map { ($0.name, $0.x + measure($0.name).height / 2) }
        } else {
            let xs = places.xs
            let way = xs.count > 1 ? xs[1] - xs[0] : screen.height
            let every = way <= 0 ? xs.count : max(Int((line / way).rounded(.up)), 1)
            let first = xs.indices.lowest { xs[$0] >= -0.5 }
            let end = xs.indices.lowest { xs[$0] > screen.height + 0.5 }
            var chosen = Array(stride(from: (first + every - 1) / every * every, to: end, by: every))
            // The last, for which the one before it, nearer than every so many, gives way: unless that is the first.
            if (first..<max(first, end)).contains(xs.count - 1), chosen.last != xs.count - 1 {
                if chosen.last ?? 0 > 0 { chosen.removeLast() }
                chosen.append(xs.count - 1)
            }
            named = chosen.map { (words.places.all[$0].onOneLine, xs[$0]) }
        }
        return named.compactMap { name, along in
            name.shortened(to: width, width: self.width).map { short in
                PlacedWords(
                    short,
                    x: isRightToLeft
                        ? screen.maxX + metrics.labelGap : screen.minX - metrics.labelGap - self.width(short),
                    y: min(max(screen.minY + along - line / 2, 0), max(size.height - line, 0))
                )
            }
        }
    }

    /// The marked values of an axis across the plot, each with its middle at its mark.
    private func marks(of axis: ValueScale, _ marked: [String], _ screen: CGRect, y: CGFloat) -> [PlacedWords] {
        zip(axis.marks, marked).map { mark, text in
            let width = width(text)
            let along = axis.share(mark) * screen.width
            let x = isRightToLeft ? screen.maxX - along : screen.minX + along
            return PlacedWords(PlaceName(text), x: inside(x - width / 2, width: width), y: y)
        }
    }

    /// The title of a second axis of values, over its values in the middle of the plot, at the top of the box.
    private func titleOver(_ title: String, _ screen: CGRect) -> PlacedWords {
        let width = width(title)
        return PlacedWords(PlaceName(title), x: inside(screen.midX - width / 2, width: width), y: 0)
    }
}
