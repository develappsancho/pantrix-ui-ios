import SwiftUI
import UIKit

/// What an outermost theme keeps for the window its content is drawn in: the window as it is read, what stands over it,
/// and what its checks suspect.
@Observable
@MainActor
package final class PantrixWindowRoot {
    fileprivate(set) var size = CGSize.zero
    fileprivate(set) var posture = PantrixWindowPosture.flat
    fileprivate(set) var verticalBar: PantrixWindowVerticalBar?

    let modalLayers = ModalLayers()
    let transients = Transients()
    let desk = DiagnosticsDesk()
    package let presses = PressWatcher()

    /// The window itself, for what only UIKit does: showing the system's own sheets, putting the keyboard away.
    @ObservationIgnored package fileprivate(set) weak var window: UIWindow?

    package init() {}

    /// The window as it is read.
    var reading: PantrixWindow { PantrixWindow(size: size, posture: posture, verticalBar: verticalBar) }

    /// The view controller over everything in the window, which shows one of the system's own sheets.
    var presenter: UIViewController? {
        var top = window?.rootViewController
        while let next = top?.presentedViewController, !next.isBeingDismissed { top = next }
        return top
    }
}

extension EnvironmentValues {
    /// What the outermost theme keeps for the window, or nil outside a theme.
    @Entry package var pantrixWindowRoot: PantrixWindowRoot?
}

extension View {
    /// Reads the window the view stands in into a theme's root.
    func readingTheWindow(into root: PantrixWindowRoot) -> some View {
        // As tall as the content, to be told of a change, and of no width: `ImageRenderer` draws a sign in the place of
        // a view of UIKit's, which would show behind a themed view an app makes a picture of.
        background {
            WindowProbe(root: root).frame(width: 0).accessibilityHidden(true).allowsHitTesting(false).ignoresSafeArea()
        }
        .modifier(FoldProbe(root: root))
    }
}

/// Reads the size of the window, whatever the size of the theme's content, and the column the system keeps for its
/// bars.
private struct WindowProbe: UIViewRepresentable {
    let root: PantrixWindowRoot

    func makeUIView(context: Context) -> ProbeView { ProbeView(root: root) }

    func updateUIView(_ view: ProbeView, context: Context) {}

    final class ProbeView: UIView {
        private let root: PantrixWindowRoot
        private var sceneChanges: NSKeyValueObservation?

        init(root: PantrixWindowRoot) {
            self.root = root
            super.init(frame: .zero)
            isUserInteractionEnabled = false
            if #available(iOS 27.1, *) {
                registerForTraitChanges(UITraitCollection.systemTraitsAffectingVerticalBarEdge) {
                    (view: ProbeView, _) in
                    view.setNeedsLayout()
                }
            }
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) { fatalError("made in code alone") }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            root.window = window
            root.presses.watch(window)
            if let window { TypedCharacters.watch(window) }
            // The window may change without this view: its scene tells of that.
            sceneChanges = window?.windowScene?.observe(\.effectiveGeometry) { [weak self] _, _ in
                Task { @MainActor in self?.setNeedsLayout() }
            }
            setNeedsLayout()
        }

        override func safeAreaInsetsDidChange() {
            super.safeAreaInsetsDidChange()
            setNeedsLayout()
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            guard let window else { return }
            if root.size != window.bounds.size { root.size = window.bounds.size }
            let bar = verticalBar(in: window)
            if root.verticalBar != bar { root.verticalBar = bar }
        }

        /// Where a bar of the system's own thickness stands: under the clock, in the middle of what is over it. A bar
        /// as thick as the whole column would stand beside that.
        @available(iOS 27.1, *)
        private static func bar(onEdge edge: UIRectEdge) -> UIView.LayoutRegion {
            if #available(iOS 27.2, *) { .bar(onEdge: edge) } else { .bar(onEdge: edge, extent: 48) }
        }

        private func verticalBar(in window: UIWindow) -> PantrixWindowVerticalBar? {
            guard #available(iOS 27.1, *) else { return nil }
            let edge = window.traitCollection.verticalBarEdge
            guard edge != .unspecified else { return nil }
            let isRightToLeft = window.traitCollection.layoutDirection == .rightToLeft
            let isOnTheRight = (edge == .trailing) != isRightToLeft
            let width = isOnTheRight ? window.safeAreaInsets.right : window.safeAreaInsets.left
            guard width > 0 else { return nil }
            let bounds = window.bounds
            let column = CGRect(
                x: isOnTheRight ? bounds.maxX - width : bounds.minX,
                y: bounds.minY,
                width: width,
                height: bounds.height
            )
            // lint:allow FixedSide: The edge the system named is turned to a side of the screen above.
            let bars = bounds.inset(by: window.edgeInsets(for: Self.bar(onEdge: isOnTheRight ? .right : .left)))
            return PantrixWindowVerticalBar(bounds: column, barBounds: bars)
        }
    }
}

/// Reads the folds of the screen, from iOS 27.1 on.
private struct FoldProbe: ViewModifier {
    let root: PantrixWindowRoot

    func body(content: Content) -> some View {
        if #available(iOS 27.1, *) {
            content.modifier(Reading(root: root))
        } else {
            content
        }
    }

    @available(iOS 27.1, *)
    private struct Reading: ViewModifier {
        let root: PantrixWindowRoot
        @State private var status: DeviceHinge.Status?
        @State private var regions: [Region] = []

        struct Region: Hashable {
            /// The fold with the room to leave around it, in the window.
            let frame: CGRect
            let margins: EdgeInsets
            let isActive: Bool
            /// Whether the screen shows nothing there.
            let isHidden: Bool

            func hash(into hasher: inout Hasher) {
                for number in [frame.minX, frame.minY, frame.width, frame.height] { hasher.combine(number) }
            }
        }

        func body(content: Content) -> some View {
            content
                .background {
                    GeometryReader { place in
                        Color.clear.onChange(of: Self.regions(in: place), initial: true) { _, now in
                            regions = now
                            tell()
                        }
                    }
                    .ignoresSafeArea()
                }
                .onHingeChange { _, now in
                    status = now.hinge?.status
                    tell()
                }
        }

        private static func regions(in place: GeometryProxy) -> [Region] {
            let origin = place.frame(in: .global).origin
            func inWindow(_ frame: CGRect) -> CGRect { frame.offsetBy(dx: origin.x, dy: origin.y) }
            // A region keeps to the screen's own sides in every language.
            let hidden = place.reservedRegions(kind: .occlusion, layoutDirectionBehavior: .fixed)
                .filter(\.isActive).map(\.frame)
            return place.reservedRegions(
                kind: .division,
                options: .includeInactive,
                layoutDirectionBehavior: .fixed
            ).map { region in
                Region(
                    frame: inWindow(region.frame),
                    margins: region.margins,
                    isActive: region.isActive,
                    isHidden: region.isActive && hidden.contains { $0.intersects(region.frame) }
                )
            }
        }

        private func tell() {
            let folds = regions.map { region in
                let inner = CGRect(
                    x: region.frame.minX + region.margins.leading,
                    y: region.frame.minY + region.margins.top,
                    width: max(0, region.frame.width - region.margins.leading - region.margins.trailing),
                    height: max(0, region.frame.height - region.margins.top - region.margins.bottom)
                )
                return PantrixWindowFold(
                    bounds: inner,
                    orientation: region.frame.height > region.frame.width ? .vertical : .horizontal,
                    isHalfOpened: status == .partiallyOpen,
                    isSeparating: region.isActive,
                    isOccluding: region.isHidden,
                    clearance: region.frame
                )
            }
            let posture = PantrixWindowPosture(folds: folds)
            if root.posture != posture { root.posture = posture }
        }
    }
}
