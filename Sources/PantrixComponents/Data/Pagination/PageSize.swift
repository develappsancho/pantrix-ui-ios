import PantrixFoundation
import SwiftUI

/// Chooses how many rows a page of a list shows: the words "Per page" and, beside them, a select of sizes.
///
/// It stands beside a `PantrixPagination` in a table's foot. A `pageSize` that is none of `pageSizes`, as one kept from
/// an earlier visit may be, is shown as the choice all the same, and is listed before the first that is larger. The
/// select is as wide as the longest of its sizes needs, so that the row stands still as the choice changes.
///
/// ```swift
/// PantrixPageSize(pageSize: $pageSize, tagKey: "orders")
/// ```
public struct PantrixPageSize: View {
    /// The sizes that are offered where none are given.
    public static let defaultPageSizes = [10, 25, 50, 100]

    private var around = Surroundings()
    @Binding private var pageSize: Int
    private let pageSizes: [Int]
    private let label: String?
    private let tagKey: String?

    /// - Parameters:
    ///   - pageSize: How many rows a page shows.
    ///   - pageSizes: The sizes to choose from, in the order they are listed: `defaultPageSizes` unless given. There is
    ///     one at the least, and each is a row or more.
    ///   - label: The words before the select, and its name for a screen reader: the theme's "Per page" unless given.
    ///   - tagKey: The row's automation key: it is `PageSize_<tagKey>`, its words `Text_label` inside it, and the
    ///     select `Select_<tagKey>_page_size`.
    public init(
        pageSize: Binding<Int>,
        pageSizes: [Int] = PantrixPageSize.defaultPageSizes,
        label: String? = nil,
        tagKey: String? = nil
    ) {
        precondition(
            !pageSizes.isEmpty && pageSizes.allSatisfy { $0 >= 1 },
            "A page's size is chosen from one size at the least, each of one row or more: \(pageSizes)"
        )
        _pageSize = pageSize
        self.pageSizes = pageSizes
        self.label = label
        self.tagKey = tagKey
    }

    public var body: some View {
        let strings = around.theme.strings
        let words = label ?? strings.perPage
        let tag = around.tag("PageSize", tagKey)
        WordsBesideAControl(words: words, tag: tag) {
            PantrixSelect(
                options: Self.listed(pageSizes, with: pageSize).map {
                    PantrixSelectOption(value: $0, label: strings.number($0), tagKey: "\($0)")
                },
                selected: Binding {
                    pageSize
                } set: { size in
                    guard size != pageSize else { return }
                    around.track("PageSize", "select", tag: tag, props: ["size": "\(size)"])
                    pageSize = size
                },
                accessibilityLabel: words,
                tagKey: tagKey.map { derivedTagKey($0, part: "page_size") }
            )
            .fixedSize(horizontal: true, vertical: false)
            .reported(as: "PageSize", tag: tag, itself: "select")
        }
    }

    /// The sizes a select lists while one is chosen: each once, in the order they are given, and the chosen one where
    /// it is none of them, before the first that is larger or after them all.
    static func listed(_ sizes: [Int], with chosen: Int) -> [Int] {
        var seen = Set<Int>()
        var listed = sizes.filter { seen.insert($0).inserted }
        if !seen.contains(chosen) { listed.insert(chosen, at: listed.firstIndex { $0 > chosen } ?? listed.count) }
        return listed
    }
}
