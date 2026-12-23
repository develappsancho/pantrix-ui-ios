#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("AutoResizeTextField") { PreviewFrame { AutoResizeTextFieldSample() } }

    #Preview("AutoResizeTextField, dark") { PreviewFrame(dark: true) { AutoResizeTextFieldSample() } }

    private struct AutoResizeTextFieldSample: View {
        @Environment(\.pantrixTheme) private var theme
        @State private var amount = "1250000000000,00"

        var body: some View {
            PantrixAutoResizeTextField(text: $amount, label: "Amount", textStyle: theme.typography.headline) {
            } trailingIcon: {
                PantrixText("TL")
            }
            PantrixAutoResizeTextField(
                text: $amount,
                label: "Note",
                textStyle: theme.typography.title,
                singleLine: false,
                maxLines: 3
            )
        }
    }
#endif
