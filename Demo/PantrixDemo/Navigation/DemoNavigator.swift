import Foundation

/// Where the app is, and how it got there: the pages one over the other, the last of them open.
///
/// The overview is always at the bottom, and a component's page always stands on the catalogue, so that going back from
/// it lands there however it was opened. "Settings" stands over whatever was open, and closing it goes back to that.
@Observable
final class DemoNavigator {
    /// The pages over the overview.
    var path: [DemoRoute] = []

    var route: DemoRoute { path.last ?? .overview }

    /// The section the catalogue shows alone, or nil for all of them.
    var category: DemoCategory?

    /// Whether the commands are open.
    var isShowingCommands = false

    /// Opens a page, over the catalogue. The page that is open stays where it was scrolled to.
    func open(_ page: DemoPage) { open(.page(page)) }

    /// Opens the catalogue with one section, or with all of them.
    func browse(_ category: DemoCategory?) {
        self.category = category
        if route.section == .components { path = [.components] } else { select(.components) }
    }

    /// Goes where a row of the navigation leads.
    func go(_ route: DemoRoute) {
        switch route {
        case .page, .earlier: open(route)
        case .overview, .components, .settings: select(route.section)
        }
    }

    /// Goes to where a link points: to a page of its own, or to the overview when it is nowhere.
    func show(_ route: DemoRoute?) {
        guard let route, route != .overview else { return path = [] }
        go(route)
    }

    func back() { if !path.isEmpty { path.removeLast() } }

    private func open(_ route: DemoRoute) { if self.route != route { path = [.components, route] } }

    /// A part of the app is opened where it was left while "Settings" stands over it, and pressed again it goes back to
    /// its first page.
    private func select(_ section: DemoSection) {
        let isOpen = route.section == section
        if section == .settings {
            if !isOpen { path.append(.settings) }
        } else {
            path.removeAll { $0 == .settings }
            if isOpen || route.section != section { path = section == .components ? [.components] : [] }
        }
    }
}
