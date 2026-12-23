#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Supporting pane") { PantrixPreviewTheme { SupportingPaneSample() } }

    #Preview("Supporting pane, dark") { PantrixPreviewTheme(dark: true) { SupportingPaneSample() } }

    private struct SupportingPaneSample: View {
        @State private var state = PantrixSupportingPaneState()

        var body: some View {
            PantrixSupportingPaneScaffold(state: state, supportingTitle: "Comments", resizable: true) { scaffold in
                VStack {
                    PantrixText("The report")
                    PantrixButton(scaffold.isSupportingShown ? "Hide the comments" : "Show the comments") {
                        if scaffold.isSupportingShown { state.hide() } else { state.show() }
                    }
                }
            } supporting: { _ in
                PantrixText("Two comments").padding()
            }
        }
    }
#endif
