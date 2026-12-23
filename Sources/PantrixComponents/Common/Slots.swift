import SwiftUI

/// What stands in a slot that is told something and was given nothing to show: the slot's default.
@usableFromInline
func emptySlot<Value>(_ value: Value) -> EmptyView { EmptyView() }

/// A slot by itself, for a part that is one type whatever stands in it, or nil where nothing does.
@MainActor
func slot<Content: View>(_ content: @escaping () -> Content) -> (() -> AnyView)? {
    Content.self == EmptyView.self ? nil : { AnyView(content()) }
}

/// A slot of a value that is made anywhere and drawn later, such as an option or a command, or nil where nothing stands
/// in it.
func heldSlot<Content: View>(_ content: @escaping @MainActor () -> Content) -> (@MainActor () -> AnyView)? {
    guard Content.self != EmptyView.self else { return nil }
    return { @MainActor in AnyView(content()) }
}

/// What stands in a slot that is told two things and was given nothing to show.
@usableFromInline
func emptySlot<First, Second>(_ first: First, _ second: Second) -> EmptyView { EmptyView() }
