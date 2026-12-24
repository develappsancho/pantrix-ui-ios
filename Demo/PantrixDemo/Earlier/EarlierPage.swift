import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The pages the demo had before each component had one of its own: a page for a whole group of them. Each goes when
/// the last of its components has its page.
enum EarlierPage: String, CaseIterable, Identifiable, Codable {
    case elements, fields, containers, overlays, dates, data, charts, foundation

    static let key = "earlier"
    static var title: String { String(localized: "Being written") }
    static var summary: String {
        String(localized: "The components whose own pages are not here yet, a page for each group of them.")
    }

    var id: Self { self }
    var key: String { rawValue }

    var title: String {
        switch self {
        case .elements: String(localized: "Elements")
        case .fields: String(localized: "Fields")
        case .containers: String(localized: "Containers")
        case .overlays: String(localized: "Overlays")
        case .dates: String(localized: "Dates")
        case .data: String(localized: "Data")
        case .charts: String(localized: "Charts")
        case .foundation: String(localized: "Foundation")
        }
    }

    @ViewBuilder var view: some View {
        switch self {
        case .elements: ElementsPage()
        case .fields: FieldsPage()
        case .containers: ContainersPage()
        case .overlays: OverlaysPage()
        case .dates: DatesPage()
        case .data: DataPage()
        case .charts: ChartsPage()
        case .foundation: FoundationPage()
        }
    }
}

/// One of these pages: its parts one under the other.
struct Page<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @Environment(DemoNavigator.self) private var navigator
    private let title: String
    private let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        PantrixPageScaffold(
            EarlierPage(rawValue: title.lowercased())?.title ?? title,
            onBack: window.widthClass == .compact ? { navigator.back() } : nil
        ) {
            VStack(alignment: .leading, spacing: theme.spacing.xl) { content }
                .pantrixTextStyle(theme.typography.label)
                .maxContentWidth()
        } trailing: {
            DemoBarButtons(page: title.lowercased())
        }
        .environment(\.locale, Locale(identifier: DemoSpeech.shared.language.rawValue))
    }
}

/// A part of the page under its title.
struct Part<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    private let title: LocalizedStringKey
    private let content: Content

    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            Text(title).pantrixTextStyle(theme.typography.title).accessibilityAddTraits(.isHeader)
            content
        }
    }
}
