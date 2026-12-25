import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The app's first page: what the library is, how much of it is here, how an app starts with it, and the sections.
struct OverviewPage: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xl) {
            Hero()
            Numbers()
            GettingStarted()
            Sections()
        }
    }
}

private struct Hero: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(DemoNavigator.self) private var navigator

    var body: some View {
        let brand = theme.colors.primary
        PantrixSurface(color: brand.container, contentColor: brand.onContainer, shape: theme.shapes.xl) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                PantrixText("Pantrix UI", style: theme.typography.display, role: .heading(level: 1))
                PantrixText(
                    String(
                        localized: """
                            A design system and adaptive UI library for SwiftUI. Built on Apple's frameworks and \
                            nothing else, with the components of Pantrix UI for Compose Multiplatform.
                            """
                    ),
                    style: theme.typography.callout
                )
                PantrixText(String(localized: "iPhone · iPad · iPhone Duo"), style: theme.typography.label)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: theme.spacing.sm) { buttons }
                    VStack(alignment: .leading, spacing: theme.spacing.sm) { buttons }
                }
                .padding(.top, theme.spacing.sm)
            }
            .padding(theme.spacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    @ViewBuilder private var buttons: some View {
        PantrixButton(String(localized: "Browse the components"), tagKey: "browse") {
            navigator.browse(nil)
        } trailingIcon: {
            PantrixIcon(.arrowForward)
        }
        PantrixButton(String(localized: "Start with Button"), variant: .outline, tagKey: "start") {
            navigator.open(.button)
        }
    }
}

/// How much there is, in numbers.
private struct Numbers: View {
    @Environment(\.pantrixTheme) private var theme

    private var numbers: [(String, String)] {
        let examples = DemoPage.allCases.reduce(0) { $0 + $1.examples.count }
        return [
            ("108", String(localized: "components")),
            ("\(DemoPage.allCases.count)", String(localized: "pages")),
            ("\(examples)", String(localized: "live examples")),
            ("\(DemoCategory.allCases.filter { !$0.pages.isEmpty }.count)", String(localized: "sections"))
        ]
    }

    var body: some View {
        DemoGrid(minCell: 140, maxColumns: numbers.count, gap: theme.spacing.md) {
            ForEach(numbers, id: \.1) { figure, label in
                PantrixCard(variant: .outlined) {
                    VStack(alignment: .leading, spacing: 0) {
                        PantrixText(figure, style: theme.typography.headline)
                        PantrixText(label, style: theme.typography.footnote, color: theme.colors.textSecondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

private struct GettingStarted: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            SectionTitle(
                title: String(localized: "Getting started"),
                summary: String(
                    localized: """
                        An app starts with `PantrixTheme`: it gives every component inside it the colours, the type \
                        scale, the spacing and the measures. The page's frame is a `PantrixScaffold`.
                        """
                )
            )
            DemoCode(
                code: """
                    @main
                    struct MyApp: App {
                        var body: some Scene {
                            WindowGroup {
                                PantrixTheme { HelloPage() }
                            }
                        }
                    }

                    struct HelloPage: View {
                        @State private var snackbars = PantrixSnackbarState()

                        var body: some View {
                            PantrixScaffold(snackbars: snackbars) {
                                PantrixButton(String(localized: "Say hello"), tagKey: "hello") {
                                    Task { await snackbars.show(String(localized: "Hello, Pantrix!")) }
                                }
                            } topBar: {
                                PantrixTopBar(String(localized: "Hello"))
                            }
                        }
                    }
                    """,
                tagKey: "copy_getting_started"
            )
        }
    }
}

private struct Sections: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(DemoNavigator.self) private var navigator

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.md) {
            SectionTitle(
                title: String(localized: "Sections"),
                summary: String(
                    localized: """
                        Every page has the same layout: what the component is, its features, its described live \
                        examples with the code that draws them, and its API with its parameters.
                        """
                )
            )
            DemoGrid(gap: theme.spacing.md) {
                ForEach(DemoCategory.allCases.filter { !$0.pages.isEmpty }) { category in
                    PantrixCard(variant: .outlined, tagKey: category.key, action: { navigator.browse(category) }) {
                        SectionCard(category: category)
                    }
                }
            }
        }
    }
}

private struct SectionCard: View {
    @Environment(\.pantrixTheme) private var theme
    let category: DemoCategory

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            HStack(spacing: theme.spacing.md) {
                PantrixIcon(category.icon, tint: theme.colors.primary.onContainer)
                    .frame(width: 40, height: 40)
                    .background(theme.colors.primary.container, in: theme.shapes.md)
                VStack(alignment: .leading, spacing: 0) {
                    let pages = category.pages.count
                    PantrixText(category.title, style: theme.typography.callout)
                    PantrixText(
                        pages == 1 ? String(localized: "1 page") : String(localized: "\(pages) pages"),
                        style: theme.typography.caption,
                        color: theme.colors.textSecondary
                    )
                }
            }
            PantrixText(category.summary, style: theme.typography.footnote, color: theme.colors.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
