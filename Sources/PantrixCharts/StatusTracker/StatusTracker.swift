import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One block of a status tracker: what was the case at one step of a run, as a colour and a few words.
///
/// ```swift
/// PantrixStatusBlock("12 October: operational", color: theme.colors.success.color)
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

    /// - Parameters:
    ///   - name: What the block stands for, in words.
    ///   - color: The colour of the block, or nil for a step of which nothing is known.
    ///   - pattern: The texture the block is drawn with besides its colour, or nil for the tracker's way.
    public init(_ name: String, color: Color? = nil, pattern: PantrixChartPattern? = nil) {
        self.name = name
        self.color = color
        self.pattern = pattern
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
/// To a screen reader the row is its `accessibilityLabel`, then each block by its name, in the blocks' order. A row of
/// more than two hundred blocks is told by its label alone. In a language read from the right the first block stands at
/// the right, and the arrows go the way they point.
public struct PantrixStatusTracker: View {
    private let blocks: [PantrixStatusBlock]
    private let caption: Bool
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
        tagKey: String? = nil,
        onSelect: ((_ index: Int) -> Void)? = nil
    ) {
        self.blocks = blocks
        self.caption = caption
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
        ChartHost(given) { site in TrackerView(blocks: blocks, hasCaption: caption, site: site) }
    }
}

private struct TrackerView: View {
    let blocks: [PantrixStatusBlock]
    let hasCaption: Bool
    let site: ChartSite
    @State private var holder = MarksHolder()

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
                        patterns: patterns,
                        look: look,
                        size: size,
                        isRightToLeft: site.isRightToLeft
                    )
                }
                .frame(height: style.trackerHeight)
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

/// The blocks of a tracker as they stand in its row: each in its colour with round corners, and with one of them
/// pointed at, the others faint.
struct TrackerMarks: Marks {
    let blocks: [PantrixStatusBlock]
    let patterns: [PantrixChartPattern]
    let look: ChartLook
    let size: CGSize
    let isRightToLeft: Bool

    var isEmpty: Bool { blocks.isEmpty }
    var center: CGPoint { CGPoint(x: size.width / 2, y: size.height / 2) }

    private func index(_ selection: PantrixChartSelection?) -> Int? {
        (selection?.x.base as? Int).flatMap { blocks.indices.contains($0) ? $0 : nil }
    }

    private func box(_ index: Int, gap: CGFloat = 0) -> CGRect {
        .band(index, of: blocks.count, in: size, gap: gap, isRightToLeft)
    }

    var stops: [MarkStop] {
        guard blocks.count <= mostStops else { return [] }
        return blocks.enumerated().map { index, block in
            MarkStop(
                id: "Block_\(index + 1)",
                box: box(index),
                said: block.name,
                selection: PantrixChartSelection(x: index)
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
            let tint = look.tint(block.color ?? look.paint.grid)
            let path = CGPath.rounded(box(index, gap: look.style.barGap ?? 0), radius: look.style.barRadius ?? 0)
            sheet.fill(path, pointed == nil || pointed == index ? tint : tint.opacity(0.45))
            sheet.pattern(patterns[index], over: path, in: ground)
        }
    }
}
