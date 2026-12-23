#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Diagnostics inspector") { InspectorSample() }

    #Preview("Diagnostics inspector, dark") { InspectorSample(dark: true) }

    private struct InspectorSample: View {
        var dark = false
        @State private var findings = PantrixFindings()

        var body: some View {
            PantrixTheme(darkTheme: dark, diagnostics: findings) {
                PantrixDiagnosticsInspector(findings: findings) {
                    PantrixIconButton(.close, accessibilityLabel: "") {}
                }
            }
        }
    }
#endif
