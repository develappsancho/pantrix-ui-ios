import SwiftUI

extension View {
    /// Has what a control reports be taken as another component's own, which is built on that control: one press is one
    /// event.
    ///
    /// The control's reports reach the app under the component's name and tag. Its report of the action the component
    /// reports by itself, with what it knows of it, is dropped.
    ///
    /// - Parameters:
    ///   - component: The name the reports carry, such as `PageSize`.
    ///   - tag: The component's own tag, in place of the control's.
    ///   - action: The action the component reports by itself.
    package func reported(as component: String, tag: String?, itself action: String) -> some View {
        transformEnvironment(\.pantrixTheme) { theme in
            var values = theme.values
            values.analytics = ReportedAs(analytics: values.analytics, component: component, tag: tag, action: action)
            theme = PantrixThemeValues(values)
        }
    }

    /// Has a control another component is built on report nothing: heard beside the component's own event, one press
    /// would be counted twice.
    package func unreported() -> some View {
        transformEnvironment(\.pantrixTheme) { theme in
            var values = theme.values
            values.analytics = .noOp
            theme = PantrixThemeValues(values)
        }
    }
}

private struct ReportedAs: PantrixAnalytics {
    let analytics: any PantrixAnalytics
    let component: String
    let tag: String?
    let action: String

    func track(_ event: PantrixUIEvent) {
        guard event.action != action else { return }
        analytics.track(
            PantrixUIEvent(
                component: component,
                action: event.action,
                testTag: tag,
                screen: event.screen,
                props: event.props
            )
        )
    }
}
