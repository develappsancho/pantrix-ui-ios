import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What a pie is drawn from, once its slices are counted and its words are known.
struct PieParts {
    let model: PieModel
    let look: ChartLook
    let strings: PantrixStrings
    /// How a value is written in the tooltip and to a screen reader, where the tooltip says.
    let format: ((Double) -> String)?
    let labels: PantrixChartDataLabels?
    let turn: PieTurn
    let hidden: Set<String>
    /// How much each slice counts for: nought for one that is taken out, or has no value to count.
    let amounts: [Double]
    private let whole: Double

    init(
        _ model: PieModel,
        hidden: Set<String>,
        _ look: ChartLook,
        _ strings: PantrixStrings,
        format: ((Double) -> String)?,
        labels: PantrixChartDataLabels?,
        turn: PieTurn
    ) {
        self.model = model
        self.hidden = hidden
        self.look = look
        self.strings = strings
        self.format = format
        self.labels = labels
        self.turn = turn
        amounts = model.slices.map { hidden.contains($0.key) ? 0 : $0.amount }
        whole = amounts.reduce(0, +)
    }

    func color(of index: Int) -> Color { look.paint.color(index, own: model.slices[index].color) }

    func pattern(of index: Int) -> PantrixChartPattern {
        .at(index, own: model.slices[index].pattern, isOn: look.hasPatterns)
    }

    /// The slice as it is handed to a tooltip and to a press: its value as the pie writes it, with its share of the
    /// whole after it. Nil for a slice that has no part of the pie.
    func point(_ index: Int) -> PantrixChartPoint? {
        guard amounts.indices.contains(index), amounts[index] > 0 else { return nil }
        return point(model.slices[index], amounts[index], color(of: index))
    }

    /// The slices one gathers, each as a point of its own: none for a slice that gathers none.
    func members(of index: Int) -> [PantrixChartPoint] {
        model.gathers(index) ? model.members.map { point($0, $0.amount, color(of: index)) } : []
    }

    private func point(_ slice: PantrixPieSlice, _ amount: Double, _ color: Color) -> PantrixChartPoint {
        let value = format?(amount) ?? strings.decimal(amount)
        return PantrixChartPoint(
            series: slice.key,
            name: slice.name,
            x: slice.key,
            label: slice.name,
            value: amount,
            text: "\(value) (\(strings.percent(amount / whole, fractionDigits: 1)))",
            color: color
        )
    }

    /// What a slice is to a screen reader: its name, its value and its share; and of one that gathers the smallest,
    /// each of those after it.
    func said(_ index: Int) -> String? {
        point(index).map { point in
            ([point] + members(of: index)).map { strings.named($0.name, $0.text) }
                .joined(separator: strings.sentenceSeparator)
        }
    }

    /// What is written about a slice: the value as the labels say, or its share of the whole, and outside the slice its
    /// name before that.
    func label(of index: Int, isOutside: Bool = false) -> String? {
        labels.map { labels in
            let text = labels.format?(amounts[index]) ?? strings.percent(whole > 0 ? amounts[index] / whole : 0)
            return isOutside ? "\(model.slices[index].name) \(text)" : text
        }
    }

    /// The legend's entries: every slice in its colour, and faint where it is taken out.
    var entries: [LegendEntry] {
        model.slices.enumerated().map { index, slice in
            LegendEntry(
                key: slice.key,
                name: slice.name,
                color: color(of: index),
                swatch: .patch(pattern(of: index)),
                isShown: !hidden.contains(slice.key)
            )
        }
    }
}

/// A pie as it lies in its box.
struct PieMarks: Marks {
    let parts: PieParts
    let size: CGSize
    let writing: Writing
    let geometry: PieGeometry
    let arcs: [PieArc]
    /// How large the words written about the slices are, where any are.
    let sizes: PieLabelSizes?

    /// The key the values of the slices are kept under while they are on their way.
    static let run = "slices"

    init(_ parts: PieParts, hole: Double, _ writing: Writing, in size: CGSize) {
        self.parts = parts
        self.size = size
        self.writing = writing
        let arcs = PieArc.all(parts.amounts, in: parts.turn)
        self.arcs = arcs
        let style = parts.look.style
        func geometry(_ room: CGSize = .zero) -> PieGeometry {
            PieGeometry(
                size: size,
                hole: hole,
                gap: style.sliceGap ?? 0,
                reach: style.selectedSliceOffset ?? 0,
                turn: parts.turn,
                room: room
            )
        }
        let plain = geometry()
        let sizes = parts.labels.map { labels in
            let indexes = parts.model.slices.indices
            return PieLabelSizes(
                position: labels.position,
                inside: indexes.map { parts.label(of: $0).map(writing.size) ?? .zero },
                outside: indexes.map { parts.label(of: $0, isOutside: true).map(writing.size) ?? .zero }
            )
        }
        self.sizes = sizes
        // With room about it for the words written outside it, where any are and the pie keeps no less than half its
        // size with that room kept; otherwise without, and those words are not written.
        if let sizes, arcs.contains(where: { sizes.isOutside(plain, $0) }) {
            let roomy = geometry(sizes.room)
            self.geometry = roomy.outer >= plain.outer / 2 ? roomy : plain
        } else {
            self.geometry = plain
        }
    }

    var look: ChartLook { parts.look }
    var isEmpty: Bool { arcs.isEmpty }
    var center: CGPoint { geometry.center }
    var hole: CGRect? { geometry.hole }

    private func index(of selection: PantrixChartSelection?) -> Int? {
        selection.flatMap { parts.model.index(of: $0.x) }
    }

    private func selection(_ index: Int) -> PantrixChartSelection {
        PantrixChartSelection(x: parts.model.slices[index].key)
    }

    var stops: [MarkStop] {
        // As much of the ring's width as a finger that feels for the slice finds it by.
        let side = max((geometry.outer - geometry.inner) * 0.6, 1)
        return arcs.map { arc in
            MarkStop(
                id: "Slice_\(arc.index + 1)",
                box: CGRect(about: geometry.middle(of: arc), size: CGSize(width: side, height: side)),
                said: parts.said(arc.index) ?? "",
                selection: selection(arc.index)
            )
        }
    }

    func mark(at place: CGPoint, isPointer: Bool) -> PantrixChartSelection? {
        geometry.arc(at: place, arcs).map { selection($0.index) }
    }

    /// The arrows go to the next slice round the pie and to the one before, through those that have a part of it.
    func next(from selection: PantrixChartSelection?, _ key: KeyEquivalent) -> PantrixChartSelection? {
        let drawn = arcs.map(\.index)
        let at = index(of: selection).flatMap(drawn.firstIndex)
        let next: Int? =
            switch key {
            case .rightArrow, .downArrow: placeRound(at, by: 1, of: drawn.count)
            case .leftArrow, .upArrow: placeRound(at, by: -1, of: drawn.count)
            case .home: drawn.isEmpty ? nil : 0
            case .end: drawn.isEmpty ? nil : drawn.count - 1
            default: nil
            }
        return next.map { self.selection(drawn[$0]) }
    }

    func point(of selection: PantrixChartSelection, near place: CGPoint?) -> PantrixChartPoint? {
        index(of: selection).flatMap(parts.point)
    }

    func said(_ selection: PantrixChartSelection) -> String? { index(of: selection).flatMap(parts.said) }

    /// The slice, and under the one that gathers the smallest each of those.
    func card(of selection: PantrixChartSelection) -> MarkCard? {
        guard let index = index(of: selection), let point = parts.point(index) else { return nil }
        let members = parts.members(of: index)
        return MarkCard(
            points: [point] + members,
            swatches: [.patch(parts.pattern(of: index))] + members.map { _ in .none }
        )
    }

    func corner(of card: CGSize, by selection: PantrixChartSelection) -> CGPoint {
        guard let arc = arcs.first(where: { $0.index == index(of: selection) }) else { return .zero }
        let gap = look.style.tooltipGap ?? 0
        return RoundTooltip(
            by: geometry.middle(of: arc),
            center: geometry.center,
            past: geometry.outer + geometry.reach + gap,
            gap: gap,
            hole: geometry.inner,
            size: size
        ).corner(of: card)
    }

    /// The slices, each cut with the texture it has, and the one that is pointed at standing out past the rim. While
    /// the pie comes in it opens from where its slices begin like a fan, every slice by the same share. A pie with
    /// nothing in it is a faint ring where its slices would lie, so that the chart is not a blank.
    func draw(on sheet: Sheet, _ moment: MarksMoment, pointed: PantrixChartSelection?) {
        let turn = parts.turn
        guard !arcs.isEmpty else {
            let ring = CGPath.ring(
                geometry.center,
                inner: geometry.inner,
                outer: geometry.outer,
                from: turn.start,
                sweep: turn.sweep,
                gap: 0
            )
            return sheet.fill(ring, look.tint(look.paint.grid))
        }
        let pulled = index(of: pointed)
        let now = PieArc.all(moment.values(Self.run, parts.amounts).map { $0 ?? 0 }, in: turn)
        let ground = look.tint(look.paint.ground)
        for arc in now {
            let path = CGPath.ring(
                geometry.center,
                inner: geometry.inner,
                outer: geometry.outer + (arc.index == pulled ? geometry.reach : 0),
                from: turn.start + (arc.start - turn.start) * moment.shown,
                sweep: arc.sweep * moment.shown,
                gap: geometry.gap
            )
            sheet.fill(path, look.tint(parts.color(of: arc.index)))
            sheet.pattern(parts.pattern(of: arc.index), over: path, in: ground)
        }
        // Written once the pie is whole: a slice that is still opening has no room to write on.
        if moment.shown >= 1 { sheet.labels(of: self, now, moment, pulled: pulled) }
    }
}
