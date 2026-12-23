import PantrixFoundation
import SwiftUI

/// The rows of a list that a keyboard's arrows walk, in the order they stand on the screen.
@Observable
@MainActor
final class RowWalk {
    /// A row, told from another by being itself.
    final class Row {
        var top: CGFloat = 0
        var isEnabled = true
        var press: () -> Void = {}
    }

    /// The row the arrows are on, or nil before the first of them.
    private(set) var current: Row?
    @ObservationIgnored private var rows: [ObjectIdentifier: Row] = [:]

    func add(_ row: Row) { rows[ObjectIdentifier(row)] = row }

    func remove(_ row: Row) {
        rows[ObjectIdentifier(row)] = nil
        if current === row { current = nil }
    }

    /// Goes to the row a key leads to, and tells whether it is one of the keys that walk.
    func walk(_ key: KeyEquivalent) -> Bool {
        let order = rows.values.filter(\.isEnabled).sorted { $0.top < $1.top }
        guard !order.isEmpty else { return false }
        let place = order.firstIndex { $0 === current }
        switch key {
        case .downArrow: current = order[place.map { ($0 + 1) % order.count } ?? 0]
        case .upArrow: current = order[place.map { ($0 + order.count - 1) % order.count } ?? order.count - 1]
        case .home: current = order.first
        case .end: current = order.last
        case .return, .space:
            guard let current, current.isEnabled else { return false }
            current.press()
        default: return false
        }
        return true
    }
}

extension EnvironmentValues {
    /// The walk the rows around stand in, or nil outside a list.
    @Entry var rowWalk: RowWalk?
}

extension View {
    /// Has a keyboard's arrows walk the rows in this view, and its return key press the one they are on.
    func walkedByKeys(_ walk: RowWalk) -> some View { modifier(WalkedByKeys(walk: walk)) }

    /// Makes the view one of the rows around that the arrows walk. It draws its focus ring while they are on it.
    ///
    /// - Parameters:
    ///   - isEnabled: Whether the row can be pressed.
    ///   - shape: The row's outline, which its ring stands inside of.
    ///   - ring: The ring's colour.
    ///   - press: Presses the row.
    func walkedRow(
        isEnabled: Bool,
        shape: PantrixShape,
        ring: Color,
        press: @escaping () -> Void
    ) -> some View {
        modifier(WalkedRow(isEnabled: isEnabled, shape: shape, ring: ring, press: press))
    }
}

private struct WalkedByKeys: ViewModifier {
    let walk: RowWalk
    @FocusState private var holdsTheKeys: Bool

    func body(content: Content) -> some View {
        content
            .environment(\.rowWalk, walk)
            .focusable(interactions: .edit)
            .focused($holdsTheKeys)
            .focusEffectDisabled()
            .onKeyPress(keys: [.upArrow, .downArrow, .home, .end, .return, .space], phases: [.down, .repeat]) { press in
                walk.walk(press.key) ? .handled : .ignored
            }
            .onAppear { holdsTheKeys = true }
    }
}

private struct WalkedRow: ViewModifier {
    let isEnabled: Bool
    let shape: PantrixShape
    let ring: Color
    let press: () -> Void
    @Environment(\.rowWalk) private var walk
    @Environment(\.pantrixTheme) private var theme
    @State private var row = RowWalk.Row()

    func body(content: Content) -> some View {
        row.isEnabled = isEnabled
        row.press = press
        return
            content
            .focusRing(
                walk?.current === row,
                shape: shape,
                color: ring,
                width: theme.platform.focusRingWidth,
                inset: true
            )
            .onGeometryChange(for: CGFloat.self) {
                $0.frame(in: .global).minY
            } action: {
                row.top = $0
            }
            .onAppear { walk?.add(row) }
            .onDisappear { walk?.remove(row) }
            .id(ObjectIdentifier(row))
    }
}

/// A part that scrolls to the row a keyboard's arrows are on.
struct WalkedScroll<Content: View>: View {
    let walk: RowWalk
    @ViewBuilder let content: Content

    var body: some View {
        ScrollViewReader { reader in
            HuggingScroll { content }
                .onChange(of: walk.current.map(ObjectIdentifier.init)) { _, row in
                    if let row { reader.scrollTo(row) }
                }
        }
    }
}
