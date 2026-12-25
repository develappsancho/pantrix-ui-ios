import SwiftUI

/// Moves a `PantrixJsonView`, for a screen that brings the line of a value into view: the value the caret stands in,
/// say, in a text beside the view.
///
/// ```swift
/// @State private var view = PantrixJsonViewState()
///
/// PantrixJsonView(json, selectedPath: path, state: view, onSelect: { path = $0 })
///     .onChange(of: path) { view.scrollToPath(path ?? "") }
/// ```
///
/// One state is one view's.
@Observable
@MainActor
public final class PantrixJsonViewState {
    struct Wanted: Equatable {
        let path: String
        /// One asked for twice is brought into view twice.
        let time: Int
    }

    /// The path of the line that is to be brought into view, until it is.
    var wanted: Wanted?
    @ObservationIgnored private var times = 0

    /// Makes the state of a view that nothing has moved yet.
    public init() {}

    /// Brings the line of a value into view, no further than it has to go: a line above comes to the top, one below to
    /// the foot, and one in view stays where it is. A view as tall as its lines asks the page it stands in.
    ///
    /// A line that is folded away is shown first: the view opens the way to it, as its reader would, or asks its
    /// `expanded` binding to. Nothing happens for a path that leads to nothing.
    ///
    /// - Parameter path: The value's path, as `PantrixJsonView.paths(of:depth:)` writes one: the empty string for the
    ///   text's own value, `/user/tags/0` for the first of `user`'s `tags`.
    public func scrollToPath(_ path: String) {
        times += 1
        wanted = Wanted(path: path, time: times)
    }
}
