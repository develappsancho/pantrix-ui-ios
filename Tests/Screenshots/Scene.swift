import PantrixComponents
import PantrixFoundation
import SwiftUI
import Testing

/// Something to draw for a screenshot: a component in every look it has, in a frame as wide as a narrow phone.
///
/// The scenes are the ones the Compose Multiplatform library draws, under the same names and with the same words, so
/// that its images can be laid beside these.
nonisolated struct Scene: CustomTestStringConvertible, Sendable {
    let name: String
    /// Why the scene is not the Compose Multiplatform library's own, or nil where it is and the two are compared.
    let differs: String?
    private let content: @MainActor @Sendable () -> AnyView

    init(_ name: String, differs: String? = nil, @ViewBuilder _ content: @escaping @MainActor @Sendable () -> some View)
    {
        self.name = name
        self.differs = differs
        self.content = { AnyView(content()) }
    }

    var testDescription: String { name }

    static var all: [Scene] { elements }

    /// The scene in a theme that nothing moves in.
    @MainActor
    func view(dark: Bool) -> some View {
        PantrixTheme(
            darkTheme: dark,
            colors: dark ? .dark : .light,
            motion: PantrixMotion(reduceMotion: true),
            locale: .english
        ) {
            content()
        }
        .environment(\.colorScheme, dark ? .dark : .light)
        .environment(\.dynamicTypeSize, .large)
        .environment(\.layoutDirection, .leftToRight)
        .frame(width: Self.width)
        .fixedSize(horizontal: false, vertical: true)
    }

    private static let width: CGFloat = 360
}

/// The frame a component is drawn in: a surface with the component's looks one under the other.
struct SceneFrame<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    @ViewBuilder let content: (PantrixThemeValues) -> Content

    var body: some View {
        PantrixSurface(shape: .rectangle) {
            VStack(alignment: .leading, spacing: theme.spacing.sm) { content(theme) }
                .padding(theme.spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
