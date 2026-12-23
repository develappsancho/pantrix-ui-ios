#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Select") { PreviewFrame { SelectSample() } }

    #Preview("Select, dark") { PreviewFrame(dark: true) { SelectSample() } }

    private struct SelectSample: View {
        @State private var country: String? = "tr"

        var body: some View {
            PantrixSelect(
                options: [
                    .init(value: "tr", label: "Türkiye"), .init(value: "de", label: "Germany"),
                    .init(value: "jp", label: "Japan", enabled: false)
                ],
                selected: $country,
                label: "Country",
                supportingText: "Where the order goes",
                searchable: true
            )
            PantrixSelect(
                options: [PantrixSelectOption<String>](),
                selected: $country,
                label: "City",
                placeholder: "Choose a city",
                error: true
            )
        }
    }
#endif
