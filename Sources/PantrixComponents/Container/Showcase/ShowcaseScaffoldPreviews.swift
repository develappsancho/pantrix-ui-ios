#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Showcase") { PantrixPreviewTheme { ShowcaseSample() } }

    #Preview("Showcase, dark") { PantrixPreviewTheme(dark: true) { ShowcaseSample() } }

    #Preview("Showcase, a tablet", traits: .fixedLayout(width: 1000, height: 700)) {
        PantrixPreviewTheme { ShowcaseSample() }
    }

    private struct ShowcaseSample: View {
        @State private var email = ""

        var body: some View {
            PantrixShowcaseScaffold(title: "Sign in", scrim: .bottom) { _ in
                PantrixText("Sign in", style: .init(weight: .bold, size: 28))
                PantrixTextField(text: $email, label: "Email")
                PantrixButton("Go on", fullWidth: true) {}
            } showcase: {
                PantrixText("What there is to show")
            } bottomBar: { _ in
                PantrixText("No account yet?")
            }
        }
    }
#endif
