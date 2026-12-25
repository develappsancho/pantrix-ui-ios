import Foundation

/// Reads the texts and the code of the pages from the files of samples, which the app carries as they are.
final class PageTexts {
    static let shared = PageTexts()

    private struct Key: Hashable {
        let page: DemoPage
        let language: DemoLanguage
    }

    private var texts: [Key: PageText] = [:]
    private var examples: [Key: [String: ExampleText]] = [:]
    private var ownNames: [String: [OwnName]] = [:]

    /// The files of samples by their names.
    private lazy var files: [String: URL] = {
        guard let folder = Bundle.main.url(forResource: "Samples", withExtension: nil),
            let found = FileManager.default.enumerator(at: folder, includingPropertiesForKeys: nil)
        else { return [:] }
        let sources = found.compactMap { $0 as? URL }.filter { $0.pathExtension == "swift" }
        return Dictionary(sources.map { ($0.deletingPathExtension().lastPathComponent, $0) }) { first, _ in first }
    }()

    private func file(of samples: any DemoSamples.Type, in language: DemoLanguage) -> SampleFile {
        let source = files[samples.file].flatMap { try? String(contentsOf: $0, encoding: .utf8) } ?? ""
        guard language != .english,
            let path = Bundle.main.path(
                forResource: samples.file,
                ofType: "md",
                inDirectory: nil,
                forLocalization: language.rawValue
            )
        else { return SampleFile(source) }
        return SampleFile(source, turkish: try? String(contentsOfFile: path, encoding: .utf8))
    }

    /// What a page says of itself in the language the app speaks.
    func text(of page: DemoPage, in language: DemoLanguage = DemoSpeech.shared.language) -> PageText {
        let key = Key(page: page, language: language)
        if let known = texts[key] { return known }
        let text = file(of: page.samples, in: language).page(page.samples.file)
        texts[key] = text
        return text
    }

    /// What an example says of itself, and its code.
    func text(
        of example: DemoExample,
        on page: DemoPage,
        in language: DemoLanguage = DemoSpeech.shared.language
    ) -> ExampleText {
        let key = Key(page: page, language: language)
        if let known = examples[key]?[example.key] { return known }
        examples[key] = file(of: page.samples, in: language).examples(page.examples.map { ($0.key, $0.name, $0.title) })
        return examples[key]?[example.key] ?? ExampleText(title: example.title)
    }

    /// The names in an example's code that are the demo's own.
    func ownNames(in code: String) -> [OwnName] {
        if let known = ownNames[code] { return known }
        let names = OwnName.all(in: code)
        ownNames[code] = names
        return names
    }
}
