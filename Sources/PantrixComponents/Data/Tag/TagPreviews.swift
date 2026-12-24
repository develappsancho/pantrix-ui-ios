#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Tag") { PreviewFrame { TagSample() } }

    #Preview("Tag, dark") { PreviewFrame(dark: true) { TagSample() } }

    private struct TagSample: View {
        var body: some View {
            ForEach(PantrixTagVariant.allCases, id: \.self) { variant in
                HStack {
                    PantrixTag("Paid", tone: .success, variant: variant, dot: true)
                    PantrixTag("Overdue", tone: .danger, variant: variant)
                    PantrixTag("Version 2.4", variant: variant)
                }
            }
            HStack {
                ForEach(PantrixTagSize.allCases, id: \.self) { PantrixTag("Live", tone: .info, dot: true, size: $0) }
            }
            PantrixTag("Draft", trailingIcon: .chevronDown, action: {})
        }
    }
#endif
