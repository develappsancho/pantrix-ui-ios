import SwiftUI

/// What a `PantrixSupportingPaneScaffold` shows: whether its supporting pane stands beside the main content, whether it
/// is open over the main content where there is no room beside it, and how wide it was dragged.
@Observable
@MainActor
public final class PantrixSupportingPaneState {
    /// Whether the supporting pane stands beside the main content where the room has space for both.
    public private(set) var isShownBeside: Bool
    /// Whether the supporting pane is open where there is no room beside the main content.
    public private(set) var isOpenOver = false
    /// How wide the supporting pane was made by its handle, or nil while it is as wide as the scaffold's style says.
    public var supportingWidth: CGFloat?
    /// Whether the scaffold has room for both, or nil before it has laid out its room.
    private var isBeside: Bool?

    /// - Parameter initiallyShownBeside: Whether the supporting pane stands beside the main content at first, where
    ///   there is room for both.
    public init(initiallyShownBeside: Bool = true) { isShownBeside = initiallyShownBeside }

    /// Whether the supporting pane is in view as the scaffold's room stands: beside the main content, or over it.
    public var isShown: Bool {
        switch isBeside {
        case true?: isShownBeside
        case false?: isOpenOver
        case nil: isShownBeside || isOpenOver
        }
    }

    /// Shows the supporting pane: beside the main content where there is room, over it where there is not. Called
    /// before the scaffold has laid out its room, it shows the pane wherever the room puts it.
    public func show() {
        if isBeside != false { isShownBeside = true }
        if isBeside != true { isOpenOver = true }
    }

    /// Hides the supporting pane, wherever it is.
    public func hide() {
        if isBeside != false { isShownBeside = false }
        if isBeside != true { isOpenOver = false }
    }

    /// The scaffold has laid out its room. A supporting pane that is open over the main content stays in view as the
    /// room grows to have space beside it.
    func laidOut(isBeside: Bool) {
        if self.isBeside != isBeside { self.isBeside = isBeside }
        if isBeside, isOpenOver { (isShownBeside, isOpenOver) = (true, false) }
    }
}
