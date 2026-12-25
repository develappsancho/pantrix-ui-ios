import Foundation

/// A search by the words of a question, in English or in Turkish.
///
/// A word counts once, by the best text it is found in: whole, it weighs twice what the text weighs, and as the start
/// of a word once. A word that few things have says more than one that most of them do. What holds more of the
/// question's words comes before what holds fewer of them, and a text that has them side by side, `bottom sheet`,
/// before one that has them apart.
struct Search: Sendable {
    /// A text of a thing, read once.
    struct Text: Sendable {
        /// The words of each of its phrases: a list of keywords is a phrase for each, and anything else is one.
        fileprivate let phrases: [[String]]
        fileprivate let words: Set<String>
        fileprivate let weight: Int

        init(_ phrases: [String], weighs weight: Int) {
            self.phrases = phrases.map(Search.words)
            words = Set(self.phrases.joined())
            self.weight = weight
        }

        init(_ text: String, weighs weight: Int) { self.init([text], weighs: weight) }

        /// A long text, of which only the words are kept.
        init(body text: String, weighs weight: Int) {
            phrases = []
            words = Set(Search.words(text))
            self.weight = weight
        }

        fileprivate func score(_ word: String) -> Int {
            if words.contains(word) || word.count > 3 && word.hasSuffix("s") && words.contains(String(word.dropLast()))
            {
                return weight * 2
            }
            guard word.utf8.count >= 3 else { return 0 }
            return words.contains { $0.hasPrefix(word) || $0.utf8.count >= 4 && word.hasPrefix($0) } ? weight : 0
        }

        /// What it adds for the words side by side: all of them in it, or a keyword of several words among them.
        fileprivate func together(_ words: [String]) -> Int {
            phrases.reduce(0) { sum, phrase in
                if phrase == words { return sum + weight * (words.count + 1) }
                if words.count > 1, phrase.holds(words) { return sum + weight * 2 }
                return phrase.count > 1 && words.holds(phrase) ? sum + weight * phrase.count : sum
            }
        }
    }

    /// The things a search looks through, each with its texts.
    struct Shelf<Item: Sendable>: Sendable {
        let items: [Item]
        private let texts: [[Text]]

        init(_ items: [Item], _ texts: (Item) -> [Text]) {
            self.items = items
            self.texts = items.map(texts)
        }

        /// What holds a word of a question, the best first; of two that hold it alike, the one the shelf has first.
        func find(_ question: String, where isWanted: (Item) -> Bool = { _ in true }) -> [Item] {
            let words = Search.words(question).filter { !Search.empty.contains($0) }
            guard !words.isEmpty else { return [] }
            let scores = texts.map { texts in words.map { word in texts.map { $0.score(word) }.max() ?? 0 } }
            let rarity = words.indices.map { word in
                1 + log(Double(items.count) / Double(max(1, scores.count { $0[word] > 0 })))
            }
            var found: [(place: Int, score: Double)] = []
            for (place, scores) in scores.enumerated() where isWanted(items[place]) {
                let held = scores.count { $0 > 0 }
                guard held > 0 else { continue }
                let apart = zip(scores, rarity).reduce(0) { $0 + Double($1.0) * $1.1 }
                let together = texts[place].reduce(0) { $0 + $1.together(words) }
                found.append((place, (apart + Double(together)) * Double(held) / Double(words.count)))
            }
            return found.sorted { ($0.score, $1.place) > ($1.score, $0.place) }.map { items[$0.place] }
        }
    }

    /// The words that say nothing of what is looked for.
    private static let empty: Set<String> = [
        "a", "an", "and", "are", "as", "at", "be", "by", "can", "do", "for", "from", "how", "i", "in", "is", "it", "my",
        "need", "of", "on", "or", "that", "the", "to", "want", "what", "when", "which", "with", "bir", "bu", "da", "de",
        "icin", "ile", "ne", "nasil", "ve",
        "ya", "pantrix"
    ]

    /// The words of a text, folded. A name is there whole and by its parts: `PantrixSnackbarState` is found by
    /// `snackbar state` too.
    static func words(_ text: String) -> [String] {
        var words: [String] = []
        var whole = ""
        var part = ""
        var parts = 0
        var last: Unicode.Scalar?
        func close() {
            guard !whole.isEmpty else { return }
            words.append(whole)
            if parts > 0 { words.append(part) }
            (whole, part, parts, last) = ("", "", 0, nil)
        }
        for letter in text.unicodeScalars {
            guard letter.properties.isAlphabetic || letter.properties.numericType != nil || letter == "+" else {
                // The dot that İ leaves over an i.
                if letter.value != 0x307 { close() }
                continue
            }
            if let before = last, letter.properties.isUppercase, !before.properties.isUppercase {
                words.append(part)
                part = ""
                parts += 1
            }
            let folded = fold(letter)
            whole += folded
            part += folded
            last = letter
        }
        close()
        return words
    }

    /// A name by its letters alone, folded: `date-picker`, `Date Picker` and `DatePicker` are one.
    static func letters(_ name: String) -> String {
        name.unicodeScalars.reduce(into: "") { letters, letter in
            if letter.properties.isAlphabetic || letter.properties.numericType != nil { letters += fold(letter) }
        }
    }

    /// A letter as it is typed on a keyboard without the Turkish ones, in small.
    private static func fold(_ letter: Unicode.Scalar) -> String {
        if letter.isASCII { return letter.properties.lowercaseMapping }
        switch letter {
        case "ç", "Ç": return "c"
        case "ğ", "Ğ": return "g"
        case "ı", "İ", "î", "Î": return "i"
        case "ö", "Ö": return "o"
        case "ş", "Ş": return "s"
        case "ü", "Ü", "û", "Û": return "u"
        case "â", "Â": return "a"
        default: return letter.properties.lowercaseMapping
        }
    }

    /// Of some names the ones nearest to a name nobody has, by their letters: `PantrixButon` is near `PantrixButton`.
    static func nearest(to name: String, among names: [String], count: Int = 5) -> [String] {
        let wanted = Array(letters(name))
        let reach = max(2, wanted.count / 4)
        return names.map { ($0, distance(wanted, Array(letters($0)))) }
            .filter { $0.1 <= reach }.sorted { $0.1 < $1.1 }.prefix(count).map(\.0)
    }

    /// How many letters are put in, left out or changed between two words.
    private static func distance(_ one: [Character], _ other: [Character]) -> Int {
        var row = Array(0...other.count)
        for (i, letter) in one.enumerated() {
            var corner = row[0]
            row[0] = i + 1
            for (j, against) in other.enumerated() {
                let changed = corner + (letter == against ? 0 : 1)
                corner = row[j + 1]
                row[j + 1] = min(changed, row[j] + 1, corner + 1)
            }
        }
        return row[other.count]
    }
}

extension [String] {
    /// Whether the words stand in it side by side, in their order.
    fileprivate func holds(_ words: [String]) -> Bool {
        guard !words.isEmpty, words.count <= count else { return false }
        return (0...(count - words.count)).contains { Array(self[$0..<($0 + words.count)]) == words }
    }
}
