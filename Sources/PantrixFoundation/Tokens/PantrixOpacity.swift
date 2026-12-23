import CoreGraphics

/// How much of a colour the library's components lay over or under themselves for a state, and on a fill: what a
/// control of an app's own takes to answer a pointer and a press as Pantrix's do.
///
/// ```swift
/// .overlay { if isHovered { content.opacity(PantrixOpacity.hover) } }
/// ```
///
/// Each is a share of the colour's own, from 0 to 1. They are the same in every theme: what a theme changes is the
/// colours they are taken of.
public enum PantrixOpacity {
    /// What is laid over a control while a pointer is over it: its own content colour, in its shape.
    public static let hover: CGFloat = 0.08

    /// What is laid over a control while it is pressed.
    public static let press: CGFloat = 0.1

    /// The track of a switch that is off, of the colour its edge and its thumb are drawn in.
    public static let switchOff: CGFloat = 0.18

    /// A line on a fill, of what is written there: a divider in a filled card, a subtle button's edge.
    public static let lineOnFill: CGFloat = 0.3

    /// A control on a fill that cannot be pressed, of what is written there.
    public static let disabledOnFill: CGFloat = 0.38

    /// What stands back on a fill, of what is written there: the tabs that are not selected.
    public static let quietOnFill: CGFloat = 0.6
}
