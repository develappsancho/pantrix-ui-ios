#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Skeleton") { PreviewFrame { SkeletonSample() } }

    #Preview("Skeleton, dark") { PreviewFrame(dark: true) { SkeletonSample() } }

    private struct SkeletonSample: View {
        var body: some View {
            PantrixSkeleton().frame(height: 96)
            PantrixSkeletonText(lines: 3)
        }
    }
#endif
