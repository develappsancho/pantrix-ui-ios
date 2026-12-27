import SwiftUI

/// Which way a fold runs.
public enum PantrixFoldOrientation: CaseIterable, Hashable, Sendable {
    /// From top to bottom: the panes stand side by side.
    case vertical
    /// From side to side: one pane stands above the other.
    case horizontal
}

/// A fold of the screen the window lies over.
public struct PantrixWindowFold: Hashable, Sendable {
    /// The fold itself, in the window, in points.
    public var bounds: CGRect
    /// Which way it runs.
    public var orientation: PantrixFoldOrientation
    /// Whether the screen is held half open.
    public var isHalfOpened: Bool
    /// Whether the fold makes two areas of the window.
    public var isSeparating: Bool
    /// Whether the fold hides what is drawn under it.
    public var isOccluding: Bool
    /// The room the system asks an app to leave around the fold: its bounds, or more.
    public var clearance: CGRect

    /// - Parameters:
    ///   - bounds: The fold itself, in the window.
    ///   - orientation: Which way it runs.
    ///   - isHalfOpened: Whether the screen is held half open.
    ///   - isSeparating: Whether the fold makes two areas of the window.
    ///   - isOccluding: Whether the fold hides what is drawn under it.
    ///   - clearance: The room to leave around it: `bounds` unless given.
    public init(
        bounds: CGRect,
        orientation: PantrixFoldOrientation,
        isHalfOpened: Bool,
        isSeparating: Bool,
        isOccluding: Bool,
        clearance: CGRect? = nil
    ) {
        self.bounds = bounds
        self.orientation = orientation
        self.isHalfOpened = isHalfOpened
        self.isSeparating = isSeparating
        self.isOccluding = isOccluding
        self.clearance = clearance ?? bounds
    }

    public func hash(into hasher: inout Hasher) {
        for number in [bounds.minX, bounds.minY, bounds.width, bounds.height] { hasher.combine(number) }
        hasher.combine(orientation)
    }

    /// The fold as something else sees it, whose corner stands at a point of the window.
    func seen(from origin: CGPoint) -> PantrixWindowFold {
        var moved = self
        moved.bounds = bounds.offsetBy(dx: -origin.x, dy: -origin.y)
        moved.clearance = clearance.offsetBy(dx: -origin.x, dy: -origin.y)
        return moved
    }
}

/// How the screen is folded: its folds, or none.
public struct PantrixWindowPosture: Hashable, Sendable {
    /// The folds the window lies over.
    public var folds: [PantrixWindowFold]

    /// - Parameter folds: The folds the window lies over.
    public init(folds: [PantrixWindowFold] = []) { self.folds = folds }

    /// No fold.
    public static let flat = PantrixWindowPosture()

    /// Whether the screen is held half open like a book.
    public var isBook: Bool { folds.contains { $0.isHalfOpened && $0.orientation == .vertical } }

    /// Whether the screen stands half open on a table.
    public var isTabletop: Bool { folds.contains { $0.isHalfOpened && $0.orientation == .horizontal } }

    /// The fold that makes two areas of the window, or nil.
    public var separatingFold: PantrixWindowFold? { folds.first(where: \.isSeparating) }
}

/// The column the system keeps along one side of the window for its bars, on the outer screen of a folding iPhone.
public struct PantrixWindowVerticalBar: Hashable, Sendable {
    /// The column, in the window, in points.
    public var bounds: CGRect
    /// Where an app's own bars stand in it: under the status bar and above the home indicator.
    public var barBounds: CGRect

    /// - Parameters:
    ///   - bounds: The column, in the window.
    ///   - barBounds: Where an app's own bars stand in it.
    public init(bounds: CGRect, barBounds: CGRect) {
        self.bounds = bounds
        self.barBounds = barBounds
    }

    public func hash(into hasher: inout Hasher) {
        for number in [bounds.minX, bounds.minY, bounds.width, bounds.height] { hasher.combine(number) }
    }
}

/// Gives its content the folds that run through it, measured from its own corner.
public struct PantrixFoldsReader<Content: View>: View {
    @Environment(\.pantrixWindow) private var window
    @State private var frame: CGRect?
    private let content: ([PantrixWindowFold]) -> Content

    /// - Parameter content: Draws by the folds that run through it: none until its place is known.
    public init(@ViewBuilder content: @escaping (_ folds: [PantrixWindowFold]) -> Content) { self.content = content }

    public var body: some View {
        content(folds).modifier(FrameReader { frame = $0 })
    }

    private var folds: [PantrixWindowFold] {
        guard let frame else { return [] }
        let room = CGRect(origin: .zero, size: frame.size)
        return window.posture.folds.map { $0.seen(from: frame.origin) }.filter { $0.bounds.crosses(room) }
    }
}

/// Gives its content the column the system keeps for its bars, measured from its own corner, where it reaches into it.
public struct PantrixVerticalBarReader<Content: View>: View {
    @Environment(\.pantrixWindow) private var window
    @State private var frame: CGRect?
    private let content: (PantrixWindowVerticalBar?) -> Content

    /// - Parameter content: Draws by the column: nil where the system keeps none, or where it is beside the content.
    public init(@ViewBuilder content: @escaping (_ verticalBar: PantrixWindowVerticalBar?) -> Content) {
        self.content = content
    }

    public var body: some View {
        content(verticalBar).modifier(FrameReader { frame = $0 })
    }

    private var verticalBar: PantrixWindowVerticalBar? {
        guard let bar = window.verticalBar, let frame else { return nil }
        let (dx, dy) = (-frame.minX, -frame.minY)
        let bounds = bar.bounds.offsetBy(dx: dx, dy: dy)
        // The whole column across, and a part of it down: a content beside it has no bar of its own.
        guard bounds.minX >= -0.5, bounds.maxX <= frame.width + 0.5, bounds.minY < frame.height, bounds.maxY > 0 else {
            return nil
        }
        return PantrixWindowVerticalBar(bounds: bounds, barBounds: bar.barBounds.offsetBy(dx: dx, dy: dy))
    }
}

/// Tells where a view stands in its window, or in the frame that stands in for one.
struct FrameReader: ViewModifier {
    /// The name a `PantrixWindowFrame` gives its own space.
    nonisolated static let space = "PantrixWindowFrame"

    let tell: (CGRect) -> Void
    @Environment(\.isInPantrixWindowFrame) private var isFramed
    @Environment(\.framePlace) private var frame
    /// Where the view is drawn in the window the app is in, while the frame's own space does not reach it.
    @State private var drawn: CGRect?

    private enum Reading: Equatable {
        case own(CGRect)
        case drawn(CGRect)
    }

    init(_ tell: @escaping (CGRect) -> Void) { self.tell = tell }

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: Reading.self) { [isFramed] place in
                guard isFramed else { return .own(place.frame(in: .global)) }
                // A page of a `NavigationStack` is drawn by a screen of its own, and a name stops at its edge.
                return place.bounds(of: .named(FrameReader.space)) == nil
                    ? .drawn(place.frame(in: .global)) : .own(place.frame(in: .named(FrameReader.space)))
            } action: {
                switch $0 {
                case .own(let place):
                    drawn = nil
                    tell(place)
                case .drawn(let place): drawn = place
                }
            }
            .onChange(of: drawn.flatMap { frame?.own($0) }) { if let place = $1 { tell(place) } }
    }
}

extension CGRect {
    /// Whether two rectangles share some room. A fold has no width of its own, and crosses what it runs through.
    func crosses(_ room: CGRect) -> Bool {
        minX < room.maxX && maxX > room.minX && minY < room.maxY && maxY > room.minY
    }
}

extension View {
    /// Keeps the view out from under a fold that hides what is drawn there: it stands on the larger side of the fold.
    public func keepClearOfFolds() -> some View { modifier(KeepClearOfFolds()) }
}

private struct KeepClearOfFolds: ViewModifier {
    @Environment(\.pantrixWindow) private var window
    @Environment(\.layoutDirection) private var direction
    @State private var frame: CGRect?

    func body(content: Content) -> some View {
        let kept = frame.map { KeptClear(of: window.posture.folds, in: $0, direction: direction) } ?? KeptClear()
        let isRightToLeft = direction == .rightToLeft
        content
            .padding(.top, kept.top)
            .padding(.bottom, kept.bottom)
            .padding(.leading, isRightToLeft ? kept.right : kept.left)
            .padding(.trailing, isRightToLeft ? kept.left : kept.right)
            .modifier(FrameReader { frame = $0 })
    }
}

/// How much of each side is left empty so that nothing stands under a fold.
struct KeptClear: Hashable {
    var left: CGFloat = 0
    var top: CGFloat = 0
    var right: CGFloat = 0
    var bottom: CGFloat = 0

    init() {}

    /// The larger side of each fold is kept; of two that are the same, the one a line of text starts at, and the upper
    /// one.
    init(of folds: [PantrixWindowFold], in frame: CGRect, direction: LayoutDirection) {
        for fold in folds where fold.isOccluding {
            let strip = fold.clearance.offsetBy(dx: -frame.minX, dy: -frame.minY)
            guard strip.crosses(CGRect(origin: .zero, size: frame.size)) else { continue }
            if fold.orientation == .vertical {
                let after = frame.width - strip.maxX
                let keepsLeft = strip.minX == after ? direction == .leftToRight : strip.minX > after
                if keepsLeft { right = max(right, frame.width - strip.minX) } else { left = max(left, strip.maxX) }
            } else if strip.minY >= frame.height - strip.maxY {
                bottom = max(bottom, frame.height - strip.minY)
            } else {
                top = max(top, strip.maxY)
            }
        }
    }
}
