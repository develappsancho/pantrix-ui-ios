extension String {
    /// This text as a search compares it, a letter for a letter: each in its small form, the dotted and the dotless I
    /// as a language has them.
    ///
    /// - Parameter language: The language's code, such as `tr`.
    func folded(for language: String) -> String {
        let isTurkic = language == "tr" || language == "az"
        return String(
            map { letter in
                if letter == "I", isTurkic { return "ı" }
                if letter == "İ" { return "i" }
                let small = letter.lowercased()
                return small.count == 1 ? Character(small) : letter
            }
        )
    }
}
