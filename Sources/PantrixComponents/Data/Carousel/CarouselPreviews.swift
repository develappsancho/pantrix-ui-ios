#if DEBUG
    import PantrixFoundation
    import SwiftUI

    #Preview("Carousel") { PreviewFrame { CarouselSample() } }

    #Preview("Carousel, dark") { PreviewFrame(dark: true) { CarouselSample() } }

    private struct CarouselSample: View {
        @State private var page = 1

        var body: some View {
            PantrixCarousel(pageCount: 4, currentPage: $page) { slide($0) }
            PantrixCarousel(
                pageCount: 4,
                currentPage: $page,
                loop: true,
                autoAdvanceMillis: 5000,
                style: PantrixCarouselStyle(controls: .always, placement: .overlaid)
            ) {
                slide($0)
            }
        }

        private func slide(_ index: Int) -> some View {
            PantrixCard { PantrixText("Slide \(index + 1)").frame(maxWidth: .infinity, minHeight: 80) }
        }
    }
#endif
