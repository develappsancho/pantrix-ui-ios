import Foundation

/// The app's pages: each component has one, and so has each subject of the theme and of the window.
///
/// A case here puts a page into the navigation, the catalogue and the links. What the page says is not here: its
/// summary, features, examples and API come from the page's own file of samples (`DemoPage.samples`).
///
/// The order is the order in the section: what is used most comes first, and what grew out of one another stands
/// together.
enum DemoPage: String, CaseIterable, Identifiable {
    case colors, typography, spacing, iconSizes, shapes, elevation, motion, density, componentStyles
    case themeInsideAnother

    case button, iconButton, buttonGroup, link, text, autoText, icon, image, avatar, badge, keycaps, chip, divider
    case spinner, progressCircle, skeleton

    case textField, filledTextField, secureTextField, filledSecureTextField, autoResizeTextField
    case filledAutoResizeTextField, textArea, filledTextArea, checkbox, radioButton, switchButton, segmentButton
    case select, multiSelect, fileDrop, form

    case datePicker, dateTextField, dateFilledTextField, timePicker, timeTextField, timeFilledTextField
    case elasticDatePicker

    case card, surface, scaffold, pageScaffold, showcaseScaffold, accordion, tabs, topBar, toolbar, statusBar, alert
    case emptyState

    case breadcrumb, navigationBar, navigationRail, sidebar

    case dialog, modal, sheet, menu, popover, tooltip, snackbar, commandPalette, diagnosticsInspector

    case carousel, codeBlock, codeEditor, dataTable, diffView, graph, jsonView, listItem, pagination, treeView
    case lazyTreeView, tag

    case chart, lineChart, areaChart, rangeChart, barChart, waterfallChart, candlestickChart, pieChart, gauge
    case meterGroup, statusTracker, sparkline, scatterChart, radarChart, polarChart, heatmap, treemap, funnelChart
    case sankeyChart, ganttChart

    case platform, haptics, clipboard, files, shortcuts, accessibility, language, analytics, analyticsConnector
    case testTags, diagnostics, buildingBlocks

    case adaptiveWindow, adaptiveVisibility, adaptiveLogin, adaptiveTable, adaptiveTwoPane, adaptiveListDetail
    case adaptiveSupportingPane, adaptiveTabletop, adaptiveFoldOverlays

    var id: Self { self }

    /// The pages that have their samples.
    static let written = allCases.filter { $0.samples != nil }

    /// The page's key in every language, which its link and its row in the side menu have: `autoResizeTextField` is
    /// `auto-resize-text-field`.
    var key: String { words.joined(separator: "-").lowercased() }

    /// The words of the page's name.
    private var words: [String] {
        rawValue.reduce(into: [""]) { words, letter in
            if letter.isUppercase { words.append("") }
            words[words.count - 1].append(letter)
        }
    }

    var category: DemoCategory {
        switch self {
        case .colors, .typography, .spacing, .iconSizes, .shapes, .elevation, .motion, .density, .componentStyles,
            .themeInsideAnother:
            .foundations
        case .button, .iconButton, .buttonGroup, .link, .text, .autoText, .icon, .image, .avatar, .badge, .keycaps,
            .chip, .divider, .spinner, .progressCircle, .skeleton:
            .elements
        case .textField, .filledTextField, .secureTextField, .filledSecureTextField, .autoResizeTextField,
            .filledAutoResizeTextField, .textArea, .filledTextArea, .checkbox, .radioButton, .switchButton,
            .segmentButton, .select, .multiSelect, .fileDrop, .form:
            .form
        case .datePicker, .dateTextField, .dateFilledTextField, .timePicker, .timeTextField, .timeFilledTextField,
            .elasticDatePicker:
            .date
        case .card, .surface, .scaffold, .pageScaffold, .showcaseScaffold, .accordion, .tabs, .topBar, .toolbar,
            .statusBar, .alert, .emptyState:
            .containers
        case .breadcrumb, .navigationBar, .navigationRail, .sidebar: .navigation
        case .dialog, .modal, .sheet, .menu, .popover, .tooltip, .snackbar, .commandPalette, .diagnosticsInspector:
            .overlays
        case .carousel, .codeBlock, .codeEditor, .dataTable, .diffView, .graph, .jsonView, .listItem, .pagination,
            .treeView, .lazyTreeView, .tag:
            .data
        case .chart, .lineChart, .areaChart, .rangeChart, .barChart, .waterfallChart, .candlestickChart, .pieChart,
            .gauge, .meterGroup, .statusTracker, .sparkline, .scatterChart, .radarChart, .polarChart, .heatmap,
            .treemap, .funnelChart, .sankeyChart, .ganttChart:
            .charts
        case .platform, .haptics, .clipboard, .files, .shortcuts, .accessibility, .language, .analytics,
            .analyticsConnector, .testTags, .diagnostics, .buildingBlocks:
            .platform
        case .adaptiveWindow, .adaptiveVisibility, .adaptiveLogin, .adaptiveTable, .adaptiveTwoPane,
            .adaptiveListDetail, .adaptiveSupportingPane, .adaptiveTabletop, .adaptiveFoldOverlays:
            .adaptive
        }
    }

    /// The page's name. A component's is what it is called in code, and is not translated.
    var title: String {
        switch self {
        case .colors: String(localized: "Colours")
        case .typography: String(localized: "Typography")
        case .spacing: String(localized: "Spacing")
        case .iconSizes: String(localized: "Icon sizes")
        case .shapes: String(localized: "Shapes")
        case .elevation: String(localized: "Elevation")
        case .motion: String(localized: "Motion")
        case .density: String(localized: "Density")
        case .componentStyles: String(localized: "Component styles")
        case .themeInsideAnother: String(localized: "Nested theme")
        case .jsonView: "JSON View"
        case .platform: String(localized: "Platform and system")
        case .haptics: String(localized: "Haptics")
        case .clipboard: String(localized: "Clipboard")
        case .files: String(localized: "Files")
        case .shortcuts: String(localized: "Keyboard shortcuts")
        case .accessibility: String(localized: "Accessibility")
        case .language: String(localized: "Language and words")
        case .analytics: String(localized: "Analytics")
        case .analyticsConnector: String(localized: "Analytics connector")
        case .testTags: String(localized: "Test tags")
        case .diagnostics: String(localized: "Diagnostics")
        case .buildingBlocks: String(localized: "Building blocks")
        case .adaptiveWindow: String(localized: "Window classes")
        case .adaptiveVisibility: String(localized: "Show and hide")
        case .adaptiveLogin: String(localized: "Sign-in screen")
        case .adaptiveTable: String(localized: "Table")
        case .adaptiveTwoPane: String(localized: "Two panes")
        case .adaptiveListDetail: String(localized: "List and detail")
        case .adaptiveSupportingPane: String(localized: "Supporting pane")
        case .adaptiveTabletop: String(localized: "Tabletop")
        case .adaptiveFoldOverlays: String(localized: "Overlays on a fold")
        default: words.map(\.capitalized).joined(separator: " ")
        }
    }
}
