import SwiftUI

/// How wide a window is, in the steps a layout changes at.
public enum PantrixWindowWidthClass: CaseIterable, Comparable, Hashable, Sendable {
    /// Under 600 points: a phone held upright, an iPad's narrow split.
    case compact
    /// From 600 points: a large phone on its side, an iPad's half.
    case medium
    /// From 840 points: an iPad, the inner screen of a folding iPhone.
    case expanded
    /// From 1200 points: a large iPad on its side.
    case large
    /// From 1600 points: an external display.
    case extraLarge
}

/// How tall a window is, in the steps a layout changes at.
public enum PantrixWindowHeightClass: CaseIterable, Comparable, Hashable, Sendable {
    /// Under 480 points: a phone on its side.
    case compact
    /// From 480 points.
    case medium
    /// From 900 points.
    case expanded
}

/// The widths and the heights a window's classes start at.
public struct PantrixBreakpoints: Hashable, Sendable {
    /// The width `medium` starts at.
    public let medium: CGFloat
    /// The width `expanded` starts at.
    public let expanded: CGFloat
    /// The width `large` starts at.
    public let large: CGFloat
    /// The width `extraLarge` starts at.
    public let extraLarge: CGFloat
    /// The height `medium` starts at.
    public let heightMedium: CGFloat
    /// The height `expanded` starts at.
    public let heightExpanded: CGFloat

    /// - Parameters:
    ///   - medium: The width `medium` starts at.
    ///   - expanded: The width `expanded` starts at.
    ///   - large: The width `large` starts at.
    ///   - extraLarge: The width `extraLarge` starts at.
    ///   - heightMedium: The height `medium` starts at.
    ///   - heightExpanded: The height `expanded` starts at.
    public init(
        medium: CGFloat = 600,
        expanded: CGFloat = 840,
        large: CGFloat = 1200,
        extraLarge: CGFloat = 1600,
        heightMedium: CGFloat = 480,
        heightExpanded: CGFloat = 900
    ) {
        precondition(medium < expanded && expanded < large && large < extraLarge, "The widths must rise")
        precondition(heightMedium < heightExpanded, "The heights must rise")
        self.medium = medium
        self.expanded = expanded
        self.large = large
        self.extraLarge = extraLarge
        self.heightMedium = heightMedium
        self.heightExpanded = heightExpanded
    }

    /// Pantrix's own.
    public static let standard = PantrixBreakpoints()

    /// The class of a width. One that is not known yet is `compact`.
    ///
    /// - Parameter width: The width.
    public func widthClass(of width: CGFloat) -> PantrixWindowWidthClass {
        switch width {
        case extraLarge...: .extraLarge
        case large...: .large
        case expanded...: .expanded
        case medium...: .medium
        default: .compact
        }
    }

    /// The class of a height. One that is not known yet is `compact`.
    ///
    /// - Parameter height: The height.
    public func heightClass(of height: CGFloat) -> PantrixWindowHeightClass {
        switch height {
        case heightExpanded...: .expanded
        case heightMedium...: .medium
        default: .compact
        }
    }
}

/// The window an app is drawn in: its size, how its screen is folded, and the bar the system keeps along its side.
///
/// A layout asks it and never the device: an iPad's window can be as narrow as a phone's, and a folding iPhone's screen
/// changes while the app runs.
///
/// ```swift
/// @Environment(\.pantrixWindow) private var window
///
/// let columns = window.byWidth(compact: 1, medium: 2, expanded: 3)
/// ```
public struct PantrixWindow: Hashable, Sendable {
    /// The size in points. Nothing each way until it is known, which it is once the window is on a screen.
    public var size: CGSize
    /// How the screen is folded.
    public var posture: PantrixWindowPosture
    /// The widths and the heights the classes start at.
    public var breakpoints: PantrixBreakpoints
    /// The column the system keeps along one side for its bars, on the outer screen of a folding iPhone, or nil where
    /// it keeps none.
    public var verticalBar: PantrixWindowVerticalBar?

    /// - Parameters:
    ///   - size: The size in points.
    ///   - posture: How the screen is folded.
    ///   - breakpoints: The widths and the heights the classes start at.
    ///   - verticalBar: The column the system keeps along one side for its bars.
    public init(
        size: CGSize,
        posture: PantrixWindowPosture = .flat,
        breakpoints: PantrixBreakpoints = .standard,
        verticalBar: PantrixWindowVerticalBar? = nil
    ) {
        self.size = size
        self.posture = posture
        self.breakpoints = breakpoints
        self.verticalBar = verticalBar
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(size.width)
        hasher.combine(size.height)
        hasher.combine(posture)
        hasher.combine(breakpoints)
        hasher.combine(verticalBar)
    }

    /// Whether the size is known.
    public var isSizeKnown: Bool { size.width > 0 && size.height > 0 }

    /// How wide the window is.
    public var widthClass: PantrixWindowWidthClass { breakpoints.widthClass(of: size.width) }

    /// How tall the window is.
    public var heightClass: PantrixWindowHeightClass { breakpoints.heightClass(of: size.height) }

    /// Whether the window is as narrow as a phone held upright.
    public var isNarrow: Bool { widthClass == .compact }

    /// Whether the window is as short as a phone on its side.
    public var isShort: Bool { heightClass == .compact }

    /// A value by the window's width. A class that is given none takes the one before it.
    ///
    /// - Parameters:
    ///   - compact: The value of a narrow window.
    ///   - medium: The value from `medium` on.
    ///   - expanded: The value from `expanded` on.
    ///   - large: The value from `large` on.
    ///   - extraLarge: The value from `extraLarge` on.
    public func byWidth<Value>(
        compact: Value,
        medium: Value? = nil,
        expanded: Value? = nil,
        large: Value? = nil,
        extraLarge: Value? = nil
    ) -> Value {
        let steps = zip(PantrixWindowWidthClass.allCases, [compact, medium, expanded, large, extraLarge])
        return steps.prefix { $0.0 <= widthClass }.compactMap(\.1).last ?? compact
    }

    /// A value by the window's height. A class that is given none takes the one before it.
    ///
    /// - Parameters:
    ///   - compact: The value of a short window.
    ///   - medium: The value from `medium` on.
    ///   - expanded: The value from `expanded` on.
    public func byHeight<Value>(compact: Value, medium: Value? = nil, expanded: Value? = nil) -> Value {
        let steps = zip(PantrixWindowHeightClass.allCases, [compact, medium, expanded])
        return steps.prefix { $0.0 <= heightClass }.compactMap(\.1).last ?? compact
    }

    /// A value by how the screen is folded.
    ///
    /// - Parameters:
    ///   - flat: The value of a screen that is not half folded.
    ///   - book: The value of one held open like a book, or `flat`'s.
    ///   - tabletop: The value of one that stands on a table half folded, or `flat`'s.
    public func byPosture<Value>(flat: Value, book: Value? = nil, tabletop: Value? = nil) -> Value {
        if posture.isBook { return book ?? flat }
        return posture.isTabletop ? tabletop ?? flat : flat
    }

    /// How many panes stand side by side in the window: one in a narrow or a medium one, two in an expanded one and,
    /// for a layout of three, three from a large one on. A fold that parts the screen from top to bottom makes them two
    /// at the least.
    ///
    /// - Parameter maxPanes: The most the layout has.
    public func paneCount(maxPanes: Int = 2) -> Int {
        precondition(maxPanes >= 1, "A layout has at least one pane: \(maxPanes)")
        let byWidth = byWidth(compact: 1, expanded: 2, large: 3)
        let isDivided = posture.separatingFold?.orientation == .vertical
        return min(isDivided ? max(byWidth, 2) : byWidth, maxPanes)
    }
}

extension EnvironmentValues {
    /// The window the view is drawn in, as its theme reads it, or the one a `PantrixWindowFrame` stands in for.
    @Entry public var pantrixWindow = PantrixWindow(size: .zero)
}

/// Gives its content the room it has as a window of its own, for a part of a screen that is to fit its own room and not
/// the window's: a card that is narrow in a wide window.
public struct PantrixWindowReader<Content: View>: View {
    @Environment(\.pantrixWindow) private var window
    private let alignment: Alignment
    private let breakpoints: PantrixBreakpoints?
    private let content: (PantrixWindow) -> Content

    /// - Parameters:
    ///   - contentAlignment: Where content smaller than the room stands in it.
    ///   - breakpoints: The widths and the heights the room's classes start at: the window's own unless given.
    ///   - content: Draws the part, by its room.
    public init(
        contentAlignment: Alignment = .topLeading,
        breakpoints: PantrixBreakpoints? = nil,
        @ViewBuilder content: @escaping (_ room: PantrixWindow) -> Content
    ) {
        alignment = contentAlignment
        self.breakpoints = breakpoints
        self.content = content
    }

    public var body: some View {
        GeometryReader { room in
            content(PantrixWindow(size: room.size, breakpoints: breakpoints ?? window.breakpoints))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: alignment)
        }
    }
}

/// Has its content take it for a window: a preview of a screen inside a screen.
///
/// The folds and the vertical bar of `window` are where they are from the frame's own corner.
public struct PantrixWindowFrame<Content: View>: View {
    @Environment(\.pantrixWindow) private var around
    @Environment(\.windowAround) private var windowAround
    @Environment(\.framePlace) private var placeAround
    @Environment(\.isInPantrixWindowFrame) private var isFramed
    @State private var place = FramePlace()
    private let window: PantrixWindow?
    private let content: Content

    /// - Parameters:
    ///   - window: The window the content is told it is in, or nil for the one around.
    ///   - content: What stands in the frame.
    public init(_ window: PantrixWindow?, @ViewBuilder content: () -> Content) {
        self.window = window
        self.content = content()
    }

    public var body: some View {
        content
            .environment(\.pantrixWindow, window ?? around)
            .environment(\.windowAround, window ?? windowAround)
            .environment(\.framePlace, window == nil ? placeAround : place)
            .environment(\.isInPantrixWindowFrame, window != nil || isFramed)
            .modifier(FrameSpace(place: window == nil ? nil : place))
    }
}

/// Names a frame's own space, where the frame stands in for a window: the nearest one of the name is what is measured
/// in.
private struct FrameSpace: ViewModifier {
    let place: FramePlace?

    func body(content: Content) -> some View {
        if let place {
            content.coordinateSpace(.named(FrameReader.space)).modifier(FramePlaced(place: place))
        } else {
            content
        }
    }
}

extension EnvironmentValues {
    /// Whether a frame around the view stands in for the window: its folds and its vertical bar are measured from the
    /// frame's corner then, and from the window's otherwise.
    @Entry var isInPantrixWindowFrame = false
}
