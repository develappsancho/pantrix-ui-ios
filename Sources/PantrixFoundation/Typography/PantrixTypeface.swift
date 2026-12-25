import CoreText
import SwiftUI
import Synchronization

/// One font of a typeface: a file of an app's resources, and the weight and the slant it is drawn for.
///
/// A variable font is one file, given once for each weight it is to be drawn in.
public struct PantrixFont: Hashable, Sendable {
    /// The file's address, such as `Bundle.main.url(forResource: "Brand-Bold", withExtension: "ttf")` gives.
    public var resource: URL
    /// The weight the file is drawn for.
    public var weight: Font.Weight
    /// Whether the file is the slanted one of its weight.
    public var isItalic: Bool

    /// - Parameters:
    ///   - resource: The file's address.
    ///   - weight: The weight the file is drawn for.
    ///   - isItalic: Whether the file is the slanted one of its weight.
    public init(resource: URL, weight: Font.Weight = .regular, isItalic: Bool = false) {
        self.resource = resource
        self.weight = weight
        self.isItalic = isItalic
    }
}

/// A typeface, as the font files it is made of.
///
/// ```swift
/// let brand = PantrixTypeface(fonts: [
///     PantrixFont(resource: regularURL),
///     PantrixFont(resource: boldURL, weight: .bold)
/// ])
/// ```
///
/// `PantrixTypography(typeface: brand)` is Pantrix's type scale in it. The files are read where a text is first drawn
/// in one of them, so neither the app's `Info.plist` nor its launch has to name them. A character none of its fonts has
/// is drawn in the system's.
public struct PantrixTypeface: Hashable, Sendable {
    /// The fonts, each a file with its weight and its slant. At least one.
    public var fonts: [PantrixFont]

    /// - Parameter fonts: The fonts, each a file with its weight and its slant.
    public init(fonts: [PantrixFont]) {
        precondition(!fonts.isEmpty, "A typeface is made of at least one font")
        self.fonts = fonts
    }

    /// Pantrix's own typeface, Plus Jakarta Sans, from the library's resources: what a theme draws in when it is given
    /// no typography. It is one variable font, whose weights run from extra light to extra bold.
    public static let standard: PantrixTypeface = {
        guard let file = FoundationResources.bundle.url(forResource: "Fonts/PlusJakartaSans", withExtension: "ttf")
        else {
            preconditionFailure("The library's typeface is missing from its bundle")
        }
        let weights: [Font.Weight] = [.ultraLight, .light, .regular, .medium, .semibold, .bold, .heavy]
        return PantrixTypeface(fonts: weights.map { PantrixFont(resource: file, weight: $0) })
    }()

    /// The font that draws a weight and a slant, or the nearest to them the typeface has.
    package func font(weight: Font.Weight, isItalic: Bool) -> PantrixFont {
        func distance(_ font: PantrixFont) -> CGFloat {
            abs(font.weight.number - weight.number) + (font.isItalic == isItalic ? 0 : 1000)
        }
        return fonts.min { distance($0) < distance($1) } ?? fonts[0]
    }
}

/// The family a text is set in.
public enum PantrixFontFamily: Hashable, Sendable {
    /// The system's own face, San Francisco.
    case system
    /// The system's monospaced face: identifiers, values, the lines of a code block.
    case monospaced
    /// A typeface of the library's or of an app's own.
    case typeface(PantrixTypeface)

    /// The font at a size that does not follow the reader's type size, which the caller has already applied.
    package func font(size: CGFloat, weight: Font.Weight, isItalic: Bool) -> Font {
        let font: Font =
            switch self {
            case .system: .system(size: size, weight: weight)
            case .monospaced: .system(size: size, weight: weight, design: .monospaced)
            case .typeface(let typeface): Self.font(of: typeface, size: size, weight: weight, isItalic: isItalic)
            }
        return isItalic && !isDrawnSlanted(weight: weight) ? font.italic() : font
    }

    private func isDrawnSlanted(weight: Font.Weight) -> Bool {
        guard case .typeface(let typeface) = self else { return false }
        return typeface.font(weight: weight, isItalic: true).isItalic
    }

    private static func font(
        of typeface: PantrixTypeface,
        size: CGFloat,
        weight: Font.Weight,
        isItalic: Bool
    ) -> Font {
        let file = typeface.font(weight: weight, isItalic: isItalic)
        guard let read = FontFiles.read(file.resource, of: typeface) else {
            return .system(size: size, weight: weight)
        }
        let font = Font.custom(read.name, fixedSize: size)
        return read.isVariable ? font.weight(file.weight) : font
    }

    /// The font as UIKit measures it, for the height of its lines and the width of a text.
    package func uiFont(size: CGFloat, weight: Font.Weight, isItalic: Bool) -> UIFont {
        let font = file(size: size, weight: weight, isItalic: isItalic)
        return isItalic && !isDrawnSlanted(weight: weight) ? font.slanted : font
    }

    private func file(size: CGFloat, weight: Font.Weight, isItalic: Bool) -> UIFont {
        switch self {
        case .system: return .systemFont(ofSize: size, weight: weight.uiWeight)
        case .monospaced: return .monospacedSystemFont(ofSize: size, weight: weight.uiWeight)
        case .typeface(let typeface):
            let file = typeface.font(weight: weight, isItalic: isItalic)
            guard let read = FontFiles.read(file.resource, of: typeface), let font = UIFont(name: read.name, size: size)
            else {
                return .systemFont(ofSize: size, weight: weight.uiWeight)
            }
            guard read.isVariable else { return font }
            // The file's own weight is its lightest or its regular one: another is a place on its axis.
            let axis = UIFontDescriptor.AttributeName(rawValue: kCTFontVariationAttribute as String)
            let descriptor = font.fontDescriptor.addingAttributes([axis: [Self.weightAxis: file.weight.number]])
            return UIFont(descriptor: descriptor, size: size)
        }
    }

    /// The name of a variable font's weight axis, `wght`, as a number.
    private static let weightAxis = 0x7767_6874
}

extension UIFont {
    /// The font's own slanted face, or its upright one leaning, as SwiftUI draws a family that has none.
    fileprivate var slanted: UIFont {
        let traits = fontDescriptor.symbolicTraits.union(.traitItalic)
        if let descriptor = fontDescriptor.withSymbolicTraits(traits) {
            let own = UIFont(descriptor: descriptor, size: pointSize)
            if own.familyName == familyName, own.fontDescriptor.symbolicTraits.contains(.traitItalic) { return own }
        }
        let leaning = CGAffineTransform(a: 1, b: 0, c: Self.lean, d: 1, tx: 0, ty: 0)
        return UIFont(descriptor: fontDescriptor.withMatrix(leaning), size: pointSize)
    }

    /// How far a letter leans for each point of its height.
    private static var lean: CGFloat { 0.25 }
}

/// The font files the process has read, each registered once.
private enum FontFiles {
    struct File: Sendable {
        /// The name the system draws the file by.
        let name: String
        /// Whether one file holds a range of weights.
        let isVariable: Bool
    }

    private static let files = Mutex<[URL: File?]>([:])

    /// Reads a file of a typeface, and the others with it: SwiftUI looks for the bold face of a part of a text among
    /// the fonts there are, and asks for none.
    static func read(_ url: URL, of typeface: PantrixTypeface) -> File? {
        files.withLock { files in
            if let known = files[url] { return known }
            for resource in typeface.fonts.map(\.resource) + [url] where files[resource] == nil {
                files[resource] = .some(register(resource))
            }
            return files[url] ?? nil
        }
    }

    private static func register(_ url: URL) -> File? {
        guard let descriptors = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
            let descriptor = descriptors.first,
            let name = CTFontDescriptorCopyAttribute(descriptor, kCTFontNameAttribute) as? String
        else { return nil }
        // A file that an app has registered itself is refused a second time, and is there all the same.
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        let axes = CTFontCopyVariationAxes(CTFontCreateWithFontDescriptor(descriptor, 0, nil)) as? [Any]
        return File(name: name, isVariable: axes?.isEmpty == false)
    }
}

extension Font.Weight {
    private static let numbers: [(weight: Font.Weight, number: CGFloat, ui: UIFont.Weight)] = [
        (.ultraLight, 200, .ultraLight), (.thin, 100, .thin), (.light, 300, .light), (.regular, 400, .regular),
        (.medium, 500, .medium), (.semibold, 600, .semibold), (.bold, 700, .bold), (.heavy, 800, .heavy),
        (.black, 900, .black)
    ]

    /// The weight as fonts number it, from 100 to 900.
    package var number: CGFloat { Self.numbers.first { $0.weight == self }?.number ?? 400 }

    package var uiWeight: UIFont.Weight { Self.numbers.first { $0.weight == self }?.ui ?? .regular }
}
