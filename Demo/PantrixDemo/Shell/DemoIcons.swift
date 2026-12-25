import PantrixFoundation

/// The app's own icons: for the sections in the navigation, a button in the top bar and a few examples. The library has
/// the icons most screens need, and an app draws the rest itself.
///
/// They are drawn on the library's grid and with its pen, 24 units and lines two units thick, so that they stand beside
/// the library's without looking a different weight.
extension PantrixVector {
    /// The settings: three sliders.
    static let sliders = PantrixVector(
        "sliders",
        lines: [
            "M4 7h7m5 0h4", "M11 7a2.5 2.5 0 1 1 5 0 2.5 2.5 0 0 1-5 0",
            "M4 17h3m5 0h8", "M7 17a2.5 2.5 0 1 1 5 0 2.5 2.5 0 0 1-5 0"
        ]
    )

    /// The foundations: three layers, one on another.
    static let layers = PantrixVector(
        "layers",
        lines: ["m12 4 8 4.5-8 4.5-8-4.5z", "m4 12.5 8 4.5 8-4.5", "m4 16.5 8 4.5 8-4.5"]
    )

    /// The elements: a button, and a press on it.
    static let element = PantrixVector(
        "element",
        lines: [
            "M7.5 6h9a4.5 4.5 0 0 1 0 9h-9a4.5 4.5 0 0 1 0-9z", "M8 10.5h8", "M12 18v3", "M8.5 19 7 20.5",
            "m15.5 19 1.5 1.5"
        ]
    )

    /// A form: a text field, and the cursor in it.
    static let form = PantrixVector(
        "form",
        lines: ["M6 6h12a3 3 0 0 1 3 3v6a3 3 0 0 1-3 3H6a3 3 0 0 1-3-3V9a3 3 0 0 1 3-3z", "M7.5 9.5v5", "M11 14.5h5.5"]
    )

    /// The containers: a card with its heading.
    static let container = PantrixVector(
        "container",
        lines: ["M7 4h10a3 3 0 0 1 3 3v10a3 3 0 0 1-3 3H7a3 3 0 0 1-3-3V7a3 3 0 0 1 3-3z", "M4 9.5h16", "M8 14.5h6"]
    )

    /// The navigation: a compass.
    static let compass = PantrixVector(
        "compass",
        lines: ["M3.5 12a8.5 8.5 0 1 1 17 0 8.5 8.5 0 0 1-17 0", "m15.5 8.5-2 5-5 2 2-5z"]
    )

    /// The overlays: one window over another.
    static let overlay = PantrixVector(
        "overlay",
        lines: [
            "M10.5 8h7a2.5 2.5 0 0 1 2.5 2.5v7a2.5 2.5 0 0 1-2.5 2.5h-7A2.5 2.5 0 0 1 8 17.5v-7A2.5 2.5 0 0 1 10.5 8z",
            "M16 5H6.5A2.5 2.5 0 0 0 4 7.5V16"
        ]
    )

    /// The data: a chart of three columns.
    static let columns = PantrixVector("columns", lines: ["M5 20v-8", "M12 20V5", "M19 20V9"])

    /// The charts: a line that rises.
    static let trend = PantrixVector("trend", lines: ["m4 17 5-6 4 3 7-8"])

    /// The adaptive examples: a tablet, and a phone before it.
    static let devices = PantrixVector(
        "devices",
        lines: [
            "M8 7v-.5A2.5 2.5 0 0 1 10.5 4h8A2.5 2.5 0 0 1 21 6.5v8a2.5 2.5 0 0 1-2.5 2.5H15",
            "M5 10h4a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-7a2 2 0 0 1 2-2z"
        ]
    )

    /// The typeface: a letter, and a smaller one beside it.
    static let letters = PantrixVector(
        "letters",
        lines: ["m3.5 18.5 5-13 5 13", "M5.5 14h6", "m15 18.5 3-7.5 3 7.5", "M16.2 16h3.6"]
    )

    /// The language: a globe, with a meridian through its middle and the equator.
    static let globe = PantrixVector(
        "globe",
        lines: ["M3 12a9 9 0 1 1 18 0 9 9 0 0 1-18 0", "M12 3a4 9 0 0 1 0 18 4 9 0 0 1 0-18", "M3 12h18"]
    )

    /// Mail: an envelope.
    static let mail = PantrixVector(
        "mail",
        lines: ["M5 5h14a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V7a2 2 0 0 1 2-2z", "m4 7 8 6 8-6"]
    )

    /// A password: a padlock.
    static let lock = PantrixVector(
        "lock",
        lines: ["M7 11h10a2 2 0 0 1 2 2v6a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-6a2 2 0 0 1 2-2z", "M8 11V8a4 4 0 0 1 8 0v3"]
    )
}

extension DemoCategory {
    /// The icon in the side menu, which stands alone where the menu is a narrow strip.
    var icon: PantrixVector {
        switch self {
        case .foundations: .layers
        case .elements: .element
        case .form: .form
        case .date: .calendar
        case .containers: .container
        case .navigation: .compass
        case .overlays: .overlay
        case .data: .columns
        case .charts: .trend
        case .platform: .code
        case .adaptive: .devices
        }
    }
}
