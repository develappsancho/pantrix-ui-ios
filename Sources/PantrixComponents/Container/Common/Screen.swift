import PantrixFoundation
import SwiftUI

extension View {
    /// Names what the view holds after a screen with a key, so that the tags inside say which screen they are on. A
    /// screen without one names nothing.
    func scoped(by tagKey: String?) -> some View { modifier(ScreenScope(tagKey: tagKey)) }

    /// Tells the theme's analytics that a screen with a key is shown.
    func screenShown(_ component: String, tag: String?, tagKey: String?) -> some View {
        modifier(ScreenShown(component: component, tag: tag, tagKey: tagKey))
    }

    /// Stands a bar at the view's foot, above the home indicator. The keyboard comes over it, and what the view holds
    /// ends at whichever of the two is higher.
    func footBar(@ViewBuilder _ bar: () -> some View) -> some View { modifier(FootBar(bar: bar())) }
}

private struct ScreenScope: ViewModifier {
    let tagKey: String?
    @Environment(\.pantrixTestScope) private var around

    func body(content: Content) -> some View {
        content.environment(\.pantrixTestScope, name)
    }

    private var name: String? {
        guard let tagKey else { return around }
        return around.map { "\($0).\(tagKey)" } ?? tagKey
    }
}

private struct ScreenShown: ViewModifier {
    let component: String
    let tag: String?
    let tagKey: String?
    private var around = Surroundings()

    init(component: String, tag: String?, tagKey: String?) {
        self.component = component
        self.tag = tag
        self.tagKey = tagKey
    }

    func body(content: Content) -> some View {
        content.task(id: tag) {
            if tagKey != nil { around.track(component, "show", tag: tag) }
        }
    }
}

private struct FootBar<Bar: View>: ViewModifier {
    let bar: Bar
    @State private var covered: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if Bar.self != EmptyView.self { CoveredBar(covered: covered) { bar } }
            }
            .readingKeyboard($covered)
    }
}

extension View {
    /// Tells how far the keyboard comes over the view's foot.
    func readingKeyboard(_ covered: Binding<CGFloat>) -> some View { modifier(KeyboardReader(covered: covered)) }
}

private struct KeyboardReader: ViewModifier {
    @Binding var covered: CGFloat
    /// What stands at the window's foot with the keyboard, and what does without it.
    @State private var whole: CGFloat = 0
    @State private var own: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .background { foot { whole = $0 } }
            .background { foot { own = $0 }.ignoresSafeArea(.keyboard) }
            .onChange(of: whole - own) { _, now in covered = max(0, now) }
    }

    private func foot(_ tell: @escaping (CGFloat) -> Void) -> some View {
        Color.clear
            .onGeometryChange(for: CGFloat.self, of: \.safeAreaInsets.bottom) { tell($0) }
            .accessibilityHidden(true)
    }
}

/// Keeps a bar where it stands without the keyboard, and takes only the room of the part of it that is over the
/// keyboard.
struct CoveredBar: Layout {
    let covered: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let bar = subviews.first?.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil)) ?? .zero
        return CGSize(width: bar.width, height: max(0, bar.height - covered))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(
            at: CGPoint(x: bounds.midX, y: bounds.maxY + covered),
            anchor: .bottom,
            proposal: ProposedViewSize(width: bounds.width, height: nil)
        )
    }
}
