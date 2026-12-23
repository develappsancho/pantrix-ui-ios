/// A command that is listed for what is typed, and the places of its label that were found, by its letters.
struct ListedCommand {
    let command: PantrixCommand
    let found: [Range<Int>]
}

/// The commands of a palette that are listed for what is typed, under their groups.
struct CommandList {
    struct Section {
        let group: String?
        let commands: [ListedCommand]
    }

    let sections: [Section]

    var listed: [ListedCommand] { sections.flatMap(\.commands) }

    /// The commands the arrows walk.
    var runnable: [PantrixCommand] { listed.map(\.command).filter(\.enabled) }

    /// The commands every typed word is found in, each group's best ones first. The groups keep their order.
    ///
    /// - Parameters:
    ///   - commands: Every command.
    ///   - query: What is typed.
    ///   - language: The language the letters are compared in.
    init(_ commands: [PantrixCommand], matching query: String, language: String) {
        let words = query.folded(for: language).split(whereSeparator: \.isWhitespace).map(Array.init)
        var order: [String?] = []
        var groups: [String?: [Match]] = [:]
        for command in commands {
            guard let match = Match(command, words, language) else { continue }
            if groups[command.group] == nil { order.append(command.group) }
            groups[command.group, default: []].append(match)
        }
        sections = order.map { group in
            let best = (groups[group] ?? []).enumerated().sorted {
                ($0.element.rank, $0.offset) < ($1.element.rank, $1.offset)
            }
            return Section(
                group: group,
                commands: best.map { ListedCommand(command: $0.element.command, found: $0.element.found) }
            )
        }
    }
}

/// How well a command fits what is typed.
private struct Match {
    let command: PantrixCommand
    /// The lower, the better: its label starts with what is typed, has it at a word's start, inside a word, has every
    /// word of it, or is found by something else.
    let rank: Int
    let found: [Range<Int>]

    init?(_ command: PantrixCommand, _ words: [[Character]], _ language: String) {
        self.command = command
        let label = Array(command.label.folded(for: language))
        let whole = Array(words.joined(separator: [" "]))
        guard !words.isEmpty else {
            (rank, found) = (command.alwaysListed ? -1 : 0, [])
            return
        }
        if command.alwaysListed {
            rank = -1
            found = label.place(of: whole).map { [$0] } ?? words.compactMap(label.place(of:)).merged()
            return
        }
        let elsewhere = ([command.group, command.supportingText].compactMap(\.self) + command.keywords)
            .map { Array($0.folded(for: language)) }
        let isHeld = words.allSatisfy { word in
            label.place(of: word) != nil || elsewhere.contains { $0.place(of: word) != nil }
        }
        guard isHeld else { return nil }
        if label.starts(with: whole) {
            rank = 0
        } else if label.wordStart(of: whole) != nil {
            rank = 1
        } else if label.place(of: whole) != nil {
            rank = 2
        } else {
            rank = words.allSatisfy { label.place(of: $0) != nil } ? 3 : 4
        }
        found =
            rank <= 2 ? [label.place(of: whole)].compactMap(\.self) : words.compactMap(label.place(of:)).merged()
    }
}

extension [Character] {
    /// Where a part stands in the text: at the start of a word before anywhere else.
    fileprivate func place(of part: [Character]) -> Range<Int>? {
        guard let start = wordStart(of: part) ?? starts(of: part).first else { return nil }
        return start..<start + part.count
    }

    fileprivate func wordStart(of part: [Character]) -> Int? {
        starts(of: part).first { $0 == 0 || !(self[$0 - 1].isLetter || self[$0 - 1].isNumber) }
    }

    private func starts(of part: [Character]) -> [Int] {
        guard !part.isEmpty, part.count <= count else { return [] }
        return (0...count - part.count).filter { self[$0..<$0 + part.count].elementsEqual(part) }
    }
}

extension [Range<Int>] {
    /// The places in their order, those that touch made one.
    fileprivate func merged() -> [Range<Int>] {
        sorted { $0.lowerBound < $1.lowerBound }.reduce(into: []) { kept, place in
            if let last = kept.last, place.lowerBound <= last.upperBound {
                kept[kept.count - 1] = last.lowerBound..<Swift.max(last.upperBound, place.upperBound)
            } else {
                kept.append(place)
            }
        }
    }
}
