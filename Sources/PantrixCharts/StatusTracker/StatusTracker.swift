import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One block of a status tracker: what was the case at one step of a run, as a colour and a few words.
///
/// ```swift
/// PantrixStatusBlock("12 October: operational", color: theme.colors.success.color)
/// ```
///
/// A block that is only partly what its colour says, a day half full, is filled so far from its foot:
///
/// ```swift
/// PantrixStatusBlock("13 October: 12 of 24 places taken", color: theme.colors.success.color, fraction: 0.5)
/// ```
public struct PantrixStatusBlock: Hashable, Sendable {
    /// What the block stands for, in words: its step and what was the case at it. Written under the row when the block
    /// is pointed at, and said to a screen reader.
    public var name: String
    /// The colour of the block. Left out, the block is in the colour of a chart's grid: a step of which nothing is
    /// known.
    public var color: Color?
    /// The texture the block is drawn with besides its colour. Left out, none, and where the tracker's patterns are on
    /// (`PantrixChartStyle.patterns`), the turn of its colour among the row's colours, in the order they first come: a
    /// status is one texture, as it is one colour, and the first status none.
    public var pattern: PantrixChartPattern?
    /// How much of the block is in its colour, from its foot up, from nought to one. The rest is in the colour of a
    /// chart's grid, as a block of which nothing is known. The name says the amount in words: nothing else tells a
    /// screen reader of it.
    public var fraction: Double

    /// - Parameters:
    ///   - name: What the block stands for, in words.
    ///   - color: The colour of the block, or nil for a step of which nothing is known.
    ///   - pattern: The texture the block is drawn with besides its colour, or nil for the tracker's way.
    ///   - fraction: How much of the block is in its colour, from its foot up, from nought to one.
    public init(_ name: String, color: Color? = nil, pattern: PantrixChartPattern? = nil, fraction: Double = 1) {
        precondition((0...1).contains(fraction), "A block is filled from nought to one: \(fraction)")
        self.name = name
        self.color = color
        self.pattern = pattern
        self.fraction = fraction
    }
}

/// A status tracker: a run of steps as a row of blocks, each in the colour of what was the case at it. The days a
/// service was up, the builds that passed: where the bad ones are is seen at a glance, and which they were is read by
/// pointing at them.
///
/// The `blocks` stand side by side from where lines start, each as wide as an even share of the row. The name of the
/// block that is pointed at is written under the row, beside a patch of its colour, unless `caption` says otherwise;
/// with a block pointed at, the others are drawn faint.
///
/// ```swift
/// PantrixStatusTracker(
///     blocks: days.map { PantrixStatusBlock("\($0.date): \($0.status)", color: color(of: $0.status)) },
///     accessibilityLabel: "Uptime, last thirty days",
///     tagKey: "uptime"
/// )
/// ```
///
/// A pointer over a block points at it; a finger does by a tap, and a tap on the block it points at lets go of it. With
/// the keyboard the row is one stop: the arrows go from block to block, Home and End to the first and the last, and
/// Escape lets go. A press, Return or the space bar on a block calls `onSelect`.
///
/// A line under the blocks of `highlighted` marks them as the ones that are meant, as the two weeks a page shows of the
/// month the row stands for. It is no selection: pointing at a block leaves it where it is.
///
/// To a screen reader the row is its `accessibilityLabel`, then each block by its name, in the blocks' order, a
/// highlighted one as selected. A row of more than two hundred blocks is told by its label alone. In a language read
/// from the right the first block stands at the right, and the arrows go the way they point.
public struct PantrixStatusTracker: View {
    private let blocks: [PantrixStatusBlock]
    private let caption: Bool
    private let highlighted: ClosedRange<Int>?
    private let given: ChartGiven

    /// - Parameters:
    ///   - blocks: The blocks, in the order they are read.
    ///   - caption: Whether the name of the block that is pointed at is written under the row. The line's room is kept
    ///     whether a block is pointed at or not, so that the row does not move.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button. The line
    ///     under the row is not in it.
    ///   - state: What the reader points at: the tracker's own where none is given. A block is pointed at by a
    ///     selection whose `x` is its place counted from nought.
    ///   - accessibilityLabel: What the row shows, in a few words, for a screen reader.
    ///   - style: This tracker's own changes to the theme's `PantrixChartStyle`.
    ///   - colors: This tracker's own colours, in place of the theme's.
    ///   - highlighted: The places of the blocks a line is drawn under, counted from nought, or nil for none: what of
    ///     the range the row has no blocks for is left out. The line is in the first of the chart's colours, and its
    ///     room is kept while a range is given, so that the row does not move as it changes.
    ///   - tagKey: The tracker's automation key: the tracker is `StatusTracker_<tagKey>`, and inside it are its row
    ///     `Blocks`, a block `Block_<number>` counted from one and the line under the row `Caption`.
    ///   - onSelect: Called with the place of the block that is pressed, counted from nought.
    public init(
        blocks: [PantrixStatusBlock],
        caption: Bool = true,
        export: PantrixChartExport? = nil,
        state: PantrixChartState? = nil,
        accessibilityLabel: String? = nil,
        style: PantrixChartStyle? = nil,
        colors: PantrixChartColors? = nil,
        highlighted: ClosedRange<Int>? = nil,
        tagKey: String? = nil,
        onSelect: ((_ index: Int) -> Void)? = nil
    ) {
        self.blocks = blocks
        self.caption = caption
        self.highlighted = highlighted
        given = ChartGiven(
            component: "StatusTracker",
            part: "block",
            export: export,
            state: state,
            label: accessibilityLabel,
            style: style,
            colors: colors,
            tagKey: tagKey,
            onSelect: onSelect.map { call in { call(Int($0.value)) } }
        )
    }

    public var body: some View {
        ChartHost(given) { site in
            TrackerView(blocks: blocks, highlighted: highlighted, hasCaption: caption, site: site)
        }
    }
}

private struct TrackerView: View {
    let blocks: [PantrixStatusBlock]
    let highlighted: ClosedRange<Int>?
    let hasCaption: Bool
    let site: ChartSite
    @State private var holder = MarksHolder()
    @Environment(\.displayScale) private var scale

    var body: some View {
        let (look, style) = (site.look, site.look.style)
        let patterns = blocks.patterns(isOn: look.hasPatterns)
        Exported(site: site, picture: picture) {
            VStack(alignment: .leading, spacing: style.legendGap) {
                MarksPlot(
                    look: look,
                    label: site.given.label ?? site.strings.chart,
                    part: "Blocks",
                    pointing: site.pointing,
                    writing: site.writing,
                    // A row of no blocks has nothing in it, and says nothing of that.
                    frame: MarksFrame(empty: { AnyView(EmptyView()) }),
                    holder: holder
                ) { size in
                    TrackerMarks(
                        blocks: blocks,
                        highlighted: highlighted,
                        patterns: patterns,
                        look: look,
                        size: size,
                        scale: scale,
                        isRightToLeft: site.isRightToLeft
                    )
                }
                .frame(height: (style.trackerHeight ?? 0) + (highlighted == nil ? 0 : TrackerMarks.markRoom))
                if hasCaption {
                    TrackerCaption(blocks: blocks, patterns: patterns, look: look, state: site.state)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .checkContrast("StatusTracker") { look.pairs }
        .pantrixTestTag(look.tag)
    }

    private func picture() -> ChartPicture? {
        guard let marks = holder.marks else { return nil }
        let sheet = Sheet(size: holder.size)
        marks.draw(on: sheet, MarksMoment(), pointed: nil)
        return ChartPicture(plot: sheet)
    }
}

/// The line under the row: the name of the block that is pointed at beside a patch of its colour, and the line's room
/// with nothing in it while none is. It is for the eye: a screen reader has the block's own box.
private struct TrackerCaption: View {
    let blocks: [PantrixStatusBlock]
    let patterns: [PantrixChartPattern]
    let look: ChartLook
    let state: PantrixChartState
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let index = (state.selection?.x.base as? Int).flatMap { blocks.indices.contains($0) ? $0 : nil }
        HStack(spacing: look.style.swatchGap) {
            if let index {
                SwatchView(
                    swatch: .patch(patterns[index]),
                    color: blocks[index].color ?? look.paint.grid,
                    look: look,
                    ground: look.paint.ground
                )
            }
            PantrixText(
                index.map { blocks[$0].name } ?? " ",
                style: theme.typography.footnote,
                color: look.paint.label,
                maxLines: 1
            )
        }
        .accessibilityHidden(true)
        .pantrixTestTag(look.tag.map { "\($0).Caption" })
    }
}

extension ClosedRange<Int> {
    /// What of the range is among some places, or nil where none of it is.
    fileprivate func clamped(within places: Range<Int>) -> ClosedRange? {
        let (first, last) = (Swift.max(lowerBound, places.lowerBound), Swift.min(upperBound, places.upperBound - 1))
        return first <= last ? first...last : nil
    }
}

extension [PantrixStatusBlock] {
    /// The textures of the blocks: each its own, and where it names none, the turn of its colour among the row's
    /// colours in the order they first come, where the tracker draws patterns.
    func patterns(isOn: Bool) -> [PantrixChartPattern] {
        var known: [Color?: Int] = [:]
        return map { block in
            let place = known[block.color] ?? known.count
            known[block.color] = place
            return .at(place, own: block.pattern, isOn: isOn)
        }
    }
}

/// The blocks of a tracker as they stand in its row: each in its colour with round corners, as far up as it is filled,
/// and with one of them pointed at, the others faint; and the line under those that are highlighted.
struct TrackerMarks: Marks {
    let blocks: [PantrixStatusBlock]
    var highlighted: ClosedRange<Int>?
    let patterns: [PantrixChartPattern]
    let look: ChartLook
    let size: CGSize
    /// How many pixels a point is.
    var scale: CGFloat = 1
    let isRightToLeft: Bool

    /// How far under the blocks the line of the highlighted ones runs, how thick it is, and the room it takes.
    private static let markGap: CGFloat = 3
    private static let markThickness: CGFloat = 2
    static let markRoom = markGap + markThickness

    /// The room of the blocks, whatever is drawn under them.
    private var row: CGSize {
        CGSize(width: size.width, height: max(0, size.height - (highlighted == nil ? 0 : Self.markRoom)))
    }

    var isEmpty: Bool { blocks.isEmpty }
    var center: CGPoint { CGPoint(x: size.width / 2, y: size.height / 2) }

    private func index(_ selection: PantrixChartSelection?) -> Int? {
        (selection?.x.base as? Int).flatMap { blocks.indices.contains($0) ? $0 : nil }
    }

    private func box(_ index: Int, gap: CGFloat = 0) -> CGRect {
        .band(index, of: blocks.count, in: row, gap: gap, isRightToLeft)
    }

    var stops: [MarkStop] {
        guard blocks.count <= mostStops else { return [] }
        return blocks.enumerated().map { index, block in
            MarkStop(
                id: "Block_\(index + 1)",
                box: box(index),
                said: block.name,
                selection: PantrixChartSelection(x: index),
                isSelected: highlighted?.contains(index) == true
            )
        }
    }

    func mark(at place: CGPoint, isPointer: Bool) -> PantrixChartSelection? {
        guard !blocks.isEmpty, size.width > 0 else { return nil }
        let along = (isRightToLeft ? size.width - place.x : place.x).clamped(to: 0...size.width) / size.width
        return PantrixChartSelection(x: min(Int(along * CGFloat(blocks.count)), blocks.count - 1))
    }

    /// The arrows go to the block the way they point, and stop at the row's two ends.
    func next(from selection: PantrixChartSelection?, _ key: KeyEquivalent) -> PantrixChartSelection? {
        guard !blocks.isEmpty else { return nil }
        let last = blocks.count - 1
        func step(_ by: Int) -> Int { index(selection).map { ($0 + by).clamped(to: 0...last) } ?? (by > 0 ? 0 : last) }
        let onwards = isRightToLeft ? -1 : 1
        switch key {
        case .rightArrow: return PantrixChartSelection(x: step(onwards))
        case .leftArrow: return PantrixChartSelection(x: step(-onwards))
        case .home: return PantrixChartSelection(x: 0)
        case .end: return PantrixChartSelection(x: last)
        default: return nil
        }
    }

    func point(of selection: PantrixChartSelection, near place: CGPoint?) -> PantrixChartPoint? {
        index(selection).map { index in
            let name = blocks[index].name
            return PantrixChartPoint(
                series: "\(index + 1)",
                name: name,
                x: index,
                label: name,
                value: Double(index),
                text: name,
                color: blocks[index].color
            )
        }
    }

    func said(_ selection: PantrixChartSelection) -> String? { index(selection).map { blocks[$0].name } }
    func card(of selection: PantrixChartSelection) -> MarkCard? { nil }
    func corner(of card: CGSize, by selection: PantrixChartSelection) -> CGPoint { .zero }

    func draw(on sheet: Sheet, _ moment: MarksMoment, pointed: PantrixChartSelection?) {
        let pointed = index(pointed)
        let ground = look.tint(look.paint.ground)
        for (index, block) in blocks.enumerated() {
            func shown(_ color: Color) -> Tint {
                pointed == nil || pointed == index ? look.tint(color) : look.tint(color).opacity(0.45)
            }
            let box = box(index, gap: look.style.barGap ?? 0)
            let path = CGPath.rounded(box, radius: look.style.barRadius ?? 0)
            let color = shown(block.color ?? look.paint.grid)
            guard block.fraction < 1 else {
                sheet.fill(path, color)
                sheet.pattern(patterns[index], over: path, in: ground)
                continue
            }
            // Its two parts meet at a pixel's edge, and neither shows through the other.
            let level = ((box.maxY - box.height * block.fraction) * scale).rounded() / scale
            let (above, below) = box.divided(atDistance: level - box.minY, from: .minYEdge)
            sheet.clipped(to: above) { sheet.fill(path, shown(look.paint.grid)) }
            sheet.clipped(to: below) {
                sheet.fill(path, color)
                sheet.pattern(patterns[index], over: path, in: ground)
            }
        }
        mark(on: sheet)
    }

    /// The line under the blocks that are highlighted, of those the row has.
    private func mark(on sheet: Sheet) {
        guard let marked = highlighted?.clamped(within: blocks.indices) else { return }
        let ends = [marked.lowerBound, marked.upperBound].map { box($0, gap: look.style.barGap ?? 0) }
        let (left, right) = (ends.map(\.minX).min() ?? 0, ends.map(\.maxX).max() ?? 0)
        let line = CGRect(x: left, y: row.height + Self.markGap, width: right - left, height: Self.markThickness)
        sheet.fill(line, radius: Self.markThickness / 2, look.tint(look.paint.color(0, own: nil)))
    }
}
