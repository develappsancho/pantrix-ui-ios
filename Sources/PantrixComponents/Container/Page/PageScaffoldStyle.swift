import PantrixFoundation
import SwiftUI

/// `PantrixPageScaffold`'s geometry: the room around what a page holds and between its parts.
///
/// The room at the page's sides is the theme's page margin, which grows with the window, unless `horizontalPadding`
/// sets one: the bar's title starts where the content does.
public struct PantrixPageScaffoldStyle: PantrixStyleKey {
    /// The room between the page's sides and what it holds: the theme's page margin unless given.
    public var horizontalPadding: CGFloat?
    /// The room above what the page holds and below it.
    public var verticalPadding: CGFloat?
    /// The room between the page's title, its header and its content.
    public var sectionGap: CGFloat?
    /// The room between two actions.
    public var actionGap: CGFloat?
    /// The page's bar's own geometry, over the theme's.
    public var topBar: PantrixTopBarStyle?
    /// The room between a title in the page's content and the line under it: none unless given.
    public var headingGap: CGFloat?
    /// The widest the line under that title is: as wide as there is room for unless given.
    public var subtitleMaxWidth: CGFloat?
    /// Where the actions after that title stand against its lines: in their middle unless given.
    public var headingActionsAlignment: PantrixPageActionsAlignment?
    /// The widest a page that is not `full` is: the theme's content width unless given.
    public var maxContentWidth: CGFloat?

    /// A style that sets what it is given of `horizontalPadding`, `verticalPadding`, `sectionGap`, `actionGap`,
    /// `topBar`, `headingGap`, `subtitleMaxWidth`, `headingActionsAlignment` and `maxContentWidth`.
    public init(
        horizontalPadding: CGFloat? = nil,
        verticalPadding: CGFloat? = nil,
        sectionGap: CGFloat? = nil,
        actionGap: CGFloat? = nil,
        topBar: PantrixTopBarStyle? = nil,
        headingGap: CGFloat? = nil,
        subtitleMaxWidth: CGFloat? = nil,
        headingActionsAlignment: PantrixPageActionsAlignment? = nil,
        maxContentWidth: CGFloat? = nil
    ) {
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.sectionGap = sectionGap
        self.actionGap = actionGap
        self.topBar = topBar
        self.headingGap = headingGap
        self.subtitleMaxWidth = subtitleMaxWidth
        self.headingActionsAlignment = headingActionsAlignment
        self.maxContentWidth = maxContentWidth
    }

    public static let name = "pageScaffold"

    public static let preset = PantrixPageScaffoldStyle(verticalPadding: 16, sectionGap: 16, actionGap: 8)

    public func merged(with other: PantrixPageScaffoldStyle?) -> PantrixPageScaffoldStyle {
        PantrixPageScaffoldStyle(
            horizontalPadding: other?.horizontalPadding ?? horizontalPadding,
            verticalPadding: other?.verticalPadding ?? verticalPadding,
            sectionGap: other?.sectionGap ?? sectionGap,
            actionGap: other?.actionGap ?? actionGap,
            topBar: topBar?.merged(with: other?.topBar) ?? other?.topBar,
            headingGap: other?.headingGap ?? headingGap,
            subtitleMaxWidth: other?.subtitleMaxWidth ?? subtitleMaxWidth,
            headingActionsAlignment: other?.headingActionsAlignment ?? headingActionsAlignment,
            maxContentWidth: other?.maxContentWidth ?? maxContentWidth
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixPageScaffoldStyle {
        var style = self
        style.horizontalPadding = horizontalPadding.scaled(by: scale)
        style.verticalPadding = verticalPadding.scaled(by: scale)
        style.sectionGap = sectionGap.scaled(by: scale)
        style.actionGap = actionGap.scaled(by: scale)
        style.headingGap = headingGap.scaled(by: scale)
        return style
    }
}

/// Where the actions after a page's title stand against its lines.
public enum PantrixPageActionsAlignment: CaseIterable, Hashable, Sendable {
    /// Beside its first line.
    case top
    /// In its middle.
    case center
    /// Beside its last line.
    case bottom

    var vertical: VerticalAlignment {
        switch self {
        case .top: .top
        case .center: .center
        case .bottom: .bottom
        }
    }
}

/// What a `PantrixPageScaffold` is painted with, for one that does not take the theme's colours.
public struct PantrixPageScaffoldColors: Hashable, Sendable {
    /// The fill behind what stands over the content of a page that does not scroll, and behind a header that stays: the
    /// theme's `background`.
    public var head: Color?

    /// Colours that set `head`, where they are given one.
    public init(head: Color? = nil) { self.head = head }
}
