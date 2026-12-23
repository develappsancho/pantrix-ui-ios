import Foundation

/// What the components say or announce themselves, in one language.
///
/// An app's own pack, or a word of its own in one of these, is a copy that sets what it has words for:
///
/// ```swift
/// let german = PantrixStrings.english.copy { $0.close = "Schließen" }
/// ```
///
/// It goes on compiling when a new component brings a new word: that one is said in the language the copy was made of
/// until the pack has it, which is heard and can be mended.
@dynamicMemberLookup
public struct PantrixStrings: Hashable, Sendable {
    /// The words, held once and shared: a theme is copied often, and they are hundreds.
    private final class Pack: Sendable {
        let words: Words
        init(_ words: Words) { self.words = words }
    }

    private let pack: Pack

    private init(_ words: Words) {
        words.checkTheTemplates()
        pack = Pack(words)
    }

    /// The words, a field for each.
    public var words: Words { pack.words }

    /// A word or a template by its field: `strings.close`.
    ///
    /// Four words share their names with a function of the pack, and are read by `words`: `strings.words.copy`,
    /// `month`, `selectRow` and `rowDetails`.
    ///
    /// - Parameter word: The field.
    public subscript<Value>(dynamicMember word: KeyPath<Words, Value>) -> Value { pack.words[keyPath: word] }

    /// English: what each word starts as. A pack of another language is a copy of it.
    public static let english = PantrixStrings(Words())

    /// Pantrix's pack for a language, and English for one it has none for.
    ///
    /// - Parameter locale: The language.
    public static func forLocale(_ locale: PantrixLocale) -> PantrixStrings {
        switch locale.language {
        case "tr": turkish
        case "ar": arabic
        default: english
        }
    }

    /// A pack with some of its words changed.
    ///
    /// - Parameter change: Sets the words that are others.
    public func copy(_ change: (inout Words) -> Void) -> PantrixStrings {
        var words = pack.words
        change(&words)
        return PantrixStrings(words)
    }

    public static func == (lhs: PantrixStrings, rhs: PantrixStrings) -> Bool {
        lhs.pack === rhs.pack || lhs.pack.words == rhs.pack.words
    }

    public func hash(into hasher: inout Hasher) { hasher.combine(pack.words) }
}

extension PantrixStrings.Words {
    /// Stops a pack that could not write what it is asked for: found where it is made, and not where it is first read.
    fileprivate func checkTheTemplates() {
        precondition(digits.count == 10, "Numbers are written with ten digits, nought to nine: \(digits)")
        precondition(
            !decimalSeparator.isEmpty && decimalSeparator != groupSeparator,
            "A fraction is told from the whole by a mark of its own, and from a group of three"
        )
        precondition(monthNames.count == 12 && longMonthNames.count == 12, "A year has twelve months, January first")
        precondition(weekdayNames.count == 7 && shortWeekdayNames.count == 7, "A week has seven days, Monday first")
        let needed: [(template: String, places: [String])] = [
            (percentTemplate, ["number"]), (thousandsTemplate, ["number"]), (millionsTemplate, ["number"]),
            (billionsTemplate, ["number"]), (trillionsTemplate, ["number"]), (twelveHourTemplate, ["time", "period"]),
            (dateFormatTemplate, ["pattern"]), (dateBetweenTemplate, ["start", "end"]), (dateFromTemplate, ["start"]),
            (dateUntilTemplate, ["end"]), (timeFormatTemplate, ["pattern"]), (timeBetweenTemplate, ["start", "end"]),
            (timeFromTemplate, ["start"]), (timeUntilTemplate, ["end"]), (namedTemplate, ["label", "value"]),
            (valueRangeTemplate, ["first", "last"])
        ]
        for (template, places) in needed {
            for place in places {
                precondition(template.contains("{\(place)}"), "A template says where {\(place)} goes: \(template)")
            }
        }
    }
}

extension PantrixStrings {
    /// A template with its places filled in, in the order they are given.
    private func filled(_ template: String, _ values: KeyValuePairs<String, String>) -> String {
        values.reduce(template) { $0.replacing("{\($1.key)}", with: $1.value) }
    }

    /// A whole number in this language's digits, in one run.
    ///
    /// - Parameter value: The number.
    public func number(_ value: Int) -> String {
        let written = String(value)
        guard self.digits != Self.westernDigits else { return written }
        let own = Array(self.digits)
        return String(written.map { sign in sign.wholeNumberValue.map { own[$0] } ?? sign })
    }

    static let westernDigits = "0123456789"

    /// What a text field's counter is announced as.
    ///
    /// - Parameters:
    ///   - count: How many characters are entered.
    ///   - max: How many there may be.
    public func characterCount(_ count: Int, max: Int) -> String {
        filled(self.characterCountTemplate, ["count": number(count), "max": number(max)])
    }

    /// What the button that takes an item out is called.
    ///
    /// - Parameter label: The item's name.
    public func remove(_ label: String) -> String { filled(self.removeTemplate, ["label": label]) }

    /// Where a carousel is.
    ///
    /// - Parameters:
    ///   - position: The slide's place, counted from one.
    ///   - count: How many slides there are.
    public func slidePosition(_ position: Int, count: Int) -> String {
        filled(self.slidePositionTemplate, ["position": number(position), "count": number(count)])
    }

    /// How many things a folded part holds.
    ///
    /// - Parameter count: How many.
    public func itemCount(_ count: Int) -> String { filled(self.itemCountTemplate, ["count": number(count)]) }

    /// How many findings the diagnostics have.
    ///
    /// - Parameter count: How many.
    public func findingCount(_ count: Int) -> String { filled(self.findingCountTemplate, ["count": number(count)]) }

    /// How far a text is past its limit.
    ///
    /// - Parameter count: How many characters are past it.
    public func overLimit(_ count: Int) -> String { filled(self.overLimitTemplate, ["count": number(count)]) }

    /// Which match of a search is selected.
    ///
    /// - Parameters:
    ///   - position: The match's place, counted from one.
    ///   - count: How many matches there are.
    public func matchPosition(_ position: Int, count: Int) -> String {
        filled(self.matchPositionTemplate, ["position": number(position), "count": number(count)])
    }

    /// Where an item stands among those beside it.
    ///
    /// - Parameters:
    ///   - position: The item's place, counted from one.
    ///   - count: How many there are.
    public func itemPosition(_ position: Int, count: Int) -> String {
        filled(self.itemPositionTemplate, ["position": number(position), "count": number(count)])
    }

    /// How many matches a search found.
    ///
    /// - Parameter count: How many.
    public func matchCount(_ count: Int) -> String { filled(self.matchCountTemplate, ["count": number(count)]) }

    /// What a screen reader says of a code editor that a keyboard writes in.
    ///
    /// - Parameter label: The editor's name.
    public func codeEditorKeys(_ label: String) -> String { filled(self.codeEditorKeysTemplate, ["label": label]) }

    /// What a JSON view says over a text that is not JSON.
    ///
    /// - Parameters:
    ///   - line: The line it stopped reading at.
    ///   - column: The place in that line.
    public func jsonUnreadable(line: Int, column: Int) -> String {
        filled(self.jsonUnreadableTemplate, ["line": number(line), "column": number(column)])
    }

    /// How deep a part of a tree is.
    ///
    /// - Parameter level: How deep, the outermost 1.
    public func level(_ level: Int) -> String { filled(self.levelTemplate, ["level": number(level)]) }

    /// What a page's button is called.
    ///
    /// - Parameter page: The page's number.
    public func page(_ page: Int) -> String { filled(self.pageTemplate, ["page": number(page)]) }

    /// Which page of how many is shown.
    ///
    /// - Parameters:
    ///   - page: The page's number.
    ///   - count: How many pages there are.
    public func pageOf(_ page: Int, count: Int) -> String {
        filled(self.pageOfTemplate, ["page": number(page), "count": number(count)])
    }

    /// Which place a column has among those a table is in the order of.
    ///
    /// - Parameter position: The place, counted from one.
    public func sortOrder(_ position: Int) -> String {
        filled(self.sortOrderTemplate, ["position": number(position)])
    }

    /// What the box that chooses a row of a table is called.
    ///
    /// - Parameter label: The row's name, or nil where it has none.
    public func selectRow(_ label: String?) -> String {
        label.map { filled(self.selectRowTemplate, ["label": $0]) } ?? words.selectRow
    }

    /// What the button that opens what a row of a table has under it is called.
    ///
    /// - Parameter label: The row's name, or nil where it has none.
    public func rowDetails(_ label: String?) -> String {
        label.map { filled(self.rowDetailsTemplate, ["label": $0]) } ?? words.rowDetails
    }

    /// Which rows of how many a page of a table shows.
    ///
    /// - Parameters:
    ///   - first: The first row's number.
    ///   - last: The last row's number.
    ///   - count: How many rows there are in all.
    public func rowRange(_ first: Int, _ last: Int, count: Int) -> String {
        filled(self.rowRangeTemplate, ["first": number(first), "last": number(last), "count": number(count)])
    }

    /// How many rows of a table are chosen.
    ///
    /// - Parameter count: How many.
    public func selectedCount(_ count: Int) -> String { filled(self.selectedCountTemplate, ["count": number(count)]) }

    /// What the handle that makes a table's column wider is called.
    ///
    /// - Parameter label: The column's name.
    public func columnWidth(_ label: String) -> String { filled(self.columnWidthTemplate, ["label": label]) }

    /// What a flow into a node of a sankey is called.
    ///
    /// - Parameter label: The node it comes from.
    public func flowFrom(_ label: String) -> String { filled(self.flowFromTemplate, ["label": label]) }

    /// What a flow out of a node of a sankey is called.
    ///
    /// - Parameter label: The node it goes to.
    public func flowTo(_ label: String) -> String { filled(self.flowToTemplate, ["label": label]) }

    /// What a stage of a funnel is as a share of the first.
    ///
    /// - Parameter share: The share, written.
    public func shareOfFirst(_ share: String) -> String { filled(self.shareOfFirstTemplate, ["label": share]) }

    /// What a stage of a funnel is as a share of the one before it.
    ///
    /// - Parameter share: The share, written.
    public func shareOfPrevious(_ share: String) -> String { filled(self.shareOfPreviousTemplate, ["label": share]) }

    /// How many rows a list has no room for.
    ///
    /// - Parameter count: How many.
    public func more(_ count: Int) -> String { filled(self.moreTemplate, ["count": number(count)]) }

    /// What a date field says of a date that is not written whole.
    ///
    /// - Parameter pattern: The field's pattern.
    public func dateFormat(_ pattern: String) -> String { filled(self.dateFormatTemplate, ["pattern": pattern]) }

    /// What a date field says of a day that is outside a stretch.
    ///
    /// - Parameters:
    ///   - start: The first day it takes, written.
    ///   - end: The last day it takes, written.
    public func dateBetween(_ start: String, _ end: String) -> String {
        filled(self.dateBetweenTemplate, ["start": start, "end": end])
    }

    /// What a date field says of a day before its first.
    ///
    /// - Parameter start: The first day it takes, written.
    public func dateFrom(_ start: String) -> String { filled(self.dateFromTemplate, ["start": start]) }

    /// What a date field says of a day after its last.
    ///
    /// - Parameter end: The last day it takes, written.
    public func dateUntil(_ end: String) -> String { filled(self.dateUntilTemplate, ["end": end]) }

    /// What a time field says of a time that is not written whole.
    ///
    /// - Parameter pattern: The field's pattern.
    public func timeFormat(_ pattern: String) -> String { filled(self.timeFormatTemplate, ["pattern": pattern]) }

    /// What a time field says of a time that is outside a stretch.
    ///
    /// - Parameters:
    ///   - start: The first time it takes, written.
    ///   - end: The last time it takes, written.
    public func timeBetween(_ start: String, _ end: String) -> String {
        filled(self.timeBetweenTemplate, ["start": start, "end": end])
    }

    /// What a time field says of a time before its first.
    ///
    /// - Parameter start: The first time it takes, written.
    public func timeFrom(_ start: String) -> String { filled(self.timeFromTemplate, ["start": start]) }

    /// What a time field says of a time after its last.
    ///
    /// - Parameter end: The last time it takes, written.
    public func timeUntil(_ end: String) -> String { filled(self.timeUntilTemplate, ["end": end]) }

    /// How many files a drop zone took.
    ///
    /// - Parameter count: How many.
    public func filesAdded(_ count: Int) -> String { filled(self.filesAddedTemplate, ["count": number(count)]) }

    /// How many files a drop zone did not take.
    ///
    /// - Parameter count: How many.
    public func filesRejected(_ count: Int) -> String { filled(self.filesRejectedTemplate, ["count": number(count)]) }

    /// What a line that a comparison's second text took out is called.
    ///
    /// - Parameter line: Its number in the first text.
    public func diffRemoved(_ line: Int) -> String { filled(self.diffRemovedTemplate, ["line": number(line)]) }

    /// What a line that a comparison's second text put in is called.
    ///
    /// - Parameter line: Its number in the second text.
    public func diffAdded(_ line: Int) -> String { filled(self.diffAddedTemplate, ["line": number(line)]) }

    /// What a comparison's row of folded unchanged lines says.
    ///
    /// - Parameter count: How many lines it holds.
    public func diffUnchangedLines(_ count: Int) -> String {
        filled(self.diffUnchangedLinesTemplate, ["count": number(count)])
    }

    /// How many lines a comparison's changes put in and took out.
    ///
    /// - Parameters:
    ///   - added: How many were put in.
    ///   - removed: How many were taken out.
    public func diffSummary(added: Int, removed: Int) -> String {
        filled(self.diffSummaryTemplate, ["added": number(added), "removed": number(removed)])
    }

    /// A stretch from one thing to another.
    ///
    /// - Parameters:
    ///   - first: What it starts at.
    ///   - last: What it ends at.
    public func range(_ first: String, _ last: String) -> String {
        filled(self.rangeTemplate, ["first": first, "last": last])
    }

    /// The two ends of what goes from one value to another, as they are written: `200 – 300`.
    ///
    /// - Parameters:
    ///   - first: What it starts at.
    ///   - last: What it ends at.
    public func valueRange(_ first: String, _ last: String) -> String {
        filled(self.valueRangeTemplate, ["first": first, "last": last])
    }

    /// What something called by a name comes to, or is: `Mar: 237`.
    ///
    /// - Parameters:
    ///   - label: The name.
    ///   - value: What it comes to, as it is written.
    public func named(_ label: String, _ value: String) -> String {
        filled(self.namedTemplate, ["label": label, "value": value])
    }

    /// The names of a list in a sentence: `a and b`, `a, b, and c`.
    ///
    /// - Parameters:
    ///   - items: The names.
    ///   - conjunction: Whether all of them are meant, or one.
    public func list(_ items: [String], conjunction: PantrixListConjunction = .and) -> String {
        let isChoice = conjunction == .or
        switch items.count {
        case 0: return ""
        case 1: return items[0]
        case 2:
            let template = isChoice ? self.listOrPairTemplate : self.listPairTemplate
            return filled(template, ["first": items[0], "second": items[1]])
        default:
            let template = isChoice ? self.listOrEndTemplate : self.listEndTemplate
            let rest = items.dropLast().joined(separator: self.listSeparator)
            return filled(template, ["rest": rest, "last": items[items.count - 1]])
        }
    }

    /// The names of a list in a sentence, with the ones it does not say counted as its last: `a, b, and 3 more`.
    ///
    /// - Parameters:
    ///   - items: The names that are said.
    ///   - more: How many are not.
    ///   - conjunction: Whether all of them are meant, or one.
    public func listWithMore(
        _ items: [String],
        more: Int,
        conjunction: PantrixListConjunction = .and
    ) -> String {
        guard more > 0 else { return list(items, conjunction: conjunction) }
        return list(items + [filled(self.othersTemplate, ["count": number(more)])], conjunction: conjunction)
    }
}
