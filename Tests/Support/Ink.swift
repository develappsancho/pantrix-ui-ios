import SwiftUI
import UIKit

/// What a view draws, pixel by pixel, for a test to look at.
struct Ink {
    let width: Int
    let height: Int
    /// How dark each pixel is, the first row first: 0 for white, 255 for black.
    private let darkness: [UInt8]

    /// Draws a view on white, a pixel a point.
    init?(@ViewBuilder of content: () -> some View) {
        let renderer = ImageRenderer(content: content().background(.white).environment(\.colorScheme, .light))
        renderer.scale = 1
        guard let image = renderer.cgImage else { return nil }
        width = image.width
        height = image.height
        var lightness = [UInt8](repeating: 0, count: width * height)
        let context = CGContext(
            data: &lightness,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width,
            space: CGColorSpaceCreateDeviceGray(),
            bitmapInfo: CGImageAlphaInfo.none.rawValue
        )
        guard let context else { return nil }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        darkness = lightness.map { 255 - $0 }
    }

    /// Whether something is drawn at a point.
    func isDark(_ x: Int, _ y: Int) -> Bool { darkness[y * width + x] > 25 }

    /// Where the drawn part stands.
    var bounds: CGRect {
        let columns = (0..<width).filter { x in (0..<height).contains { isDark(x, $0) } }
        let rows = (0..<height).filter { y in (0..<width).contains { isDark($0, y) } }
        guard let left = columns.first, let right = columns.last, let top = rows.first, let bottom = rows.last else {
            return .null
        }
        return CGRect(x: left, y: top, width: right - left + 1, height: bottom - top + 1)
    }

    /// Whether another drawing is the same but for the edges' smoothing.
    func isSame(as other: Ink) -> Bool {
        width == other.width && height == other.height
            && zip(darkness, other.darkness).allSatisfy { abs(Int($0) - Int($1)) < 40 }
    }

    /// The drawing seen in a mirror.
    var mirrored: Ink {
        Ink(
            width: width,
            height: height,
            darkness: (0..<height).flatMap { darkness[($0 * width)..<(($0 + 1) * width)].reversed() }
        )
    }

    private init(width: Int, height: Int, darkness: [UInt8]) {
        self.width = width
        self.height = height
        self.darkness = darkness
    }
}
