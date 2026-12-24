import SwiftUI

/// Moves a `PantrixLazyTreeView`, for a screen that brings a row into view: the row a reader chose in a document's
/// text, or one a search found.
///
/// ```swift
/// @State private var tree = PantrixTreeViewState()
///
/// PantrixLazyTreeView(nodes: document, expanded: $open, state: tree)
///     .onChange(of: chosen) { tree.scrollToKey(chosen) }
/// ```
///
/// One state is one tree's.
@Observable
@MainActor
public final class PantrixTreeViewState {
    struct Wanted: Equatable {
        let key: String
        /// One asked for twice is brought into view twice.
        let time: Int
    }

    /// The row that is to be brought into view, until it is.
    var wanted: Wanted?
    @ObservationIgnored private var times = 0

    /// Makes the state of a tree that nothing has moved yet.
    public init() {}

    /// Brings a row into view, no further than it has to go: a row above comes to the top, one below to the foot.
    ///
    /// Nothing happens for a row in view already. One in a closed branch is brought into view once the tree shows it.
    ///
    /// - Parameter key: The key of the row's node.
    public func scrollToKey(_ key: String) {
        times += 1
        wanted = Wanted(key: key, time: times)
    }
}
