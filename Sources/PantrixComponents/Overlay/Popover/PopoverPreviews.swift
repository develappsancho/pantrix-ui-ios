#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Popover") { PreviewFrame { PopoverSample() } }

    #Preview("Popover, dark") { PreviewFrame(dark: true) { PopoverSample() } }

    private struct PopoverSample: View {
        @State private var isOpen = true

        var body: some View {
            PantrixPopover(visible: $isOpen, alignment: .start, title: "Awaiting payment") {
                PantrixButton("Status", variant: .outline) { isOpen = true }
            } content: {
                PantrixText("The order leaves the warehouse once the payment is in.")
            }
        }
    }
#endif
