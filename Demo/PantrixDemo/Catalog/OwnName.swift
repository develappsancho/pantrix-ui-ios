import Foundation

/// A name in an example's code that is the demo's and not the library's: whoever copies the code finds it nowhere, and
/// the page says what stands in its place.
struct OwnName: Hashable, Identifiable {
    let name: String
    let description: String

    var id: String { name }

    /// The names of the demo that a piece of code uses.
    static func all(in code: String) -> [OwnName] { known.filter { SwiftFile.isNamed($0.name, in: code) } }

    private static var known: [OwnName] {
        [
            OwnName(name: "exampleLog", description: String(localized: "writes the last event under the example")),
            OwnName(name: "ownColor", description: String(localized: "a purple that is in none of the theme's roles")),
            OwnName(name: "poppins", description: String(localized: "Poppins, from the demo's own files")),
            OwnName(
                name: "FlowRow",
                description: String(localized: "a layout that goes on in another row where there is no more room")
            ),
            OwnName(name: "landscape", description: String(localized: "a picture among the demo's assets"))
        ]
            + ["sliders", "layers", "compass", "globe", "mail", "lock", "letters"]
            .map { OwnName(name: $0, description: String(localized: "an icon of the demo's")) }
    }
}
