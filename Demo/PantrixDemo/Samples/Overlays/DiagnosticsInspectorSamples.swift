import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What the theme's diagnostics have found, over the app: a button with the number of findings, and on its press a
/// list; the component of the finding that is chosen in the list is outlined on the screen. This app is under one too:
/// the button in the window's bottom corner, while there is one, is for the app's own findings. It is for development:
/// leave it out of what people are given.
///
/// - **It wraps the app.** `PantrixDiagnosticsInspector(findings: findings) { App() }`: the content fills the room, and
///   gets every press but the ones on the button.
/// - **Unseen while nothing is found.** The button comes with the first finding and goes when the list is cleared.
/// - **Outline.** The component of the finding chosen in the list is outlined until the screen is next pressed; a
///   finding whose component is not on the screen says so, and cannot be chosen.
/// - **Where it stands.** `alignment` chooses the button's corner; the default is the bottom of the end edge
///   (`.bottomTrailing`).
enum DiagnosticsInspectorSamples: DemoSamples {
    static let api = ["PantrixDiagnosticsInspector"]

    static let examples = [
        DemoExample("Over a screen") { DiagnosticsInspectorOverAScreenSample() },
        DemoExample("Its button at the top") { DiagnosticsInspectorAtTheTopSample() }
    ]
}

/// A screen with two findings: a button in a pale colour and an icon button with a blank name. They are found a moment
/// after the screen is there. Press the button at the bottom of the end edge, and choose a finding in the list: its
/// component is outlined.
private struct DiagnosticsInspectorOverAScreenSample: View {
    @State private var findings = PantrixFindings()

    var body: some View {
        PantrixTheme(diagnostics: findings) {
            PantrixDiagnosticsInspector(findings: findings, tagKey: "orders") {
                OrdersScreen(tagKey: "orders")
            }
            .frame(height: 240)
        }
    }
}

/// The button at the top, where it can stand beside a bar's actions.
private struct DiagnosticsInspectorAtTheTopSample: View {
    @State private var findings = PantrixFindings()

    var body: some View {
        PantrixTheme(diagnostics: findings) {
            PantrixDiagnosticsInspector(findings: findings, alignment: .topTrailing, tagKey: "orders_top") {
                OrdersScreen(tagKey: "orders_top")
            }
            .frame(height: 240)
        }
    }
}

/// The screen of the orders, with two defects in it for the diagnostics to find. The keys of its controls are made of
/// `tagKey`: the same screen stands in two places, and one tag on two components would be a defect more.
private struct OrdersScreen: View {
    @Environment(\.pantrixTheme) private var theme
    let tagKey: String

    var body: some View {
        PantrixCard(variant: .outlined) {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                PantrixText(String(localized: "Orders"), style: theme.typography.headline)
                PantrixText(String(localized: "Three orders are waiting to be sent."))
                // The first defect: the text is in the colour of a ground, and hardly reads on the pale fill.
                PantrixButton(
                    String(localized: "Send"),
                    fullWidth: true,
                    colors: PantrixButtonColors(
                        container: theme.colors.warning.container,
                        content: theme.colors.surface
                    ),
                    tagKey: "\(tagKey)_send"
                ) {}
                // The second: a blank name, for which VoiceOver says nothing.
                PantrixIconButton(.moreHorizontal, accessibilityLabel: "", tagKey: "\(tagKey)_more") {}
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}
