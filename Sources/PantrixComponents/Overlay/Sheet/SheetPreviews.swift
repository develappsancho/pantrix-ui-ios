#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Sheet") { PreviewFrame { SheetSample(edge: .bottom) } }

    #Preview("Sheet, dark") { PreviewFrame(dark: true) { SheetSample(edge: .bottom) } }

    #Preview("Sheet, at the end") { PreviewFrame { SheetSample(edge: .end) } }

    private struct SheetSample: View {
        let edge: PantrixSheetEdge
        @State private var isOpen = true
        @State private var sort = "Newest"
        @Environment(\.pantrixTheme) private var theme

        var body: some View {
            PantrixButton("Sort", variant: .outline) { isOpen = true }
                .pantrixSheet(visible: $isOpen, title: "Sort by", edge: edge) {
                    VStack(alignment: .leading) {
                        ForEach(["Newest", "Oldest", "Price"], id: \.self) { name in
                            PantrixRadioButton(selected: sort == name, label: name) { sort = name }
                        }
                    }
                    .padding(.horizontal, theme.spacing.lg)
                }
        }
    }
#endif
