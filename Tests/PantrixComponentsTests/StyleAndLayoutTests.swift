import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing

@testable import PantrixComponents

struct StyleAndLayoutTests {
    /// What every style promises, whatever it holds.
    private func check<Style: PantrixStyleKey>(_ type: Style.Type) {
        #expect(!Style.name.isEmpty)
        #expect(Style.preset.merged(with: nil) == Style.preset)
        #expect(Style.preset.merged(with: Style.preset) == Style.preset)
        #expect(Style.preset.scaled(by: 1) == Style.preset)
        #expect(Style.brandOverride(PantrixComponentTokenOverrides()) == nil)
    }

    @Test func `every style keeps what it is not given`() {
        check(PantrixAvatarStyle.self)
        check(PantrixBadgeStyle.self)
        check(PantrixButtonStyle.self)
        check(PantrixButtonGroupStyle.self)
        check(PantrixCheckboxStyle.self)
        check(PantrixChipStyle.self)
        check(PantrixFileDropStyle.self)
        check(PantrixFileItemStyle.self)
        check(PantrixIconButtonStyle.self)
        check(PantrixIconStyle.self)
        check(PantrixKeycapsStyle.self)
        check(PantrixProgressCircleStyle.self)
        check(PantrixRadioStyle.self)
        check(PantrixSegmentButtonStyle.self)
        check(PantrixSpinnerStyle.self)
        check(PantrixSwitchStyle.self)
        check(PantrixTextFieldStyle.self)
        check(PantrixFilledTextFieldStyle.self)
    }

    @Test func `every style of a container, a bar and an overlay keeps what it is not given`() {
        check(PantrixAccordionStyle.self)
        check(PantrixAlertStyle.self)
        check(PantrixBreadcrumbStyle.self)
        check(PantrixCardStyle.self)
        check(PantrixCommandPaletteStyle.self)
        check(PantrixDialogStyle.self)
        check(PantrixEmptyStateStyle.self)
        check(PantrixListDetailScaffoldStyle.self)
        check(PantrixMenuStyle.self)
        check(PantrixNavigationBarStyle.self)
        check(PantrixNavigationRailStyle.self)
        check(PantrixPageScaffoldStyle.self)
        check(PantrixPopoverStyle.self)
        check(PantrixScaffoldStyle.self)
        check(PantrixSelectStyle.self)
        check(PantrixSheetStyle.self)
        check(PantrixShowcaseScaffoldStyle.self)
        check(PantrixSidebarStyle.self)
        check(PantrixSnackbarStyle.self)
        check(PantrixStatusBarStyle.self)
        check(PantrixSupportingPaneScaffoldStyle.self)
        check(PantrixTabsStyle.self)
        check(PantrixToolbarStyle.self)
        check(PantrixTooltipStyle.self)
        check(PantrixTopBarStyle.self)
    }

    @Test func `every style of the data components keeps what it is not given`() {
        check(PantrixCarouselStyle.self)
        check(PantrixCodeBlockStyle.self)
        check(PantrixCodeEditorStyle.self)
        check(PantrixDataTableStyle.self)
        check(PantrixDiffViewStyle.self)
        check(PantrixGraphStyle.self)
        check(PantrixJsonViewStyle.self)
        check(PantrixListItemStyle.self)
        check(PantrixPaginationStyle.self)
        check(PantrixTagStyle.self)
        check(PantrixTreeViewStyle.self)
    }

    @Test func `a brand can set each of the data components' measures`() {
        checkBrand(
            PantrixCarouselStyle.self,
            dimensions: ["indicatorGap", "indicatorSize", "indicatorSpacing", "pageSpacing", "peek"]
        )
        checkBrand(
            PantrixCodeBlockStyle.self,
            shapes: ["shape"],
            dimensions: [
                "barWidth", "borderWidth", "gutterGap", "headerHeight", "headerHorizontalPadding", "headerLineWidth",
                "horizontalPadding", "linePadding", "verticalPadding"
            ]
        )
        checkBrand(
            PantrixCodeEditorStyle.self,
            shapes: ["shape"],
            dimensions: [
                "barWidth", "borderWidth", "focusedBorderWidth", "gutterGap", "horizontalPadding", "linePadding",
                "verticalPadding"
            ]
        )
        checkBrand(
            PantrixDataTableStyle.self,
            shapes: ["shape"],
            dimensions: [
                "accentCorner", "accentInset", "accentWidth", "borderWidth", "cellPadding", "cellVerticalPadding",
                "columnMinWidth", "compactWidth", "edgePadding", "headerMinHeight", "rowMinHeight"
            ]
        )
        checkBrand(
            PantrixDiffViewStyle.self,
            shapes: ["shape"],
            dimensions: ["barWidth", "borderWidth", "gutterGap", "horizontalPadding", "linePadding", "verticalPadding"]
        )
        checkBrand(
            PantrixGraphStyle.self,
            shapes: ["shape"],
            dimensions: [
                "arrowSize", "borderWidth", "contentPadding", "dotSize", "dotSpacing", "elevation", "layerGap",
                "linkWidth", "selectedBorderWidth", "siblingGap", "zoomPadding"
            ]
        )
        checkBrand(
            PantrixJsonViewStyle.self,
            shapes: ["shape"],
            dimensions: [
                "borderWidth", "chevronGap", "guideWidth", "horizontalPadding", "indent", "linePadding",
                "verticalPadding"
            ]
        )
        checkBrand(
            PantrixListItemStyle.self,
            shapes: ["shape"],
            dimensions: ["gap", "horizontalPadding", "verticalPadding"]
        )
        checkBrand(
            PantrixPaginationStyle.self,
            shapes: ["itemShape"],
            dimensions: ["itemGap", "itemSize"]
        )
        checkBrand(
            PantrixTagStyle.self,
            shapes: ["shape"],
            dimensions: ["borderWidth"]
        )
        checkBrand(
            PantrixTreeViewStyle.self,
            shapes: ["shape"],
            dimensions: ["gap", "guideWidth", "horizontalPadding", "indent", "rowHeight"]
        )
    }

    /// Whether a brand's override at each of a style's paths changes the style.
    private func checkBrand<Style: PantrixStyleKey>(
        _ type: Style.Type,
        shapes: [String] = [],
        dimensions: [String] = [],
        flags: [String] = []
    ) {
        let start = Style.name + "."
        for path in shapes {
            let brand = Style.brandOverride(PantrixComponentTokenOverrides(shapes: [start + path: .extraLarge]))
            #expect(brand != nil && Style.preset.merged(with: brand) != Style.preset, "\(start + path)")
        }
        for path in dimensions {
            let brand = Style.brandOverride(PantrixComponentTokenOverrides(dimensions: [start + path: 333]))
            #expect(brand != nil && Style.preset.merged(with: brand) != Style.preset, "\(start + path)")
        }
        for path in flags {
            let brands = [true, false].map {
                Style.brandOverride(PantrixComponentTokenOverrides(flags: [start + path: $0]))
            }
            #expect(brands[0] != nil && brands[0] != brands[1], "\(start + path)")
        }
        #expect(Style.preset.scaled(by: 0.5).merged(with: Style.preset) == Style.preset)
    }

    @Test func `a brand says by their paths what a component does`() {
        checkBrand(PantrixCardStyle.self, flags: ["hairline"])
        checkBrand(PantrixChipStyle.self, flags: ["reservesTouchTarget"])
        checkBrand(PantrixDataTableStyle.self, dimensions: ["groupMinHeight"], flags: ["fillsHeight"])
        checkBrand(PantrixElasticDatePickerStyle.self, flags: ["fillsWidth"])
        checkBrand(PantrixMenuStyle.self, flags: ["checksSelected"])
        checkBrand(PantrixNavigationBarStyle.self, flags: ["divider"])
        checkBrand(PantrixNavigationRailStyle.self, flags: ["divider"])
        checkBrand(PantrixSidebarStyle.self, flags: ["columnMarker", "headerDivider"])
        checkBrand(PantrixSwitchStyle.self, flags: ["thumbAlwaysLight"])
        let rest = PantrixComponentTokenOverrides(millis: ["tooltip.pointerRestMillis": 200])
        #expect(PantrixTooltipStyle.brandOverride(rest)?.pointerRestMillis == 200)
    }

    @Test func `the date pickers' styles keep what they are not given, and take a brand's sizes`() {
        check(PantrixDatePickerStyle.self)
        check(PantrixTimePickerStyle.self)
        check(PantrixElasticDatePickerStyle.self)
        checkBrand(
            PantrixDatePickerStyle.self,
            dimensions: ["cellSize", "daySize", "gap", "maxCellWidth", "padding"]
        )
        checkBrand(
            PantrixTimePickerStyle.self,
            dimensions: ["cellSize", "columnWidth", "gap", "markHeight", "padding"]
        )
        checkBrand(
            PantrixElasticDatePickerStyle.self,
            shapes: ["shape"],
            dimensions: ["gap", "height", "maxWidth", "padding"]
        )
    }

    @Test func `a brand sets each of a style's sizes by its path`() {
        let sizes = ["extraSmall", "small", "medium", "large", "extraLarge"]
        checkBrand(PantrixAvatarStyle.self, shapes: ["shape"], dimensions: ["borderWidth", "size"])
        checkBrand(PantrixBadgeStyle.self, dimensions: ["dotSize", "height", "horizontalPadding", "minWidth"])
        checkBrand(
            PantrixButtonStyle.self,
            shapes: ["shape"],
            dimensions: sizes.flatMap { ["size.\($0).height", "size.\($0).horizontalPadding", "size.\($0).iconSize"] }
        )
        checkBrand(PantrixButtonGroupStyle.self, shapes: ["shape"], dimensions: ["dividerWidth", "gap"])
        checkBrand(PantrixCheckboxStyle.self, shapes: ["shape"], dimensions: ["size", "strokeWidth"])
        checkBrand(
            PantrixChipStyle.self,
            shapes: ["shape"],
            dimensions: ["borderWidth", "height", "horizontalPadding", "iconPadding", "iconSize"]
        )
        checkBrand(
            PantrixFileDropStyle.self,
            shapes: ["shape"],
            dimensions: ["borderWidth", "dashGap", "dashLength", "gap", "iconSize", "minHeight", "padding"]
        )
        checkBrand(
            PantrixFileItemStyle.self,
            shapes: ["shape"],
            dimensions: [
                "borderWidth", "gap", "horizontalPadding", "iconSize", "minHeight", "progressHeight", "verticalPadding"
            ]
        )
        checkBrand(
            PantrixIconButtonStyle.self,
            dimensions: sizes.flatMap { ["size.\($0).size", "size.\($0).iconSize"] }
        )
        checkBrand(PantrixIconStyle.self, dimensions: ["size"])
        checkBrand(
            PantrixKeycapsStyle.self,
            shapes: ["shape"],
            dimensions: ["borderWidth", "gap"]
                + ["small", "medium"].flatMap {
                    ["size.\($0).minWidth", "size.\($0).horizontalPadding", "size.\($0).verticalPadding"]
                }
        )
        checkBrand(PantrixProgressCircleStyle.self, dimensions: ["size", "strokeWidth"])
        checkBrand(PantrixRadioStyle.self, dimensions: ["dotSize", "size", "strokeWidth"])
        checkBrand(
            PantrixSegmentButtonStyle.self,
            shapes: ["shape"],
            dimensions: ["height", "iconGap", "iconSize", "segmentPadding", "trackPadding"]
        )
        checkBrand(PantrixSpinnerStyle.self, dimensions: ["size"])
        let box = [
            "height", "minWidth", "horizontalPadding", "verticalPadding", "iconPadding", "iconSize", "borderWidth"
        ]
        checkBrand(
            PantrixTextFieldStyle.self,
            shapes: ["shape"],
            dimensions: box + ["focusedBorderWidth", "labelGap", "labelWidth"]
        )
        checkBrand(PantrixFilledTextFieldStyle.self, shapes: ["shape"], dimensions: box)
        checkBrand(
            PantrixSwitchStyle.self,
            dimensions: [
                "strokeWidth", "thumbShadow", "thumbSizeOff", "thumbSizeOn", "thumbSizePressed", "trackHeight",
                "trackWidth"
            ]
        )
    }

    @Test func `a brand sets the sizes of containers, bars and overlays by their paths`() {
        checkBrand(
            PantrixAccordionStyle.self,
            shapes: ["shape"],
            dimensions: [
                "borderWidth", "contentPadding", "headerMinHeight", "horizontalPadding", "iconGap", "iconSize",
                "sectionGap", "verticalPadding"
            ]
        )
        checkBrand(
            PantrixAlertStyle.self,
            shapes: ["shape"],
            dimensions: [
                "accentWidth", "borderWidth", "contentGap", "horizontalPadding", "iconSize", "padding",
                "verticalPadding"
            ]
        )
        checkBrand(PantrixBreadcrumbStyle.self, dimensions: ["iconSize", "itemGap", "minHeight", "separatorSize"])
        checkBrand(PantrixCardStyle.self, shapes: ["shape"], dimensions: ["elevation"])
        checkBrand(
            PantrixCommandPaletteStyle.self,
            shapes: ["shape"],
            dimensions: [
                "elevation", "iconGap", "iconSize", "itemHeight", "itemHorizontalPadding", "margin", "maxHeight",
                "maxWidth", "topSpace"
            ]
        )
        checkBrand(
            PantrixDialogStyle.self,
            shapes: ["shape"],
            dimensions: ["elevation", "iconSize", "margin", "maxWidth", "minWidth"]
        )
        checkBrand(
            PantrixEmptyStateStyle.self,
            shapes: ["iconShape"],
            dimensions: ["actionGap", "iconContainerSize", "iconGap", "iconSize", "maxTextWidth", "padding", "textGap"]
        )
        checkBrand(
            PantrixListDetailScaffoldStyle.self,
            dimensions: [
                "extraWidth", "gap", "handleHeight", "handleTarget", "handleWidth", "listWidth", "minDetailWidth",
                "minListWidth"
            ]
        )
        checkBrand(
            PantrixMenuStyle.self,
            shapes: ["itemShape", "shape"],
            dimensions: [
                "elevation", "gap", "horizontalPadding", "iconGap", "iconSize", "itemHeight", "itemHorizontalPadding",
                "margin", "maxHeight", "maxWidth", "minWidth", "verticalPadding"
            ]
        )
        checkBrand(
            PantrixNavigationBarStyle.self,
            dimensions: ["height", "iconSize", "indicatorHeight", "indicatorWidth", "labelGap", "uprightIndicatorWidth"]
        )
        checkBrand(
            PantrixNavigationRailStyle.self,
            dimensions: [
                "headerGap", "iconSize", "indicatorHeight", "indicatorWidth", "itemMinHeight", "itemSpacing",
                "labelGap", "verticalPadding", "width"
            ]
        )
        checkBrand(
            PantrixPopoverStyle.self,
            shapes: ["shape"],
            dimensions: ["elevation", "gap", "margin", "maxHeight", "maxWidth", "minWidth", "padding"]
        )
        checkBrand(PantrixScaffoldStyle.self, dimensions: ["sideNavigationMinWidth"])
        checkBrand(
            PantrixSelectStyle.self,
            shapes: ["shape"],
            dimensions: [
                "elevation", "gap", "horizontalPadding", "iconGap", "iconSize", "itemHeight", "margin", "maxHeight",
                "minListWidth", "verticalPadding"
            ]
        )
        checkBrand(
            PantrixSheetStyle.self,
            shapes: ["shape"],
            dimensions: ["elevation", "handleHeight", "handlePadding", "handleWidth", "margin", "maxWidth", "sideWidth"]
        )
        checkBrand(
            PantrixSidebarStyle.self,
            shapes: ["shape"],
            dimensions: [
                "childIndent", "childRowHeight", "collapsedIconSize", "collapsedWidth", "guideWidth",
                "horizontalPadding", "iconGap", "iconSize", "markerSize", "rowHeight", "width"
            ]
        )
        checkBrand(
            PantrixSnackbarStyle.self,
            shapes: ["shape"],
            dimensions: ["elevation", "margin", "maxWidth", "minHeight"]
        )
        checkBrand(PantrixStatusBarStyle.self, dimensions: ["gap", "height", "horizontalPadding"])
        checkBrand(
            PantrixSupportingPaneScaffoldStyle.self,
            dimensions: [
                "gap", "handleHeight", "handleTarget", "handleWidth", "minMainWidth", "minSupportingWidth",
                "supportingWidth"
            ]
        )
        checkBrand(
            PantrixTabsStyle.self,
            dimensions: [
                "dividerWidth", "edgePadding", "gap", "height", "horizontalPadding", "iconGap", "iconSize",
                "indicatorHeight", "indicatorPadding", "minTabWidth"
            ]
        )
        checkBrand(PantrixToolbarStyle.self, dimensions: ["dividerHeight", "gap"])
        checkBrand(
            PantrixTooltipStyle.self,
            shapes: ["shape"],
            dimensions: ["elevation", "gap", "horizontalPadding", "margin", "maxWidth", "verticalPadding"]
        )
        checkBrand(
            PantrixTopBarStyle.self,
            dimensions: ["expandedHeight", "height", "horizontalPadding", "titleGap", "titleInset"]
        )
    }

    @Test func `a reader's larger type makes a control taller`() async throws {
        var heights: [[String: CGFloat]] = []
        for size in [DynamicTypeSize.large, .accessibility5] {
            let seen = Box<[String: CGFloat]>([:])
            let stage = try await Stage(dynamicTypeSize: size) {
                PantrixButton("Save") {}.sized { seen.value["button"] = $0.height }
                PantrixChip("Swift", action: {}).sized { seen.value["chip"] = $0.height }
                PantrixBadge(count: 12).sized { seen.value["badge"] = $0.height }
                PantrixCheckbox(checked: .constant(true), label: "Remember me").sized { seen.value["box"] = $0.height }
                PantrixSegmentButton(
                    options: [.init(value: 1, label: "Day"), .init(value: 2, label: "Week")],
                    selected: .constant(1)
                )
                .sized { seen.value["segments"] = $0.height }
            }
            heights.append(seen.value)
            _ = stage
        }
        #expect(heights[0].count == 5)
        for (name, height) in heights[0] { #expect(heights[1][name] ?? 0 > height, "\(name)") }
    }

    @Test func `what stands in place of an icon is as large as it is, and no larger than the icon`() async throws {
        let sizes = Box<[String: CGSize]>([:])
        _ = try await Stage {
            Color.red.inPlaceOfAnIcon(24).sized { sizes.value["fills"] = $0 }
            Color.red.frame(width: 8, height: 8).inPlaceOfAnIcon(24).sized { sizes.value["dot"] = $0 }
        }
        #expect(sizes.value["fills"] == CGSize(width: 24, height: 24))
        #expect(sizes.value["dot"] == CGSize(width: 8, height: 8))
    }

    @Test func `the texts of a line stand on one baseline, and a long one goes under`() async throws {
        let places = Box<[Int: CGRect]>([:])
        let stage = try await Stage {
            FlowLayout(spacing: 10, lineSpacing: 5) {
                ForEach([100, 200, 80, 150], id: \.self) { width in
                    Color.clear.frame(width: CGFloat(width), height: 20)
                        .placed { places.value[width] = $0 }
                }
            }
            .frame(width: 320, alignment: .leading)
        }
        let first = try #require(places.value[100])
        #expect(places.value[200]?.minX == first.minX + 110)
        #expect(places.value[80]?.minY == first.minY + 25)
        #expect(places.value[150]?.minX == first.minX + 90)
        _ = stage
    }

    @Test(arguments: [LayoutDirection.leftToRight, .rightToLeft])
    func `a mark turns clockwise, and one along the row turns down, in every language`(
        _ direction: LayoutDirection
    ) throws {
        // Ten points of black at the top of a square of twenty go to its right side.
        let quarter = try #require(
            Ink {
                Color.black.frame(width: 20, height: 10).frame(height: 20, alignment: .top).turned(by: 90)
                    .environment(\.layoutDirection, direction)
            }
        )
        #expect(quarter.bounds == CGRect(x: 10, y: 0, width: 10, height: 20))
        // The same black at the end of the row goes to the bottom.
        func pointing(_ isDown: Bool) throws -> CGRect {
            let ink = Ink {
                Color.black.frame(width: 10, height: 20).frame(width: 20, alignment: .trailing).turnedDown(isDown)
                    .environment(\.layoutDirection, direction)
            }
            return try #require(ink).bounds
        }
        #expect(try pointing(true) == CGRect(x: 0, y: 10, width: 20, height: 10))
        #expect(try pointing(false).minX == (direction == .rightToLeft ? 0 : 10))
    }
}
