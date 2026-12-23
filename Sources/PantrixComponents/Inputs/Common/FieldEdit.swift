/// What a field does to a text as it is typed, and how it is shown.
struct FieldRules {
    /// The most characters the text may have, or nil. An edit that passes it is turned down whole.
    var maxLength: Int?
    /// What is done to a text that was typed.
    var input: ((String) -> String)?
    /// How the text is shown: its own characters in their order, with others between them.
    var output: ((String) -> String)?

    func shown(_ text: String) -> String { output?(text) ?? text }

    /// Whether what is typed can end up another text than it was typed as.
    var isPlain: Bool { maxLength == nil && input == nil && output == nil }
}

/// An edit of a field's text, worked out from what the field showed and what it shows after a person typed in it.
struct FieldEdit: Equatable {
    /// The text after the edit.
    let text: String
    /// How many of the text's characters stand before the caret.
    let caret: Int

    /// - Parameters:
    ///   - text: The text before the edit.
    ///   - typed: What the field shows after it.
    ///   - rules: What the field does to a text.
    init(of text: String, typed: String, rules: FieldRules) {
        let (own, before, after) = (Array(text), Array(rules.shown(text)), Array(typed))
        var start = 0
        while start < min(before.count, after.count), before[start] == after[start] { start += 1 }
        var end = 0
        while end < min(before.count, after.count) - start,
            before[before.count - 1 - end] == after[after.count - 1 - end]
        { end += 1 }

        let places = Self.places(of: own, in: before)
        /// How many of the text's own characters stand before a place in what is shown.
        func count(before place: Int) -> Int { places.prefix { $0 < place }.count }
        var first = count(before: start)
        let last = count(before: before.count - end)
        let added = after[start..<(after.count - end)]
        // Only what stands between the text's characters was deleted: the one before it goes.
        if added.isEmpty, first == last, before.count > after.count, first > 0 { first -= 1 }

        let head = String(own[..<first] + added)
        let whole = head + String(own[last...])
        let result = rules.input?(whole) ?? whole
        if let limit = rules.maxLength, result.count > limit, result.count >= own.count {
            self.text = text
            caret = first
        } else {
            self.text = result
            caret = min(result.count, rules.input?(head).count ?? head.count)
        }
    }

    /// Where each of a text's characters stands in what is shown of it. One that is shown as another character stands
    /// where it would.
    private static func places(of text: [Character], in shown: [Character]) -> [Int] {
        var next = 0
        return text.map { character in
            let place = shown[min(next, shown.count)...].firstIndex(of: character) ?? next
            next = place + 1
            return place
        }
    }

    /// Where the caret stands in what is shown of the text: before the character that follows it, past what stands
    /// between.
    ///
    /// - Parameter shown: What is shown of the text.
    func place(in shown: String) -> String.Index {
        let characters = Array(shown)
        let places = Self.places(of: Array(text), in: characters)
        let offset = caret < places.count ? places[caret] : characters.count
        return shown.index(shown.startIndex, offsetBy: min(offset, characters.count))
    }
}
