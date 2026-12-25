import PantrixComponents
import PantrixFoundation
import SwiftUI

/// What the components say by themselves: "Close", "Loading", "Per page", everything said to VoiceOver. The theme takes
/// them from its language; the app's own texts are the app's.
///
/// - **Language.** `PantrixLocale` is a language, the direction of its script and the day its week starts on;
///   `PantrixLocale("ar-EG")` works them out from the tag. `PantrixTheme(locale:)` gives the language to what is in it,
///   and `theme.locale` is the nearest theme's. A theme that is given none speaks the app's language.
/// - **Words.** `PantrixStrings` is the components' words. Turkish, English and Arabic packs come with it
///   (`PantrixStrings.forLocale(_:)`); another language is given by a pack's `copy`: `PantrixTheme(strings:)`.
/// - **The words of time.** `PantrixTimeWords` is the words that count time: "Last 15 minutes", "~ 2 hours ago", "in 3
///   days"; a pack's `timeWords`.
enum LanguageSamples: DemoSamples {
    static let api = [
        "PantrixLocale", "PantrixTimeWords", "PantrixThemeValues.locale", "PantrixThemeValues.strings",
        "PantrixListConjunction"
    ]

    static let examples = [
        DemoExample("Three packs") { LanguagePacksSample() },
        DemoExample("A language Pantrix does not know") { LanguageOwnPackSample() },
        DemoExample("The words of time") { LanguageTimeWordsSample() },
        DemoExample("A date and a list") { LanguageDateAndListSample() },
        DemoExample("Searching by a language's letters") { LanguageSearchSample() }
    ]
}

/// The words of three packs: each line is a pack's "Close", its "Loading" and how it writes a number. Arabic writes in
/// its own digits. The pack is found from the language: `PantrixStrings.forLocale(PantrixLocale("ar-EG"))` is Arabic's.
private struct LanguagePacksSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        ForEach(["tr", "en", "ar-EG"], id: \.self) { tag in
            let strings = PantrixStrings.forLocale(PantrixLocale(tag))
            PantrixText(
                "\(tag) · \(strings.close) · \(strings.loading) · \(strings.number(1_234_567))",
                style: theme.typography.footnote
            )
        }
    }
}

/// A language Pantrix has no pack for: German. The inner theme was given `PantrixLocale("de-DE")` and a copy of the
/// English pack translated into German. The page size picker reads its words from the new pack. The line underneath
/// reads the language and "Close" from the theme around it (`theme.locale`, `theme.strings`).
private struct LanguageOwnPackSample: View {
    @State private var pageSize = 25

    var body: some View {
        PantrixTheme(locale: PantrixLocale("de-DE"), strings: .german) {
            PantrixPageSize(pageSize: $pageSize, tagKey: "german_size")
            ThemeWords()
        }
    }
}

/// The language of the theme around it, and one of that theme's words.
private struct ThemeWords: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixText(
            "\(theme.locale.languageTag) · \(theme.strings.close)",
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
    }
}

extension PantrixStrings {
    /// A few words of the English pack in German: those that are not given stay English.
    fileprivate static let german = english.copy { words in
        words.close = "Schließen"
        words.loading = "Wird geladen"
        words.perPage = "Pro Seite"
        words.goToPage = "Gehe zu Seite"
    }
}

/// The words of time in three languages: a range ("Last 15 minutes"), an approximate past ("~ 2 hours ago") and a
/// future ("in 3 days"). After a number the noun stays singular in Turkish, takes the plural in English, and changes
/// with the number in Arabic.
private struct LanguageTimeWordsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        ForEach([PantrixLocale.turkish, .english, .arabic], id: \.self) { locale in
            let words = PantrixStrings.forLocale(locale).timeWords
            let parts = [
                words.last(15, .minutes), words.ago(2, .hours, approximate: true),
                words.fromNow(3, .days, approximate: false)
            ]
            PantrixText(parts.joined(separator: " · "), style: theme.typography.footnote)
        }
    }
}

/// A date and a few names, each in its pack's own pattern: `fullDate` writes the month by its name with no day of the
/// week ("28 Ekim 2026", "October 28, 2026"), and `list` joins names in one sentence with the language's conjunction
/// ("Ada, Grace, and Alan"). Where one of the names is meant, `conjunction: .or` puts the language's "or" ("Ada, Grace,
/// or Alan"); `listWithMore` counts the names it does not say at the end ("Ada and 2 more"). Arabic uses its own comma
/// and its own conjunction.
///
/// The last line puts a name beside what it comes to (`named`): here a range between two values (`valueRange`), "Total:
/// 200 – 300". The charts join what they tell VoiceOver with these patterns.
private struct LanguageDateAndListSample: View {
    @Environment(\.pantrixTheme) private var theme
    private let names = ["Ada", "Grace", "Alan"]

    var body: some View {
        ForEach([PantrixLocale.turkish, .english, .arabic], id: \.self) { locale in
            let strings = PantrixStrings.forLocale(locale)
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                PantrixText(
                    "\(strings.fullDate(day: 28, month: 10, year: 2026)) · \(strings.list(names))",
                    style: theme.typography.footnote
                )
                quiet("\(strings.list(names, conjunction: .or)) · \(strings.listWithMore(["Ada"], more: 2))")
                quiet(strings.named(strings.total, strings.valueRange(strings.decimal(200), strings.decimal(300))))
            }
        }
    }

    private func quiet(_ line: String) -> some View {
        PantrixText(line, style: theme.typography.footnote, color: theme.colors.textSecondary)
    }
}

/// Searching by a language's letters: `contains` compares two texts in the language's small letters. In Turkish the
/// small form of "İ" is "i", and of "I" "ı": "IŞIK" finds "ışık", and in English it does not. `fold` turns a text into
/// those letters, one for one, so that a match stands in the same place in the text.
private struct LanguageSearchSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var query = "IŞIK"
    private let places = ["Işıklar Caddesi", "İstiklal Caddesi", "Iğdır", "ılık su"]

    var body: some View {
        PantrixTextField(text: $query, label: String(localized: "Search"), tagKey: "search_places")
        ForEach([PantrixLocale.turkish, .english], id: \.self) { locale in
            let found = places.filter { locale.contains($0, query) }
            let written = found.isEmpty ? "—" : found.joined(separator: ", ")
            PantrixText(
                "\(locale.languageTag) · \(locale.fold(query)) · \(written)",
                style: theme.typography.footnote
            )
        }
    }
}
