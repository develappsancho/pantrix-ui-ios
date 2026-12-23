import CoreGraphics
import SwiftUI
import UIKit

/// A picture as its pixels, a pixel a point, to be kept in a file and laid over another.
nonisolated struct Picture {
    let width: Int
    let height: Int
    /// Red, green, blue and alpha of each pixel, the first row first.
    private(set) var bytes: [UInt8]

    /// Draws a view.
    @MainActor
    init?(of view: some View) {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 1
        renderer.isOpaque = true
        guard let image = renderer.cgImage else { return nil }
        self.init(image)
    }

    /// Draws a view with fields of the system's own, which are drawn in a window alone.
    ///
    /// - Parameter width: The view's width. It is as tall as it wants to be.
    @MainActor
    init?(ofFieldsIn view: some View, width: CGFloat) async {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return nil }
        let window = UIWindow(windowScene: scene)
        let height = Box(CGFloat(1000))
        let host = UIHostingController(
            rootView: view.onGeometryChange(for: CGFloat.self, of: \.size.height) { height.value = $0 }
                .frame(maxHeight: .infinity, alignment: .top)
        )
        host.safeAreaRegions = []
        host.traitOverrides.displayScale = 1
        window.traitOverrides.displayScale = 1
        window.frame = CGRect(x: 0, y: 0, width: width, height: height.value)
        window.rootViewController = host
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        // A text that is set smaller to fit is measured once it is laid out, and the scene is as tall as it is then.
        for _ in 0..<4 {
            window.layoutIfNeeded()
            try? await Task.sleep(for: .milliseconds(20))
            window.frame.size.height = height.value.rounded()
        }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        format.preferredRange = .standard
        // The layers and not the screen: iOS leaves a password out of a picture of the screen.
        let image = UIGraphicsImageRenderer(size: window.frame.size, format: format).image {
            window.layer.render(in: $0.cgContext)
        }
        guard let drawn = image.cgImage else { return nil }
        self.init(drawn)
    }

    /// Reads a picture out of a file, or gives nil where there is none.
    init?(at url: URL) {
        guard let data = try? Data(contentsOf: url), let image = UIImage(data: data)?.cgImage else { return nil }
        self.init(image)
    }

    private init?(_ image: CGImage) {
        width = image.width
        height = image.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        guard let context = Self.context(&bytes, width, height) else { return nil }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        self.bytes = bytes
    }

    /// The picture as a file's content.
    var png: Data? {
        var bytes = bytes
        return Self.context(&bytes, width, height)?.makeImage().flatMap { UIImage(cgImage: $0).pngData() }
    }

    private static func context(_ bytes: UnsafeMutablePointer<UInt8>, _ width: Int, _ height: Int) -> CGContext? {
        CGContext(
            data: bytes,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        )
    }

    /// How far a pixel is from another picture's: the most of its three colours, from 0 to 255.
    private func distance(to other: Picture, x: Int, y: Int) -> Int {
        let (own, its) = ((y * width + x) * 4, (y * other.width + x) * 4)
        return (0..<3).map { abs(Int(bytes[own + $0]) - Int(other.bytes[its + $0])) }.max() ?? 0
    }

    /// The share of the pixels that are further from another picture's than something, over the room both have.
    ///
    /// - Parameters:
    ///   - other: The picture to lay it over.
    ///   - least: The distance from which on a pixel counts as another one.
    ///   - reach: How many pixels up and down a like one is looked for, which leaves out what has only moved a little.
    func share(from other: Picture, further least: Int, reach: Int = 0) -> Double {
        let (columns, rows) = (min(width, other.width), min(height, other.height))
        var count = 0
        for y in 0..<rows {
            for x in 0..<columns where isFar(x, y, from: other, x, y, least) {
                let near = max(0, y - reach)...min(other.height - 1, y + reach)
                let across = max(0, x - 1)...min(other.width - 1, x + 1)
                let hasMoved =
                    reach > 0
                    && near.contains { row in
                        across.contains { !isFar(x, y, from: other, $0, row, least) }
                    }
                if !hasMoved { count += 1 }
            }
        }
        return Double(count) / Double(max(1, columns * rows))
    }

    /// How many squares of a grid hold something here and nothing in another picture, or the other way round: a word or
    /// an icon that is missing is a small share of a picture, and is all of its square.
    ///
    /// - Parameters:
    ///   - other: The picture to lay it over.
    ///   - reach: How far round the square the other is looked through, which leaves out what has only moved a little.
    func gaps(beside other: Picture, reach: Int) -> Int {
        let side = 16
        var count = 0
        for y in stride(from: 0, to: min(height, other.height) - side, by: side) {
            for x in stride(from: 0, to: min(width, other.width) - side, by: side) {
                let square = (x..<x + side, y..<y + side)
                let around = (x - reach..<x + side + reach, y - reach..<y + side + reach)
                let isMissingThere = contrast(square) > 96 && other.contrast(around) < 24
                if isMissingThere || (other.contrast(square) > 96 && contrast(around) < 24) { count += 1 }
            }
        }
        return count
    }

    /// The most that one of the three colours changes in a part of the picture.
    private func contrast(_ part: (columns: Range<Int>, rows: Range<Int>)) -> Int {
        var most = 0
        let columns = part.columns.clamped(to: 0..<width)
        for colour in 0..<3 {
            var (least, greatest) = (UInt8.max, UInt8.min)
            for y in part.rows.clamped(to: 0..<height) {
                for x in columns {
                    let value = bytes[(y * width + x) * 4 + colour]
                    (least, greatest) = (min(least, value), max(greatest, value))
                }
            }
            most = max(most, Int(greatest) - Int(least))
        }
        return most
    }

    private func isFar(_ x: Int, _ y: Int, from other: Picture, _ column: Int, _ row: Int, _ least: Int) -> Bool {
        let (own, its) = ((y * width + x) * 4, (row * other.width + column) * 4)
        for colour in 0..<3 where abs(Int(bytes[own + colour]) - Int(other.bytes[its + colour])) > least { return true }
        return false
    }

    /// This picture, another and what sets them apart, side by side, for a person to look at.
    func beside(_ other: Picture) -> Picture {
        let gap = 8
        var all = self
        let (columns, rows) = (max(width, other.width), max(height, other.height))
        all = Picture(blank: columns * 3 + gap * 2, rows)
        for y in 0..<rows {
            for x in 0..<columns {
                let own = x < width && y < height
                let its = x < other.width && y < other.height
                if own { all.set(x, y, pixel(x, y)) }
                if its { all.set(columns + gap + x, y, other.pixel(x, y)) }
                let far = own && its ? distance(to: other, x: x, y: y) : 255
                all.set((columns + gap) * 2 + x, y, [255, UInt8(255 - far), UInt8(255 - far), 255])
            }
        }
        return all
    }

    private init(blank width: Int, _ height: Int) {
        self.width = width
        self.height = height
        bytes = [UInt8](repeating: 128, count: width * height * 4)
    }

    private func pixel(_ x: Int, _ y: Int) -> [UInt8] {
        let start = (y * width + x) * 4
        return Array(bytes[start..<(start + 4)])
    }

    private mutating func set(_ x: Int, _ y: Int, _ pixel: [UInt8]) {
        let start = (y * width + x) * 4
        bytes.replaceSubrange(start..<(start + 4), with: pixel)
    }
}
