import PantrixFoundation
import SwiftUI

/// The two halves of a room that a fold parts, on each side of the room the fold is to be left.
struct FoldHalves: Equatable {
    /// The half on the left, or the one above.
    let first: CGRect
    /// The half on the right, or the one below.
    let second: CGRect
    /// Whether the fold runs from top to bottom.
    let isUpright: Bool

    /// The halves a room is parted in by the first of some folds that runs through it, or nil where none does.
    init?(of room: CGRect, folds: [PantrixWindowFold]) {
        for fold in folds where fold.isSeparating {
            let (bounds, strip) = (fold.bounds, fold.clearance)
            if fold.orientation == .vertical {
                guard bounds.minX > room.minX, bounds.maxX < room.maxX, bounds.minY < room.maxY,
                    bounds.maxY > room.minY
                else { continue }
                first = CGRect(
                    x: room.minX,
                    y: room.minY,
                    width: max(0, strip.minX - room.minX),
                    height: room.height
                )
                second = CGRect(
                    x: min(strip.maxX, room.maxX),
                    y: room.minY,
                    width: max(0, room.maxX - strip.maxX),
                    height: room.height
                )
                isUpright = true
                return
            }
            guard bounds.minY > room.minY, bounds.maxY < room.maxY, bounds.minX < room.maxX, bounds.maxX > room.minX
            else { continue }
            first = CGRect(x: room.minX, y: room.minY, width: room.width, height: max(0, strip.minY - room.minY))
            second = CGRect(
                x: room.minX,
                y: min(strip.maxY, room.maxY),
                width: room.width,
                height: max(0, room.maxY - strip.maxY)
            )
            isUpright = false
            return
        }
        return nil
    }

    /// The half a line of text starts at, or the one above.
    func leading(_ direction: LayoutDirection) -> CGRect { isUpright && direction == .rightToLeft ? second : first }

    /// The half a line of text ends at, or the one below.
    func trailing(_ direction: LayoutDirection) -> CGRect { isUpright && direction == .rightToLeft ? first : second }

    /// The half a point is in, or nil for one on the fold.
    func holding(_ point: CGPoint) -> CGRect? {
        first.contains(point) ? first : second.contains(point) ? second : nil
    }

    /// The half that holds the most of something, or nil where it stands beside both.
    func holdingMost(of rect: CGRect) -> CGRect? {
        func shared(_ half: CGRect) -> CGFloat {
            isUpright
                ? min(rect.maxX, half.maxX) - max(rect.minX, half.minX)
                : min(rect.maxY, half.maxY) - max(rect.minY, half.minY)
        }
        let (inFirst, inSecond) = (shared(first), shared(second))
        guard inFirst > 0 || inSecond > 0 else { return nil }
        return inSecond > inFirst ? second : first
    }
}
