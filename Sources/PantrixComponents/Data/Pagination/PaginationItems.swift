import CoreGraphics

/// How many pages a row of numbers shows beside the page on screen and at each of its ends.
struct PaginationFold: Hashable {
    var siblings: Int
    var boundaries: Int

    /// What a row that folds its pages has beside its ends and the pages round the page on screen: it, and two gaps.
    static let unfolded = 3

    /// How many items a row of pages has when it is folded so, as many on every page.
    func count(of pages: Int) -> Int { min(pages, boundaries * 2 + siblings * 2 + Self.unfolded) }

    /// The items of a row of numbers, in order: a page's number, and nil where pages are folded into a gap.
    ///
    /// The first and the last `boundaries` pages are always there, and `siblings` pages on each side of the page. A gap
    /// stands for two pages or more: a single page between the ones shown is shown itself. Once there are enough pages
    /// to fold, the list is as long whichever page is on screen.
    func items(page: Int, of pages: Int) -> [Int?] {
        let firstOfTheEnd = max(pages - boundaries + 1, boundaries + 1)
        let end = firstOfTheEnd > pages ? [] : Array(firstOfTheEnd...pages)
        // The pages round the one on screen, held away from both ends by the pages kept there, and as many near an end
        // as in the middle.
        let start = max(min(page - siblings, pages - boundaries - siblings * 2 - 1), boundaries + 2)
        let last = min(
            max(page + siblings, boundaries + siblings * 2 + 2),
            end.isEmpty ? pages - 1 : firstOfTheEnd - 2
        )
        var items: [Int?] = boundaries > 0 ? Array(1...boundaries) : []
        if start > boundaries + 2 {
            items.append(nil)
        } else if boundaries + 1 < pages - boundaries {
            items.append(boundaries + 1)
        }
        if start <= last { items += Array(start...last) }
        if last < pages - boundaries - 1 {
            items.append(nil)
        } else if pages - boundaries > boundaries {
            items.append(pages - boundaries)
        }
        return items + end
    }

    /// This fold and the narrower ones after it, each a step: fewer pages beside the page on screen, and with none of
    /// them fewer at the ends, down to one.
    ///
    /// - Parameter pages: How many pages there are: a row that shows them all has nothing to fold further than that.
    func narrower(than pages: Int) -> [PaginationFold] {
        let beside = stride(from: siblings, through: 0, by: -1).map {
            PaginationFold(siblings: $0, boundaries: boundaries)
        }
        let ends = stride(from: boundaries - 1, through: 1, by: -1).map { PaginationFold(siblings: 0, boundaries: $0) }
        var counts = Set<Int>()
        return (beside + ends).filter { counts.insert($0.count(of: pages)).inserted }
    }
}

/// A button of a row of pages besides their numbers, by the name it is tagged and reported with.
enum PaginationStep: String {
    case first
    case previous
    case next
    case last

    /// Whether it goes towards the first page.
    var isBack: Bool { self == .first || self == .previous }
}

/// What of a row of pages the keyboard's focus can be on.
enum PaginationStop: Hashable {
    case step(PaginationStep)
    case page(Int)

    /// What the focus goes to from here on a page, or nil where it stays: a button at the end it goes towards can no
    /// longer be pressed, and would drop it. The page on screen takes it, and in a row without numbers the button on
    /// the other side.
    func onward(at page: Int, of pages: Int, isNumbered: Bool) -> PaginationStop? {
        guard case .step(let step) = self, page == (step.isBack ? 1 : pages) else { return nil }
        if isNumbered { return .page(page) }
        return pages > 1 ? .step(step.isBack ? .next : .previous) : nil
    }
}
