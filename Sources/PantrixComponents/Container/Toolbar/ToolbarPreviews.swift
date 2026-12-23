#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Toolbar") { PreviewFrame { ToolbarSample() } }

    #Preview("Toolbar, dark") { PreviewFrame(dark: true) { ToolbarSample() } }

    private struct ToolbarSample: View {
        var body: some View {
            ForEach([360, 240, 120], id: \.self) { width in
                PantrixToolbar(
                    start: [
                        .button(key: "copy", label: "Copy", icon: .copy, priority: 1) {},
                        .divider(key: "line"),
                        .menu(key: "format", label: "JSON", items: [], icon: .code)
                    ],
                    end: [.iconButton(key: "refresh", icon: .refresh, label: "Refresh") {}]
                )
                .frame(width: width)
            }
        }
    }
#endif
