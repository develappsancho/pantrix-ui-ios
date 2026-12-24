import PantrixFoundation
import SwiftUI

/// The parts a carousel lays out: its slides, and what stands under them or over them.
enum CarouselPart: LayoutValueKey {
    case slides
    case previous
    case middle
    case next

    static let defaultValue = CarouselPart.slides
}

/// The height the slides have to be laid out in, which each of them is measured by.
@MainActor
final class CarouselRoom {
    nonisolated(unsafe) var height: CGFloat?
}

/// Lays a carousel out: its slides, and its two buttons and what stands between them. Under the slides those are a row
/// of their own; over them they take no room.
struct CarouselLayout: Layout {
    let spacing: CGFloat
    let isOverlaid: Bool
    /// How tall the slide on screen is, or on the way to another as much of the way as is gone, once it is known.
    let tall: CGFloat?
    let room: CarouselRoom

    private func size(_ part: CarouselPart, in subviews: Subviews, _ proposal: ProposedViewSize) -> CGSize {
        subviews.first { $0[CarouselPart.self] == part }?.sizeThatFits(proposal) ?? .zero
    }

    /// How tall what stands under the slides is.
    private func foot(_ subviews: Subviews, _ width: CGFloat?) -> CGFloat {
        guard !isOverlaid, subviews.count > 1 else { return 0 }
        let row = subviews.dropFirst().map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
        return spacing + (row.max() ?? 0)
    }

    /// How tall the slides are in a width, and no taller than what is left of the height the carousel has.
    private func slides(_ subviews: Subviews, _ proposal: ProposedViewSize, _ foot: CGFloat) -> CGFloat {
        room.height = proposal.height.flatMap { $0.isFinite ? max(0, $0 - foot) : nil }
        let whole = size(.slides, in: subviews, ProposedViewSize(width: proposal.width, height: room.height)).height
        return min(tall ?? whole, room.height ?? .infinity)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let foot = foot(subviews, proposal.width)
        let width = proposal.width ?? size(.slides, in: subviews, .unspecified).width
        return CGSize(width: width, height: slides(subviews, proposal, foot) + foot)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let foot = foot(subviews, bounds.width)
        let slides = CGSize(width: bounds.width, height: max(0, bounds.height - foot))
        let within = ProposedViewSize(width: bounds.width, height: isOverlaid ? slides.height : nil)
        let (previous, next) = (size(.previous, in: subviews, within), size(.next, in: subviews, within))
        for part in subviews {
            switch part[CarouselPart.self] {
            case .slides:
                part.place(at: bounds.origin, proposal: ProposedViewSize(slides))
            case .previous, .next:
                let isNext = part[CarouselPart.self] == .next
                let (own, inset) = (isNext ? next : previous, isOverlaid ? spacing : 0)
                part.place(
                    at: CGPoint(
                        x: isNext ? bounds.maxX - inset - own.width : bounds.minX + inset,
                        y: middle(bounds, slides, foot)
                    ),
                    anchor: .leading,
                    proposal: within
                )
            case .middle:
                // It has the room the buttons leave, and is not written over them where it is long.
                let between = isOverlaid ? bounds.width : max(0, bounds.width - previous.width - next.width)
                part.place(
                    at: CGPoint(
                        x: bounds.midX,
                        y: isOverlaid ? bounds.minY + slides.height - spacing : middle(bounds, slides, foot)
                    ),
                    anchor: isOverlaid ? .bottom : .center,
                    proposal: ProposedViewSize(width: between, height: within.height)
                )
            }
        }
    }

    /// The middle of the row under the slides, or half way up the slides.
    private func middle(_ bounds: CGRect, _ slides: CGSize, _ foot: CGFloat) -> CGFloat {
        isOverlaid ? bounds.minY + slides.height / 2 : bounds.minY + slides.height + spacing + (foot - spacing) / 2
    }
}

/// A slide, measured by the height the slides have and not by the one they were given last, and at the top of it.
struct SlideRoom: Layout {
    let room: CarouselRoom

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        subviews.first?.sizeThatFits(ProposedViewSize(width: proposal.width, height: room.height)) ?? .zero
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
    }
}
