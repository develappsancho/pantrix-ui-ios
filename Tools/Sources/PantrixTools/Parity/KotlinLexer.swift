/// A piece of Kotlin source: a word, a mark or a literal.
struct KotlinToken: Equatable {
    enum Kind { case word, mark, literal }

    let kind: Kind
    let text: String
    /// Whether nothing stands between this piece and the one before it.
    let isJoined: Bool
}

/// Cuts Kotlin source into its pieces, without its comments.
///
/// It knows what a declaration's header needs to be read, and no more: strings with the code inside them, nested
/// comments, and `->`, which is one mark so that its `>` closes no bracket.
struct KotlinLexer {
    private let source: [Unicode.Scalar]
    private var position = 0

    init(_ text: String) { source = Array(text.unicodeScalars) }

    static func tokens(of text: String) -> [KotlinToken] {
        var lexer = KotlinLexer(text)
        return lexer.all()
    }

    private mutating func all() -> [KotlinToken] {
        var tokens: [KotlinToken] = []
        var isJoined = false
        while position < source.count {
            let scalar = source[position]
            if scalar.properties.isWhitespace {
                position += 1
                isJoined = false
            } else if starts(with: "//") {
                while position < source.count, source[position] != "\n" { position += 1 }
                isJoined = false
            } else if starts(with: "/*") {
                skipComment()
                isJoined = false
            } else {
                tokens.append(next(isJoined: isJoined))
                isJoined = true
            }
        }
        return tokens
    }

    private mutating func next(isJoined: Bool) -> KotlinToken {
        let start = position
        let scalar = source[position]
        if scalar == "\"" {
            skipString()
            return token(.literal, from: start, isJoined)
        }
        if scalar == "'" {
            skipCharacter()
            return token(.literal, from: start, isJoined)
        }
        if scalar == "`" {
            position += 1
            while position < source.count, source[position] != "`" { position += 1 }
            position += 1
            return token(.word, from: start, isJoined)
        }
        if isWord(scalar) {
            while position < source.count, isWord(source[position]) { position += 1 }
            return token(.word, from: start, isJoined)
        }
        position += starts(with: "->") ? 2 : 1
        return token(.mark, from: start, isJoined)
    }

    private func token(_ kind: KotlinToken.Kind, from start: Int, _ isJoined: Bool) -> KotlinToken {
        var text = ""
        text.unicodeScalars.append(contentsOf: source[start..<min(position, source.count)])
        return KotlinToken(kind: kind, text: text, isJoined: isJoined)
    }

    private func isWord(_ scalar: Unicode.Scalar) -> Bool {
        scalar == "_" || scalar == "$" || scalar.properties.isAlphabetic || ("0"..."9").contains(scalar)
    }

    private func starts(with text: String) -> Bool {
        let scalars = Array(text.unicodeScalars)
        return position + scalars.count <= source.count
            && source[position..<(position + scalars.count)].elementsEqual(scalars)
    }

    private mutating func skipComment() {
        var depth = 0
        repeat {
            if starts(with: "/*") {
                depth += 1
                position += 2
            } else if starts(with: "*/") {
                depth -= 1
                position += 2
            } else {
                position += 1
            }
        } while depth > 0 && position < source.count
    }

    private mutating func skipCharacter() {
        position += 1
        while position < source.count, source[position] != "'" { position += source[position] == "\\" ? 2 : 1 }
        position += 1
    }

    private mutating func skipString() {
        let isRaw = starts(with: "\"\"\"")
        position += isRaw ? 3 : 1
        while position < source.count {
            if starts(with: "${") {
                position += 2
                skipTemplate()
            } else if !isRaw, source[position] == "\\" {
                position += 2
            } else if isRaw ? starts(with: "\"\"\"") : source[position] == "\"" {
                position += isRaw ? 3 : 1
                // A raw string may end with quotes of its own before the three that close it.
                while isRaw, position < source.count, source[position] == "\"" { position += 1 }
                return
            } else {
                position += 1
            }
        }
    }

    private mutating func skipTemplate() {
        var depth = 1
        while position < source.count, depth > 0 {
            switch source[position] {
            case "\"": skipString()
            case "'": skipCharacter()
            case "{":
                depth += 1
                position += 1
            case "}":
                depth -= 1
                position += 1
            default: position += 1
            }
        }
    }
}
