import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The window the theme gives: the width class and the height class of the window the content is drawn in, its size and
/// how its device is folded. Nothing is set up for it: `PantrixTheme` provides it, and every view inside the theme
/// reads it from the environment, `@Environment(\.pantrixWindow)`.
///
/// It is the window, not the device and not the screen: an app in half of a split screen, or in an iPad window that was
/// made smaller, is as wide as that. A layout asks the class rather than the size. The examples on this page show the
/// window's answer as it is now: the values change when you turn the phone, or narrow and widen the window on an iPad.
/// The window selector in each card shows the same answers without touching the window: "Narrow", "Medium", "Short" and
/// "Wide" give that example a fixed window, and "Real" the app's. The four are in four different width classes:
/// `compact`, `medium`, `expanded` and `large`. On the selector of the examples that look at the fold, "Book", "Table"
/// and "Cover" stand too: the inner screen of an iPhone that folds, held half open with the fold upright in one and
/// lying across in the other, and its outer screen.
///
/// - **Five width classes.** `widthClass`: `compact` is narrower than 600 points, `medium` is from 600 points,
///   `expanded` from 840, `large` from 1200 and `extraLarge` from 1600. The classes are in order: "from this width on"
///   is a comparison, `widthClass >= .expanded`.
/// - **Three height classes.** `heightClass`: `compact` is shorter than 480 points, `medium` is from 480 points and
///   `expanded` from 900. A layout follows the width first; the height says when there is no room left to stack things.
/// - **Yes or no.** `isNarrow` says the width class is `compact`, and `isShort` that the height class is: a phone held
///   upright is narrow, one on its side is short.
/// - **A value by class.** `byWidth`, `byHeight` and `byPosture` pick a value by the window's class or its posture: a
///   number of columns, a spacing, a type style. A class left out takes the value of the class below it.
/// - **The short form.** A value a view wants without the window itself is given a name in an extension of
///   `PantrixWindow`, and is read by that name: `@Environment(\.pantrixWindow.formColumns)`.
/// - **The page's measures.** `theme.layout(for: window)` gives the page's margin (`margin`), the gutter between
///   columns (`gutter`), how many columns its grid has (`columns`) and how wide its content grows at the most
///   (`maxContentWidth`) by the window's class; the theme's density scales the air, and neither the columns nor the
///   widest.
/// - **Spanning columns.** `layout.spanWidth(available:span:)` is the width of a part a few columns wide;
///   `.maxContentWidth()` keeps content to the theme's widest, at the start or in the middle.
/// - **A threshold of your own.** A width none of the classes begins at is asked of `size.width`. Read by a name, as
///   the short form is, it draws the view again only when the window crosses that width.
/// - **Drawing again.** A view that reads `\.pantrixWindow` as a whole is drawn again at every change of the window,
///   its size too; one that reads a part of it, `\.pantrixWindow.widthClass`, only when that part changes.
/// - **Fold posture.** `posture` says how the device is folded: like a book (`isBook`), like a laptop on a table
///   (`isTabletop`), or flat. The theme reads it from the system on an iPhone that folds, from iOS 27.1 on; on every
///   other device it is flat.
/// - **Vertical bar.** `verticalBar` is the column the system keeps along one edge of the window for bars that stand
///   upright: on the iPhone Duo's outer screen, from iOS 27.1 on. Where the system keeps none it is nil.
///   `PantrixVerticalBarReader` gives the column in its content's own coordinates; `PantrixScaffold` puts the
///   navigation and the top bar's buttons there.
/// - **Breakpoints of your own.** Where the classes begin is `PantrixBreakpoints`; the widths and heights above are its
///   `standard`. A product gives a theme the window with breakpoints of its own, `PantrixTheme(window:)`.
enum AdaptiveWindowSamples: DemoSamples {
    static let api = [
        "EnvironmentValues.pantrixWindow", "PantrixWindow", "PantrixWindow.isNarrow", "PantrixWindow.isShort",
        "PantrixWindow.byWidth", "PantrixWindow.byHeight", "PantrixWindow.byPosture", "PantrixWindowWidthClass",
        "PantrixWindowHeightClass", "PantrixFoldOrientation", "PantrixBreakpoints", "PantrixThemeValues.layout",
        "PantrixLayout", "PantrixLayouts", "View.maxContentWidth", "PantrixWindowPosture", "PantrixWindowFold",
        "PantrixWindowVerticalBar", "PantrixVerticalBarReader"
    ]

    static let examples = [
        DemoExample("Width class and height class", windowed: true) { AdaptiveWindowClassesSample() },
        DemoExample("Is it narrow, is it short?", windowed: true) { AdaptiveWindowNarrowAndShortSample() },
        DemoExample("Number of columns by class", windowed: true) { AdaptiveWindowColumnsSample() },
        DemoExample("A value by height", windowed: true) { AdaptiveWindowBarHeightSample() },
        DemoExample("The short form: a value read by its name", windowed: true) { AdaptiveWindowResponsiveSample() },
        DemoExample("Layout measures", windowed: true) { AdaptiveWindowMeasuresSample() },
        DemoExample("A grid of columns", windowed: true) { AdaptiveWindowGridSample() },
        DemoExample("Parts spanning columns", windowed: true) { AdaptiveWindowSpansSample() },
        DemoExample("The content's widest", windowed: true) { AdaptiveWindowContentWidthSample() },
        DemoExample("A threshold that fits none of the classes", windowed: true) {
            AdaptiveWindowOwnThresholdSample()
        },
        DemoExample("The window's size", windowed: true) { AdaptiveWindowSizeSample() },
        DemoExample("Fold posture", windowed: true, folds: true) { AdaptiveWindowPostureSample() },
        DemoExample("The system's vertical bar", windowed: true, folds: true) { AdaptiveWindowVerticalBarSample() },
        DemoExample("What a layout would pick in this window", windowed: true, folds: true) {
            AdaptiveWindowLayoutChoiceSample()
        },
        DemoExample("A window classed by breakpoints of its own", windowed: true) { AdaptiveWindowBreakpointsSample() },
        DemoExample("Your own breakpoints and layout measures", windowed: true) { AdaptiveWindowOwnLayoutsSample() }
    ]
}

/// The window stands in the environment, `\.pantrixWindow`; a layout asks its class. On a phone held upright the width
/// is `compact`; on most phones turned on their side the width becomes `expanded` and the height `compact`. An iPad's
/// window is `large` from 1200 points: make it narrower, and the classes change one after another. In the card's window
/// selector "Narrow" shows a `compact` width, "Medium" a `medium` one, "Short" an `expanded` one and "Wide" a `large`
/// one; the height is `compact` in "Short", `expanded` in "Medium" and `medium` in the other two.
///
/// This view reads the two classes and not the window as a whole, so it is drawn again only when a class changes: while
/// the window grows and shrinks inside a class, the example stays as it is. The last line looks at the height class: a
/// window whose height is `compact` has no room for a bar at the bottom.
private struct AdaptiveWindowClassesSample: View {
    @Environment(\.pantrixWindow.widthClass) private var widthClass
    @Environment(\.pantrixWindow.heightClass) private var heightClass

    var body: some View {
        let (width, height) = ("\(widthClass)", "\(heightClass)")
        PantrixText(String(localized: "Width class: \(width)"), tagKey: "width_class")
        PantrixText(String(localized: "Height class: \(height)"), tagKey: "height_class")
        PantrixText(
            heightClass == .compact
                ? String(localized: "By the height: no bar at the bottom")
                : String(localized: "By the height: a bar at the bottom"),
            tagKey: "bars_by_height"
        )
    }
}

/// `isNarrow` says the width class is `compact`, as a phone held upright is: it is the question of the layout of one
/// pane, with its navigation along the bottom. `isShort` says the height class is `compact`, as a phone on its side is;
/// such a window is often wide, but has no height to stack bars in along the bottom.
///
/// On a phone held upright the first says yes and the second no; turn the phone on its side and on most phones it is
/// the other way round. On an iPad the first answer changes when the window is made narrower than 600 points. In the
/// card's window selector "Narrow" says yes to the first and "Short" to the second; "Medium" and "Wide" say no to both.
/// For "from this width on", compare the class: `widthClass >= .expanded`.
private struct AdaptiveWindowNarrowAndShortSample: View {
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        PantrixText("isNarrow: \(window.isNarrow.inWords)", tagKey: "is_narrow")
        PantrixText("isShort: \(window.isShort.inWords)", tagKey: "is_short")
    }
}

extension Bool {
    /// The answer in a word.
    fileprivate var inWords: String { self ? String(localized: "yes") : String(localized: "no") }
}

/// `byWidth` picks a value by the window's width class. Here it is the number of columns: with
/// `byWidth(compact: 2, medium: 4)` the boxes stand two to a row in a narrow window, and all four side by side from 600
/// points on. A class left out takes the value of the class below it: `expanded` and those after it are 4 too. Try
/// "Narrow" and "Wide" in the card's window selector, turn the phone, or narrow an iPad's window to under 600 points:
/// the arrangement changes.
///
/// The gap between the boxes, at their sides and under them alike, is the theme's gutter:
/// `theme.layout(for: window).gutter`.
private struct AdaptiveWindowColumnsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        let columns = window.byWidth(compact: 2, medium: 4)
        let gutter = theme.layout(for: window).gutter
        let figures = SummaryFigure.all
        Grid(horizontalSpacing: gutter, verticalSpacing: gutter) {
            ForEach(Array(stride(from: 0, to: figures.count, by: columns)), id: \.self) { first in
                GridRow {
                    ForEach(figures[first..<min(first + columns, figures.count)]) { SummaryCard(figure: $0) }
                }
            }
        }
    }
}

/// A figure of a summary: what is counted, and how many there are.
private struct SummaryFigure: Identifiable {
    let id: Int
    let name: String
    let count: String

    static var all: [SummaryFigure] {
        [
            SummaryFigure(id: 0, name: String(localized: "Apps"), count: "12"),
            SummaryFigure(id: 1, name: String(localized: "Builds"), count: "48"),
            SummaryFigure(id: 2, name: String(localized: "Testers"), count: "310"),
            SummaryFigure(id: 3, name: String(localized: "Invites"), count: "5")
        ]
    }
}

/// A figure in a box as wide as its column.
private struct SummaryCard: View {
    @Environment(\.pantrixTheme) private var theme
    let figure: SummaryFigure

    var body: some View {
        PantrixCard(variant: .filled, tagKey: "kpi_\(figure.id)") {
            VStack(alignment: .leading, spacing: 0) {
                PantrixText(figure.count, style: theme.typography.title)
                PantrixText(figure.name, style: theme.typography.footnote)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// `byHeight` does the same with the height class: it makes a value smaller where height is scarce. Here it is a bar's
/// height: 44 points in a short window, 56 points in the others. Pick "Short" in the card's window selector, or turn
/// the phone on its side, and the bar gets lower.
private struct AdaptiveWindowBarHeightSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        let barHeight = window.byHeight(compact: 44, medium: 56)
        PantrixSurface(color: theme.colors.primary.container) {
            PantrixText(String(localized: "byHeight: a bar \(barHeight) points tall"), tagKey: "by_height")
                .padding(.horizontal, theme.spacing.md)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .frame(height: CGFloat(barHeight))
    }
}

/// A value a view wants without the window itself is given a name in an extension of `PantrixWindow`, and the view
/// reads it by that name in one line: `@Environment(\.pantrixWindow.formColumns)`. Here it is the number of columns of
/// a form: 1 in `compact`, 2 from `medium` on, 3 from `large` on. `expanded` is left out and takes the value of
/// `medium`, and `extraLarge` that of `large`. In the card's window selector "Narrow" says 1 column, "Medium" and
/// "Short" 2, and "Wide" 3.
///
/// The view is drawn again when the value changes, and not as the window is resized within a class. The name can be
/// read by every view that lays the same form out, and the rule stands in one place.
private struct AdaptiveWindowResponsiveSample: View {
    @Environment(\.pantrixWindow.formColumns) private var formColumns

    var body: some View {
        PantrixText(String(localized: "formColumns: a \(formColumns)-column form"), tagKey: "responsive")
    }
}

extension PantrixWindow {
    /// How many columns a form has.
    fileprivate var formColumns: Int { byWidth(compact: 1, medium: 2, large: 3) }
}

/// `theme.layout(for: window)` gives the page's measures for this window's class; they are not chosen by hand. `margin`
/// is the room at the page's sides: 16 on a phone, 24 from 600 points, 32 from 1200 points. Every page of this app pads
/// its content by it; as the window grows, the page's edges open. `gutter` is the room between columns and between
/// panes side by side: 16, and 24 from 840 points. `columns` is how many columns the grid has: 4, 8 from 600 points, 12
/// from 840 points. `maxContentWidth` is how wide the content grows at the most: nil, which is without a bound, up to
/// 1200 points, then 1040. Try "Narrow" and "Wide" in the card's window selector: the numbers grow.
///
/// The margin and the gutter are air: the theme's density scales them with the spacing scale. The columns are a count
/// and the widest is a measure of the content; the density does not change them. Change the density in "Settings": the
/// first two numbers change.
private struct AdaptiveWindowMeasuresSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        let layout = theme.layout(for: window)
        PantrixText(
            String(localized: "margin: \(layout.margin.wholePoints) points at the page's sides"),
            tagKey: "layout_margin"
        )
        PantrixText(
            String(localized: "gutter: \(layout.gutter.wholePoints) points between columns"),
            tagKey: "layout_gutter"
        )
        PantrixText(String(localized: "columns: a grid of \(layout.columns) columns"), tagKey: "layout_columns")
        PantrixText(
            layout.maxContentWidth.map { String(localized: "maxContentWidth: \($0.wholePoints) points") }
                ?? String(localized: "maxContentWidth: no bound"),
            tagKey: "layout_max_content_width"
        )
    }
}

extension CGFloat {
    /// The nearest whole number, as a measure in points is written.
    fileprivate var wholePoints: String { String(Int(rounded())) }
}

/// The page's grid: each strip a column, the theme's gutter between them. `layout.columns` is 4 on a phone, 8 from 600
/// points and 12 from 840 points; the columns share the room inside the page's margins. Try "Narrow", "Medium" and
/// "Wide" in the card's window selector: the number of strips changes.
private struct AdaptiveWindowGridSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        let layout = theme.layout(for: window)
        let widthClass = "\(window.widthClass)"
        let primary = theme.colors.primary
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            HStack(spacing: layout.gutter) {
                ForEach(1...layout.columns, id: \.self) { column in
                    PantrixText("\(column)", style: theme.typography.caption, color: primary.onContainer)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(primary.container, in: theme.shapes.sm)
                }
            }
            .frame(height: 96)
            PantrixText(
                String(
                    localized: """
                        \(widthClass): \(layout.columns) columns, \(layout.gutter.wholePoints) points between them
                        """
                ),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary,
                tagKey: "grid_columns"
            )
        }
    }
}

/// `layout.spanWidth(available:span:)` gives the width of a part a few columns wide: its columns, and the gutters
/// between them. Here an article and the links beside it. On a phone both are 4 columns, one above the other; from 600
/// points 5 and 3 columns, and from 840 points 8 and 4 columns, side by side. Two parts side by side and the gutter
/// between them fill the row exactly. `byWidth` chooses how many columns each part has.
private struct AdaptiveWindowSpansSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @State private var room: CGFloat = 0

    var body: some View {
        let layout = theme.layout(for: window)
        let (article, links) = window.byWidth(compact: (4, 4), medium: (5, 3), expanded: (8, 4))
        let arrangement =
            article + links <= layout.columns
            ? AnyLayout(HStackLayout(alignment: .top, spacing: layout.gutter))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: layout.gutter))
        arrangement {
            SpannedPart(
                name: String(localized: "Article"),
                span: article,
                width: layout.spanWidth(available: room, span: article),
                tagKey: "span_article"
            )
            SpannedPart(
                name: String(localized: "Links"),
                span: links,
                width: layout.spanWidth(available: room, span: links),
                tagKey: "span_links"
            )
        }
        // As wide as the room there is now, however wide the parts were made for the room before.
        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { room = $0 }
    }
}

/// A part: its name, how many columns it spans and how wide it is.
private struct SpannedPart: View {
    @Environment(\.pantrixTheme) private var theme
    let name: String
    let span: Int
    let width: CGFloat
    let tagKey: String

    var body: some View {
        PantrixCard(variant: .filled, tagKey: tagKey) {
            VStack(alignment: .leading, spacing: 0) {
                PantrixText(name, style: theme.typography.title)
                PantrixText(
                    String(localized: "\(span) columns · \(width.wholePoints) points"),
                    style: theme.typography.footnote,
                    tagKey: "\(tagKey)_width"
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(width: width)
    }
}

/// `.maxContentWidth()` keeps content to the theme's widest: 1040 points in a window of 1200 points or wider, and no
/// bound in a narrower one. A line that runs across a large screen is hard to read; the rest of the room is left empty
/// beside the content. The content is aligned at the start or in the middle: at the start, in line with its title; in
/// the middle, with as much room on either side. Pick "Wide" in the card's window selector: the text stops at 1040
/// points and the frame reaches past it. In "Medium" the text is as wide as the frame.
private struct AdaptiveWindowContentWidthSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @State private var isCentred = false

    var body: some View {
        let primary = theme.colors.primary
        let widthClass = "\(window.widthClass)"
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            PantrixSegmentButton(
                options: [
                    PantrixSegmentOption(
                        value: false,
                        label: String(localized: "At the start"),
                        tagKey: "content_start"
                    ),
                    PantrixSegmentOption(
                        value: true,
                        label: String(localized: "In the middle"),
                        tagKey: "content_centre"
                    )
                ],
                selected: $isCentred,
                fullWidth: false,
                tagKey: "content_alignment"
            )
            PantrixSurface(color: primary.container) {
                PantrixText(
                    String(
                        localized: """
                            A paragraph that runs across a large screen loses the eye on its way back from the end of \
                            a line to the start of the next. The content stops at a width, and the rest of the window \
                            is left empty beside it.
                            """
                    ),
                    color: primary.onContainer,
                    tagKey: "content_text"
                )
                .padding(theme.spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .maxContentWidth(alignment: isCentred ? .center : .leading)
            // The page's room: the content reaches across it up to its widest.
            .overlay { theme.shapes.sm.stroke(theme.colors.border) }
            PantrixText(
                theme.layout(for: window).maxContentWidth
                    .map { String(localized: "\(widthClass): \($0.wholePoints) points at the most") }
                    ?? String(localized: "\(widthClass): no bound"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary,
                tagKey: "content_width"
            )
        }
    }
}

/// Whether the window is at least 1000 points wide: a threshold of one screen's own, which neither `expanded`,
/// beginning at 840, nor `large`, beginning at 1200, meets. It is asked of the window's `size` and given a name in an
/// extension of `PantrixWindow`. On an iPad, make the window narrower and wider than 1000 points: that is where the
/// answer changes. In the card's window selector "Narrow", "Medium" and "Short" say no, and "Wide" says yes.
///
/// The view reads the answer by its name, `\.pantrixWindow.fitsThreeColumns`, and is drawn again only when the window
/// crosses 1000 points; reading the window and asking `window.size.width >= 1000` in the view would draw it again at
/// every size.
private struct AdaptiveWindowOwnThresholdSample: View {
    @Environment(\.pantrixWindow.fitsThreeColumns) private var fitsThreeColumns

    var body: some View {
        PantrixText(
            fitsThreeColumns
                ? String(localized: "fitsThreeColumns: yes, three columns")
                : String(localized: "fitsThreeColumns: no, two columns"),
            tagKey: "at_least_1000"
        )
    }
}

extension PantrixWindow {
    /// Whether the window has room for this screen's third column.
    fileprivate var fitsThreeColumns: Bool { size.width >= 1000 }
}

/// `size` is the window's size in points. Whoever reads it follows every change: it is drawn again as the phone is
/// turned and at each step of an iPad window's edge that is dragged. So it is not read for a layout decision. Here it
/// is only shown; since this example reads it in a view of its own, the rest of the page is left alone while the window
/// is dragged.
///
/// `isSizeKnown` is false until the window is on the screen. The size comes before the first picture is drawn, but the
/// content is made once before that, and at that moment the window reads as `compact` both ways. A decision that is
/// made once and kept, such as a start page, waits for this.
///
/// The "Narrow", "Medium", "Short" and "Wide" windows of the card's window selector are fixed sizes: here that size is
/// shown, and it is known from the start.
private struct AdaptiveWindowSizeSample: View {
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        let (width, height) = (window.size.width.wholePoints, window.size.height.wholePoints)
        // Until the size is known the numbers to show would be zero; it says the size is not known instead.
        PantrixText(
            window.isSizeKnown
                ? String(localized: "Size: \(width) × \(height) points") : String(localized: "Size: not known yet"),
            tagKey: "size"
        )
        PantrixText("isSizeKnown: \(window.isSizeKnown.inWords)", tagKey: "is_size_known")
    }
}

/// `posture` says how the device is folded. A layout is written for two postures: `isBook` is half open with the fold
/// upright (two panes side by side, split at the fold), `isTabletop` is half open with the fold lying across (what is
/// looked at above, controls below). An iPhone Duo opened flat still has its fold, but the fold separates nothing:
/// `separatingFold` is nil.
///
/// `byPosture` picks a value by posture; a posture left out takes the value of `flat`, so nothing changes on a device
/// that does not fold. On a phone that does not fold and on an iPad it says "Flat" and "one piece" here; the others are
/// seen on the iPhone Duo, from iOS 27.1 on. Pick "Book" and "Table" in the card's window selector: both are fixed
/// windows with a fold held half open.
///
/// Each fold is a `PantrixWindowFold`: its orientation, whether it is half open, whether it separates the window,
/// whether it hides what is drawn under it, and the room to leave around it (`clearance`). The theme reads the folds
/// from the system by itself.
private struct AdaptiveWindowPostureSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    private var named: String {
        let posture = window.posture
        if posture.isBook { return String(localized: "Book (half open, fold upright)") }
        if posture.isTabletop { return String(localized: "Tabletop (half open, fold lying across)") }
        return posture.folds.isEmpty
            ? String(localized: "Flat") : String(localized: "Flat (there is a fold, the screen is one piece)")
    }

    var body: some View {
        // How the two halves lie, by posture: side by side in a book, one above the other on a table, one piece
        // otherwise.
        let halves = window.byPosture(
            flat: String(localized: "one piece"),
            book: String(localized: "two halves side by side"),
            tabletop: String(localized: "two halves, one above the other")
        )
        PantrixText(String(localized: "Posture: \(named)"), tagKey: "posture")
        PantrixText("byPosture: \(halves)", tagKey: "by_posture")
        ForEach(window.posture.folds, id: \.self) { FoldLine(fold: $0) }
    }
}

/// What a fold says of itself.
private struct FoldLine: View {
    @Environment(\.pantrixTheme) private var theme
    let fold: PantrixWindowFold

    var body: some View {
        let runs = "\(fold.orientation)"
        let (halfOpen, separates) = (fold.isHalfOpened.inWords, fold.isSeparating.inWords)
        let occludes = fold.isOccluding.inWords
        PantrixText(
            String(
                localized: """
                    Fold: \(runs), half open: \(halfOpen), separating: \(separates), occluding: \(occludes)
                    """
            ),
            style: theme.typography.footnote
        )
    }
}

/// On the iPhone Duo's outer screen, from iOS 27.1 on, the system keeps a column along one edge of the window for bars
/// that stand upright: the status bar at its top and the app's bars below it. The window tells of it with
/// `verticalBar`, a `PantrixWindowVerticalBar`: the column itself (`bounds`) and the bars' place (`barBounds`), in the
/// window's points. Where the system keeps no column it is nil. Pick "Cover" in the card's window selector.
///
/// A layout asks where the column is beside it with `PantrixVerticalBarReader`: its content is given the column in the
/// content's own coordinates, and nil where the content does not reach it. In the box the column is drawn in a faint
/// fill and the bars' place in a frame. `PantrixScaffold` puts the navigation and the top bar's buttons there this way.
///
/// A preview or a test builds a screen with a column with `PantrixWindow(size:verticalBar:)`; the card's "Cover" is
/// built so.
private struct AdaptiveWindowVerticalBarSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    private var said: String {
        guard let bar = window.verticalBar else { return String(localized: "Vertical bar: none") }
        let (width, top) = (bar.bounds.width.wholePoints, bar.barBounds.minY.wholePoints)
        let bottom = bar.barBounds.maxY.wholePoints
        return String(
            localized: """
                Vertical bar: a column \(width) points wide; the bars' place is between \(top) and \(bottom) points
                """
        )
    }

    var body: some View {
        PantrixText(said, tagKey: "vertical_bar")
        PantrixVerticalBarReader { bar in
            PantrixText(
                bar == nil
                    ? String(localized: "The box does not reach the column")
                    : String(localized: "The box reaches the column"),
                tagKey: "bar_in_box"
            )
            .padding(theme.spacing.lg)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background {
                Canvas { context, _ in
                    guard let bar else { return }
                    context.fill(Path(bar.bounds), with: .color(theme.colors.textPrimary.opacity(0.08)))
                    context.stroke(Path(bar.barBounds), with: .color(theme.colors.primary.color))
                }
            }
        }
        .frame(height: 400)
        .border(theme.colors.divider)
    }
}

/// The helpers put together: what a layout would pick in this window. Where the navigation goes, how many panes there
/// are and where the main action goes. The rules are in this example's code and are an example for a product's layout;
/// they are not the library's rule.
///
/// On a phone held upright the answer is a tab bar at the bottom, one pane and a fixed action bar at the bottom. With
/// the phone on its side the navigation moves to the side and the action goes up into the header: in a short window no
/// bars are stacked along the bottom. From 840 points the list and the detail come side by side; from 1200 points the
/// navigation becomes a sidebar and a third pane comes beside the two. Try "Narrow", "Medium", "Short" and "Wide" in
/// the card's window selector: each of the four gives a different layout. In the book posture the two panes part
/// exactly at the fold.
private struct AdaptiveWindowLayoutChoiceSample: View {
    @Environment(\.pantrixWindow) private var window

    // In the tabletop posture the lower half is where the controls go. In a short window the rail stays at the side but
    // carries the tab bar's five items: more than that do not fit in that height.
    private var navigation: String {
        if window.posture.isTabletop { return String(localized: "Tab bar in the lower half") }
        if window.isNarrow { return String(localized: "Tab bar at the bottom") }
        if window.isShort { return String(localized: "Rail at the side, with five items (short window)") }
        if window.widthClass >= .large { return String(localized: "Sidebar and top bar") }
        return String(localized: "Labelled rail at the side")
    }

    // The number of panes: by posture first, and by width in a flat window. Two helpers, one inside the other:
    // `byWidth` picks the `flat` value of `byPosture`.
    private var panes: String {
        window.byPosture(
            flat: window.byWidth(
                compact: String(localized: "One pane; the detail opens over it"),
                medium: String(localized: "One wide pane"),
                expanded: String(localized: "List (360 points) and detail side by side"),
                large: String(localized: "List, detail and a supporting pane side by side")
            ),
            book: String(localized: "Two panes, split at the fold"),
            tabletop: String(localized: "What is looked at in the upper half, controls in the lower")
        )
    }

    // The main action stays fixed at the bottom only on a phone held upright.
    private var mainAction: String {
        window.isNarrow && !window.isShort
            ? String(localized: "Fixed bar at the bottom") : String(localized: "Button in the header")
    }

    var body: some View {
        PantrixText(String(localized: "Navigation: \(navigation)"), tagKey: "navigation")
        PantrixText(String(localized: "Panes: \(panes)"), tagKey: "panes")
        PantrixText(String(localized: "Main action: \(mainAction)"), tagKey: "main_action")
    }
}

/// The breakpoints of the classes are `PantrixBreakpoints`. Its `standard` begins the classes at 600, 840, 1200 and
/// 1600 points in width and at 480 and 900 points in height. A product whose layouts change at other widths gives a
/// theme the window with its own breakpoints, `PantrixTheme(window:)`, and every helper that is asked inside follows
/// them.
///
/// Here the same width is classed by two sets of breakpoints: those of the theme's window, and those of a product whose
/// `medium` begins at 360 points. A phone held upright that is at least 360 points wide is `compact` by the first and
/// `medium` by the second; from 600 points on the two give the same answer. In the card's window selector "Narrow" is
/// such a phone; in "Wide" both lines say `large`.
private struct AdaptiveWindowBreakpointsSample: View {
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        let own = PantrixBreakpoints(medium: 360)
        let byTheme = "\(window.widthClass)"
        // Classing by hand reads the size: this example is drawn again at every size of the window. A product does not
        // do this: it gives its breakpoints to the theme.
        let byItself = "\(own.widthClass(of: window.size.width))"
        PantrixText(String(localized: "By the theme's breakpoints: \(byTheme)"), tagKey: "theme_breakpoints")
        PantrixText(String(localized: "If medium begins at 360 points: \(byItself)"), tagKey: "own_breakpoints")
    }
}

/// A product's own breakpoints and own layout measures, in a theme. The inner theme was given the window around it with
/// a `medium` that starts at 360 points, and margins of its own with `PantrixLayouts(…)`: a phone 360 points wide is
/// `medium` there, and the page's margin is 28 points. The last line reads the library's own measures for the same
/// class, `PantrixLayouts().forWidth(_:)`.
///
/// Only the breakpoints are changed: the size, the folds and the vertical bar are still those of the window around. Try
/// "Narrow", "Short" and "Wide" in the card's window selector: the inner theme follows. A window that is `large` takes
/// the `large` of `PantrixLayouts`, which was not given and is the library's own.
private struct AdaptiveWindowOwnLayoutsSample: View {
    @Environment(\.pantrixWindow) private var window

    private var ownWindow: PantrixWindow {
        var own = window
        own.breakpoints = PantrixBreakpoints(medium: 360)
        return own
    }

    var body: some View {
        PantrixTheme(window: ownWindow, layouts: .product) { PageMeasures() }
    }
}

extension PantrixLayouts {
    /// A product's own layout measures: the margins a little wider, the gutters a little narrower.
    fileprivate static let product = PantrixLayouts(
        compact: PantrixLayout(margin: 20, gutter: 12),
        medium: PantrixLayout(margin: 28, gutter: 16, columns: 8),
        expanded: PantrixLayout(margin: 32, gutter: 20, columns: 12)
    )
}

/// The class and the margin of a page, as the theme it stands in has them, and the library's margin for that class.
private struct PageMeasures: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window

    var body: some View {
        let widthClass = "\(window.widthClass)"
        let margin = theme.layout(for: window).margin.wholePoints
        let standard = PantrixLayouts().forWidth(window.widthClass).margin.wholePoints
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixText(String(localized: "Width class: \(widthClass)"), tagKey: "own_width_class")
            PantrixText(String(localized: "The page's margin: \(margin) points"), tagKey: "own_margin")
            PantrixText(
                String(localized: "The library's own margin for this class: \(standard) points"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary
            )
        }
    }
}
