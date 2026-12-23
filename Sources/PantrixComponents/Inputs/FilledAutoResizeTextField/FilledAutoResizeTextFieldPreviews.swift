#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("FilledAutoResizeTextField") { PreviewFrame { FilledAutoResizeTextFieldSample() } }

    #Preview("FilledAutoResizeTextField, dark") { PreviewFrame(dark: true) { FilledAutoResizeTextFieldSample() } }

    private struct FilledAutoResizeTextFieldSample: View {
        @Environment(\.pantrixTheme) private var theme
        @State private var amount = "1250000000000,00"

        var body: some View {
            PantrixFilledAutoResizeTextField(text: $amount, label: "Amount", textStyle: theme.typography.headline) {
            } trailingIcon: {
                PantrixText("TL")
            }
            PantrixFilledAutoResizeTextField(
                text: $amount,
                label: "Note",
                textStyle: theme.typography.title,
                singleLine: false,
                maxLines: 3
            )
        }
    }
#endif
