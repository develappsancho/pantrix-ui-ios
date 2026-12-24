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
            // How far what is in view will have gone up once every scroll inside the next has come to its end: a scroll
            // that is on its way still says where it was.
            var gone: CGFloat = 0
            var around = superview
            while let next = around {
                if let scroll = next as? UIScrollView {
                    let row = convert(bounds, to: scroll).offsetBy(dx: 0, dy: -gone)
                    let way = scroll.way(to: row)
                    if way != 0 {
                        let to = CGPoint(x: scroll.contentOffset.x, y: scroll.contentOffset.y + way)
                        scroll.setContentOffset(to, animated: !UIAccessibility.isReduceMotionEnabled)
                    }
                    gone += way
                }
                around = next.superview
            }
            done()
        }
    }
}

extension UIScrollView {
    /// How far the view has to scroll for a row to be in sight, no further than it has to go and than there is: down
    /// for one below, up for one above, and nothing for one in sight already.
    fileprivate func way(to row: CGRect) -> CGFloat {
        let seen = bounds.inset(by: adjustedContentInset)
        let way =
            row.minY < seen.minY || row.height > seen.height
            ? row.minY - seen.minY : max(0, row.maxY - seen.maxY)
        let least = -adjustedContentInset.top
        let most = max(least, contentSize.height + adjustedContentInset.bottom - bounds.height)
        return min(max(contentOffset.y + way, least), most) - contentOffset.y
    }
}
