import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The app's frame: the navigation where the window has room for it, the open page, and the snackbars over it.
struct DemoShell: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(DemoSettings.self) private var settings
    @State private var snackbars = PantrixSnackbarState()

    var body: some View {
        let own = PantrixSnackbarColors(container: theme.ownColor.color, content: theme.ownColor.onColor)
        PantrixScaffold(snackbars: snackbars) {
            DemoPages()
        } navigation: { placement in
            DemoNavigation(placement: placement)
        } snackbarHost: {
            PantrixSnackbarHost(snackbars, colors: settings.hasOwnSnackbars ? own : nil)
        }
        .clearFocusOnTap()
        .demoCommands()
    }
}

/// The open page. A phone pushes one page over another and goes back with a swipe; beside a side menu the next page is
/// there at once, in the place of the one before.
private struct DemoPages: View {
    @Environment(\.pantrixWindow) private var window
    @Environment(DemoNavigator.self) private var navigator

    var body: some View {
        @Bindable var navigator = navigator
        if window.widthClass == .compact {
            NavigationStack(path: $navigator.path) {
                RoutePage(route: .overview)
                    .navigationDestination(for: DemoRoute.self) { RoutePage(route: $0) }
            }
        } else {
            RoutePage(route: navigator.route).id(navigator.route)
        }
    }
}

private struct RoutePage: View {
    let route: DemoRoute

    var body: some View {
        Group {
            switch route {
            case .page(let page): ComponentPage(page: page)
            case .earlier(let page): PantrixTestScope(page.key) { page.view }
            case .overview: section { OverviewPage() }
            case .components: section { CataloguePage() }
            case .settings: section { SettingsPage() }
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }

    private func section(@ViewBuilder content: () -> some View) -> some View {
        PantrixPageScaffold(route.title, content: content, trailing: { DemoBarButtons(page: route.key) })
    }
}
