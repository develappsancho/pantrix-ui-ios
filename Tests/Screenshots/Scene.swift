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
    /// Whether the scene has views of the system's own, fields or a scroll, which only a window draws.
    let hasFields: Bool
    /// How much of the scene may be drawn another way than the Compose Multiplatform library draws it, once the texts'
    /// heights are left out: the edges of the letters, and a text that is set smaller to fit, whose size the two find
    /// in steps of their own.
    let allowance: Double
    /// How many squares of the picture may hold something in one library's alone: a word that iOS puts on another line,
    /// so that none stands alone on the last one, and a scroll bar, which iOS shows only as something scrolls.
    let gaps: Int
    let width: CGFloat
    private let content: @MainActor @Sendable () -> AnyView

    init(
        _ name: String,
        differs: String? = nil,
        hasFields: Bool = false,
        allowance: Double = 0.005,
        gaps: Int = 0,
        width: CGFloat = 360,
        @ViewBuilder _ content: @escaping @MainActor @Sendable () -> some View
    ) {
        self.name = name
        self.differs = differs
        self.hasFields = hasFields
        self.allowance = allowance
        self.gaps = gaps
        self.width = width
        self.content = { AnyView(content()) }
    }

    var testDescription: String { name }

    /// Every scene, or the ones that `PANTRIX_SCENES` names a part of.
    static var all: [Scene] {
        let all = elements + inputs + containers + navigation + overlays + dates + data + charts
        guard let asked = ProcessInfo.processInfo.environment["PANTRIX_SCENES"] else { return all }
        return all.filter { $0.name.contains(asked) }
    }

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
        .frame(width: width)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// The scene's picture.
    @MainActor
    func picture(dark: Bool) async -> Picture? {
        hasFields ? await Picture(ofFieldsIn: view(dark: dark), width: width) : Picture(of: view(dark: dark))
    }
}

/// The frame a field is drawn in: the page, whose ground tells a field's box from it.
struct PageFrame<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    @ViewBuilder let content: (PantrixThemeValues) -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) { content(theme) }
            .padding(theme.spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(theme.colors.background)
    }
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
