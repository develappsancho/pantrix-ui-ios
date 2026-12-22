#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Badge") { PreviewFrame { BadgeSample() } }

    #Preview("Badge, dark") { PreviewFrame(dark: true) { BadgeSample() } }

    private struct BadgeSample: View {
        var body: some View {
            HStack {
                ForEach(PantrixBadgeTone.allCases, id: \.self) { PantrixBadge(count: 12, tone: $0) }
                PantrixBadge(count: 1200)
                PantrixBadge(pulse: true)
            }
            HStack(spacing: 24) {
                PantrixBadgedBox {
                    PantrixIcon(.inbox)
                } badge: {
                    PantrixBadge(count: 3)
                }
                PantrixBadgedBox(overlap: .circular) {
                    PantrixAvatar(accessibilityLabel: nil, initials: "AL")
                } badge: {
                    PantrixBadge(tone: .success)
                }
            }
        }
    }
#endif
