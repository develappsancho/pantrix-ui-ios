import PantrixFoundation
import SwiftUI

/// Where an anchored overlay goes beside what it was opened from.
struct AnchoredPlacement: Equatable {
    var side = PantrixPopoverSide.bottom
    var alignment = PantrixPopoverAlignment.center
    /// The room between the anchor and the overlay.
    var gap: CGFloat = 0
    /// The least room between the overlay and the edges of the window.
    var margin: CGFloat = 0
    /// Whether the overlay keeps the side it was given, with less room there than it would take.
    var keepsItsSide = false
    /// How tall an overlay gets while it is open that opens lower, or nought for one that stays as tall: it opens on
    /// the side that has the room for that, and does not go to the other as it grows.
    var tallest: CGFloat = 0

    /// Where the overlay stands: beside the anchor on its side, or on the other one where only that has the room, and
    /// in the room as a whole wherever that is.
    ///
    /// - Parameters:
    ///   - size: How large the overlay is.
    ///   - anchor: Where what it was opened from stands.
    ///   - room: Where the overlay may stand.
    ///   - direction: Which way the language runs.
    func origin(of size: CGSize, beside anchor: CGRect, in room: CGRect, direction: LayoutDirection) -> CGPoint {
        let across = Span(from: room.minX, to: room.maxX)
        let down = Span(from: room.minY, to: room.maxY)
        let isLeftToRight = direction == .leftToRight
        switch side {
        case .top, .bottom:
            let below = anchor.maxY + gap
            let above = anchor.minY - gap - size.height
            let isUnder = (side == .bottom) != isBetterTurned(anchor, down)
            return CGPoint(
                x: aligned(Span(from: anchor.minX, to: anchor.maxX), size.width, across, towardsEnd: isLeftToRight),
                y: placed(isUnder ? below : above, or: isUnder ? above : below, size.height, down)
            )
        case .start, .end:
            let left = anchor.minX - gap - size.width
            let right = anchor.maxX + gap
            let isOnTheLeft = (side == .start) == isLeftToRight
            return CGPoint(
                x: placed(isOnTheLeft ? left : right, or: isOnTheLeft ? right : left, size.width, across),
                y: aligned(Span(from: anchor.minY, to: anchor.maxY), size.height, down, towardsEnd: true)
            )
        }
    }

    private struct Span {
        let from: CGFloat
        let to: CGFloat
    }

    private func placed(_ preferred: CGFloat, or other: CGFloat, _ size: CGFloat, _ room: Span) -> CGFloat {
        if fits(preferred, size, room) { return preferred }
        if !keepsItsSide, fits(other, size, room) { return other }
        return inside(preferred, size, room)
    }

    /// Whether the overlay is to open on the other side of its anchor for the height it gets.
    private func isBetterTurned(_ anchor: CGRect, _ down: Span) -> Bool {
        guard tallest > 0, !keepsItsSide else { return false }
        let under = down.to - margin - anchor.maxY - gap
        let over = anchor.minY - gap - down.from - margin
        let (asked, other) = side == .bottom ? (under, over) : (over, under)
        return asked < tallest && other >= tallest
    }

    private func fits(_ place: CGFloat, _ size: CGFloat, _ room: Span) -> Bool {
        place >= room.from + margin - 0.01 && place + size <= room.to - margin + 0.01
    }

    private func aligned(_ anchor: Span, _ size: CGFloat, _ room: Span, towardsEnd: Bool) -> CGFloat {
        let place =
            switch alignment {
            case .start: towardsEnd ? anchor.from : anchor.to - size
            case .center: anchor.from + (anchor.to - anchor.from - size) / 2
            case .end: towardsEnd ? anchor.to - size : anchor.from
            }
        return inside(place, size, room)
    }

    private func inside(_ place: CGFloat, _ size: CGFloat, _ room: Span) -> CGFloat {
        let least = room.from + margin
        return min(max(place, least), max(least, room.to - margin - size))
    }
}

/// The room beside an anchor that an overlay is kept in, for one that scrolls in what is left there.
struct RoomBeside: Equatable {
    let height: CGFloat
    /// Whether it is under the anchor.
    let isUnder: Bool

    /// The least room an overlay needs beside its anchor.
    struct Least: Equatable {
        /// To open on a side.
        var toTakeASide: CGFloat
        /// To stay on the side it is on, as the keyboard comes up.
        var toStay: CGFloat
    }

    /// The room under the anchor where there is enough, over it where only there is, or nil where neither side has it.
    ///
    /// - Parameters:
    ///   - anchor: Where the anchor stands.
    ///   - room: Where the overlay may stand.
    ///   - clear: The gap and the margin.
    ///   - least: The least the overlay needs.
    ///   - wasUnder: The side it is on, or nil as it opens.
    init?(anchor: CGRect, room: CGRect, clear: CGFloat, least: Least, wasUnder: Bool?) {
        let under = room.maxY - anchor.maxY - clear
        let above = anchor.minY - room.minY - clear
        let needed = wasUnder == nil ? least.toTakeASide : min(least.toTakeASide, least.toStay)
        if wasUnder == false, above >= needed {
            (height, isUnder) = (above, false)
        } else if under >= needed {
            (height, isUnder) = (under, true)
        } else if above >= needed {
            (height, isUnder) = (above, false)
        } else {
            return nil
        }
    }
}
