import SwiftUI

/// One hue in eleven steps, from all but white to all but black.
///
/// In the default themes a role's colour is its 600 or 700 in the light theme and its 400 in the dark, and its
/// container its 100 in the light theme and its 900 in the dark, Slate's 800 for `neutral`.
public struct PantrixColorScale: Hashable, Sendable {
    /// The lightest step, all but white.
    public var shade50: Color
    /// A pale tint.
    public var shade100: Color
    /// A light tint.
    public var shade200: Color
    /// The last of the light tints.
    public var shade300: Color
    /// A light middle step.
    public var shade400: Color
    /// The middle of the scale.
    public var shade500: Color
    /// A dark middle step.
    public var shade600: Color
    /// A dark step.
    public var shade700: Color
    /// A deeper step.
    public var shade800: Color
    /// A deep step, near the end of the scale.
    public var shade900: Color
    /// The darkest step, all but black.
    public var shade950: Color

    /// Makes a scale of a hue of an app's own, from its lightest step, `shade50`, through `shade100`, `shade200`,
    /// `shade300`, `shade400`, `shade500`, `shade600`, `shade700`, `shade800` and `shade900` to its darkest,
    /// `shade950`.
    public init(
        shade50: Color,
        shade100: Color,
        shade200: Color,
        shade300: Color,
        shade400: Color,
        shade500: Color,
        shade600: Color,
        shade700: Color,
        shade800: Color,
        shade900: Color,
        shade950: Color
    ) {
        self.shade50 = shade50
        self.shade100 = shade100
        self.shade200 = shade200
        self.shade300 = shade300
        self.shade400 = shade400
        self.shade500 = shade500
        self.shade600 = shade600
        self.shade700 = shade700
        self.shade800 = shade800
        self.shade900 = shade900
        self.shade950 = shade950
    }
}
