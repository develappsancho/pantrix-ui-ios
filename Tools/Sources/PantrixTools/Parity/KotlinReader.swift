/// Reads the public declarations out of a Kotlin file.
///
/// The library is compiled in Kotlin's explicit API mode, so each public declaration says `public`; the reader looks
/// for that word where a declaration can stand, reads the header after it, and goes into a type's body. It does not
/// understand the code. What it could miss, the count of the library's ABI dump shows (`KotlinDump`).
struct KotlinReader {
    private let tokens: [KotlinToken]
    private var position = 0
    private var package = ""
    private var found: [KotlinDeclaration] = []
    /// The types that say how they are made where they are named, or in a constructor that was read already.
    private var made: Set<String> = []

    private static let modifiers: Set = [
        "abstract", "actual", "annotation", "companion", "const", "data", "enum", "expect", "external", "final",
        "infix",
        "inline", "inner", "lateinit", "open", "operator", "override", "sealed", "suspend", "tailrec", "value"
    ]

    private init(_ source: String) { tokens = KotlinLexer.tokens(of: source) }

    static func declarations(in source: String) -> [KotlinDeclaration] {
        var reader = KotlinReader(source)
        reader.readPackage()
        reader.readBody(owner: nil)
        return reader.found
    }

    private var current: KotlinToken? { position < tokens.count ? tokens[position] : nil }

    private func isAt(_ text: String) -> Bool { current?.text == text && current?.kind != .literal }

    private mutating func readPackage() {
        guard let start = tokens.firstIndex(where: { $0.text == "package" }) else { return }
        position = start + 1
        while let token = current, token.text == "." ? true : package.isEmpty || package.hasSuffix(".") {
            package += token.text
            position += 1
        }
    }

    /// Reads up to the end of a type's body, or of the file, taking each public declaration that stands right in it.
    private mutating func readBody(owner: String?) {
        var depth = 0
        var isComposable = false
        while let token = current {
            switch token.text {
            case _ where token.kind == .literal: position += 1
            case "{", "(", "[":
                depth += 1
                position += 1
            case "}", ")", "]":
                position += 1
                if depth == 0 { return }
                depth -= 1
            case "Composable" where depth == 0 && position > 0 && tokens[position - 1].text == "@":
                isComposable = true
                position += 1
            case "public" where depth == 0:
                position += 1
                readDeclaration(owner: owner, isComposable: isComposable)
                isComposable = false
            case "private", "internal", "protected", "override":
                isComposable = false
                position += 1
            default: position += 1
            }
        }
    }

    private mutating func readDeclaration(owner: String?, isComposable: Bool) {
        var modifiers: Set<String> = []
        while let token = current, Self.modifiers.contains(token.text) {
            modifiers.insert(token.text)
            position += 1
        }
        guard let keyword = current?.text else { return }
        position += 1
        // A platform's half of a declaration the common code already made.
        let isHalf = modifiers.contains("actual") && ["fun", "val", "var", "typealias"].contains(keyword)
        let count = found.count
        defer { if isHalf { found.removeSubrange(count...) } }
        if keyword == "fun", isAt("interface") {
            position += 1
            readType(.interface, owner: owner, modifiers: modifiers)
            return
        }
        switch keyword {
        case "class": readType(modifiers.contains("enum") ? .enumeration : .type, owner: owner, modifiers: modifiers)
        case "interface": readType(.interface, owner: owner, modifiers: modifiers)
        case "object": readType(.object, owner: owner, modifiers: modifiers)
        case "typealias": found.append(.init(kind: .alias, package: package, name: named(takeWord(), in: owner)))
        case "fun": readFunction(owner: owner, isComposable: isComposable, isOverride: modifiers.contains("override"))
        case "val", "var": readProperty(owner: owner, isOverride: modifiers.contains("override"))
        case "constructor": readConstructor(owner: owner)
        default: break
        }
    }

    private func named(_ name: String, in owner: String?) -> String { owner.map { "\($0).\(name)" } ?? name }

    private mutating func takeWord() -> String {
        defer { position += 1 }
        return current?.text ?? ""
    }

    private mutating func readType(_ kind: KotlinDeclaration.Kind, owner: String?, modifiers: Set<String>) {
        let isCompanion = modifiers.contains("companion") && current?.kind != .word
        let name = named(isCompanion ? "Companion" : takeWord(), in: owner)
        if isAt("<") { skipAngles() }
        var hasPublicConstructor = true
        while let token = current,
            ["private", "internal", "protected", "public", "@", "constructor"].contains(token.text)
        {
            if token.text == "@" {
                skipAnnotation()
                continue
            }
            if ["private", "internal", "protected"].contains(token.text) { hasPublicConstructor = false }
            position += 1
        }
        var parameters: [KotlinDeclaration.Parameter]?
        var properties: [String] = []
        if isAt("(") {
            made.insert(name)
            let list = takeBrackets()
            let read = Self.parameters(in: list)
            if hasPublicConstructor { parameters = read.map(\.parameter) }
            // The explicit API mode asks for no `public` on a data class's own.
            let isData = modifiers.contains("data")
            properties = read.filter { $0.isPublicProperty || isData && !$0.isHidden }.map(\.parameter.name)
        } else if kind == .type, hasPublicConstructor, !modifiers.contains("abstract"), !modifiers.contains("sealed") {
            parameters = []
        }
        if modifiers.contains("abstract") || modifiers.contains("sealed") || kind == .enumeration { parameters = nil }
        var declaration = KotlinDeclaration(kind: kind, package: package, name: name, parameters: parameters)
        let index = found.count
        found.append(declaration)
        for property in properties {
            found.append(.init(kind: .property, package: package, name: "\(name).\(property)"))
        }
        guard skipToBody() else { return }
        if kind == .enumeration {
            declaration.entries = readEntries()
            found[index] = declaration
        }
        readBody(owner: name)
    }

    /// Steps over what a type extends, up to its body; false where it has none.
    private mutating func skipToBody() -> Bool {
        if isAt(":") {
            position += 1
            var canEnd = false
            while let token = current {
                switch token.text {
                case "(":
                    _ = takeBrackets()
                    canEnd = true
                case "<":
                    skipAngles()
                    canEnd = true
                case ".", ",", "by":
                    position += 1
                    canEnd = false
                case "{": return enterBody()
                default:
                    if canEnd { return false }
                    position += 1
                    canEnd = true
                }
            }
            return false
        }
        return isAt("{") ? enterBody() : false
    }

    private mutating func enterBody() -> Bool {
        position += 1
        return true
    }

    private mutating func readEntries() -> [String] {
        var entries: [String] = []
        while let token = current {
            switch token.text {
            case ",": position += 1
            case ";":
                position += 1
                return entries
            case "}": return entries
            case "@": skipAnnotation()
            case "(", "{": _ = takeBrackets()
            default:
                if token.kind != .word || token.text == "public" { return entries }
                entries.append(token.text)
                position += 1
            }
        }
        return entries
    }

    private mutating func readFunction(owner: String?, isComposable: Bool, isOverride: Bool) {
        if isAt("<") { skipAngles() }
        guard let (receiver, name) = takeName(before: ["("]) else { return }
        let parameters = Self.parameters(in: takeBrackets()).map(\.parameter)
        guard !isOverride else { return }
        found.append(
            .init(
                kind: .function,
                package: package,
                name: named(name, in: owner),
                receiver: receiver,
                isComposable: isComposable ? true : nil,
                parameters: parameters
            )
        )
    }

    private mutating func readProperty(owner: String?, isOverride: Bool) {
        if isAt("<") { skipAngles() }
        guard let (receiver, name) = takeName(before: [":", "=", "by", "get"]), !isOverride else { return }
        found.append(.init(kind: .property, package: package, name: named(name, in: owner), receiver: receiver))
    }

    private mutating func readConstructor(owner: String?) {
        guard isAt("("), let owner else { return }
        let parameters = Self.parameters(in: takeBrackets()).map(\.parameter)
        guard let index = found.lastIndex(where: { $0.name == owner && $0.kind == .type }) else { return }
        if made.insert(owner).inserted || found[index].parameters == nil {
            found[index].parameters = parameters
        } else {
            // Another way to make the type, read as the function of its name that would be one.
            found.append(.init(kind: .function, package: package, name: owner, parameters: parameters))
        }
    }

    /// Takes a declaration's name and, before it, the type it extends: `PantrixColors.buttonColors`.
    private mutating func takeName(before ends: Set<String>) -> (receiver: String?, name: String)? {
        var pieces: [KotlinToken] = []
        var depth = 0
        while let token = current {
            if depth == 0, ends.contains(token.text), !pieces.isEmpty { break }
            if ["<", "("].contains(token.text) { depth += 1 }
            if [">", ")"].contains(token.text) { depth -= 1 }
            pieces.append(token)
            position += 1
        }
        guard let last = pieces.last, last.kind == .word else { return nil }
        let receiver = pieces.count > 2 ? Self.text(of: pieces.dropLast(2)) : nil
        return (receiver, last.text)
    }

    private mutating func skipAnnotation() {
        position += 2
        while isAt(".") { position += 2 }
        if isAt("("), current?.isJoined == true { _ = takeBrackets() }
    }

    private mutating func skipAngles() {
        var depth = 0
        repeat {
            if isAt("<") { depth += 1 }
            if isAt(">") { depth -= 1 }
            position += 1
        } while depth > 0 && current != nil
    }

    /// Takes the pieces between the bracket it stands at and the one that closes it.
    private mutating func takeBrackets() -> [KotlinToken] {
        var depth = 0
        let start = position + 1
        while let token = current {
            position += 1
            guard token.kind == .mark else { continue }
            if "([{".contains(token.text) { depth += 1 }
            if ")]}".contains(token.text) { depth -= 1 }
            if depth == 0 { break }
        }
        return Array(tokens[start..<max(start, position - 1)])
    }

    private struct ReadParameter {
        var parameter: KotlinDeclaration.Parameter
        var isPublicProperty: Bool
        /// Whether it is no property, or one that says who may see it.
        var isHidden: Bool
    }

    private static func parameters(in list: [KotlinToken]) -> [ReadParameter] {
        split(list).compactMap { pieces in
            var pieces = pieces[...]
            var isPublic = false
            var isProperty = false
            var isHidden = false
            while let first = pieces.first {
                if first.text == "@" {
                    pieces = pieces.dropFirst(2)
                    while pieces.first?.text == "." { pieces = pieces.dropFirst(2) }
                    if pieces.first?.text == "(", pieces.first?.isJoined == true { pieces = afterBrackets(pieces) }
                } else if ["vararg", "noinline", "crossinline", "private", "internal", "protected"].contains(first.text)
                {
                    isHidden = isHidden || ["private", "internal", "protected"].contains(first.text)
                    pieces = pieces.dropFirst()
                } else if ["public", "override"].contains(first.text) {
                    isPublic = first.text == "public"
                    isHidden = first.text == "override"
                    pieces = pieces.dropFirst()
                } else if ["val", "var"].contains(first.text) {
                    isProperty = true
                    pieces = pieces.dropFirst()
                } else {
                    break
                }
            }
            guard let name = pieces.first?.text, pieces.dropFirst().first?.text == ":" else { return nil }
            let rest = pieces.dropFirst(2)
            let equals = rest.firstIndex { $0.text == "=" && $0.kind == .mark }
            return ReadParameter(
                parameter: .init(
                    name: name,
                    type: text(of: rest[..<(equals ?? rest.endIndex)]),
                    default: equals.map { text(of: rest[($0 + 1)...]) }
                ),
                isPublicProperty: isPublic && isProperty,
                isHidden: isHidden || !isProperty
            )
        }
    }

    private static func afterBrackets(_ pieces: ArraySlice<KotlinToken>) -> ArraySlice<KotlinToken> {
        var depth = 0
        for index in pieces.indices where pieces[index].kind == .mark {
            if pieces[index].text == "(" { depth += 1 }
            if pieces[index].text == ")" { depth -= 1 }
            if depth == 0 { return pieces[(index + 1)...] }
        }
        return []
    }

    /// Cuts a list at its own commas. In a type `<` opens a bracket; in a default it does only when joined to a word,
    /// as in `emptyMap<String, Int>()`.
    private static func split(_ list: [KotlinToken]) -> [[KotlinToken]] {
        var parts: [[KotlinToken]] = [[]]
        var depth = 0
        var angles = 0
        var isDefault = false
        for token in list {
            if token.kind == .mark {
                if "([{".contains(token.text) { depth += 1 }
                if ")]}".contains(token.text) { depth -= 1 }
                if token.text == "<", !isDefault || token.isJoined { angles += 1 }
                if token.text == ">", angles > 0 { angles -= 1 }
                if token.text == "=", depth == 0, angles == 0 { isDefault = true }
                if token.text == ",", depth == 0, angles == 0 {
                    parts.append([])
                    isDefault = false
                    continue
                }
            }
            parts[parts.count - 1].append(token)
        }
        return parts.filter { !$0.isEmpty }
    }

    /// The pieces as one line of code, spaced as they were written and with no line break.
    private static func text(of pieces: ArraySlice<KotlinToken>) -> String {
        var text = ""
        for piece in pieces {
            if !text.isEmpty, !piece.isJoined { text += " " }
            text += piece.text
        }
        return text
    }
}
