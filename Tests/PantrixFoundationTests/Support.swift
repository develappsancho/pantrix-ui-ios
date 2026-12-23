import CoreGraphics
import Foundation

@testable import PantrixFoundation

/// A moment as ISO 8601 writes it, for a test to name one.
nonisolated func moment(_ text: String) -> Date {
    let style = Date.ISO8601FormatStyle(includingFractionalSeconds: text.contains("."))
    guard let date = try? style.parse(text) else { fatalError("not a moment: \(text)") }
    return date
}

/// An hour in seconds, for a clock's offset.
nonisolated let hour: TimeInterval = 3600

/// What the parity check read out of the Compose Multiplatform library, which the tests hold the data to.
nonisolated enum Pinned {
    private static let folder = URL(filePath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().appending(path: "Parity")

    /// The words of each language by their names.
    static func words() throws -> [String: [String: Word]] {
        try JSONDecoder().decode(
            [String: [String: Word]].self,
            from: Data(contentsOf: folder.appending(path: "words.json"))
        )
    }

    static func tokens() throws -> Tokens {
        try JSONDecoder().decode(Tokens.self, from: Data(contentsOf: folder.appending(path: "tokens.json")))
    }

    /// A word, or a list of them.
    enum Word: Decodable, Equatable {
        case one(String)
        case many([String])

        init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let one = try? container.decode(String.self) {
                self = .one(one)
            } else {
                self = .many(try container.decode([String].self))
            }
        }
    }

    struct Tokens: Decodable {
        struct Group: Decodable {
            let tokens: [Token]
            subscript(name: String) -> String? { tokens.first { $0.name == name }?.value.light }
        }

        struct Token: Decodable {
            let name: String
            let value: Value
        }

        /// A token's value in each theme: one value where they do not differ.
        struct Value: Decodable {
            let light: String
            let dark: String

            private enum CodingKeys: String, CodingKey { case light, dark }

            init(from decoder: any Decoder) throws {
                if let one = try? decoder.singleValueContainer().decode(String.self) {
                    light = one
                    dark = one
                } else {
                    let container = try decoder.container(keyedBy: CodingKeys.self)
                    light = try container.decode(String.self, forKey: .light)
                    dark = try container.decode(String.self, forKey: .dark)
                }
            }
        }

        struct TypeScale: Decodable {
            struct Group: Decodable {
                let family: String
                let styles: [Style]
            }

            struct Style: Decodable {
                let name: String
                let fontSize: String
                let lineHeight: String
                let fontWeight: Int
                let letterSpacing: String?
            }

            let groups: [Group]
        }

        let color: Group
        let type: TypeScale
        let spacing: Group
        let radius: Group
        let elevation: Group
        let density: Group
        let duration: Group
        let easing: Group
        let opacity: Group
        let shadow: Group
        let iconSize: Group

        private enum CodingKeys: String, CodingKey {
            case color, type, spacing, radius, elevation, density, duration, easing, opacity, shadow
            case iconSize = "icon-size"
        }
    }
}

/// The number at the start of a CSS value: `12` of `12px`.
nonisolated func number(_ value: String?) -> Double? {
    value.flatMap { Double($0.prefix { "-.0123456789".contains($0) }) }
}

extension CGRect {
    /// Whether a rectangle is where another is, but for the part of a point a screen's own pixels round it by.
    nonisolated func isNear(_ other: CGRect) -> Bool {
        abs(minX - other.minX) < 0.5 && abs(minY - other.minY) < 0.5 && abs(width - other.width) < 0.5
            && abs(height - other.height) < 0.5
    }
}
