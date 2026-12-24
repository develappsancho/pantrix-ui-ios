import Foundation
import PantrixFoundation

/// The two languages the app speaks. It opens in the device's, and changes in "Settings" and in the top bar: all that
/// it says changes at once, the shell's words, the pages, the examples and what the components say by themselves.
enum DemoLanguage: String, CaseIterable {
    case turkish = "tr"
    case english = "en"

    /// The language's name in the language itself: whoever reads only one of them finds it.
    var title: String { self == .turkish ? "Türkçe" : "English" }

    var locale: PantrixLocale { self == .turkish ? .turkish : .english }

    var other: DemoLanguage { self == .turkish ? .english : .turkish }

    /// The device's: Turkish on a device that speaks it, and English on any other.
    static var ofTheDevice: DemoLanguage {
        Locale.preferredLanguages.first?.hasPrefix("tr") == true ? .turkish : .english
    }

    /// The texts of the language, or nil for English, which the code itself is written in.
    fileprivate var bundle: Bundle? {
        guard self != .english else { return nil }
        return Bundle.main.path(forResource: rawValue, ofType: "lproj").flatMap(Bundle.init(path:))
    }
}

/// What the app speaks now. A view that says something reads it, and is drawn again when it changes.
@Observable
final class DemoSpeech {
    static let shared = DemoSpeech()

    var language = DemoLanguage.ofTheDevice {
        didSet { if language != oldValue { bundle = language.bundle } }
    }

    fileprivate private(set) var bundle: Bundle?

    private init() { bundle = language.bundle }

    /// The table a file's texts stand in: its own, or the one of the files that have none.
    fileprivate func table(of file: String) -> String {
        let name = file.split(separator: "/").last.map { String($0.dropLast(".swift".count)) } ?? ""
        return bundle?.path(forResource: name, ofType: "strings") == nil ? "Localizable" : name
    }
}

extension String {
    /// Reads a text in the language chosen in the app, where the system's own initializer reads it in the device's. An
    /// example says `String(localized:)` as any app does, and here it comes to this one.
    ///
    /// The Turkish of a file's texts stands in a table of the file's name: `ButtonSamples.strings`.
    init(localized text: String.LocalizationValue, file: String = #fileID) {
        let speech = DemoSpeech.shared
        let locale = Locale(identifier: speech.language.rawValue)
        guard let bundle = speech.bundle else {
            // A table that is not there gives the text as it is written in the code.
            self = String(localized: text, table: "English", bundle: .main, locale: locale)
            return
        }
        self = String(localized: text, table: speech.table(of: file), bundle: bundle, locale: locale)
    }
}
