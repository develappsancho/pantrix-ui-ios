import CoreGraphics

/// A component's geometry and appearance: what a preset decides, and a brand, a theme or a part of a screen can change.
///
/// Every field is optional, so one type is both a complete preset and a partial override: `PantrixButtonStyle(shape:
/// .large)` changes the shape and leaves the rest to the style underneath.
public protocol PantrixStyle: Hashable, Sendable {
    /// This style with every field another one sets taken from that one.
    ///
    /// - Parameter other: The style on top, or nil for none.
    func merged(with other: Self?) -> Self

    /// This style with its air multiplied by the interface density, and nothing else.
    ///
    /// Heights, paddings, gaps and margins scale; strokes, dividers, elevations, icon sizes and dots do not. A compact
    /// screen has less air in it, not thinner hairlines and blurry icons. That cannot be told apart generally, so every
    /// style tells it for itself. A scale of 1 gives a style equal to this one.
    ///
    /// - Parameter scale: The density's scale.
    func scaled(by scale: CGFloat) -> Self
}

/// A component's style that a theme can look up and change: it has a name and a preset.
///
/// The type itself is the key: `theme.style(PantrixButtonStyle.self)` reads it, and
/// `.pantrixStyles(PantrixButtonStyle(shape: .large))` changes it for a part of a screen.
public protocol PantrixStyleKey: PantrixStyle {
    /// The style's name, and the first part of the paths a brand changes it by: `button` in `button.shape`.
    static var name: String { get }

    /// The style as Pantrix draws it. Complete: every field is given.
    static var preset: Self { get }

    /// The fields a brand's overrides set for this style, or nil where they set none.
    ///
    /// - Parameter overrides: The brand's overrides.
    static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> Self?
}

extension PantrixStyleKey {
    /// No field: a style that no brand changes by a path.
    ///
    /// - Parameter overrides: The brand's overrides.
    public static func brandOverride(_ overrides: PantrixComponentTokenOverrides) -> Self? { nil }

    /// The style in force: its preset, the brand's overrides, the theme's and the screen's `styles`, and then the
    /// density. What `theme.style(_:)` gives, for code that has no theme.
    ///
    /// The density comes last, so that a height an app sets is scaled too: the setting belongs to the person using the
    /// screen, and holds for whatever the screen decided.
    ///
    /// - Parameters:
    ///   - componentOverrides: The brand's overrides.
    ///   - styles: The theme's and the screen's.
    ///   - density: The interface density.
    public static func resolve(
        componentOverrides: PantrixComponentTokenOverrides = .none,
        styles: PantrixStyles = .none,
        density: PantrixDensity = .comfortable
    ) -> Self {
        preset
            .merged(with: brandOverride(componentOverrides))
            .merged(with: styles.override(for: Self.self))
            .scaled(by: density.scale)
    }
}

extension Optional where Wrapped == CGFloat {
    /// A dimension of a style scaled by the interface density. One that is not given stays not given, so that a partial
    /// override stays partial.
    package func scaled(by scale: CGFloat) -> CGFloat? { map { $0 * scale } }
}

/// A brand's changes to the components' styles, by path: the first part names the style and the rest the field, as in
/// `button.shape` or `icon.size`. A path no style reads changes nothing.
public struct PantrixComponentTokenOverrides: Hashable, Sendable {
    /// The shapes the brand sets, as steps of its shape scale.
    public var shapes: [String: PantrixShapeRole]
    /// The sizes the brand sets: heights, paddings, icon sizes.
    public var dimensions: [String: CGFloat]
    /// What the brand turns on or off: a bar's hairline (`navigationBar.divider`), a switch's thumb that stays light
    /// (`switch.thumbAlwaysLight`).
    public var flags: [String: Bool]
    /// The times the brand sets, in milliseconds: how long a pointer rests before a tooltip
    /// (`tooltip.pointerRestMillis`).
    public var millis: [String: Int]

    /// - Parameters:
    ///   - shapes: The shapes the brand sets.
    ///   - dimensions: The sizes the brand sets.
    ///   - flags: What the brand turns on or off.
    ///   - millis: The times the brand sets, in milliseconds.
    public init(
        shapes: [String: PantrixShapeRole] = [:],
        dimensions: [String: CGFloat] = [:],
        flags: [String: Bool] = [:],
        millis: [String: Int] = [:]
    ) {
        self.shapes = shapes
        self.dimensions = dimensions
        self.flags = flags
        self.millis = millis
    }

    /// No overrides: every style keeps its preset.
    public static let none = PantrixComponentTokenOverrides()

    /// Whether any path belongs to a component.
    ///
    /// - Parameter component: A style's name, such as `button`.
    public func hasOverrides(for component: String) -> Bool {
        let start = component + "."
        let paths = [Array(shapes.keys), Array(dimensions.keys), Array(flags.keys), Array(millis.keys)].joined()
        return paths.contains { $0.hasPrefix(start) }
    }

    /// The shape set at a path, or nil, which leaves the preset's.
    ///
    /// - Parameter path: The style's name and the field.
    public func shape(_ path: String) -> PantrixShapeSpec? { shapes[path].map(PantrixShapeSpec.role) }

    /// The size set at a path, or nil, which leaves the preset's.
    ///
    /// - Parameter path: The style's name and the field.
    public func dimension(_ path: String) -> CGFloat? { dimensions[path] }

    /// What is turned on or off at a path, or nil, which leaves the preset's.
    ///
    /// - Parameter path: The style's name and the field.
    public func flag(_ path: String) -> Bool? { flags[path] }

    /// The time set at a path, in milliseconds, or nil, which leaves the preset's.
    ///
    /// - Parameter path: The style's name and the field.
    public func millis(_ path: String) -> Int? { millis[path] }

    /// The icon size set at a path, a size of its own, or nil, which leaves the preset's.
    ///
    /// - Parameter path: The style's name and the field, as in `button.size.small.iconSize`.
    public func iconSize(_ path: String) -> PantrixIconSizeSpec? { dimensions[path].map(PantrixIconSizeSpec.fixed) }
}
