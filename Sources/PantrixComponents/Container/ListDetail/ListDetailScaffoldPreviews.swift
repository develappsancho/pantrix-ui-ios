#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("List and detail") { PantrixPreviewTheme { ListDetailSample() } }

    #Preview("List and detail, dark") { PantrixPreviewTheme(dark: true) { ListDetailSample() } }

    private struct ListDetailSample: View {
        @State private var state = PantrixListDetailState()

        var body: some View {
            PantrixListDetailScaffold(state: state, resizable: true) { _ in
                VStack {
                    ForEach(["Ada", "Grace"], id: \.self) { name in
                        PantrixButton(name, variant: .text, fullWidth: true) { state.select(name) }
                    }
                    Spacer()
                }
            } detail: { key, scaffold in
                VStack {
                    if scaffold.isSinglePane { PantrixBackButton { state.back() } }
                    PantrixText(key)
                    Spacer()
                }
            } emptyDetail: { _ in
                PantrixEmptyState("Choose a person")
            }
        }
    }
#endif
