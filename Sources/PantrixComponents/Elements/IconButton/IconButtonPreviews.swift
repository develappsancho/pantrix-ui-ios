#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("IconButton") { PreviewFrame { IconButtonSample() } }

    #Preview("IconButton, dark") { PreviewFrame(dark: true) { IconButtonSample() } }

    private struct IconButtonSample: View {
        var body: some View {
            ForEach([false, true], id: \.self) { isDisabled in
                HStack {
                    ForEach(PantrixButtonVariant.allCases, id: \.self) { variant in
                        PantrixIconButton(.close, accessibilityLabel: "Close", variant: variant) {}
                    }
                }
                .disabled(isDisabled)
            }
            HStack {
                ForEach(PantrixButtonSize.allCases, id: \.self) { size in
                    PantrixIconButton(.check, accessibilityLabel: "Done", variant: .soft, size: size) {}
                }
            }
        }
    }
#endif
