import PantrixFoundation
import SwiftUI

/// Which side of a `PantrixShowcaseScaffold` its showcase stands on.
public enum PantrixShowcaseSide: CaseIterable, Hashable, Sendable {
    /// The leading side.
    case start
    /// The trailing side.
    case end
}

/// How a `PantrixShowcaseScaffold` stands in its window.
public enum PantrixShowcaseFrame: CaseIterable, Hashable, Sendable {
    /// In a card in the middle of a window as wide as a large one, and to the edges of a narrower one.
    case adaptive
    /// To the window's edges, however wide it is.
    case edge
}

/// Where the parts of a `PantrixShowcaseScaffold`'s form stand down its side.
public enum PantrixShowcaseFormLayout: CaseIterable, Hashable, Sendable {
    /// Together, in the middle.
    case centered
    /// The header at the top, the footer at the bottom and the form in the middle of what is left.
    case spread
}

/// What is laid over a `PantrixShowcaseScaffold`'s background, so that what is written on it reads.
public enum PantrixShowcaseScrim: CaseIterable, Hashable, Sendable {
    /// Nothing.
    case none
    /// A shade that deepens towards the bottom.
    case bottom
    /// One shade over all of it.
    case full
}

/// `PantrixShowcaseScaffold`'s geometry: how the window is shared, and the room round the form and the showcase.
public struct PantrixShowcaseScaffoldStyle: PantrixStyleKey {
    /// The share of the width the showcase takes, between nought and one.
    public var showcaseShare: CGFloat?
    /// The widest the form is.
    public var formMaxWidth: CGFloat?
    /// The room round the form.
    public var formPadding: CGFloat?
    /// The room between the header, the form and the footer.
    public var sectionGap: CGFloat?
    /// The room round what the showcase holds.
    public var showcasePadding: CGFloat?
    /// The room round the showcase itself: with some it is a panel, and with none it runs to the edges.
    public var showcaseInset: CGFloat?
    /// The corners of a showcase that is a panel.
    public var showcaseShape: PantrixShapeSpec?
    /// The widest the card is.
    public var cardMaxWidth: CGFloat?
    /// The tallest the card is.
    public var cardMaxHeight: CGFloat?
    /// The room round the card.
    public var cardMargin: CGFloat?
    /// The card's corners.
    public var cardShape: PantrixShapeSpec?
    /// How far the card stands off the backdrop.
    public var cardElevation: CGFloat?
    /// The room above what a bar holds and below it.
    public var barPadding: CGFloat?

    /// A style that sets what it is given of `showcaseShare`, `formMaxWidth`, `formPadding`, `sectionGap`,
    /// `showcasePadding`, `showcaseInset`, `showcaseShape`, `cardMaxWidth`, `cardMaxHeight`, `cardMargin`, `cardShape`,
    /// `cardElevation` and `barPadding`.
    public init(
        showcaseShare: CGFloat? = nil,
        formMaxWidth: CGFloat? = nil,
        formPadding: CGFloat? = nil,
        sectionGap: CGFloat? = nil,
        showcasePadding: CGFloat? = nil,
        showcaseInset: CGFloat? = nil,
        showcaseShape: PantrixShapeSpec? = nil,
        cardMaxWidth: CGFloat? = nil,
        cardMaxHeight: CGFloat? = nil,
        cardMargin: CGFloat? = nil,
        cardShape: PantrixShapeSpec? = nil,
        cardElevation: CGFloat? = nil,
        barPadding: CGFloat? = nil
    ) {
        precondition(showcaseShare.map { $0 > 0 && $0 < 1 } ?? true, "The showcase takes a part of the width, not all")
        self.showcaseShare = showcaseShare
        self.formMaxWidth = formMaxWidth
        self.formPadding = formPadding
        self.sectionGap = sectionGap
        self.showcasePadding = showcasePadding
        self.showcaseInset = showcaseInset
        self.showcaseShape = showcaseShape
        self.cardMaxWidth = cardMaxWidth
        self.cardMaxHeight = cardMaxHeight
        self.cardMargin = cardMargin
        self.cardShape = cardShape
        self.cardElevation = cardElevation
        self.barPadding = barPadding
    }

    public static let name = "showcaseScaffold"

    public static let preset = PantrixShowcaseScaffoldStyle(
        showcaseShare: 0.5,
        formMaxWidth: 440,
        formPadding: 24,
        sectionGap: 24,
        showcasePadding: 24,
        showcaseInset: 0,
        showcaseShape: .large,
        cardMaxWidth: 1120,
        cardMaxHeight: 760,
        cardMargin: 32,
        cardShape: .large,
        cardElevation: 0,
        barPadding: 12
    )

    public func merged(with other: PantrixShowcaseScaffoldStyle?) -> PantrixShowcaseScaffoldStyle {
        PantrixShowcaseScaffoldStyle(
            showcaseShare: other?.showcaseShare ?? showcaseShare,
            formMaxWidth: other?.formMaxWidth ?? formMaxWidth,
            formPadding: other?.formPadding ?? formPadding,
            sectionGap: other?.sectionGap ?? sectionGap,
            showcasePadding: other?.showcasePadding ?? showcasePadding,
            showcaseInset: other?.showcaseInset ?? showcaseInset,
            showcaseShape: other?.showcaseShape ?? showcaseShape,
            cardMaxWidth: other?.cardMaxWidth ?? cardMaxWidth,
            cardMaxHeight: other?.cardMaxHeight ?? cardMaxHeight,
            cardMargin: other?.cardMargin ?? cardMargin,
            cardShape: other?.cardShape ?? cardShape,
            cardElevation: other?.cardElevation ?? cardElevation,
            barPadding: other?.barPadding ?? barPadding
        )
    }

    public func scaled(by scale: CGFloat) -> PantrixShowcaseScaffoldStyle {
        var style = self
        style.formPadding = formPadding.scaled(by: scale)
        style.sectionGap = sectionGap.scaled(by: scale)
        style.showcasePadding = showcasePadding.scaled(by: scale)
        style.showcaseInset = showcaseInset.scaled(by: scale)
        style.cardMargin = cardMargin.scaled(by: scale)
        style.barPadding = barPadding.scaled(by: scale)
        return style
    }
}

/// What a `PantrixShowcaseScaffold` is painted with, for one that does not take the theme's colours: a colour that is
/// set is used, and one that is left out stays the theme's.
public struct PantrixShowcaseScaffoldColors: Hashable, Sendable {
    /// The showcase's fill: the primary role's `color`.
    public var showcase: Color?
    /// What is written on it: what the theme writes on that fill.
    public var showcaseContent: Color?
    /// The form's fill, and the card's: the theme's `surface`.
    public var form: Color?
    /// What is round the card: the theme's `background`.
    public var backdrop: Color?
    /// The shade over the showcase's background: the theme's `scrim`.
    public var scrim: Color?

    /// Colours that set what they are given of `showcase`, `showcaseContent`, `form`, `backdrop` and `scrim`.
    public init(
        showcase: Color? = nil,
        showcaseContent: Color? = nil,
        form: Color? = nil,
        backdrop: Color? = nil,
        scrim: Color? = nil
    ) {
        self.showcase = showcase
        self.showcaseContent = showcaseContent
        self.form = form
        self.backdrop = backdrop
        self.scrim = scrim
    }
}

struct ShowcasePaint {
    let showcase: Color
    let showcaseContent: Color
    let form: Color
    let backdrop: Color
    let scrim: Color

    init(_ own: PantrixShowcaseScaffoldColors?, in theme: PantrixColors) {
        let primary = theme.primary
        showcase = own?.showcase ?? primary.color
        showcaseContent =
            own?.showcaseContent
            ?? theme.contentColor(on: own?.showcase, usual: primary.color, otherwise: primary.onColor)
        form = own?.form ?? theme.surface
        backdrop = own?.backdrop ?? theme.background
        scrim = own?.scrim ?? theme.scrim
    }
}
