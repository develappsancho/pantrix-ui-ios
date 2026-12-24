import Foundation

/// Which of a line's two sides a row shows.
enum DiffSide: String {
    /// Both: side by side, or an unchanged line shown once.
    case both = ""
    case before = "_before"
    case after = "_after"
}

/// One row of a comparison.
struct DiffRow: Identifiable, Equatable {
    enum Kind: Equatable {
        /// A line of the comparison, or one side of it, and the place of the change it belongs to.
        case line(DiffSide, change: Int?)
        /// Unchanged lines folded into one row, which a press opens: how many it holds.
        case fold(Int)
    }

    /// The place among the comparison's lines of the line, or of the first one it folds.
    let at: Int
    let kind: Kind

    /// What names the row in its tag.
    var name: String { if case .line(let side, _) = kind { "\(at)\(side.rawValue)" } else { "\(at)" } }

    var id: String { if case .fold = kind { "fold\(at)" } else { name } }

    var change: Int? { if case .line(_, let change) = kind { change } else { nil } }
}

extension [PantrixDiffLine] {
    /// The rows a view shows of these lines: the unchanged ones that stand further than `context` from every change and
    /// every marked line folded into one row each run, unless the run was opened; and in one column each change's lines
    /// of the text before first and then its lines of the text after.
    func rows(context: Int?, opened: Set<Int>, isUnified: Bool) -> [DiffRow] {
        var rows: [DiffRow] = []
        rows.reserveCapacity(count)
        var (at, change) = (0, 0)
        while at < count {
            let start = at
            let isUnchanged = self[at].kind == .unchanged
            while at < count, (self[at].kind == .unchanged) == isUnchanged { at += 1 }
            if isUnchanged {
                // A marked line stands with the lines around it, as a change does.
                var from = start
                for marked in (start..<at) where self[marked].isMarked {
                    fold(from..<marked, context, opened, &rows)
                    rows.append(DiffRow(at: marked, kind: .line(.both, change: nil)))
                    from = marked + 1
                }
                fold(from..<at, context, opened, &rows)
                continue
            }
            if isUnified {
                for line in start..<at where self[line].before != nil {
                    rows.append(DiffRow(at: line, kind: .line(.before, change: change)))
                }
                for line in start..<at where self[line].after != nil {
                    rows.append(DiffRow(at: line, kind: .line(.after, change: change)))
                }
            } else {
                rows += (start..<at).map { DiffRow(at: $0, kind: .line(.both, change: change)) }
            }
            change += 1
        }
        return rows
    }

    /// The rows of a run of unchanged lines, none of them marked: those near what stands before and after it, and the
    /// rest folded. A run that would fold no more than one line is shown: a row that says so takes the line's room.
    private func fold(_ run: Range<Int>, _ context: Int?, _ opened: Set<Int>, _ rows: inout [DiffRow]) {
        func shown(_ lines: Range<Int>) { rows += lines.map { DiffRow(at: $0, kind: .line(.both, change: nil)) } }
        guard let context = context.map({ Swift.max(0, $0) }) else { return shown(run) }
        let head = run.lowerBound == 0 ? 0 : context
        let tail = run.upperBound == count ? 0 : context
        let folded = run.count - head - tail
        guard folded > 1, !opened.contains(run.lowerBound + head) else { return shown(run) }
        shown(run.lowerBound..<(run.lowerBound + head))
        rows.append(DiffRow(at: run.lowerBound + head, kind: .fold(folded)))
        shown((run.upperBound - tail)..<run.upperBound)
    }
}

/// A comparison as a view draws it: its lines, the tokens a highlighter gave each side of each, and its changes.
struct DiffContent {
    let lines: [PantrixDiffLine]
    let before: [[PantrixCodeToken]]
    let after: [[PantrixCodeToken]]
    let changes: [PantrixDiffChange]
    /// The widest number either text gives a line: what the room of the numbers is measured by.
    let lastNumber: Int

    init(_ lines: [PantrixDiffLine], _ highlighter: AnyHighlighter?) {
        self.lines = lines
        before = Self.read(lines.map(\.before), highlighter)
        after = Self.read(lines.map(\.after), highlighter)
        changes = lines.changes
        lastNumber = lines.reduce(0) { max($0, $1.beforeNumber ?? 0, $1.afterNumber ?? 0) }
    }

    /// The tokens of one side of the lines, read one after another as a text's lines are.
    private static func read(_ lines: [String?], _ highlighter: AnyHighlighter?) -> [[PantrixCodeToken]] {
        guard let highlighter else { return Array(repeating: [], count: lines.count) }
        var state = highlighter.initialState
        return lines.map { line in
            guard let line, !Task.isCancelled else { return [] }
            let read = highlighter.highlight(line, from: state)
            state = read.state
            return read.tokens
        }
    }
}
