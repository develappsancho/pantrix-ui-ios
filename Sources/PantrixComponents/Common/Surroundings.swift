import PantrixFoundation
import SwiftUI

/// What a component reads of the screen around it: the theme, whether it can be used, and what it stands on.
@MainActor
package struct Surroundings: DynamicProperty {
    /// One value for all of it: each one a view holds by itself is code of its own to copy the view.
    @Environment(\.surroundings) private var read

    package init() {}

    package var theme: PantrixThemeValues { read.theme }
    package var isEnabled: Bool { read.isEnabled }
    package var scope: String? { read.scope }
    package var contentColor: Color? { read.contentColor }

    package var colors: PantrixColors { theme.colors }

    /// What is written on the fill the component stands on, or nil on the theme's own grounds.
    ///
    /// A fill says what is written on it with the content colour. A ground gives none, or one of the inks the theme
    /// writes on its grounds with. Where what is written is such an ink the ground is still the theme's, unless the
    /// component that gave it says that it stands on a fill of its own.
    package var written: Color? {
        guard let contentColor else { return nil }
        if let ink = read.inkOnAFill, ink.given == contentColor { return ink.ink }
        let inks = [colors.onSurface, colors.textPrimary, colors.textSecondary]
        return inks.contains(contentColor) ? nil : contentColor
    }

    /// A line's colour where the component stands: the theme's `divider`, or on a fill a share of what is written
    /// there.
    package var line: Color { written?.asLineOnAFill ?? colors.divider }

    /// The focus ring's colour where the component stands.
    package var ring: Color { written ?? colors.focusRing }

    /// A component's automation tag, or nil for one without a key: `Checkout.Button_save`.
    ///
    /// - Parameters:
    ///   - component: The component's name without `Pantrix`.
    ///   - key: The key the component was given.
    package func tag(_ component: String, _ key: String?) -> String? {
        key.map { pantrixTestTagOf(component, tagKey: $0, scope: scope) }
    }

    /// The tag of a part of a control, inside the control's own where that has a key:
    /// `ButtonGroup_clipboard.Button_copy`.
    ///
    /// - Parameters:
    ///   - part: The part's name.
    ///   - key: The part's own key, or nil.
    ///   - position: The part's place, which stands in for a key it was not given.
    ///   - control: The control's tag, or nil for one without a key.
    package func partTag(_ part: String, _ key: String?, at position: Int, in control: String?) -> String? {
        guard let control else { return tag(part, key) }
        return "\(control).\(pantrixTestTagOf(part, tagKey: key ?? "\(position)"))"
    }

    /// Tells the theme's analytics what a person did.
    ///
    /// - Parameters:
    ///   - component: The component's name without `Pantrix`.
    ///   - action: What was done with it.
    ///   - tag: The component's tag.
    ///   - props: What else there is to say of it.
    package func track(_ component: String, _ action: String, tag: String?, props: [String: String] = [:]) {
        theme.analytics.track(
            PantrixUIEvent(component: component, action: action, testTag: tag, screen: scope, props: props)
        )
    }
}

/// A choice as an analytics event says it: `.solid` is `Solid`, as it is in the Compose Multiplatform library, so that
/// a product that hears an app on both has one word for it.
package func eventWord(_ choice: some Any) -> String {
    let word = "\(choice)"
    return word.prefix(1).uppercased() + word.dropFirst()
}

/// What is written on the fill of a component that gives what stands in it one of the theme's own inks, as a text field
/// given a container of its own gives the icons in its slots.
package struct InkOnAFill: Hashable, Sendable {
    /// The colour the component gives what stands in it. What stands on another fill inside is given another, and this
    /// says nothing of it.
    package let given: Color
    /// What is written on the fill.
    package let ink: Color
}

extension View {
    /// Has what stands in a component written in a colour, on a fill of the component's own.
    ///
    /// On a fill that is no ground of the theme's, what stands there is told that it is on one: a line in it is a share
    /// of the colour whichever that is, the theme's own ink among them.
    ///
    /// - Parameters:
    ///   - ink: What it is written in, or nil where each thing has the theme's default.
    ///   - fill: The fill.
    ///   - theme: The theme's colours.
    package func written(in ink: Color?, on fill: Color, _ theme: PantrixColors) -> some View {
        let isOnAFill = ink != nil && !theme.isGround(fill)
        return environment(\.pantrixContentColor, ink)
            .environment(\.inkOnAFill, isOnAFill ? ink.map { InkOnAFill(given: $0, ink: $0) } : nil)
    }
}

extension PantrixColors {
    /// What a component given a fill writes what it holds in, where it is given no colour for it: none on the theme's
    /// own grounds, the colour the theme pairs with a role's fill, and another on a fill no role has.
    package func written(on fill: Color?, otherwise: Color) -> Color? {
        guard let fill, !isGround(fill) else { return nil }
        return contentColor(for: fill) ?? otherwise
    }
}

/// What `Surroundings` reads, as one value of the environment.
private struct SurroundingValues {
    let theme: PantrixThemeValues
    let isEnabled: Bool
    let scope: String?
    let contentColor: Color?
    let inkOnAFill: InkOnAFill?
}

extension EnvironmentValues {
    fileprivate var surroundings: SurroundingValues {
        SurroundingValues(
            theme: pantrixTheme,
            isEnabled: isEnabled,
            scope: pantrixTestScope,
            contentColor: pantrixContentColor,
            inkOnAFill: inkOnAFill
        )
    }

    /// What the component around says of its own fill, or nil.
    @Entry package var inkOnAFill: InkOnAFill?
}

extension Color {
    /// This colour, which is written on a fill, as a line there is drawn in: enough of it to be seen and no more.
    package var asLineOnAFill: Color { opacity(PantrixOpacity.lineOnFill) }

    /// This colour, which is written on a fill, as a control that cannot be used is drawn in there: the theme's
    /// disabled colours are for its own grounds.
    package var disabledOnAFill: Color { opacity(PantrixOpacity.disabledOnFill) }

    /// Whether nothing is drawn in the colour.
    package var isClear: Bool { ColorComponents(self).alpha == 0 }
}

extension PantrixStrings {
    /// Names a screen reader is told one after the other, joined as the language joins a list. One that is not there is
    /// left out.
    package func listed(_ names: String?...) -> String {
        names.compactMap(\.self).joined(separator: self.listSeparator)
    }
}
