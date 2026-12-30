import SwiftUI

/// What stands in a slot that is told something and was given nothing to show: the slot's default.
@usableFromInline
package func emptySlot<Value>(_ value: Value) -> EmptyView { EmptyView() }

/// A slot by itself, for a part that is one type whatever stands in it, or nil where nothing does.
@MainActor
package func slot<Content: View>(_ content: @escaping () -> Content) -> (() -> AnyView)? {
    Content.self == EmptyView.self ? nil : { AnyView(content()) }
}

/// A slot of a value that is made anywhere and drawn later, such as an option or a command, or nil where nothing stands
/// in it.
package func heldSlot<Content: View>(_ content: @escaping @MainActor () -> Content) -> (@MainActor () -> AnyView)? {
    guard Content.self != EmptyView.self else { return nil }
    return { @MainActor in AnyView(content()) }
}

/// What stands in a slot that is told two things and was given nothing to show.
@usableFromInline
package func emptySlot<First, Second>(_ first: First, _ second: Second) -> EmptyView { EmptyView() }

/// What stands in a slot that is told a value of the caller's own type and was given nothing to show.
@usableFromInline
package func noSlot<Value>(_ value: Value) -> AnyView? { nil }

/// The same for a slot that is told two values.
@usableFromInline
package func noSlot<First, Second>(_ first: First, _ second: Second) -> AnyView? { nil }

/// Builds what stands in a slot that is told a value of the caller's own type, such as a table's row: views as
/// `ViewBuilder` takes them, and one type whatever they are, so that the slot can be left out.
@resultBuilder
public enum PantrixSlotBuilder {
    /// Takes the views of a slot.
    ///
    /// - Parameter content: The views.
    public static func buildBlock<each Content: View>(_ content: repeat each Content) -> TupleView<
        (repeat each Content)
    > {
        TupleView((repeat each content))
    }

    /// Takes a slot's one view as it is.
    ///
    /// - Parameter content: The view.
    public static func buildBlock<Content: View>(_ content: Content) -> Content { content }

    /// Takes the views of an `if` that may have none.
    ///
    /// - Parameter content: The views, or nil.
    public static func buildOptional<Content: View>(_ content: Content?) -> Content? { content }

    /// Takes the views of an `if`'s first way.
    ///
    /// - Parameter first: The views.
    public static func buildEither<First: View, Second: View>(first: First) -> _ConditionalContent<First, Second> {
        ViewBuilder.buildEither(first: first)
    }

    /// Takes the views of an `else`.
    ///
    /// - Parameter second: The views.
    public static func buildEither<First: View, Second: View>(second: Second) -> _ConditionalContent<First, Second> {
        ViewBuilder.buildEither(second: second)
    }

    /// Takes the views of a slot as one.
    ///
    /// - Parameter content: The views.
    public static func buildFinalResult(_ content: some View) -> AnyView? { AnyView(content) }
}
