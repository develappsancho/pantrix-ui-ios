import Foundation

/// Which items of two lists the shortest edit between them keeps: the longest run of items the two have in common, in
/// their order. What is not kept is taken out of the first or put into the second.
///
/// The edit is Myers' (1986), found by halves: where the shortest ways from the two ends meet, the two halves are
/// compared on their own, so that it needs room for no more than a few rows of the items' count however far apart the
/// two are.
struct KeptItems {
    /// For each item of the first list, whether it is kept.
    private(set) var before: [Bool]
    /// For each item of the second, whether it is kept.
    private(set) var after: [Bool]

    init(_ a: [Int], _ b: [Int]) {
        before = Array(repeating: false, count: a.count)
        after = Array(repeating: false, count: b.count)
        var forward = [Int](repeating: -1, count: a.count + b.count + 5)
        var backward = forward
        var left = [(a: 0..<a.count, b: 0..<b.count)]
        while let (x, y) = left.popLast() {
            if Task.isCancelled { return }
            // What the two start and end with alike is kept before anything is looked for.
            var (x, y) = (x, y)
            while let i = x.first, let j = y.first, a[i] == b[j] {
                keep(i, j)
                x = (i + 1)..<x.upperBound
                y = (j + 1)..<y.upperBound
            }
            while let i = x.last, let j = y.last, a[i] == b[j] {
                keep(i, j)
                x = x.lowerBound..<i
                y = y.lowerBound..<j
            }
            guard !x.isEmpty, !y.isEmpty, let at = Self.middle(a, x, b, y, &forward, &backward) else { continue }
            left.append((x.lowerBound..<at.x, y.lowerBound..<at.y))
            left.append((at.x..<x.upperBound, at.y..<y.upperBound))
        }
    }

    private mutating func keep(_ i: Int, _ j: Int) {
        before[i] = true
        after[j] = true
    }

    /// Where the shortest ways from the two ends meet, or nil where the two have nothing in common.
    private static func middle(
        _ a: [Int],
        _ x: Range<Int>,
        _ b: [Int],
        _ y: Range<Int>,
        _ forward: inout [Int],
        _ backward: inout [Int]
    ) -> (x: Int, y: Int)? {
        let (n, m) = (x.count, y.count)
        let most = (n + m + 1) / 2
        let zero = most + 1
        let delta = n - m
        let isOdd = !delta.isMultiple(of: 2)
        for place in 0..<(2 * most + 3) {
            forward[place] = -1
            backward[place] = -1
        }
        forward[zero + 1] = 0
        backward[zero + 1] = 0
        /// Whether a way that has come so far on a diagonal is still in the two lists.
        func isIn(_ far: Int, _ k: Int) -> Bool { far >= 0 && far <= n && far - k >= 0 && far - k <= m }
        for step in 0...most {
            if step.isMultiple(of: 64), Task.isCancelled { return nil }
            for k in stride(from: -step, through: step, by: 2) {
                var far =
                    k == -step || k != step && forward[zero + k - 1] < forward[zero + k + 1]
                    ? forward[zero + k + 1] : forward[zero + k - 1] + 1
                while far < n, far - k < m, a[x.lowerBound + far] == b[y.lowerBound + far - k] { far += 1 }
                forward[zero + k] = far
                let across = delta - k
                if isOdd, abs(across) < step, isIn(far, k), isIn(backward[zero + across], across),
                    far + backward[zero + across] >= n
                {
                    return (x.lowerBound + far, y.lowerBound + far - k)
                }
            }
            for k in stride(from: -step, through: step, by: 2) {
                var far =
                    k == -step || k != step && backward[zero + k - 1] < backward[zero + k + 1]
                    ? backward[zero + k + 1] : backward[zero + k - 1] + 1
                while far < n, far - k < m, a[x.upperBound - 1 - far] == b[y.upperBound - 1 - far + k] { far += 1 }
                backward[zero + k] = far
                let across = delta - k
                if !isOdd, abs(across) <= step, isIn(far, k), isIn(forward[zero + across], across),
                    far + forward[zero + across] >= n
                {
                    return (x.upperBound - far, y.upperBound - far + k)
                }
            }
        }
        return nil
    }

    /// Two lists of texts as numbers, one number to equal texts.
    static func numbered(_ a: [String], _ b: [String]) -> ([Int], [Int]) {
        var numbers: [String: Int] = [:]
        func number(_ text: String) -> Int {
            if let known = numbers[text] { return known }
            numbers[text] = numbers.count
            return numbers.count - 1
        }
        return (a.map(number), b.map(number))
    }
}

/// The comparison `PantrixDiffLine.lines(from:to:ignoreWhitespace:)` makes, written from what the edit kept: each kept
/// line where both texts have it, and the lines between two kept ones as a change.
struct LineDiff {
    private let a: [String]
    private let b: [String]
    private let ignoreWhitespace: Bool
    private(set) var lines: [PantrixDiffLine] = []

    init(_ before: String, _ after: String, ignoreWhitespace: Bool) {
        a = Self.lines(of: before)
        b = Self.lines(of: after)
        self.ignoreWhitespace = ignoreWhitespace
        lines.reserveCapacity(max(a.count, b.count))
        let (x, y) =
            ignoreWhitespace
            ? KeptItems.numbered(a.map(Self.squeezed), b.map(Self.squeezed)) : KeptItems.numbered(a, b)
        let kept = KeptItems(x, y)
        var (i, j) = (0, 0)
        while i < a.count || j < b.count, !Task.isCancelled {
            if i < a.count, j < b.count, kept.before[i], kept.after[j] {
                lines.append(
                    PantrixDiffLine(.unchanged, before: a[i], after: b[j], beforeNumber: i + 1, afterNumber: j + 1)
                )
                (i, j) = (i + 1, j + 1)
            } else {
                let (removed, added) = (i, j)
                while i < a.count, !kept.before[i] { i += 1 }
                while j < b.count, !kept.after[j] { j += 1 }
                change(removed..<i, added..<j)
            }
        }
    }

    /// The text's lines, a line to each line feed, a carriage return before one taken off. A line feed at the text's
    /// end starts no line, and an empty text has none.
    static func lines(of text: String) -> [String] {
        if text.isEmpty { return [] }
        var lines = text.utf8.split(separator: 10, omittingEmptySubsequences: false)
        if lines.last?.isEmpty == true { lines.removeLast() }
        return lines.map { String(decoding: $0.last == 13 ? $0.dropLast() : $0, as: UTF8.self) }
    }

    /// A line as it is compared where spaces are ignored: its ends trimmed, each run of spaces in it one.
    private static func squeezed(_ line: String) -> String {
        line.split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    /// The lines of a change: those of the two that are most alike side by side, between those the rest side by side
    /// from the first, and what one side has more of alone.
    private mutating func change(_ removed: Range<Int>, _ added: Range<Int>) {
        var (x, y) = (removed.lowerBound, added.lowerBound)
        for (from, to) in alikePairs(removed, added) {
            inOrder(x..<from, y..<to)
            lines.append(changed(from, to))
            (x, y) = (from + 1, to + 1)
        }
        inOrder(x..<removed.upperBound, y..<added.upperBound)
    }

    private mutating func inOrder(_ removed: Range<Int>, _ added: Range<Int>) {
        for (x, y) in zip(removed, added) { lines.append(changed(x, y)) }
        for x in removed.dropFirst(added.count) {
            lines.append(PantrixDiffLine(.removed, before: a[x], after: nil, beforeNumber: x + 1))
        }
        for y in added.dropFirst(removed.count) {
            lines.append(PantrixDiffLine(.added, before: nil, after: b[y], afterNumber: y + 1))
        }
    }

    /// The lines of the two sides that are alike enough to be one line written otherwise, two by two in the order of
    /// both: the pairs whose likeness adds up to the most. None for a change too large to weigh every pair of.
    private func alikePairs(_ removed: Range<Int>, _ added: Range<Int>) -> [(Int, Int)] {
        let (k, m) = (removed.count, added.count)
        guard k > 0, m > 0, k * m <= 1600 else { return [] }
        let like = removed.map { x in added.map { y in likeness(a[x], b[y]) } }
        // The most likeness the lines from x and y on can add up to.
        var best = [[Double]](repeating: Array(repeating: 0, count: m + 1), count: k + 1)
        for x in (0..<k).reversed() {
            for y in (0..<m).reversed() {
                let paired = like[x][y] >= 0.5 ? like[x][y] + best[x + 1][y + 1] : -1
                best[x][y] = max(paired, best[x + 1][y], best[x][y + 1])
            }
        }
        var pairs: [(Int, Int)] = []
        var (x, y) = (0, 0)
        while x < k, y < m {
            if best[x][y] == best[x + 1][y] {
                x += 1
            } else if best[x][y] == best[x][y + 1] {
                y += 1
            } else {
                pairs.append((removed.lowerBound + x, added.lowerBound + y))
                (x, y) = (x + 1, y + 1)
            }
        }
        return pairs
    }

    /// How alike two lines are, from nought to one: the share of their letters that stand in words they have in common.
    private func likeness(_ before: String, _ after: String) -> Double {
        let marks = Self.changedWords(before, after, ignoreWhitespace: ignoreWhitespace)
        let total = before.utf16.count + after.utf16.count
        let changed = (marks.before + marks.after).reduce(0) { $0 + $1.count }
        return total == 0 ? 1 : Double(total - changed) / Double(total)
    }

    private func changed(_ x: Int, _ y: Int) -> PantrixDiffLine {
        let marks = Self.changedWords(a[x], b[y], ignoreWhitespace: ignoreWhitespace)
        return PantrixDiffLine(
            .changed,
            before: a[x],
            after: b[y],
            beforeNumber: x + 1,
            afterNumber: y + 1,
            beforeMarks: marks.before,
            afterMarks: marks.after
        )
    }

    /// The stretches of each of two lines that the other does not have, word by word: a word is a run of letters and
    /// digits, a run of spaces is one too, and each other character is one by itself. Stretches that touch are one.
    /// Where spaces are ignored, no run of them is marked.
    static func changedWords(_ before: String, _ after: String, ignoreWhitespace: Bool = false)
        -> (before: [Range<Int>], after: [Range<Int>])
    {
        let (a, b) = (words(of: before), words(of: after))
        func text(_ word: Word) -> String { ignoreWhitespace && word.isSpace ? " " : word.text }
        let (x, y) = KeptItems.numbered(a.map(text), b.map(text))
        let kept = KeptItems(x, y)
        func marked(_ words: [Word], _ kept: [Bool]) -> [Range<Int>] {
            var marks: [Range<Int>] = []
            for (word, isKept) in zip(words, kept) where !isKept && !(ignoreWhitespace && word.isSpace) {
                if let last = marks.last, last.upperBound == word.place.lowerBound {
                    marks[marks.count - 1] = last.lowerBound..<word.place.upperBound
                } else {
                    marks.append(word.place)
                }
            }
            return marks
        }
        return (marked(a, kept.before), marked(b, kept.after))
    }

    private struct Word {
        var text: String
        /// Where it stands in its line, in UTF-16 units.
        var place: Range<Int>
        let isSpace: Bool
        let isLetters: Bool
    }

    private static func words(of line: String) -> [Word] {
        var words: [Word] = []
        var at = 0
        for letter in line {
            let end = at + letter.utf16.count
            let isLetters = letter.isLetter || letter.isNumber || letter == "_"
            let isSpace = letter.isWhitespace
            if let last = words.last, isLetters && last.isLetters || isSpace && last.isSpace {
                words[words.count - 1].text.append(letter)
                words[words.count - 1].place = last.place.lowerBound..<end
            } else {
                words.append(Word(text: String(letter), place: at..<end, isSpace: isSpace, isLetters: isLetters))
            }
            at = end
        }
        return words
    }
}
