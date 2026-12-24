import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A page: what it is about, its features, and under two tabs its examples and its API. Every page is laid out by this
/// one view.
struct ComponentPage: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var window
    @Environment(DemoNavigator.self) private var navigator
    @State private var tab = 0
    let page: DemoPage

    var body: some View {
        PantrixLazyPageScaffold(
            page.title,
            onBack: window.widthClass == .compact ? { navigator.back() } : nil,
            spacing: theme.spacing.lg
        ) {
            PageHeader(page: page)
            if theme.density != .comfortable { DensityNote() }
            if !page.api.isEmpty { tabs }
            if tab == 0 || page.api.isEmpty {
                ForEach(page.examples) { ExampleCard(example: $0, page: page) }
            } else {
                ApiReference(names: page.api)
            }
        } trailing: {
            DemoBarButtons(page: page.key)
        }
    }

    private var tabs: some View {
        PantrixTabs(
            tabs: [
                PantrixTabItem(label: String(localized: "Examples (\(page.examples.count))"), tagKey: "examples"),
                PantrixTabItem(label: "API (\(page.api.count))", tagKey: "api")
            ],
            selectedIndex: $tab,
            tagKey: "page"
        )
        .padding(.top, theme.spacing.xl - theme.spacing.lg)
    }
}

/// Said over the examples while the density is not the usual one: the measures the page tells are for that one.
private struct DensityNote: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let name = theme.density.title
        let usual = PantrixDensity.comfortable.title
        let locale = Locale(identifier: DemoSpeech.shared.language.rawValue)
        let ratio = Double(theme.density.scale).formatted(.number.precision(.fractionLength(2)).locale(locale))
        PantrixAlert(
            String(
                localized: """
                    The measures on this page are for the default density (\(usual)). Heights, paddings, gaps and \
                    margins are drawn at this ratio right now; strokes, borders and icons stay as they are.
                    """
            ),
            title: String(localized: "Density: \(name) (×\(ratio))"),
            announce: false,
            tagKey: "density"
        )
    }
}

private struct PageHeader: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(DemoNavigator.self) private var navigator
    let page: DemoPage

    var body: some View {
        let text = PageTexts.shared.text(of: page)
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            PantrixBreadcrumb(
                items: [
                    PantrixBreadcrumbItem(key: "components", label: DemoSection.components.title),
                    PantrixBreadcrumbItem(key: page.category.key, label: page.category.title),
                    PantrixBreadcrumbItem(key: page.key, label: page.title)
                ],
                tagKey: "page"
            ) { key in
                if key != page.key { navigator.browse(key == page.category.key ? page.category : nil) }
            }
            PantrixText(page.title, style: theme.typography.headline, role: .heading(level: 1))
            chips
            DocBlocks(blocks: text.summary)
            if !text.features.isEmpty { Features(features: text.features) }
        }
    }

    private var chips: some View {
        FlowRow(spacing: theme.spacing.sm) {
            PantrixChip(page.category.title, leadingIcon: page.category.icon, tagKey: "category") {
                navigator.browse(page.category)
            }
            let examples = page.examples.count
            PantrixChip(examples == 1 ? String(localized: "1 example") : String(localized: "\(examples) examples"))
            let declarations = page.api.count
            if declarations > 0 {
                PantrixChip(
                    declarations == 1
                        ? String(localized: "1 API declaration") : String(localized: "\(declarations) API declarations")
                )
            }
        }
    }
}

/// What the component can do: open in a wide window, and a press away in a narrow one, where it would push the examples
/// off the screen.
private struct Features: View {
    @Environment(\.pantrixWindow) private var window
    /// Whether the reader has opened or closed it, which is theirs from then on.
    @State private var chosen: Bool?
    let features: [String]

    var body: some View {
        let isCompact = window.widthClass == .compact
        let isOpen = chosen ?? !isCompact
        PantrixAccordion(
            sections: [
                PantrixAccordionSection(
                    key: "features",
                    title: String(localized: "Features"),
                    subtitle: String(localized: "\(features.count) items"),
                    tagKey: "features"
                ) {
                    FeatureColumns(features: features, columns: isCompact ? 1 : 2)
                }
            ],
            expanded: Binding {
                isOpen ? ["features"] : []
            } set: {
                chosen = !$0.isEmpty
            },
            variant: .bordered,
            tagKey: "features"
        )
    }
}

private struct FeatureColumns: View {
    @Environment(\.pantrixTheme) private var theme
    let features: [String]
    let columns: Int

    var body: some View {
        Grid(alignment: .topLeading, horizontalSpacing: theme.spacing.xl, verticalSpacing: theme.spacing.md) {
            ForEach(Array(stride(from: 0, to: features.count, by: columns)), id: \.self) { first in
                GridRow {
                    ForEach(first..<first + columns, id: \.self) { place in
                        if place < features.count {
                            feature(features[place])
                        } else {
                            Color.clear.frame(maxWidth: .infinity).frame(height: 0)
                        }
                    }
                }
            }
        }
    }

    private func feature(_ text: String) -> some View {
        HStack(alignment: .top, spacing: theme.spacing.sm) {
            PantrixIcon(.check, size: 16, tint: theme.colors.success.color).padding(.top, 2)
            MarkedText(text, style: theme.typography.footnote)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
