import SwiftUI

/// What a `PantrixDiffView` tells a screen, and how the screen moves it: the changes it shows, and the one that is
/// shown to its reader.
///
/// ```swift
/// @State private var compare = PantrixDiffViewState()
///
/// PantrixDiffView(before: saved, after: edited, state: compare)
/// PantrixButton("Next change") { compare.scrollToChange((compare.shownChange ?? -1) + 1) }
/// ```
///
/// One state is one view's.
@Observable
@MainActor
public final class PantrixDiffViewState {
    struct Wanted: Equatable {
        let change: Int
        /// One asked for twice is brought into view twice.
        let time: Int
    }

    /// The changes of what the view shows now, in their order: none before it has compared its texts.
    public internal(set) var changes: [PantrixDiffChange] = []
    /// The place among `changes` of the change shown to the reader, drawn with a bar down its start, or nil for none. A
    /// screen sets it itself to mark a change without moving the view.
    public var shownChange: Int?
    /// The change that is to be brought into view, until it is.
    var wanted: Wanted?
    @ObservationIgnored private var times = 0

    /// Makes the state of a comparison that shows no change yet.
    public init() {}

    /// Shows a change and brings it into view, no further than it has to go: a change taller than the view comes with
    /// its first row at the top.
    ///
    /// One asked for before the view has compared its texts waits for that. Nothing happens for a place `changes` has
    /// not.
    ///
    /// - Parameter index: The change's place among `changes`.
    public func scrollToChange(_ index: Int) {
        times += 1
        wanted = Wanted(change: index, time: times)
    }
}
