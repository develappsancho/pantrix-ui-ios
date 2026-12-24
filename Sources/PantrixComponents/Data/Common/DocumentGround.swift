import PantrixFoundation
import SwiftUI

/// What a view of code or of data stands on, and what is written there.
///
/// A fill of its own covers what is behind the view. Without one it stands on that, and is written as what stands there
/// is. The colours of the theme's roles are for the theme's own grounds: on another fill they are not known to read,
/// and everything is in the one colour that does.
struct DocumentGround {
    /// The fill, or nil where the view has none of its own.
    let container: Color?
    /// Whether it is one of the theme's own grounds.
    let isTheThemes: Bool
    /// What is written on it.
    let written: Color

    /// - Parameters:
    ///   - fill: The fill the view was given, `.clear` for none, or nil for the theme's `surface`.
    ///   - around: What is written on the fill the view stands on, or nil on the theme's own grounds.
    ///   - theme: The theme's colours.
    init(_ fill: Color?, around: Color?, in theme: PantrixColors) {
        if fill?.isClear == true {
            container = nil
            isTheThemes = around == nil
            written = around ?? theme.textPrimary
        } else {
            container = fill ?? theme.surface
            isTheThemes = fill.map(theme.isGround) ?? true
            written = theme.contentColor(on: fill, usual: theme.surface, otherwise: theme.textPrimary)
        }
    }

    /// A colour of the theme's own on its grounds, and on a fill what is written there.
    func themed(_ role: Color) -> Color { isTheThemes ? role : written }

    /// The theme draws its line for its own grounds. On a fill a line is told by what is written there.
    func line(in theme: PantrixColors) -> Color { isTheThemes ? theme.divider : written.asLineOnAFill }
}
