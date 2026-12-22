#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Avatar") { PreviewFrame { AvatarSample() } }

    #Preview("Avatar, dark") { PreviewFrame(dark: true) { AvatarSample() } }

    private struct AvatarSample: View {
        var body: some View {
            HStack {
                ForEach(PantrixAvatarTone.allCases, id: \.self) {
                    PantrixAvatar(accessibilityLabel: nil, initials: "AL", tone: $0)
                }
            }
            HStack {
                PantrixAvatar(accessibilityLabel: nil, icon: .person, size: 56)
                PantrixAvatar(accessibilityLabel: nil, initials: "AL", style: PantrixAvatarStyle(shape: .medium))
                PantrixAvatar(accessibilityLabel: nil, colors: PantrixAvatarColors(border: .gray)) { Color.teal }
            }
        }
    }
#endif
