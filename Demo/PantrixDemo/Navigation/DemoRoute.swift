import Foundation
import PantrixFoundation

/// The parts of the app a bar can stand for. The pages of the components belong to `components`: while one is open, it
/// is that part that is marked.
enum DemoSection: String, CaseIterable {
    case overview, components, settings

    var title: String {
        switch self {
        case .overview: String(localized: "Overview")
        case .components: String(localized: "Components")
        case .settings: String(localized: "Settings")
        }
    }

    var icon: PantrixVector {
        switch self {
        case .overview: .home
        case .components: .grid
        case .settings: .sliders
        }
    }

    /// The page the part opens with.
    var route: DemoRoute {
        switch self {
        case .overview: .overview
        case .components: .components
        case .settings: .settings
        }
    }
}

/// Where the app can be.
enum DemoRoute: Hashable, Codable {
    case overview, components, settings
    case page(DemoPage)
    /// A page of the demo as it was before each component had its own: open until the ones it has are written.
    case earlier(EarlierPage)

    var title: String {
        switch self {
        case .overview: "Pantrix UI"
        case .components: DemoSection.components.title
        case .settings: DemoSection.settings.title
        case .page(let page): page.title
        case .earlier(let page): page.title
        }
    }

    /// The route's key in every language: what its link and its row in the side menu say.
    var key: String {
        switch self {
        case .overview: "overview"
        case .components: "components"
        case .settings: "settings"
        case .page(let page): page.key
        case .earlier(let page): page.key
        }
    }

    var section: DemoSection {
        switch self {
        case .overview: .overview
        case .components, .page, .earlier: .components
        case .settings: .settings
        }
    }

    /// The route of a key, or nil where nothing has it.
    init?(key: String) {
        if let section = DemoSection.allCases.first(where: { $0.route.key == key }) {
            self = section.route
        } else if let page = DemoPage.written.first(where: { $0.key == key }) {
            self = .page(page)
        } else if let page = EarlierPage.allCases.first(where: { $0.key == key }) {
            self = .earlier(page)
        } else {
            return nil
        }
    }

    /// The route of a link: `pantrixui-ios://page/<key>`.
    init?(link: URL) {
        guard link.scheme == "pantrixui-ios", link.host() == "page" else { return nil }
        self.init(key: link.lastPathComponent)
    }
}

extension DemoPage: Codable {}
