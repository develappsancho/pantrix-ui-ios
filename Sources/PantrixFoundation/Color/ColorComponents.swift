import SwiftUI

extension Color {
    /// A colour of the sRGB space by its six hexadecimal digits, `0x2563EB`.
    ///
    /// - Parameters:
    ///   - hex: The red, the green and the blue, two digits each.
    ///   - opacity: How much of what is under it the colour covers.
    package init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double(hex >> 16 & 0xFF) / 255,
            green: Double(hex >> 8 & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }
}

/// A colour's parts in the sRGB space, which its contrast is reckoned from.
package struct ColorComponents: Hashable, Sendable {
    package var red: Double
    package var green: Double
    package var blue: Double
    package var alpha: Double

    package init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    /// The parts of a colour as it is drawn in light surroundings with no contrast asked for: Pantrix's own colours are
    /// the same everywhere, and a theme holds one set for each appearance.
    package init(_ color: Color) {
        let resolved = color.resolve(in: EnvironmentValues())
        self.init(
            red: Double(resolved.red),
            green: Double(resolved.green),
            blue: Double(resolved.blue),
            alpha: Double(resolved.opacity)
        )
    }

    /// The colour as it is drawn on another: mixed with it by its own alpha.
    package func composited(over background: ColorComponents) -> ColorComponents {
        let under = background.alpha * (1 - alpha)
        let total = alpha + under
        guard total > 0 else { return ColorComponents(red: 0, green: 0, blue: 0, alpha: 0) }
        func mixed(_ top: Double, _ bottom: Double) -> Double { (top * alpha + bottom * under) / total }
        return ColorComponents(
            red: mixed(red, background.red),
            green: mixed(green, background.green),
            blue: mixed(blue, background.blue),
            alpha: total
        )
    }

    /// The relative luminance WCAG measures by: 0 for black, 1 for white.
    package var luminance: Double {
        func linear(_ part: Double) -> Double {
            part <= 0.04045 ? part / 12.92 : pow((part + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    /// The colour in hexadecimal digits, as a finding writes it: `#2563EB`, with its alpha before them where it has
    /// one.
    package var hex: String {
        func digits(_ part: Double) -> String {
            let byte = Int((min(max(part, 0), 1) * 255).rounded())
            return (byte < 16 ? "0" : "") + String(byte, radix: 16, uppercase: true)
        }
        return "#" + (alpha < 1 ? digits(alpha) : "") + digits(red) + digits(green) + digits(blue)
    }
}

/// How far a colour stands out from what it is drawn on, as WCAG 2.2 measures it.
///
/// It runs from 1, for a colour on itself, to 21, for black on white. Text is read at 4.5 and more; large text and the
/// mark of a control, as a checkbox's box, at 3 and more. A `foreground` that lets the background through is measured
/// as it is drawn, laid over `background`; the `background` is measured as it is given.
///
/// - Parameters:
///   - foreground: The colour of the text or the mark.
///   - background: The colour it stands on.
public func contrastRatio(of foreground: Color, on background: Color) -> Double {
    contrastRatio(of: ColorComponents(foreground), on: ColorComponents(background))
}

package func contrastRatio(of foreground: ColorComponents, on background: ColorComponents) -> Double {
    // What WCAG adds to each luminance before it divides them, so that black is not nothing.
    let offset = 0.05
    let one = foreground.composited(over: background).luminance + offset
    let other = background.luminance + offset
    return max(one, other) / min(one, other)
}
