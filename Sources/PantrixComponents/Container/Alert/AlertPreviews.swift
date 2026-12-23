#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Alert") { PreviewFrame { AlertSample() } }

    #Preview("Alert, dark") { PreviewFrame(dark: true) { AlertSample() } }

    private struct AlertSample: View {
        var body: some View {
            PantrixAlert("The report is ready.", tone: .success)
            PantrixAlert("Your card runs out this month.", tone: .warning, title: "Check your payment") {
                PantrixButton("Update", variant: .outline, size: .small) {}
            } onDismiss: {
            }
            PantrixAlert("The upload failed.", tone: .danger, variant: .outline)
            PantrixAlert("A new version is ready.", tone: .primary, variant: .accent)
        }
    }
#endif
