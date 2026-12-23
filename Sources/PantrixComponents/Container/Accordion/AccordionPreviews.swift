#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Accordion") { PreviewFrame { AccordionSample() } }

    #Preview("Accordion, dark") { PreviewFrame(dark: true) { AccordionSample() } }

    private struct AccordionSample: View {
        @State private var open: Set<String> = ["delivery"]

        var body: some View {
            ForEach(PantrixAccordionVariant.allCases, id: \.self) { variant in
                PantrixAccordion(
                    sections: [
                        .init(key: "delivery", title: "When will it arrive?", icon: .calendar) {
                            PantrixText("Within three days.")
                        },
                        .init(key: "returns", title: "Can I send it back?", subtitle: "Thirty days") {
                            PantrixText("Yes, for free.")
                        }
                    ],
                    expanded: $open,
                    variant: variant
                )
            }
        }
    }
#endif
