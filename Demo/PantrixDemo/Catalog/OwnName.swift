import Foundation

/// A name in an example's code that is the demo's and not the library's: whoever copies the code finds it nowhere, and
/// the page says what stands in its place.
struct OwnName: Hashable, Identifiable {
    let name: String
    let description: String
    /// How the code says it: an icon with its dot, or the word "mail" in a text would count for one.
    var written: String

    init(name: String, written: String? = nil, description: String) {
        self.name = name
        self.written = written ?? name
        self.description = description
    }

    var id: String { name }

    /// The names of the demo that a piece of code uses.
    static func all(in code: String) -> [OwnName] { known.filter { SwiftFile.isNamed($0.written, in: code) } }

    private static var known: [OwnName] {
        [
            OwnName(name: "exampleLog", description: String(localized: "writes the last event under the example")),
            OwnName(name: "ownColor", description: String(localized: "a purple that is in none of the theme's roles")),
            OwnName(name: "poppins", description: String(localized: "Poppins, from the demo's own files")),
            OwnName(
                name: "FlowRow",
                description: String(localized: "a layout that goes on in another row where there is no more room")
            ),
            OwnName(name: "DemoSettings", description: String(localized: "what is chosen in the demo's settings")),
            OwnName(
                name: "ExportedFile",
                description: String(localized: "shows the file a chart made, and hands it over to be saved")
            ),
            OwnName(name: "landscape", description: String(localized: "a picture among the demo's assets"))
        ]
            + ["sliders", "layers", "compass", "globe", "mail", "lock", "letters"]
            .map { OwnName(name: $0, written: ".\($0)", description: String(localized: "an icon of the demo's")) }
    }
}
