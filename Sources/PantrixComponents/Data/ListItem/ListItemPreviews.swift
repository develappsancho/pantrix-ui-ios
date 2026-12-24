#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("List item") { PreviewFrame { ListItemSample() } }

    #Preview("List item, dark") { PreviewFrame(dark: true) { ListItemSample() } }

    private struct ListItemSample: View {
        @State private var open = "Mert"

        var body: some View {
            VStack(spacing: 0) {
                ForEach(["Ada", "Mert"], id: \.self) { name in
                    PantrixListItem(
                        name,
                        supportingText: "The agenda of Monday's meeting",
                        trailingText: "12:40",
                        selected: name == open,
                        divider: .inset
                    ) {
                        open = name
                    } leading: {
                        PantrixAvatar(accessibilityLabel: nil, initials: name)
                    }
                }
                PantrixListItem(
                    "Order 1042",
                    supportingText: "Two books",
                    overline: "28 October",
                    trailing: {
                        PantrixTag("On its way", tone: .info)
                    }
                )
                PantrixListItem("Downloads", trailingText: "Wi-Fi only", chevron: true, action: {})
            }
        }
    }
#endif
