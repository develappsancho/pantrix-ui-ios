import CoreGraphics
import Testing

@testable import PantrixFoundation

struct WindowTests {
    private let widths: [CGFloat] = [400, 700, 900, 1300, 1700]

    private func window(width: CGFloat = 700, height: CGFloat = 700, _ fold: PantrixWindowFold? = nil) -> PantrixWindow
    {
        PantrixWindow(size: CGSize(width: width, height: height), posture: .init(folds: fold.map { [$0] } ?? []))
    }

    private func fold(
        _ orientation: PantrixFoldOrientation,
        halfOpened: Bool = true,
        separating: Bool = true
    ) -> PantrixWindowFold {
        PantrixWindowFold(
            bounds: orientation == .vertical
                ? CGRect(x: 200, y: 0, width: 0, height: 700) : CGRect(x: 0, y: 350, width: 700, height: 0),
            orientation: orientation,
            isHalfOpened: halfOpened,
            isSeparating: separating,
            isOccluding: false
        )
    }

    @Test func `a window has the classes of its size`() {
        #expect(widths.map { window(width: $0).widthClass } == PantrixWindowWidthClass.allCases)
        #expect([400, 700, 1000].map { window(height: $0).heightClass } == PantrixWindowHeightClass.allCases)
        #expect([599, 600, 839, 840].map { window(width: $0).widthClass } == [.compact, .medium, .medium, .expanded])
        let onItsSide = window(width: 874, height: 402)
        #expect(onItsSide.widthClass == .expanded)
        #expect(onItsSide.isShort)
        #expect(window(width: 402, height: 874).isNarrow)
        let own = PantrixWindow(size: CGSize(width: 620, height: 800), breakpoints: PantrixBreakpoints(medium: 640))
        #expect(own.widthClass == .compact)
        #expect(PantrixWindowWidthClass.compact < .extraLarge)
    }

    @Test func `a value left out is the one of the size below`() {
        #expect(widths.map { window(width: $0).byWidth(compact: 2, medium: 4) } == [2, 4, 4, 4, 4])
        #expect(
            widths.map { window(width: $0).byWidth(compact: "a", expanded: "c", extraLarge: "e") }
                == ["a", "a", "c", "c", "e"]
        )
        #expect([400, 700, 1000].map { window(height: $0).byHeight(compact: 1, expanded: 3) } == [1, 1, 3])
        let table = window(fold(.horizontal))
        #expect(table.byPosture(flat: 1, book: 2, tabletop: 3) == 3)
        #expect(window(fold(.vertical)).byPosture(flat: 1, tabletop: 3) == 1)
    }

    @Test func `a half opened fold is a book or a table`() {
        let book = window(fold(.vertical)).posture
        #expect(book.isBook && !book.isTabletop)
        let table = window(fold(.horizontal)).posture
        #expect(table.isTabletop && !table.isBook)
        let flat = window(fold(.vertical, halfOpened: false, separating: false)).posture
        #expect(!flat.isBook && flat.separatingFold == nil && flat.folds.count == 1)
        let hinge = window(fold(.vertical, halfOpened: false)).posture
        #expect(
            !hinge.isBook && hinge.separatingFold != nil,
            "a hinge between two screens divides them opened flat too"
        )
        #expect(PantrixWindowPosture.flat.separatingFold == nil)
    }

    @Test func `the width and an upright fold say how many panes`() {
        #expect(widths.map { window(width: $0).paneCount() } == [1, 1, 2, 2, 2])
        #expect(widths.map { window(width: $0).paneCount(maxPanes: 3) } == [1, 1, 2, 3, 3])
        #expect(window(width: 1700).paneCount(maxPanes: 1) == 1)
        #expect(window(width: 400, fold(.vertical)).paneCount() == 2)
        #expect(window(width: 400, fold(.vertical)).paneCount(maxPanes: 1) == 1)
        #expect(window(width: 1300, fold(.vertical)).paneCount(maxPanes: 3) == 3)
        #expect(window(width: 700, fold(.horizontal)).paneCount() == 1)
        #expect(window(width: 400, fold(.vertical, halfOpened: false, separating: false)).paneCount() == 1)
    }

    @Test func `a page has the measures of its window's class`() {
        let layouts = PantrixLayouts()
        let all = PantrixWindowWidthClass.allCases.map(layouts.forWidth)
        #expect(all.map(\.margin) == [16, 24, 24, 32, 32])
        #expect(all.map(\.gutter) == [16, 16, 24, 24, 24])
        #expect(all.map(\.columns) == [4, 8, 12, 12, 12])
        #expect(all.map(\.maxContentWidth) == [nil, nil, nil, 1040, 1040])
        let large = PantrixLayout(margin: 40, gutter: 32)
        #expect(PantrixLayouts(large: large).extraLarge == large)
        #expect(
            PantrixWindowWidthClass.allCases.map(layouts.scaled(by: 2).forWidth).map(\.margin) == [32, 48, 48, 64, 64]
        )
        #expect(layouts.large.scaled(by: 0.5).maxContentWidth == 1040, "a line of text is as long at any density")
    }

    @Test func `a span is its columns and the gutters between them`() {
        let layout = PantrixLayout(margin: 16, gutter: 16, columns: 4)
        #expect(layout.spanWidth(available: 368, span: 1) == 80)
        #expect(layout.spanWidth(available: 368, span: 2) == 176)
        #expect(layout.spanWidth(available: 368, span: 4) == 368)
    }
}
