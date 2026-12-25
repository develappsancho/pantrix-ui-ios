import Foundation
import PantrixFoundation

/// The sections of the pages: each is a heading that opens in the side menu, and a group in the catalogue.
///
/// They are not the library's own folders. What stands together in a form is together here, whatever it is made of, and
/// the foundations and the adaptive examples are pages of the theme and of the window, not of a component.
enum DemoCategory: String, CaseIterable, Identifiable {
    case foundations, elements, form, date, containers, navigation, overlays, data, charts, platform, adaptive

    var id: Self { self }

    /// The section's key in every language: its row in the side menu, its filter in the catalogue.
    var key: String { "category-\(rawValue)" }

    /// The section's pages, in the order they stand in `DemoPage`.
    var pages: [DemoPage] { DemoPage.allCases.filter { $0.category == self } }

    var title: String {
        switch self {
        case .foundations: String(localized: "Foundations")
        case .elements: String(localized: "Elements")
        case .form: String(localized: "Form")
        case .date: String(localized: "Date & Time")
        case .containers: String(localized: "Containers")
        case .navigation: String(localized: "Navigation")
        case .overlays: String(localized: "Overlays")
        case .data: String(localized: "Data")
        case .charts: String(localized: "Charts")
        case .platform: String(localized: "Platform & services")
        case .adaptive: String(localized: "Adaptive")
        }
    }

    /// The line under the section's name in the catalogue.
    var summary: String {
        switch self {
        case .foundations:
            String(localized: "Colours, the type scale and the theme itself: the ground every component stands on.")
        case .elements: String(localized: "The smallest parts of a screen: button, text, icon, badge.")
        case .form:
            String(localized: "Everything that takes a value from the user: text fields, checkboxes, switches.")
        case .date: String(localized: "Components that have a day, a stretch of days or a time chosen.")
        case .containers:
            String(
                localized: """
                    Surfaces that gather and arrange content: card, tabs, accordion, the scaffolds of a page and of a \
                    sign-in screen.
                    """
            )
        case .navigation: String(localized: "Components that say where in the app you are and take you somewhere else.")
        case .overlays: String(localized: "What opens over the page: dialog, sheet, menu, tooltip, snackbar.")
        case .data: String(localized: "Components that show a set of content.")
        case .charts:
            String(
                localized: """
                    Components that show numbers as lines, areas, ranges, bars, steps, candles, slices, gauges, \
                    points, webs, cells, tiles, funnels, flows and bars of time.
                    """
            )
        case .platform:
            String(
                localized: """
                    The services under the components: platform, haptics, clipboard, files, shortcuts, language, events.
                    """
            )
        case .adaptive:
            String(localized: "Screens that change with the window's size, and the helpers that build them.")
        }
    }

    /// The icon in the side menu, which stands alone where the menu is a narrow strip.
    var icon: PantrixVector {
        switch self {
        case .foundations: .layers
        case .elements: .element
        case .form: .form
        case .date: .calendar
        case .containers: .container
        case .navigation: .compass
        case .overlays: .overlay
        case .data: .columns
        case .charts: .trend
        case .platform: .code
        case .adaptive: .devices
        }
    }
}
