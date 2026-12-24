import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A sample of how a series is drawn, for a legend and a tooltip: a short run of its line with its dashes and its mark,
/// or a patch of its fill.
struct Swatch {
    var isPatch = false
    var dash = PantrixChartDash.solid
    var marker = PantrixChartMarker.none
    /// Whether a line runs through the mark. A series of points alone has none, and a sample with neither is an empty
    /// place: what keeps the rows of a tooltip in step where only the first has a sample.
    var hasLine = true
    /// The colour of the second half of a patch, for one of two halves: a series of candles, rising and falling.
    var split: Color?
    var pattern = PantrixChartPattern.none

    static let none = Swatch(hasLine: false)
    static func patch(_ pattern: PantrixChartPattern = .none) -> Swatch { Swatch(isPatch: true, pattern: pattern) }

    /// How tall a sample is: a patch is as wide as it is tall, in the middle of the sample's width.
    static let height: CGFloat = 12

    init(
        isPatch: Bool = false,
        dash: PantrixChartDash = .solid,
        marker: PantrixChartMarker = .none,
        hasLine: Bool = true,
        split: Color? = nil,
        pattern: PantrixChartPattern = .none
    ) {
        self.isPatch = isPatch
        self.dash = dash
        self.marker = marker
        self.hasLine = hasLine
        self.split = split
        self.pattern = pattern
    }

    /// The sample of a series of a chart with axes.
    init(_ run: SeriesRun, _ look: ChartLook) {
        if case .line(let series) = run.drawing {
            self.init(
                isPatch: series.fill != .none,
                dash: look.dash(of: run),
                marker: look.marker(of: run),
                pattern: look.pattern(of: run)
            )
        } else {
            self.init(isPatch: true, pattern: look.pattern(of: run))
        }
    }
}

extension Sheet {
    /// The sample of a series in a box.
    ///
    /// - Parameters:
    ///   - swatch: The sample.
    ///   - tint: The colour the series is drawn in.
    ///   - box: The box.
    ///   - look: How the chart is drawn.
    ///   - ground: What a texture is cut in.
    ///   - isRightToLeft: Whether the first half of a sample of two is at the right.
    func swatch(
        _ swatch: Swatch,
        _ tint: Tint,
        in box: CGRect,
        _ look: ChartLook,
        ground: Tint,
        isRightToLeft: Bool = false
    ) {
        if swatch.isPatch {
            let side = min(box.width, box.height)
            let square = CGRect(about: box.center, size: CGSize(width: side, height: side))
            let patch = CGPath.rounded(square, radius: 2)
            guard let split = swatch.split.map(look.tint) else {
                fill(patch, tint)
                return pattern(swatch.pattern, over: patch, in: ground)
            }
            let half = CGSize(width: side / 2, height: side)
            let left = CGRect(origin: square.origin, size: half)
            let right = CGRect(origin: CGPoint(x: square.midX, y: square.minY), size: half)
            clipped(to: isRightToLeft ? right : left) { fill(patch, tint) }
            clipped(to: isRightToLeft ? left : right) {
                fill(patch, split)
                pattern(swatch.pattern, over: patch, in: ground)
            }
            return
        }
        if swatch.hasLine {
            // Inside the box by half the line, whose round ends would stand out of it.
            let width = look.lineWidth
            line(
                from: CGPoint(x: box.minX + width / 2, y: box.midY),
                to: CGPoint(x: box.maxX - width / 2, y: box.midY),
                tint,
                width: width,
                cap: .round,
                dash: swatch.dash.lengths(for: width)
            )
        }
        if swatch.marker != .none {
            let mark = swatch.marker.path(about: box.center, size: look.markerSize)
            fill(mark, tint)
            if swatch.marker == .circle { pattern(swatch.pattern, over: mark, in: ground) }
        }
    }
}

/// Draws a sheet as a view of its size.
struct SheetView: View {
    let sheet: Sheet

    var body: some View {
        Canvas { context, _ in context.withCGContext { sheet.draw(in: $0) } }
            .frame(width: sheet.size.width, height: sheet.size.height)
            .allowsHitTesting(false)
            // It is drawn from the left whichever way lines go.
            .environment(\.layoutDirection, .leftToRight)
    }
}

/// The sample of a series, as wide as the style says.
struct SwatchView: View {
    let swatch: Swatch
    let color: Color?
    let look: ChartLook
    let ground: Color
    @Environment(\.layoutDirection) private var direction

    var body: some View {
        let sheet = Sheet(size: CGSize(width: look.style.swatchSize ?? 0, height: Swatch.height))
        if let color {
            sheet.swatch(
                swatch,
                look.tint(color),
                in: sheet.bounds,
                look,
                ground: look.tint(ground),
                isRightToLeft: direction == .rightToLeft
            )
        }
        return SheetView(sheet: sheet).accessibilityHidden(true)
    }
}
