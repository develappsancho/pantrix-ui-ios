import PantrixComponents
import PantrixFoundation
import SwiftUI

/// One of the amounts a meter group sets side by side on its bar.
///
/// ```swift
/// PantrixMeterItem("photos", "Photos", 24)
/// ```
public struct PantrixMeterItem: Hashable, Sendable {
    /// What tells the item from the others of its group, and stays the same while its value changes. Written as a test
    /// tag's key is, in small letters and digits.
    public var key: String
    /// What the item is called, in the legend and to a screen reader.
    public var name: String
    /// How much of the bar the item takes, counted in what the bar's `max` is counted in. An item whose value is no
    /// number, or is not over nought, takes none of it, and keeps its name in the legend.
    public var value: Double?
    /// The colour the item is drawn in. Left out, it is the theme's chart colour for its place among the items.
    public var color: Color?
    /// The texture the item is drawn with besides its colour. Left out, none, and where the group's patterns are on
    /// (`PantrixChartStyle.patterns`), its turn by its place among the items: none for the first.
    public var pattern: PantrixChartPattern?

    /// - Parameters:
    ///   - key: What tells the item from the others of its group.
    ///   - name: What the item is called.
    ///   - value: How much of the bar the item takes, or nil for none.
    ///   - color: The colour the item is drawn in, or nil for the theme's chart colour of its place.
    ///   - pattern: The texture the item is drawn with besides its colour, or nil for the group's way.
    public init(
        _ key: String,
        _ name: String,
        _ value: Double?,
        color: Color? = nil,
        pattern: PantrixChartPattern? = nil
    ) {
        self.key = key
        self.name = name
        self.value = value
        self.color = color
        self.pattern = pattern
    }
}

/// A meter group: several amounts of one whole, side by side on one bar. What a storage is filled with, how a budget is
/// spent: the parts are read against each other and against what is left.
///
/// The bar is as long as `max`. Each of the `items` takes as much of it as its value, one after the other from where
/// lines start, in the theme's chart colour for its place unless it names its own; what no item takes shows the bar's
/// track. What the items come to past `max` is cut off at the bar's end.
///
/// ```swift
/// PantrixMeterGroup(
///     items: [
///         PantrixMeterItem("apps", "Apps", 16), PantrixMeterItem("photos", "Photos", 24),
///         PantrixMeterItem("system", "System", 10)
///     ],
///     max: 64,
///     format: { "\(Int($0)) GB" },
///     accessibilityLabel: "Storage",
///     tagKey: "storage"
/// )
/// ```
///
/// The `legend` writes each item's name with its value after it, beside a patch of its colour. It stands above the bar
/// or under it: a legend at the start is above, and one at the end under. Its entries are no switches here: a meter
/// group shows what it is given.
///
/// To a screen reader the bar is a picture with its `accessibilityLabel`, and the legend's entries say the items. A
/// group with no legend says the items with the bar. In a language read from the right the first item stands at the
/// right.
public struct PantrixMeterGroup: View {
    private let items: [PantrixMeterItem]
    private let max: Double
    private let format: ((Double) -> String)?
    private let given: ChartGiven

    /// - Parameters:
    ///   - items: The amounts, in the order they lie on the bar. Their keys tell them apart.
    ///   - max: How much the whole bar is: more than nought.
    ///   - format: How a value is written in the legend. Left out, it is written as a number in the theme's language.
    ///   - legend: Where the names of the items stand, above the bar or under it. Nil shows none.
    ///   - export: What lets the reader take the chart out of the app as a file, or nil for no such button. The legend
    ///     stands under the bar in the file.
    ///   - accessibilityLabel: What the bar measures, in a few words, for a screen reader.
    ///   - style: This group's own changes to the theme's `PantrixChartStyle`.
    ///   - colors: This group's own colours, in place of the theme's.
    ///   - tagKey: The group's automation key: the group is `MeterGroup_<tagKey>`, and inside it are its bar `Bar` and
    ///     the legend's entry of an item `Legend_<item's key>`.
    public init(
        items: [PantrixMeterItem],
        max: Double = 100,
        format: ((Double) -> String)? = nil,
        legend: PantrixChartLegend? = PantrixChartLegend(),
        export: PantrixChartExport? = nil,
        accessibilityLabel: String? = nil,
        style: PantrixChartStyle? = nil,
        colors: PantrixChartColors? = nil,
        tagKey: String? = nil
    ) {
        precondition(max.isFinite && max > 0, "The whole a meter group's bar is counts for more than nought: \(max)")
        precondition(
            Set(items.map(\.key)).count == items.count,
            "The items of a meter group are told apart by their keys, and two share one: \(items.map(\.key))"
        )
        self.items = items
        self.max = max
        self.format = format
        given = ChartGiven(
            component: "MeterGroup",
            part: "item",
            legend: legend,
            export: export,
            label: accessibilityLabel,
            style: style,
            colors: colors,
            tagKey: tagKey
        )
    }

    public var body: some View {
        ChartHost(given) { site in
            MeterView(meter: Meter(items, max: max, site.look, site.strings, format: format), site: site)
        }
    }
}

private struct MeterView: View {
    let meter: Meter
    let site: ChartSite
    @State private var holder = PlotHolder()

    var body: some View {
        let style = site.look.style
        // The legend's entries are no switches in a group.
        let legend = site.given.legend.map {
            PantrixChartLegend(position: $0.position, alignment: $0.alignment, toggles: false)
        }
        Exported(site: site, picture: picture) {
            VStack(spacing: style.legendGap) {
                if let legend, legend.leads { names(legend) }
                GeometryReader { proxy in
                    let _ = holder.size = proxy.size
                    SheetView(sheet: meter.sheet(proxy.size, isRightToLeft: site.isRightToLeft))
                }
                .frame(height: style.meterHeight)
                .accessibilityElement()
                .accessibilityLabel(meter.said(site.given.label ?? site.strings.chart, withItems: legend == nil))
                .accessibilityAddTraits(.isImage)
                .pantrixTestTag(site.look.tag.map { "\($0).Bar" })
                if let legend, !legend.leads { names(legend) }
            }
        }
        .accessibilityElement(children: .contain)
        .checkContrast("MeterGroup") { site.look.pairs }
        .pantrixTestTag(site.look.tag)
    }

    private func names(_ legend: PantrixChartLegend) -> some View {
        // Above the bar or under it, whatever side it is said to stand at.
        LegendView(
            entries: meter.entries,
            legend: PantrixChartLegend(
                position: legend.leads ? .top : .bottom,
                alignment: legend.alignment,
                toggles: false
            ),
            look: site.look
        ) { _ in }
    }

    private func picture() -> ChartPicture? {
        ChartPicture(
            plot: meter.sheet(holder.size, isRightToLeft: site.isRightToLeft),
            under: site.given.legend == nil
                ? nil
                : .legend(
                    meter.entries,
                    width: holder.size.width,
                    site.look,
                    site.writing,
                    isRightToLeft: site.isRightToLeft
                )
        )
    }
}

/// A group's items as they lie on its bar and as they are written.
struct Meter {
    /// A part of the bar, by shares of it.
    struct Part {
        let index: Int
        let from: Double
        let to: Double
    }

    let items: [PantrixMeterItem]
    /// The parts of the bar the items take, one after the other: what they come to past the bar's end is cut off there,
    /// and an item that counts for nothing has none.
    let parts: [Part]
    private let look: ChartLook
    private let strings: PantrixStrings
    private let format: ((Double) -> String)?

    init(
        _ items: [PantrixMeterItem],
        max: Double,
        _ look: ChartLook,
        _ strings: PantrixStrings,
        format: ((Double) -> String)?
    ) {
        self.items = items
        self.look = look
        self.strings = strings
        self.format = format
        var before = 0.0
        parts = items.enumerated().compactMap { index, item in
            let from = before / max
            before += item.value.flatMap { $0.isFinite && $0 > 0 ? $0 : nil } ?? 0
            let part = Part(index: index, from: from, to: min(before / max, 1))
            return part.to > part.from ? part : nil
        }
    }

    private func pattern(_ index: Int) -> PantrixChartPattern {
        .at(index, own: items[index].pattern, isOn: look.hasPatterns)
    }

    /// What an item says of itself: its name, and its value after it where it has one.
    private func said(_ item: PantrixMeterItem) -> String {
        guard let value = item.value, value.isFinite else { return item.name }
        return strings.named(item.name, format?(value) ?? strings.decimal(value))
    }

    /// The legend's entries: each item's name and value beside a patch of its colour.
    var entries: [LegendEntry] {
        items.enumerated().map { index, item in
            LegendEntry(
                key: item.key,
                name: said(item),
                color: look.paint.color(index, own: item.color),
                swatch: .patch(pattern(index)),
                isShown: true
            )
        }
    }

    /// What the bar says to a screen reader: what it measures and, with its items, each of them after it.
    func said(_ label: String, withItems: Bool) -> String {
        withItems && !items.isEmpty
            ? strings.named(label, items.map(said).joined(separator: strings.listSeparator)) : label
    }

    /// The bar: its track with round ends, and on it each part in its item's colour, a gap from the next.
    func sheet(_ size: CGSize, isRightToLeft: Bool) -> Sheet {
        let sheet = Sheet(size: size)
        let gap = look.style.sliceGap ?? 0
        let ground = look.tint(look.paint.ground)
        sheet.clipped(to: .rounded(sheet.bounds, radius: look.style.barRadius ?? 0)) {
            sheet.fill(sheet.bounds, look.tint(look.paint.grid))
            for (place, part) in parts.enumerated() {
                // Half a gap at each side where another part is: the first begins where the bar does, and the last ends
                // where its value does.
                let left = size.width * part.from + (place > 0 ? gap / 2 : 0)
                let right = size.width * part.to - (place < parts.count - 1 ? gap / 2 : 0)
                let box = CGRect(
                    x: isRightToLeft ? size.width - right : left,
                    y: 0,
                    width: max(right - left, 0),
                    height: size.height
                )
                sheet.fill(box, look.tint(look.paint.color(part.index, own: items[part.index].color)))
                sheet.pattern(pattern(part.index), over: box, in: ground)
            }
        }
        return sheet
    }
}
