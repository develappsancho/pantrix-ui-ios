import PantrixComponents
import PantrixFoundation
import SwiftUI

/// All of the pages under their sections, narrowed by a word and by a section.
struct CataloguePage: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(DemoNavigator.self) private var navigator
    @State private var query = ""

    /// The sections with the pages that are looked for.
    private var found: [(DemoCategory, [DemoPage])] {
        DemoCategory.allCases
            .filter { navigator.category == nil || navigator.category == $0 }
            .map { ($0, $0.pages.filter { $0.matches(query) }) }
            .filter { !$0.1.isEmpty }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.lg) {
            PantrixTextField(
                text: $query,
                placeholder: String(localized: "Search a component, a feature or an API name"),
                showClearButton: true,
                accessibilityLabel: String(localized: "Search the pages"),
                tagKey: "search"
            ) {
                PantrixIcon(.search)
            }
            filters
            if found.isEmpty {
                PantrixAlert(
                    String(localized: "Try another word, or clear the section filter."),
                    tone: .neutral,
                    title: String(localized: "No page matches \"\(query)\""),
                    tagKey: "no_results"
                )
            }
            ForEach(found, id: \.0) { category, pages in
                group(title: category.title, summary: category.summary) {
                    ForEach(pages) { page in
                        PageCard(title: page.title, summary: PageTexts.shared.text(of: page).line, key: page.rawValue) {
                            navigator.open(page)
                        }
                    }
                }
            }
            if navigator.category == nil, query.isEmpty {
                group(title: EarlierPage.title, summary: EarlierPage.summary) {
                    ForEach(EarlierPage.allCases) { page in
                        PageCard(title: page.title, summary: "", key: page.key) { navigator.go(.earlier(page)) }
                    }
                }
            }
        }
    }

    private var filters: some View {
        ScrollView(.horizontal) {
            HStack(spacing: theme.spacing.sm) {
                PantrixChip(String(localized: "All"), selected: chosen(nil), tagKey: "all")
                ForEach(DemoCategory.allCases.filter { !$0.pages.isEmpty }) { category in
                    PantrixChip(category.title, selected: chosen(category), tagKey: category.rawValue)
                }
            }
        }
        .scrollIndicators(.hidden)
        .scrollClipDisabled()
    }

    private func chosen(_ category: DemoCategory?) -> Binding<Bool> {
        Binding {
            navigator.category == category
        } set: { isChosen in
            navigator.category = isChosen ? category : nil
        }
    }

    private func group(title: String, summary: String, @ViewBuilder cards: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            SectionTitle(title: title, summary: summary)
            DemoGrid(gap: theme.spacing.md) { cards() }
        }
    }
}

private struct PageCard: View {
    @Environment(\.pantrixTheme) private var theme
    let title: String
    let summary: String
    let key: String
    let open: () -> Void

    var body: some View {
        PantrixCard(variant: .outlined, tagKey: key, action: open) {
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                HStack(spacing: theme.spacing.sm) {
                    PantrixText(title, style: theme.typography.callout)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    PantrixIcon(.chevronForward, tint: theme.colors.textSecondary)
                }
                if !summary.isEmpty {
                    PantrixText(
                        summary,
                        style: theme.typography.footnote,
                        color: theme.colors.textSecondary,
                        maxLines: 3
                    )
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }
}

extension DemoPage {
    /// Whether a word is in the page's name, in what it says of itself, or in the name of a declaration it tells of.
    fileprivate func matches(_ query: String) -> Bool {
        let wanted = query.trimmingCharacters(in: .whitespaces)
        guard !wanted.isEmpty else { return true }
        let words = [title, key.replacingOccurrences(of: "-", with: " "), PageTexts.shared.text(of: self).line] + api
        return words.contains { $0.localizedCaseInsensitiveContains(wanted) }
    }
}
