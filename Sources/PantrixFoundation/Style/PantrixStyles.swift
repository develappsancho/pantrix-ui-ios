import SwiftUI

/// Changes to the styles of any number of components.
///
/// Given to a theme they hold for the whole app, and by `.pantrixStyles(_:)` for a part of it. A component's style is
/// its preset with the brand's overrides on top, then the theme's, then each enclosing part's from the outside in. A
/// component's own `style` still wins over all of them.
///
/// ```swift
/// PantrixTheme(styles: PantrixStyles(PantrixButtonStyle(shape: .large), PantrixIconStyle(size: .large))) { App() }
/// ```
public struct PantrixStyles: Hashable, Sendable {
    /// The overrides by the type of their style. What is held for a type is always a style of that type.
    private var overrides: [ObjectIdentifier: AnyStyle] = [:]

    /// - Parameter overrides: The changes, a style for each component. A component given twice gets the later one on
    ///   top.
    public init(_ overrides: any PantrixStyleKey...) {
        for style in overrides { add(style) }
    }

    /// No changes: every component keeps its preset and its brand's overrides.
    public static let none = PantrixStyles()

    /// The changes to one component's style, or nil where these leave it alone.
    ///
    /// - Parameter key: The style's type.
    public func override<Style: PantrixStyleKey>(for key: Style.Type) -> Style? {
        overrides[ObjectIdentifier(key)]?.style as? Style
    }

    /// These changes with others on top: where both set a field, the others win.
    ///
    /// - Parameters:
    ///   - lhs: The changes underneath.
    ///   - rhs: The changes on top.
    public static func + (lhs: PantrixStyles, rhs: PantrixStyles) -> PantrixStyles {
        var combined = lhs
        for style in rhs.overrides.values { combined.add(style.style) }
        return combined
    }

    private mutating func add<Style: PantrixStyleKey>(_ style: Style) {
        let merged = override(for: Style.self)?.merged(with: style) ?? style
        overrides[ObjectIdentifier(Style.self)] = AnyStyle(style: merged)
    }

    /// A style of some type, which can be compared with another.
    private struct AnyStyle: Hashable, Sendable {
        let style: any PantrixStyleKey

        static func == (lhs: AnyStyle, rhs: AnyStyle) -> Bool { AnyHashable(lhs.style) == AnyHashable(rhs.style) }

        func hash(into hasher: inout Hasher) { hasher.combine(AnyHashable(style)) }
    }
}

extension View {
    /// Changes the components' styles in this view alone: denser rows on one settings screen, pill buttons in one
    /// dialog.
    ///
    /// The changes add to those already in effect, the theme's and any enclosing view's, and win where both set a
    /// field.
    ///
    /// - Parameter styles: The changes, a style for each component.
    public func pantrixStyles(_ styles: any PantrixStyleKey...) -> some View {
        var added = PantrixStyles.none
        for style in styles { added = added + PantrixStyles(style) }
        return modifier(AddedStyles(added: added))
    }
}

private struct AddedStyles: ViewModifier {
    let added: PantrixStyles
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixThemeAround) private var around
    @State private var kept = KeptTheme()

    func body(content: Content) -> some View {
        var values = theme.values
        values.styles = values.styles + added
        let changed = kept.taking(values)
        return
            content
            .environment(\.pantrixTheme, changed)
            // A theme further in takes from this one, the changes with it. Outside a theme there is none to take from.
            .environment(\.pantrixThemeAround, around == nil ? nil : changed)
    }
}
