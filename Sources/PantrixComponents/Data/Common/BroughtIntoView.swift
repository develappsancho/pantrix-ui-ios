import SwiftUI
import UIKit

/// Brings the row it stands behind into view, in everything that scrolls around it, once it is there.
///
/// SwiftUI scrolls the one view a `ScrollViewReader` is round. A view that is as tall as its lines stands in a page of
/// the app's, which is asked here.
struct BroughtIntoView: UIViewRepresentable {
    let done: () -> Void

    func makeUIView(context: Context) -> Marker { Marker(done: done) }

    func updateUIView(_ view: Marker, context: Context) {}

    final class Marker: UIView {
        private let done: () -> Void

        init(done: @escaping () -> Void) {
            self.done = done
            super.init(frame: .zero)
            isUserInteractionEnabled = false
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { nil }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil else { return }
            // Once it is laid out where it stands.
            Task { @MainActor [weak self] in self?.show() }
        }

        private func show() {
            var around = superview
            while let next = around {
                if let scroll = next as? UIScrollView {
                    var row = convert(bounds, to: scroll)
                    // Up and down alone: a row may be wider than what it scrolls in.
                    row.origin.x = scroll.contentOffset.x
                    row.size.width = 1
                    scroll.scrollRectToVisible(row, animated: !UIAccessibility.isReduceMotionEnabled)
                }
                around = next.superview
            }
            done()
        }
    }
}
