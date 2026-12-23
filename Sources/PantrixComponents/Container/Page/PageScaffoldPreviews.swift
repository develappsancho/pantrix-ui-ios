#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Page") { PantrixPreviewTheme { PageSample() } }

    #Preview("Page, dark") { PantrixPreviewTheme(dark: true) { PageSample() } }

    #Preview("Page, a large title") { PantrixPreviewTheme { PageSample(largeTitle: true) } }

    private struct PageSample: View {
        var largeTitle = false

        var body: some View {
            PantrixLazyPageScaffold(
                "Orders",
                subtitle: "This week",
                onBack: {},
                actions: [
                    .init(key: "new", label: "New order", icon: .plus, primary: true),
                    .init(key: "export", label: "Export", icon: .download), .init(key: "archive", label: "Archive")
                ],
                largeTitle: largeTitle,
                spacing: 12
            ) {
                ForEach(1..<30) { PantrixText("Order \($0)") }
            }
        }
    }
#endif
