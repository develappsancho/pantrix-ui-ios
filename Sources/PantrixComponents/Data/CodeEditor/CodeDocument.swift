import Foundation

/// A change of a text: some of it taken out at a place, and other text put in there. Places count UTF-16 units.
struct CodeChange: Equatable {
    let start: Int
    let removed: String
    let inserted: String

    var removedRange: Range<Int> { start..<(start + removed.utf16.count) }
    var insertedRange: Range<Int> { start..<(start + inserted.utf16.count) }
    var inverse: CodeChange { CodeChange(start: start, removed: inserted, inserted: removed) }

    /// A selection as the change moves the text around it: an end inside what was taken out goes to the end of what was
    /// put in.
    func moved(_ range: Range<Int>) -> Range<Int> {
        func moved(_ place: Int) -> Int {
            if place < removedRange.lowerBound { return place }
            return place >= removedRange.upperBound
                ? place + insertedRange.count - removedRange.count : insertedRange.upperBound
        }
        let (start, end) = (moved(range.lowerBound), moved(range.upperBound))
        return min(start, end)..<max(start, end)
    }
}

/// The text of an editor, and where its lines start. Every line feed starts a line: a text that ends with one has an
/// empty line after it.
@MainActor
final class CodeDocument {
    private let letters: NSMutableString
    /// The place each line starts at.
    private(set) var starts: [Int]
    private var made: String?

    init(_ text: String) {
        letters = NSMutableString(string: Self.normalized(text))
        starts = [0] + Self.feeds(in: letters).map { $0 + 1 }
    }

    var length: Int { letters.length }
    var lineCount: Int { starts.count }
    /// The whole text, made when it is asked for and kept until the next change.
    var text: String {
        if let made { return made }
        let text = letters as String
        made = text
        return text
    }

    /// A carriage return, alone or before a line feed, is kept as a line feed.
    static func normalized(_ text: String) -> String {
        guard text.utf8.contains(13) else { return text }
        return text.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n")
    }

    private static func feeds(in text: NSString) -> [Int] {
        var (found, at) = ([Int](), 0)
        while at < text.length {
            let feed = text.range(of: "\n", options: .literal, range: NSRange(location: at, length: text.length - at))
            if feed.location == NSNotFound { break }
            found.append(feed.location)
            at = feed.location + 1
        }
        return found
    }

    /// The line a place is on: the place before a line feed is on the line it ends.
    func line(at place: Int) -> Int {
        var (low, high) = (0, starts.count - 1)
        while low < high {
            let middle = (low + high + 1) / 2
            if starts[middle] <= place { low = middle } else { high = middle - 1 }
        }
        return low
    }

    /// Where a line stands, without its line feed.
    func range(ofLine line: Int) -> Range<Int> {
        starts[line]..<(line + 1 < starts.count ? starts[line + 1] - 1 : length)
    }

    func line(_ index: Int) -> String { substring(range(ofLine: index)) }

    func substring(_ range: Range<Int>) -> String { letters.substring(with: NSRange(range)) }

    /// The character at a place on its line, or nil at a line's end and outside the text.
    func character(at place: Int) -> Character? {
        guard place >= 0, place < length else { return nil }
        let unit = letters.character(at: place)
        return unit == 10 ? nil : Unicode.Scalar(unit).map(Character.init)
    }

    /// Makes a change, and gives how the lines changed: the first that did, how many were taken out after it, and how
    /// many put in.
    @discardableResult
    func apply(_ change: CodeChange) -> (line: Int, removed: Int, added: Int) {
        let first = line(at: change.start)
        let last = line(at: change.removedRange.upperBound)
        letters.replaceCharacters(in: NSRange(change.removedRange), with: change.inserted)
        let grown = change.insertedRange.count - change.removedRange.count
        let feeds = Self.feeds(in: change.inserted as NSString).map { change.start + $0 + 1 }
        if grown != 0 { for line in (last + 1)..<max(last + 1, starts.count) { starts[line] += grown } }
        if first != last || !feeds.isEmpty { starts.replaceSubrange((first + 1)..<(last + 1), with: feeds) }
        made = nil
        return (first, last - first, feeds.count)
    }

    /// A range with both its ends inside the text.
    func within(_ range: Range<Int>) -> Range<Int> {
        let start = min(max(0, range.lowerBound), length)
        return start..<min(max(start, range.upperBound), length)
    }
}

/// The steps a text went through, to be undone and made again.
struct CodeHistory {
    enum Kind { case typing, deleting, other }

    struct Step {
        var changes: [CodeChange]
        /// The selection before the step, and after it.
        let before: Range<Int>
        var after: Range<Int>
        let kind: Kind
    }

    private(set) var undone: [Step] = []
    private(set) var done: [Step] = []
    /// Whether what is typed next is a step of its own.
    private var isSealed = false

    mutating func seal() { isSealed = true }

    /// Keeps a step. Typing is undone a word at a time, and so are characters taken out one after another.
    mutating func record(_ step: Step) {
        undone = []
        defer { isSealed = false }
        if !isSealed, let last = done.last, last.kind == step.kind, step.kind != .other, last.after == step.before,
            let one = last.changes.last, let next = step.changes.first, step.changes.count == 1,
            Self.continues(one, next, step.kind)
        {
            done[done.count - 1].changes.append(next)
            done[done.count - 1].after = step.after
            return
        }
        done.append(step)
    }

    private static func continues(_ last: CodeChange, _ next: CodeChange, _ kind: Kind) -> Bool {
        if kind == .deleting {
            return next.start == last.start || next.removedRange.upperBound == last.start
        }
        guard next.start == last.insertedRange.upperBound else { return false }
        // A word begins where a letter follows a space.
        let startsAWord = next.inserted.first?.isWhitespace == false && last.inserted.last?.isWhitespace == true
        return !startsAWord && next.inserted.first?.isNewline != true
    }

    mutating func undo() -> Step? {
        guard let step = done.popLast() else { return nil }
        undone.append(step)
        isSealed = true
        return step
    }

    mutating func redo() -> Step? {
        guard let step = undone.popLast() else { return nil }
        done.append(step)
        isSealed = true
        return step
    }
}
