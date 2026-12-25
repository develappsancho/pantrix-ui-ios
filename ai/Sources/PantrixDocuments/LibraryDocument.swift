import Foundation

/// The library as data, in one language: what a tool or a site reads, and what the Markdown is written from. Its schema
/// is `ai/schema/pantrix-ui-ios.schema.json`. What would say nothing is left out of the file.
public struct LibraryDocument: Codable, Sendable {
    public struct Library: Codable, Sendable {
        public let name: String
        /// The address an app takes the package from.
        public let package: String
        public let version: String
        public let platform: String
        public let description: String
        public let modules: [Module]
    }

    public struct Module: Codable, Sendable {
        public let name: String
        public let description: String
    }

    public struct Category: Codable, Sendable {
        public let key: String
        public let title: String
        public let summary: String
    }

    public struct Page: Codable, Sendable {
        public let key: String
        public let title: String
        public let category: String
        /// Its document, from the folder of the documents.
        public let path: String
        public let summary: String
        public let features: [String]?
        public let components: [String]?
        /// The declarations the page documents, by their names.
        public let api: [String]
        public let examples: [Example]
    }

    public struct Example: Codable, Sendable {
        public let name: String
        public let title: String
        public let description: String?
        public let imports: [String]
        public let code: String
        /// The names in the code that are the demo's own.
        public let ownNames: [Note]?
    }

    public struct Note: Codable, Sendable {
        public let name: String
        public let description: String
    }

    public struct Component: Codable, Sendable {
        public let name: String
        public let module: String
        public let category: String
        public let page: String
        public let description: String
        /// The words it is also known by, SwiftUI's and UIKit's names of it among them.
        public let keywords: [String]
        /// What its automation tags start with: `Button` for `Button_save`.
        public let tags: [String]?
    }

    public struct Declaration: Codable, Sendable {
        /// `PantrixButton`, or `View.pantrixMenu` for what is added to a type of Apple's.
        public let name: String
        public let kind: String
        public let module: String
        /// The file it is written in, from the root of the repository.
        public let source: String
        public let isView: Bool?
        public let signature: String?
        public let description: String?
        /// The ways to make it or to call it.
        public let calls: [Call]?
        /// The values of an `enum`, and what a type has.
        public let members: [Member]?
        /// The pages that document it.
        public let pages: [String]?
    }

    public struct Call: Codable, Sendable {
        public let signature: String
        public let description: String?
        public let parameters: [Parameter]?
        public let returns: String?
    }

    public struct Parameter: Codable, Sendable {
        public let name: String
        public let type: String
        /// What it is where a call leaves it out. Without one it has to be given.
        public let standard: String?
        public let description: String

        enum CodingKeys: String, CodingKey { case name, type, standard = "default", description }
    }

    public struct Member: Codable, Sendable {
        public let name: String
        public let type: String?
        public let description: String
    }

    public let schema: String
    public let library: Library
    public let categories: [Category]
    public let pages: [Page]
    public let components: [Component]
    public let declarations: [Declaration]
    public let icons: [Note]

    enum CodingKeys: String, CodingKey {
        case schema = "$schema"
        case library, categories, pages, components, declarations, icons
    }

    /// The file, the same bytes for the same library.
    public func json() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        return try encoder.encode(self)
    }
}

/// A language the documents are written in.
public enum DocumentLanguage: String, CaseIterable, Sendable {
    case english = "en"
    case turkish = "tr"

    /// The folder of its documents among the others.
    public var folder: String { self == .english ? "" : "tr/" }

    /// How its files end beside the English ones: `clipboard.tr.md`.
    var ending: String { self == .english ? ".md" : ".tr.md" }
}
