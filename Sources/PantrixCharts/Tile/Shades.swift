import PantrixComponents
import PantrixFoundation
import SwiftUI

extension ColorComponents {
    // lint:allow ColorOutsideTokens: it is a colour of the theme already, mixed
    var color: Color { Color(.sRGB, red: red, green: green, blue: blue, opacity: alpha) }

    /// This colour so much of the way to another, mixed in Oklab, where each step along looks as large as the next.
    func mixed(with other: ColorComponents, _ share: Double) -> ColorComponents {
        let (one, two) = (oklab, other.oklab)
        func along(_ part: KeyPath<Oklab, Double>) -> Double {
            one[keyPath: part] + (two[keyPath: part] - one[keyPath: part]) * share
        }
        return Oklab(l: along(\.l), a: along(\.a), b: along(\.b)).tint(alpha: alpha + (other.alpha - alpha) * share)
    }

    private var oklab: Oklab {
        func linear(_ part: Double) -> Double { part <= 0.04045 ? part / 12.92 : pow((part + 0.055) / 1.055, 2.4) }
        let (r, g, b) = (linear(red), linear(green), linear(blue))
        let l = cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
        let m = cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
        let s = cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
        return Oklab(
            l: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
        )
    }
}

private struct Oklab {
    let l: Double
    let a: Double
    let b: Double

    func tint(alpha: Double) -> Tint {
        func cubed(_ part: Double) -> Double { part * part * part }
        let long = cubed(l + 0.3963377774 * a + 0.2158037573 * b)
        let middle = cubed(l - 0.1055613458 * a - 0.0638541728 * b)
        let short = cubed(l - 0.0894841775 * a - 1.2914855480 * b)
        func written(_ part: Double) -> Double {
            let part = part.clamped(to: 0...1)
            return part <= 0.0031308 ? part * 12.92 : 1.055 * pow(part, 1 / 2.4) - 0.055
        }
        return Tint(
            red: written(4.0767416621 * long - 3.3077115913 * middle + 0.2309699292 * short),
            green: written(-1.2684380046 * long + 2.6097574011 * middle - 0.3413193965 * short),
            blue: written(-0.0041960863 * long - 0.7034186147 * middle + 1.7076147010 * short),
            alpha: alpha
        )
    }
}

/// The shades of a scale of colours: the colour a value is drawn in, in a heatmap's cell or a treemap's tile.
struct Shades {
    let scale: PantrixChartColorScale
    /// The values the first shade and the last stand for: the scale's own, or else the least and the most of the
    /// chart's values.
    let least: Double
    let most: Double
    let look: ChartLook
    private let base: Tint
    private let low: Tint?
    private let ground: Tint
    private let bands: [Tint]

    init(_ scale: PantrixChartColorScale, _ values: Extent?, _ look: ChartLook) {
        self.scale = scale
        self.look = look
        least = scale.min ?? values?.least ?? 0
        most = scale.max ?? values?.most ?? 1
        base = look.tint(scale.color ?? look.paint.series[0])
        low = scale.low.map(look.tint)
        let ground = look.tint(look.paint.ground)
        self.ground = ground
        bands = scale.bands.map { look.tint($0.color).composited(over: ground) }
    }

    /// The shade of what is so much of the way along the scale: from its `low` colour, where it names one, to its
    /// colour, and otherwise the more of the colour the further along. Either is laid on the chart's ground, so that a
    /// cell is opaque and its writing reads wherever the chart stands.
    func shade(at share: Double) -> Tint {
        (low.map { $0.mixed(with: base, share) } ?? base.opacity(0.12 + 0.88 * share)).composited(over: ground)
    }

    /// The shade of a value: of how far along the scale it is, or the colour of its band where the scale has bands.
    func shade(of value: Double) -> Tint {
        guard !bands.isEmpty else {
            return shade(at: Self.share(of: value, from: least, to: most, steps: scale.steps))
        }
        return bands[scale.bands.lastIndex { value >= $0.from } ?? 0]
    }

    /// How far along a scale a value is, and no further than its ends. On a scale of steps, which is cut into so many
    /// even ranges, a value is as far along as its range is among them. A scale of one step, and a scale whose two ends
    /// are one value, has everything at its most.
    static func share(of value: Double, from least: Double, to most: Double, steps: Int) -> Double {
        guard most > least, steps != 1 else { return 1 }
        let along = ((value - least) / (most - least)).clamped(to: 0...1)
        return steps > 1 ? min((along * Double(steps)).rounded(.down), Double(steps - 1)) / Double(steps - 1) : along
    }
}

/// A scale of colours, a heatmap's or a treemap's: a bar that goes from the shade of the least to the shade of the
/// most, with the two values written at its ends. Above the chart and under it it lies along the chart, the least where
/// lines start; beside it it stands, the most at its top, and is no longer than the chart leaves it between its two
/// values. A scale of steps is so many blocks, and any other one run of colour. A scale cut into bands writes each
/// band's name by its colour instead.
struct ScaleView: View {
    let shades: Shades
    let written: (Double) -> String
    let legend: PantrixChartLegend
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.layoutDirection) private var direction

    /// How long the bar is.
    nonisolated static let length: CGFloat = 120

    var body: some View {
        let gap = shades.look.style.swatchGap ?? 0
        let thick = shades.look.style.swatchSize ?? 0
        Group {
            if !shades.scale.bands.isEmpty {
                bands(gap)
            } else if legend.isBeside {
                VStack(spacing: gap) {
                    text(shades.most)
                    GeometryReader { bar(CGSize(width: thick, height: $0.size.height)) }
                        .frame(width: thick)
                        .frame(minHeight: 0, idealHeight: Self.length, maxHeight: Self.length)
                    text(shades.least)
                }
            } else {
                HStack(spacing: gap) {
                    text(shades.least)
                    bar(CGSize(width: Self.length, height: thick))
                    text(shades.most)
                }
                .frame(maxWidth: .infinity, alignment: Alignment(horizontal: along, vertical: .center))
            }
        }
        .accessibilityElement(children: .combine)
        .pantrixTestTag(shades.look.tag.map { "\($0).Legend" })
    }

    private var along: HorizontalAlignment {
        switch legend.alignment {
        case .start: .leading
        case .center: .center
        case .end: .trailing
        }
    }

    private func text(_ value: Double) -> some View { name(written(value)) }

    private func name(_ text: String) -> some View {
        PantrixText(text, style: theme.typography.caption, color: shades.look.paint.label, maxLines: 1)
    }

    private func bar(_ size: CGSize) -> some View {
        let sheet = Sheet(size: size)
        sheet.scale(shades, in: sheet.bounds, isUpright: legend.isBeside, direction == .rightToLeft)
        return SheetView(sheet: sheet)
    }

    /// Each band's colour and its name, one after another along the chart above it and under it, and one under another
    /// beside it.
    @ViewBuilder
    private func bands(_ gap: CGFloat) -> some View {
        let side = shades.look.style.swatchSize ?? 0
        let entries = ForEach(shades.scale.bands, id: \.self) { band in
            HStack(spacing: gap) {
                let sheet = Sheet(size: CGSize(width: side, height: side))
                let _ = sheet.fill(
                    sheet.bounds,
                    radius: shades.look.style.barRadius ?? 0,
                    shades.shade(of: band.from)
                )
                SheetView(sheet: sheet)
                name(band.name)
            }
        }
        if legend.isBeside {
            VStack(alignment: .leading, spacing: gap) { entries }
        } else {
            FlowLayout(spacing: gap * 2, lineSpacing: gap, alignment: along) { entries }
                .frame(maxWidth: .infinity, alignment: Alignment(horizontal: along, vertical: .center))
        }
    }
}

extension Sheet {
    /// The bar of a scale: its shades from its least to its most, along the bar from where lines start, or up it from
    /// its foot. A run that mixes two colours in Oklab is drawn through a shade at every eighth of the way, as the
    /// cells have it: a run from one colour straight to the other would mix them otherwise.
    func scale(_ shades: Shades, in box: CGRect, isUpright: Bool, _ isRightToLeft: Bool) {
        let radius = shades.look.style.barRadius ?? 0
        let steps = shades.scale.steps
        // Where the least stands: the bar's foot, or the end lines start at.
        let isReversed = isUpright || isRightToLeft
        guard steps > 1 else {
            let parts = shades.scale.low == nil ? 1 : 8
            let stops = (0...parts).map { part -> (at: CGFloat, tint: Tint) in
                let share = Double(part) / Double(parts)
                return (share, shades.shade(at: isReversed ? 1 - share : share))
            }
            let from = isUpright ? CGPoint(x: box.midX, y: box.minY) : CGPoint(x: box.minX, y: box.midY)
            let to = isUpright ? CGPoint(x: box.midX, y: box.maxY) : CGPoint(x: box.maxX, y: box.midY)
            return fill(.rounded(box, radius: radius), .gradient(from: from, to: to, stops: stops))
        }
        let length = isUpright ? box.height : box.width
        let block = (length - 2 * CGFloat(steps - 1)) / CGFloat(steps)
        for step in 0..<steps {
            let at = CGFloat(isReversed ? steps - 1 - step : step) * (block + 2)
            let (from, to) = (at.rounded(), (at + block).rounded())
            let own =
                isUpright
                ? CGRect(x: box.minX, y: box.minY + from, width: box.width, height: to - from)
                : CGRect(x: box.minX + from, y: box.minY, width: to - from, height: box.height)
            fill(own, radius: radius, shades.shade(at: Double(step) / Double(steps - 1)))
        }
    }

    /// A scale of colours as a chart's file has it, whatever side of the chart it stands at on the screen: under the
    /// chart, in the middle of the picture's width, the least where lines start; or each band's colour and its name.
    static func scale(
        _ shades: Shades,
        written: (Double) -> String,
        width: CGFloat,
        _ writing: Writing,
        isRightToLeft: Bool
    ) -> Sheet {
        let style = shades.look.style
        let (gap, thick, above) = (style.swatchGap ?? 0, style.swatchSize ?? 0, style.legendGap ?? 0)
        let ink = shades.look.tint(shades.look.paint.label)
        let bands = shades.scale.bands
        let names = (bands.isEmpty ? [shades.least, shades.most].map(written) : bands.map(\.name)).map {
            writing.words($0)
        }
        let tall = max(thick, names.map(\.size.height).max() ?? 0)
        let sheet = Sheet(size: CGSize(width: width, height: above + tall))
        let middle = above + tall / 2
        func write(_ words: Words, at x: CGFloat) {
            sheet.write(words, at: CGPoint(x: x.rounded(), y: middle - words.size.height / 2), ink)
        }
        let widths = names.map(\.size.width).reduce(0, +)
        guard !bands.isEmpty else {
            var x = max((width - widths - gap * 2 - ScaleView.length) / 2, 0).rounded()
            let (first, last) = isRightToLeft ? (names[1], names[0]) : (names[0], names[1])
            write(first, at: x)
            x += first.size.width + gap
            let bar = CGRect(x: x, y: middle - thick / 2, width: ScaleView.length, height: thick)
            sheet.scale(shades, in: bar, isUpright: false, isRightToLeft)
            write(last, at: bar.maxX + gap)
            return sheet
        }
        let count = CGFloat(bands.count)
        var x = max((width - widths - (thick + gap) * count - gap * 2 * (count - 1)) / 2, 0).rounded()
        for place in isRightToLeft ? bands.indices.reversed() : Array(bands.indices) {
            let swatch = CGRect(x: x, y: middle - thick / 2, width: thick, height: thick)
            sheet.fill(swatch, radius: style.barRadius ?? 0, shades.shade(of: bands[place].from))
            write(names[place], at: swatch.maxX + gap)
            x = swatch.maxX + gap + names[place].size.width + gap * 2
        }
        return sheet
    }
}

extension ChartSite {
    /// What stands about a chart whose parts are shaded by their values: at its side the scale they are read by.
    func frame(_ shades: Shades?, written: @escaping (Double) -> String) -> MarksFrame {
        var frame = MarksFrame(export: given.export, empty: given.empty)
        guard let shades, let legend = given.legend else { return frame }
        frame.legend = legend
        frame.side = AnyView(ScaleView(shades: shades, written: written, legend: legend))
        frame.under = { width in
            .scale(shades, written: written, width: width, writing, isRightToLeft: isRightToLeft)
        }
        return frame
    }

    /// A chart of rectangles in its place.
    func tiles(_ parts: any TileParts, label: String, frame: MarksFrame) -> MarksChart {
        MarksChart(look: look, label: given.label ?? label, pointing: pointing, writing: writing, frame: frame) {
            TileMarks(parts, in: $0, self)
        }
    }
}
