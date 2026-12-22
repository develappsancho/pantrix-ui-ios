import SwiftUI

extension EnvironmentValues {
    /// The colour that reads on the fill a view stands on, or nil on the theme's own grounds, where each component
    /// draws in its own default.
    ///
    /// A container that is filled sets it for what it holds, as a card of the brand's colour does:
    /// `.environment(\.pantrixContentColor, theme.colors.contentColor(for: fill))`.
    @Entry public var pantrixContentColor: Color?

    /// The fill a view stands on, where the container that draws it has told: what the diagnostics measure a
    /// see-through fill on.
    @Entry public var pantrixGround: Color?
}
