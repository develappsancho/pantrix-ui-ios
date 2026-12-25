import Foundation

/// The library's documentation as Markdown.
public enum Markdown {
    /// Paragraphs, lists and code, each with a blank line before the next but the items of one list.
    static func text(_ blocks: [DocBlock]) -> String {
        var text = ""
        var isInAList = false
        for block in blocks {
            let (piece, isItem) =
                switch block {
                case .text(let words): (words, false)
                case .bullet(let words): ("- \(words)", true)
                case .code(let code): ("```swift\n\(code)\n```", false)
                }
            text += (text.isEmpty ? "" : isItem && isInAList ? "\n" : "\n\n") + piece
            isInAList = isItem
        }
        return text
    }

    /// The same, or nil where nothing is said.
    static func said(_ blocks: [DocBlock]) -> String? { blocks.isEmpty ? nil : text(blocks) }

    /// The first sentence of a text: what an index has room for.
    public static func firstSentence(_ text: String) -> String {
        let paragraph = text.components(separatedBy: "\n\n").first ?? text
        guard let end = paragraph.firstMatch(of: #/[.!?:](?=\s|$)/#) else { return paragraph }
        return paragraph[..<end.range.lowerBound] + "."
    }
}
