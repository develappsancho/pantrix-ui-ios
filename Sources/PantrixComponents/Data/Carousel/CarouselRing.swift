import CoreGraphics

/// How a carousel's slides stand in the pages it scrolls through.
///
/// In a row a slide is the page of its own number. In a ring, where the last slide goes on to the first, there are more
/// pages than a reader turns and the slides stand in them over and over. A ring of one slide has nowhere to go round
/// to, and is a row.
struct CarouselRing: Hashable {
    let count: Int
    let loop: Bool

    /// How many times the slides stand in a ring's pages.
    private static let rounds = 2000

    var turns: Bool { loop && count > 1 }
    var pages: Int { turns ? count * Self.rounds : count }

    /// The slide that stands in a page.
    func slide(of page: Int) -> Int { turns ? page % count : page }

    /// The page a carousel begins on for a slide: in a ring, far from either end.
    func page(of slide: Int) -> Int { turns ? count * (Self.rounds / 2) + slide : slide }

    /// The page to turn to for a slide from another page.
    ///
    /// In a ring it is the nearest one, and the one ahead where two are as near; or the nearest ahead or behind where
    /// the carousel was asked for the slide by a step, so that the slides go the way the reader sent them.
    ///
    /// - Parameters:
    ///   - slide: The slide to go to.
    ///   - page: The page to go from.
    ///   - way: More than nought for a step on, less for a step back, and nought for neither.
    func page(of slide: Int, from page: Int, by way: Int) -> Int {
        guard turns else { return slide }
        let ahead = ((slide - self.slide(of: page)) % count + count) % count
        if ahead == 0 { return page }
        if way > 0 { return page + ahead }
        if way < 0 { return page + ahead - count }
        return page + (ahead * 2 <= count ? ahead : ahead - count)
    }

    /// The slide some steps on from one, or back: round the ring, and no further than an end of a row.
    func beside(_ slide: Int, steps: Int) -> Int {
        turns ? ((slide + steps) % count + count) % count : min(max(0, slide + steps), max(0, count - 1))
    }

    /// The slide whose dot is so far along the row of them, a share of it, each in the middle of an even part: the
    /// first or the last for a place past the row's ends.
    func dot(at share: CGFloat) -> Int { min(max(0, Int((share * CGFloat(count)).rounded(.down))), max(0, count - 1)) }
}
