/// A public declaration of the Compose Multiplatform library, as its source gives it.
public struct KotlinDeclaration: Codable, Hashable, Sendable {
    public enum Kind: String, Codable, Sendable {
        case type
        case enumeration = "enum"
        case interface
        case object
        case alias
        case function
        case property
    }

    /// A parameter of a function or of a type's constructor.
    public struct Parameter: Codable, Hashable, Sendable {
        public var name: String
        public var type: String
        /// What the parameter is when a call leaves it out, or nil where a call has to give it.
        public var `default`: String?
    }

    public var kind: Kind
    public var package: String
    /// The declaration's name, after the types it stands in: `PantrixStrings.Words`.
    public var name: String
    /// What an extension is called on, as it is written: `Modifier`.
    public var receiver: String?
    /// Whether the function draws or reads the composition.
    public var isComposable: Bool?
    /// A function's parameters, or those of a type's public constructor; nil where there is none.
    public var parameters: [Parameter]?
    /// An enum's entries, in their order.
    public var entries: [String]?

    public init(
        kind: Kind,
        package: String,
        name: String,
        receiver: String? = nil,
        isComposable: Bool? = nil,
        parameters: [Parameter]? = nil,
        entries: [String]? = nil
    ) {
        self.kind = kind
        self.package = package
        self.name = name
        self.receiver = receiver
        self.isComposable = isComposable
        self.parameters = parameters
        self.entries = entries
    }

    /// The path findings and the files of `Parity/` name the declaration by: `com.pantrixui.foundation/PantrixTheme`.
    public var path: String { "\(package)/\(receiver.map { "\($0)." } ?? "")\(name)" }
}
