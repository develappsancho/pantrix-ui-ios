/// A brand's look in one place: its colours, its type, its corners and its changes to the components.
///
/// ```swift
/// PantrixTheme(preset: Brand()) { App() }
/// ```
public protocol PantrixDesignPreset: Sendable {
    /// The brand's name.
    var name: String { get }

    /// The brand's colours.
    ///
    /// - Parameter dark: Whether the dark set is asked for.
    func colors(dark: Bool) -> PantrixColors

    /// The brand's type scale.
    func typography() -> PantrixTypography

    /// The brand's corners.
    func shapes() -> PantrixShapes

    /// The brand's changes to the components' styles.
    func componentOverrides() -> PantrixComponentTokenOverrides
}

extension PantrixDesignPreset {
    /// Pantrix's own type scale.
    public func typography() -> PantrixTypography { .standard }

    /// Pantrix's own corners.
    public func shapes() -> PantrixShapes { PantrixShapes() }

    /// No changes.
    public func componentOverrides() -> PantrixComponentTokenOverrides { .none }
}
