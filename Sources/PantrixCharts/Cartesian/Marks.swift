import CoreGraphics
import PantrixComponents
import PantrixFoundation

/// A mark as it lies in a plot.
struct LaidMark {
    let mark: any PantrixChartMark
    /// What it covers: a band its rectangle, and a line one with no height or no width.
    let room: CGRect
    /// Whether it lies across the plot, at a value or between two, and not up it at a place.
    let isAcross: Bool

    var isLine: Bool { mark is PantrixChartReferenceLine }
}

/// A mark's words as they are written in a plot.
struct MarkWords {
    let text: String
    let room: CGRect
}

extension PlotGeometry {
    /// Where a mark lies in this plot, or nil where it has no place in it: a value past an end of its axis, a place the
    /// chart does not have.
    ///
    /// In a chart whose places stand by their values, moments or numbers, a mark stands at any value the plot covers, a
    /// place of the chart or not, and a band goes from a value to another.
    func lay(_ mark: any PantrixChartMark, _ model: CartesianModel) -> LaidMark? {
        switch mark {
        case let line as PantrixChartReferenceLine: lay(line, model)
        case let band as PantrixChartReferenceBand: band.levels.isEmpty ? layUp(band, model) : layAcross(band)
        default: nil
        }
    }

    private func lay(_ line: PantrixChartReferenceLine, _ model: CartesianModel) -> LaidMark? {
        if let value = line.y {
            // An axis whose own ends are named short of the value has no line for it.
            let level = read(by: line.axis).y(value)
            guard level >= plot.minY - 1, level <= plot.maxY + 1 else { return nil }
            return LaidMark(
                mark: line,
                room: CGRect(x: plot.minX, y: level, width: plot.width, height: 0),
                isAcross: true
            )
        }
        guard let named = line.x,
            let place = model.index(of: named).map({ xs[$0] }) ?? along?.read(named).flatMap({ x(of: $0) })
        else { return nil }
        return LaidMark(
            mark: line,
            room: CGRect(x: place, y: plot.minY, width: 0, height: plot.height),
            isAcross: false
        )
    }

    /// A band between two values: from one to the other, or from the one it has to the end of its axis, with the room
    /// the axis keeps past that end.
    private func layAcross(_ band: PantrixChartReferenceBand) -> LaidMark {
        let own = read(by: band.axis)
        let from = metrics.whole(own.yWithin(band.y1 ?? own.scale.least - own.scale.room))
        let to = metrics.whole(own.yWithin(band.y2 ?? own.scale.most + own.scale.room))
        return LaidMark(
            mark: band,
            room: CGRect(left: plot.minX, top: min(from, to), right: plot.maxX, bottom: max(from, to)),
            isAcross: true
        )
    }

    /// A band between two places: from one to the other, or from the one it has to the last place or from the first. In
    /// a chart whose places have bands it takes in the bands of both, and where they are points, half the way to the
    /// place on the other side of each.
    private func layUp(_ band: PantrixChartReferenceBand, _ model: CartesianModel) -> LaidMark? {
        func laid(_ left: CGFloat, _ right: CGFloat) -> LaidMark {
            let room = CGRect(left: metrics.whole(left), top: plot.minY, right: metrics.whole(right), bottom: plot.maxY)
            return LaidMark(mark: band, room: room, isAcross: false)
        }
        if let along {
            guard let from = band.x1.map(along.read) ?? along.from, let to = band.x2.map(along.read) ?? along.to,
                max(from, to) >= along.from, min(from, to) <= along.to
            else { return nil }
            let sides = [from, to].compactMap { x(of: $0.clamped(to: along.from...along.to)) }
            guard let left = sides.min(), let right = sides.max() else { return nil }
            return laid(left, right)
        }
        guard !xs.isEmpty, let first = band.x1.map(model.index) ?? 0,
            let last = band.x2.map(model.index) ?? xs.count - 1
        else { return nil }
        func around(_ index: Int) -> (CGFloat, CGFloat) {
            if isBanded { return (strip(index).minX, strip(index).maxX) }
            let x = xs[index]
            var sides = [index - 1, index + 1].filter(xs.indices.contains).map { (xs[$0] + x) / 2 }
            if sides.count == 1 { sides.append(2 * x - sides[0]) }
            if sides.isEmpty { sides = [x - plot.width / 2, x + plot.width / 2] }
            return (max(sides.min() ?? x, plot.minX), min(sides.max() ?? x, plot.maxX))
        }
        let ends = [around(first), around(last)]
        return laid(min(ends[0].0, ends[1].0), max(ends[0].1, ends[1].1))
    }

    /// The words of marks as they are written in this plot, in the marks' order: each at the first of its places where
    /// no words written before them stand, and at the first of them where they would stand on others at every one.
    func words(of marks: [LaidMark], measure: (String) -> CGSize) -> [MarkWords] {
        var written: [MarkWords] = []
        for laid in marks {
            guard let label = laid.mark.label else { continue }
            let size = measure(label)
            let boxes = places(of: laid, words: size).map { CGRect(origin: $0, size: size) }
            let free = boxes.first { box in !written.contains { $0.room.overlaps(box) } }
            written.append(MarkWords(text: label, room: free ?? boxes[0]))
        }
        return written
    }

    /// The places a mark's words may begin at in this plot, the one they are written at by themselves first.
    ///
    /// A line across the plot has them over it, and under it where it is too near the plot's top; the other of the two
    /// is their second place. A line up the plot has them beside it: after it, as lines go, or before it where they
    /// have no room after. A second place is one only where the words are inside the plot there. A band has them inside
    /// it, at its top.
    private func places(of laid: LaidMark, words: CGSize) -> [CGPoint] {
        let (pad, room) = (metrics.labelGap / 2, laid.room)
        func along(_ room: CGRect) -> CGFloat {
            let (left, right) = (room.minX + pad, room.maxX - pad - words.width)
            return switch laid.mark.labelPosition {
            case .start: isRightToLeft ? right : left
            case .center: room.midX - words.width / 2
            case .end: isRightToLeft ? left : right
            }
        }
        var places: [CGPoint] = []
        if !laid.isLine {
            places = [CGPoint(x: along(room), y: room.minY + pad)]
        } else if laid.isAcross {
            let x = along(plot)
            let over = CGPoint(x: x, y: room.minY - pad - words.height)
            let under = CGPoint(x: x, y: room.minY + pad)
            places = over.y < plot.minY ? [under, over] : [over, under]
        } else {
            let y: CGFloat =
                switch laid.mark.labelPosition {
                case .start: plot.maxY - pad - words.height
                case .center: plot.midY - words.height / 2
                case .end: plot.minY + pad
                }
            let after = isRightToLeft ? room.minX - pad - words.width : room.minX + pad
            let before = isRightToLeft ? room.minX + pad : room.minX - pad - words.width
            let hasRoom = after >= plot.minX && after + words.width <= plot.maxX
            places = (hasRoom ? [after, before] : [before, after]).map { CGPoint(x: $0, y: y) }
        }
        let whole = places.map { CGPoint(x: metrics.whole($0.x), y: metrics.whole($0.y)) }
        return Array(whole.prefix(1)) + whole.dropFirst().filter { CGRect(origin: $0, size: words).isWithin(plot) }
    }
}

extension CGRect {
    /// Whether this box is inside another, its edges on the other's at the most.
    func isWithin(_ other: CGRect) -> Bool {
        minX >= other.minX && minY >= other.minY && maxX <= other.maxX && maxY <= other.maxY
    }

    /// Whether this box and another have room in common, and do not only touch.
    func overlaps(_ other: CGRect) -> Bool {
        maxX > other.minX && other.maxX > minX && maxY > other.minY && other.maxY > minY
    }
}

extension Sheet {
    /// The marks that are drawn in front of the series, or behind them: each band in a tint of its colour, and each
    /// line over them.
    func marks(_ marks: [LaidMark], inFront: Bool, _ geometry: PlotGeometry, _ look: ChartLook) {
        let drawn = marks.filter { $0.mark.inFront == inFront }
        for laid in drawn where !laid.isLine {
            fill(
                laid.room,
                look.tint(laid.mark.color ?? look.paint.label).opacity(Double(look.style.markBandOpacity ?? 0))
            )
        }
        let width = look.style.markLineWidth ?? 0
        for laid in drawn {
            guard let mark = laid.mark as? PantrixChartReferenceLine, width > 0 else { continue }
            let room = laid.room
            var (from, to) = (room.origin, CGPoint(x: room.maxX, y: room.maxY))
            if laid.isAcross {
                from.y = geometry.metrics.crisp(room.minY, width: width)
                to.y = from.y
            } else {
                from.x = geometry.metrics.crisp(room.minX, width: width)
                to.x = from.x
            }
            // Dashes and dots are measured for a line with round ends; a whole line ends where the plot does.
            line(
                from: from,
                to: to,
                look.tint(mark.color ?? look.paint.label),
                width: width,
                cap: mark.dash == .solid ? .butt : .round,
                dash: mark.dash.lengths(for: width)
            )
        }
    }

    /// Over the series: what is written at each mark, on a plate of the tooltip's colour, and clear of the words of the
    /// marks before it.
    func words(of marks: [LaidMark], _ geometry: PlotGeometry, _ look: ChartLook, _ writing: Writing) {
        for words in geometry.words(of: marks, measure: { geometry.across(writing.size($0)) }) {
            upright(geometry, words.room) { corner in
                write(
                    writing.words(words.text),
                    onPlate: look.tint(look.paint.tooltipContainer),
                    at: corner,
                    look.tint(look.paint.label)
                )
            }
        }
    }
}
