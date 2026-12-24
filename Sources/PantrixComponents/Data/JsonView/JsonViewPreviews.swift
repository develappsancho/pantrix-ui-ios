#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("JSON view") { PreviewFrame { JsonViewSample() } }

    #Preview("JSON view, dark") { PreviewFrame(dark: true) { JsonViewSample() } }

    private struct JsonViewSample: View {
        var body: some View {
            PantrixJsonView(#"{"id": 42, "name": "Ada", "tags": ["maths", "engine"], "manager": null}"#, search: "en")
            PantrixJsonView(#"{"retries": 3,}"#)
        }
    }
#endif
