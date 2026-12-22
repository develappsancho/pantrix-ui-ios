#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Link") { PreviewFrame { LinkSample() } }

    #Preview("Link, dark") { PreviewFrame(dark: true) { LinkSample() } }

    private struct LinkSample: View {
        var body: some View {
            PantrixLink("Forgot your password?") {}
            PantrixLink("Not available yet") {}.disabled(true)
        }
    }
#endif
