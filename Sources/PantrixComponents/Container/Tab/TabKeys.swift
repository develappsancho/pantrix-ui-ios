import SwiftUI

/// What a key does to a row of tabs, over the arrows that go from one to the next.
enum TabMove: Equatable {
    case select(Int)
    case close(Int)
    /// The key is the row's, and there is nothing to be done.
    case stay
}

/// What a key pressed on a tab does, or nil for a key that is none of the tabs': Home and End go to the first and the
/// last tab that can be selected, and Delete closes a tab that can be closed.
///
/// Both of a keyboard's Delete keys do: the one an iPad's has writes a backspace.
///
/// - Parameters:
///   - key: The key.
///   - index: The tab it is pressed on.
///   - tabs: The tabs.
@MainActor
func tabMove(_ key: KeyEquivalent, on index: Int, of tabs: [PantrixTabItem]) -> TabMove? {
    let target: Int?
    switch key {
    case .home: target = tabs.firstIndex(where: \.enabled)
    case .end: target = tabs.lastIndex(where: \.enabled)
    case .delete, .deleteForward: return tabs[index].onClose == nil ? nil : .close(index)
    default: return nil
    }
    guard let target else { return nil }
    return target == index ? .stay : .select(target)
}

extension View {
    /// Has Home, End and Delete heard by the tab that has the focus. Once a key has closed one, the focus goes to the
    /// tab that is selected then.
    ///
    /// - Parameters:
    ///   - focused: The tab that has the focus.
    ///   - tabs: The tabs.
    ///   - selected: The selected tab's place.
    ///   - select: Selects a tab.
    func tabKeys(
        on focused: FocusState<Int?>.Binding,
        of tabs: [PantrixTabItem],
        selected: Int,
        select: @escaping (Int) -> Void
    ) -> some View {
        modifier(TabKeys(focused: focused, tabs: tabs, selected: selected, select: select))
    }
}

private struct TabKeys: ViewModifier {
    let focused: FocusState<Int?>.Binding
    let tabs: [PantrixTabItem]
    let selected: Int
    let select: (Int) -> Void
    /// How many tabs there were as a key closed one.
    @State private var closedFrom: Int?

    func body(content: Content) -> some View {
        content
            .onKeyPress(keys: [.home, .end, .delete, .deleteForward], phases: .down) { press in
                guard let index = focused.wrappedValue, tabs.indices.contains(index),
                    let move = tabMove(press.key, on: index, of: tabs)
                else { return .ignored }
                switch move {
                case .select(let target):
                    focused.wrappedValue = target
                    select(target)
                case .close:
                    closedFrom = tabs.count
                    tabs[index].onClose?()
                case .stay: break
                }
                return .handled
            }
            .onChange(of: tabs.count) { _, count in
                // An app that asks before it closes the tab may take its time.
                if let closedFrom, count < closedFrom, tabs.indices.contains(selected) {
                    focused.wrappedValue = selected
                }
                closedFrom = nil
            }
    }
}
