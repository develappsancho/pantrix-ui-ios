import PantrixFoundation
import SwiftUI

/// What a key pressed on a row of a tree does.
enum TreeMove: Equatable {
    /// The keys go to a row.
    case go(to: String)
    case open([String])
    case close(String)
}

extension TreeShape {
    /// What a key pressed on a row does, or nil where it does nothing: another key, or an arrow at the end of its way.
    ///
    /// Down and up are the row after and the row before, Home and End the first row and the last. The arrow that points
    /// away from where lines start opens a closed branch, and on an open one goes to its first child; the other closes
    /// an open branch, and on any other row goes to the branch it stands in.
    func move(for key: KeyEquivalent, at row: String, isRightToLeft: Bool) -> TreeMove? {
        guard let index = index(of: row) else { return nil }
        let at = self.row(at: index)
        let node = at.node
        switch key {
        case isRightToLeft ? .leftArrow : .rightArrow:
            guard node.hasChildren else { return nil }
            return open.contains(node.key) ? firstChild(of: node).map { .go(to: $0.key) } : .open([node.key])
        case isRightToLeft ? .rightArrow : .leftArrow:
            if node.hasChildren, open.contains(node.key) { return .close(node.key) }
            return at.parent.map { .go(to: $0.key) }
        case .downArrow: return step(to: index + 1, from: index)
        case .upArrow: return step(to: index - 1, from: index)
        case .home: return step(to: 0, from: index)
        case .end: return step(to: count - 1, from: index)
        default: return nil
        }
    }

    private func step(to next: Int, from index: Int) -> TreeMove? {
        next != index && (0..<count).contains(next) ? .go(to: row(at: next).node.key) : nil
    }

    /// What a letter typed on a row does: `*` opens every closed branch beside the row, and any other goes to the next
    /// row whose label starts with it, after the row and round from the top again.
    func typed(_ letter: Character, at row: String, _ locale: PantrixLocale) -> TreeMove? {
        guard let index = index(of: row) else { return nil }
        if letter == "*" {
            let closed = beside(self.row(at: index)).filter { $0.hasChildren && !open.contains($0.key) }.map(\.key)
            return closed.isEmpty ? nil : .open(closed)
        }
        guard letter.isLetter || letter.isNumber, count > 1 else { return nil }
        let wanted = locale.fold(String(letter))
        for step in 1...min(typedReach, count - 1) {
            let node = self.row(at: (index + step) % count).node
            if let first = node.label.first, locale.fold(String(first)) == wanted { return .go(to: node.key) }
        }
        return nil
    }
}
