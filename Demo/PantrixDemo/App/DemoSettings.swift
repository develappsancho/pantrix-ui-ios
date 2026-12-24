import Foundation
import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The app's theme: the system's light or dark, or one of the two whatever the system says.
enum DemoAppearance: String, CaseIterable {
    case system, light, dark

    var title: String {
        switch self {
        case .system: String(localized: "System")
        case .light: String(localized: "Light")
        case .dark: String(localized: "Dark")
        }
    }

    var isDark: Bool? { self == .system ? nil : self == .dark }
}

/// The typeface of the app's type scale. The scale stays as it is, and only the letters change.
enum DemoTypeface: String, CaseIterable {
    /// The library's own, Plus Jakarta Sans.
    case library
    /// The device's, San Francisco.
    case system
    /// One the app brings with it.
    case poppins

    var title: String {
        switch self {
        case .library: "Plus Jakarta Sans"
        case .system: "San Francisco"
        case .poppins: "Poppins"
        }
    }

    /// A name short enough for a button of three on a phone.
    var shortTitle: String {
        switch self {
        case .library: "Jakarta"
        case .system: String(localized: "System's")
        case .poppins: "Poppins"
        }
    }

    var typography: PantrixTypography {
        switch self {
        case .library: .standard
        case .system: PantrixTypography(family: .system)
        case .poppins: PantrixTypography(typeface: .poppins)
        }
    }
}

/// The app's settings: its language, and the look a component is to be seen in. Each holds for the whole app: a setting
/// is changed, and then the page is opened that is to be looked at so.
///
/// The buttons in the top bar and the page "Settings" change the same ones. They are kept when the app is closed.
@Observable
final class DemoSettings {
    static let shared = DemoSettings()

    var language: DemoLanguage {
        get { DemoSpeech.shared.language }
        set {
            DemoSpeech.shared.language = newValue
            keep(newValue.rawValue, "language")
        }
    }

    var appearance: DemoAppearance { didSet { keep(appearance.rawValue, "appearance") } }
    var typeface: DemoTypeface { didSet { keep(typeface.rawValue, "typeface") } }
    var density: PantrixDensity { didSet { keep("\(density)", "density") } }
    /// Whether the app is laid out from the right, as in Arabic or Hebrew, with its words left as they are.
    var isRightToLeft: Bool { didSet { keep(isRightToLeft, "rightToLeft") } }
    /// Whether the theme's diagnostics look for defects on the running screen.
    var hasDiagnostics: Bool {
        didSet {
            keep(hasDiagnostics, "diagnostics")
            // What was found is forgotten with them: no old count stays on the inspector's button.
            if !hasDiagnostics { findings.clear() }
        }
    }
    /// Whether the snackbars are in the app's own colour: the switch on the page "Snackbar".
    var hasOwnSnackbars = false

    /// What the diagnostics found.
    let findings = PantrixFindings(then: .log)

    private let store = UserDefaults.standard
    private static let keys = ["language", "appearance", "typeface", "density", "rightToLeft", "diagnostics"]

    /// Reads what was kept. A launch with `-demo_settings none` starts as on a device that has never had the app, which
    /// is where a test starts.
    private init() {
        let store = UserDefaults.standard
        if store.string(forKey: "demo_settings") == "none" {
            for key in Self.keys { store.removeObject(forKey: "demo.\(key)") }
        }
        func kept<Value: RawRepresentable<String>>(_ key: String, _ standard: Value) -> Value {
            guard let kept = store.string(forKey: "demo.\(key)") else { return standard }
            return Value(rawValue: kept) ?? standard
        }
        appearance = kept("appearance", .system)
        typeface = kept("typeface", .library)
        density = PantrixDensity.allCases.first { "\($0)" == store.string(forKey: "demo.density") } ?? .comfortable
        isRightToLeft = store.bool(forKey: "demo.rightToLeft")
        hasDiagnostics = store.object(forKey: "demo.diagnostics") as? Bool ?? true
        DemoSpeech.shared.language = kept("language", .ofTheDevice)
    }

    private func keep(_ value: Any, _ key: String) { store.set(value, forKey: "demo.\(key)") }
}

extension PantrixDensity {
    /// The density's name in "Settings".
    var title: String {
        switch self {
        case .compact: String(localized: "Compact")
        case .comfortable: String(localized: "Comfortable")
        case .spacious: String(localized: "Spacious")
        }
    }
}
