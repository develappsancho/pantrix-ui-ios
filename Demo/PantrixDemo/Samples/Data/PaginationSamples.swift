import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The row that moves between the pages of a long list or a table: previous, the pages by their numbers, and next. It
/// stands under the results of a search, a table of orders or an archive.
///
/// Which page is on screen is the screen's state: the row is given a binding to the number of the page on screen
/// (`page`, counted from one) and how many pages there are (`pageCount`); when a page is asked for, its number is
/// written into the binding. The row keeps nothing by itself: it shows the page `page` says.
///
/// The numbers stay as long as they fit in the row. In a place too narrow for them the row shows fewer numbers first;
/// where no row of numbers fits, on a phone held upright or in a table's narrow foot, it is laid out as previous, "Page
/// 3 of 10" and next; with its numbers again once it has the room.
///
/// In a table's foot its two companions stand beside it: `PantrixPageSize` chooses how many rows a page shows, and
/// `PantrixPageJump` goes to the page whose number is typed.
///
/// - **Numbers and gaps.** The first and the last `boundaryCount` pages are shown, and `siblingCount` pages on each
///   side of the page on screen; those between them fold into a gap of three dots. Each is one unless given. A gap
///   stands for two pages at the least: where a single page is left in between, that page itself is shown. Once there
///   are enough pages to fold, the row has as many items whichever page is on screen: near an end, more pages stand on
///   that side.
/// - **In a narrow place.** A row too narrow for its numbers folds step by step: first it shows fewer pages beside the
///   page on screen, as many as fit; if that does not fit either, fewer pages at its ends, down to one. Where no row of
///   numbers fits it is laid out as previous, "Page 3 of 10" and next. The room is asked for the page on which the row
///   is widest: the row folds the same way on every page, and its layout does not change as the page moves. How it is
///   laid out is decided by the width left to the row, not by the window. `PantrixPaginationLayout.compact` asks for
///   the short row at every width. In a place narrower than its buttons the short row is drawn smaller, and is not cut.
/// - **First and last page.** `firstAndLast: true` puts one more button outside previous and outside next: one goes to
///   the first page, the other to the last. On the first page the two buttons at the start cannot be pressed, nor the
///   two at the end on the last page. Four buttons leave less room for the numbers.
/// - **The page on screen.** It is told by its fill and is no button: a press on it does nothing.
/// - **The ends.** Previous cannot be pressed on the first page, nor next on the last. A `page` outside the pages is
///   taken as the nearest page. A `pageCount` under one is taken as one: a list with nothing in it has one page, an
///   empty one, and the row's arrows cannot be pressed.
/// - **A row that cannot be pressed.** `.disabled(true)` turns the whole row off: no part of it can be pressed, and the
///   row is drawn in the theme's disabled colours.
/// - **Keyboard.** With Full Keyboard Access the numbers and the arrows are each a stop of their own, and the space bar
///   presses them. The page on screen is a stop too: on a page opened by the keyboard the focus stays where it is. An
///   arrow that has come to the last page, or the first, can no longer be pressed, and gives its focus to the page on
///   screen; in the short row, to the arrow on the other side.
/// - **Sizes.** `PantrixPaginationStyle.itemSize` is the size of a number, of previous and of next: 36 points. A number
///   too long for it makes its item wider; the icon of previous and of next is 4 points more than half the item.
///   `itemShape` gives the corners, fully round unless given. `itemGap` is the room between two neighbours, and follows
///   the density. The 44 points a finger needs are kept free around every item; the row is as wide as its items, and at
///   least as tall as that.
/// - **Type.** `textStyle` is the text style of the numbers and of the short row's words, the theme's `label` style
///   unless given. A style that makes an item larger does not make its text larger: a large item is given a large type
///   too.
/// - **Digits.** The numbers, the numbers in the short row's words and the numbers in the names said by VoiceOver are
///   written in the digits of the theme's language: in Arabic digits in the Arabic pack. `page` is the same number in
///   every language.
/// - **Colours.** `PantrixPaginationColors` paints the numbers and the short row's words (`content`), previous, next
///   and the gaps' marks (`control`), and the fill and the number of the page on screen (`selectedContainer`,
///   `selectedContent`) one by one. On a fill, all of a row that is given no colour is in the colour that is written on
///   the fill; the page on screen is told by its fill, a share of that colour.
/// - **VoiceOver.** A number is a button named by the page it opens: "Page 4". The page on screen is no button: it is
///   read with the value "Current page". The gaps are not read. The buttons that go to the first and the last page are
///   named "First page" and "Last page". The row is a group named "Pagination".
/// - **Right to left.** In languages read from right to left the row starts on the right, and the arrows turn round.
/// - **Page size.** `PantrixPageSize` is the words "Per page" and, beside them, a select of sizes. The size that is
///   chosen is its caller's: `pageSize` is a binding to it, and another size that is chosen is written there; choosing
///   the chosen size again writes nothing. The sizes are 10, 25, 50 and 100 unless given
///   (`PantrixPageSize.defaultPageSizes`); `pageSizes` gives others. A `pageSize` that is none of the sizes is shown as
///   chosen too, and stands in the list before the first size larger than itself. The select is as wide as the longest
///   size needs: the row stands still as the choice changes.
/// - **Go to page.** `PantrixPageJump` is the words "Go to page" and, beside them, a short field. The return key
///   reports the page that was typed through `onPageChange` and empties the field, which keeps the focus: the next
///   number is typed without another press. A number outside the pages is taken as the nearest page; an empty field
///   reports nothing. The field takes digits alone, those of any script, and holds as many digits as the last page's
///   number has.
/// - **The companions' words.** In both the words stand before the control, on the side where the row starts, and are
///   for the eye: VoiceOver is given one control, named by those words. `label` changes the words. In a narrow place
///   the words give way and the control does not. `.disabled(true)` writes the words in the disabled text colour and
///   turns the control off.
/// - **Automation.** A row given a `tagKey` is `Pagination_<tagKey>`, and its parts are named inside it:
///   `Pagination_orders.Page_4`, `Pagination_orders.Step_previous`, `Pagination_orders.Step_next`,
///   `Pagination_orders.Step_first`, `Pagination_orders.Step_last`, and the short row's words
///   `Pagination_orders.Text_position`. Every page that is asked for is reported as `select`, with its number and with
///   what asked for it (`page`, `previous`, `next`, `first`, `last`). The companions are `PageSize_<tagKey>` and
///   `PageJump_<tagKey>`; the select in one carries the tag `Select_<tagKey>_page_size`, the field in the other
///   `TextField_<tagKey>_page_jump`.
enum PaginationSamples: DemoSamples {
    static let api = [
        "PantrixPagination", "PantrixPageSize", "PantrixPageJump", "PantrixPaginationStyle",
        "PantrixPaginationLayout", "PantrixPaginationColors"
    ]

    static let examples = [
        DemoExample("Moving between pages") { PaginationPlainSample() },
        DemoExample("A list shown a page at a time") { PaginationOrdersSample() },
        DemoExample("How many pages beside the one on screen and at the ends") { PaginationSiblingsSample() },
        DemoExample("With buttons that go to the first and the last page") { PaginationFirstLastSample() },
        DemoExample("Where it is too narrow for the numbers") { PaginationNarrowSample() },
        DemoExample("The short row at every width") { PaginationCompactSample() },
        DemoExample("A row that cannot be pressed while the list loads") { PaginationDisabledSample() },
        DemoExample("In a table's foot: page size and go to page") { PaginationFootSample() },
        DemoExample("In Arabic: a row that starts on the right, and Arabic digits") { PaginationArabicSample() },
        DemoExample("With its own colours, and on a fill") { PaginationOwnColorsSample() },
        DemoExample("Sizes and shape") { PaginationSizesSample() }
    ]
}

/// At its plainest: a binding to the page on screen (`page`) and how many pages there are (`pageCount`). Which page the
/// app is on is the screen's state; the row does not hold it: it writes the number of the page that was asked for into
/// the binding, and shows the page the binding says. What is to happen as the page changes is said with
/// `onChange(of:)`.
///
/// Press a number, or one of the arrows at the two ends: the page that was asked for is written on the card's "Last
/// event" line. The page on screen has a fill and is no button: a press on it does nothing. Previous cannot be pressed
/// on the first page, nor next on the last.
///
/// There are ten pages: the row shows the first and the last, the one on screen and the ones on its two sides, and
/// folds those between into a gap of three dots. On a phone held upright that much does not fit. There the row, by the
/// phone's width, either shows fewer numbers or is in its short form: previous, "Page 1 of 10" and next.
private struct PaginationPlainSample: View {
    @Environment(\.exampleLog) private var log
    @State private var page = 1

    var body: some View {
        PantrixPagination(page: $page, pageCount: 10, tagKey: "plain")
            .onChange(of: page) { log(String(localized: "Page \(page) was asked for")) }
    }
}

/// A list of forty-eight orders, five to a page: that makes ten pages, with three orders left for the last. The number
/// of pages is worked out from the list itself. The row only says which page was asked for; showing that page's orders
/// is the screen's work.
///
/// Press next, or a number where the numbers fit: the list goes to that page's orders, and the text under it says which
/// orders are shown. Go to the last page: there are three orders there, and next cannot be pressed.
///
/// The list is five orders tall on every page: on the last page the two rows that have no order stand empty. Had the
/// list grown shorter, the row under it would have moved up, out from under the finger that pressed it.
private struct PaginationOrdersSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var page = 1
    private let perPage = 5

    var body: some View {
        let first = (page - 1) * perPage + 1
        let last = min(page * perPage, OrderRows.count)
        OrderRows(first: first, last: last, rows: perPage, tagKey: "order")
        PantrixText(
            String(localized: "\(first)–\(last) of \(OrderRows.count) orders"),
            color: theme.colors.textSecondary,
            tagKey: "orders_shown"
        )
        PantrixPagination(page: $page, pageCount: (OrderRows.count + perPage - 1) / perPage, tagKey: "orders")
    }
}

/// The orders of a page, from `first` to `last`: each a row, with a line between two of them. The list is `rows` rows
/// tall on every page: a row that has no order is not seen, and keeps its place.
private struct OrderRows: View {
    /// How many orders the list has.
    static let count = 48

    @Environment(\.pantrixTheme) private var theme
    let first: Int
    let last: Int
    let rows: Int
    let tagKey: String

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            VStack(spacing: 0) {
                ForEach(first..<first + rows, id: \.self) { order in
                    VStack(spacing: 0) {
                        if order > first { PantrixHorizontalDivider() }
                        HStack(spacing: theme.spacing.md) {
                            PantrixText(
                                String(localized: "Order #\(String(4800 + order))"),
                                tagKey: "\(tagKey)_\(order)"
                            )
                            .frame(maxWidth: .infinity, alignment: .leading)
                            PantrixText(
                                String(localized: "Items: \(1 + order % 4)"),
                                color: theme.colors.textSecondary
                            )
                        }
                        .padding(theme.spacing.md)
                    }
                    .opacity(order <= last ? 1 : 0)
                    .accessibilityHidden(order > last)
                }
            }
        }
    }
}

/// `siblingCount` says how many pages are shown on each side of the page on screen, and `boundaryCount` how many at
/// each end of the row; each is one unless given. Four rows of twenty pages show the same page: press a page in one of
/// them, and all four go there.
///
/// The first row is given neither. The second shows two pages on each side of the page on screen, and the third two
/// pages at each end. In the last one both are zero: only the page on screen is left in the middle, and the others are
/// reached by the arrows.
///
/// A row has as many items whichever page is on screen. Press 1 in the first row: at an end one of the gaps goes, and
/// the pages at that end take its place; in the last row the second page stands beside the first.
///
/// The rows are in a `ScrollView` that scrolls sideways: there the width has no end, and the rows keep their numbers on
/// a narrow screen too.
private struct PaginationSiblingsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var page = 10

    var body: some View {
        let secondary = theme.colors.textSecondary
        ScrollView(.horizontal) {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                PantrixText(
                    String(localized: "Neither is given: one page on each side, one at each end"),
                    color: secondary
                )
                PantrixPagination(page: $page, pageCount: 20, tagKey: "around_usual")
                PantrixText("siblingCount: 2", color: secondary)
                PantrixPagination(page: $page, pageCount: 20, siblingCount: 2, tagKey: "around_siblings")
                PantrixText("boundaryCount: 2", color: secondary)
                PantrixPagination(page: $page, pageCount: 20, boundaryCount: 2, tagKey: "around_boundaries")
                PantrixText("siblingCount: 0, boundaryCount: 0", color: secondary)
                PantrixPagination(
                    page: $page,
                    pageCount: 20,
                    siblingCount: 0,
                    boundaryCount: 0,
                    tagKey: "around_none"
                )
            }
        }
    }
}

/// `firstAndLast: true` puts one more button outside previous and outside next: one goes to the first page, the other
/// to the last. It is for going from one end to the other in one press, in a list of many pages such as an archive.
///
/// Press the last page button: the row goes to the fortieth page; there neither next nor the last page button can be
/// pressed. The first page button goes to the first page, and there the two buttons at the start cannot be pressed. The
/// page that was asked for is written on the card's "Last event" line.
///
/// Four buttons leave less room for the numbers: at the same width this row folds before one with two buttons does. On
/// a phone held upright it is in its short form: two buttons, "Page 12 of 40" and two buttons. Where four buttons leave
/// too little room for the words, as with a large Dynamic Type size, the end of the words is cut and the buttons are
/// not.
private struct PaginationFirstLastSample: View {
    @Environment(\.exampleLog) private var log
    @State private var page = 12

    var body: some View {
        PantrixPagination(page: $page, pageCount: 40, firstAndLast: true, tagKey: "ends")
            .onChange(of: page) { log(String(localized: "Page \(page) was asked for")) }
    }
}

/// The same row at three widths: the first as wide as the example, the second in a frame of 360 points at the most, the
/// third in one of 240. The row fits its place step by step. Where the example is wide enough, as on an iPad, the first
/// row has all seven items of ten pages; the second frame is too narrow for them: there the row gives up the pages
/// beside the page on screen, and stands with five items. In the third frame that does not fit either: the row is laid
/// out as previous, "Page 3 of 10" and next. Nothing was given for this: the row looks at the width left to it, not at
/// the window.
///
/// The three show the same page: press next in one of the frames, and all three go to that page. A row folds the same
/// way on every page: none of them changes its layout as the page moves. Make the window narrower on an iPad: the row
/// at the top also shows fewer numbers first, and then goes to its short form.
///
/// On a phone held upright the row at the top, by the phone's width, shows fewer numbers or is short already. The
/// second frame is no wider than the example there, and its row goes to its short form before the one at the top does.
private struct PaginationNarrowSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var page = 3

    var body: some View {
        PantrixPagination(page: $page, pageCount: 10, tagKey: "roomy")
        PantrixSurface(border: theme.colors.divider) {
            PantrixPagination(page: $page, pageCount: 10, tagKey: "fewer")
                .padding(.horizontal, theme.spacing.md)
                .frame(maxWidth: 360, alignment: .leading)
        }
        PantrixSurface(border: theme.colors.divider) {
            PantrixPagination(page: $page, pageCount: 10, tagKey: "narrow")
                .padding(.horizontal, theme.spacing.md)
                .frame(width: 240, alignment: .leading)
        }
    }
}

/// `PantrixPaginationStyle(layout: .compact)` asks for the short row at every width: where the numbers would fit, too,
/// the row is previous, the page's place and next. It is for a place where people step from page to page and do not
/// jump to a number, such as the foot of a table.
///
/// Press next: the words become "Page 2 of 5". Next cannot be pressed on the fifth page, nor previous on the first.
private struct PaginationCompactSample: View {
    @State private var page = 1

    var body: some View {
        PantrixPagination(
            page: $page,
            pageCount: 5,
            style: PantrixPaginationStyle(layout: .compact),
            tagKey: "compact"
        )
    }
}

/// `.disabled(true)` turns the whole row off: the numbers, previous and next cannot be pressed, and the row is drawn in
/// the theme's disabled colours. It is used so that a second page is not asked for while one is loading:
/// `.disabled(isLoading)`.
///
/// While the switch is on, the list counts as loading: press next or, where the numbers fit, a number; the card's "Last
/// event" line does not change. Turn the switch off and press again: the page that was asked for is reported. The page
/// on screen is told in a row that cannot be pressed too: by its fill in a row of numbers, by its words in the short
/// row.
private struct PaginationDisabledSample: View {
    @Environment(\.exampleLog) private var log
    @State private var isLoading = true
    @State private var page = 4

    var body: some View {
        PantrixSwitchButton(
            checked: $isLoading,
            label: String(localized: "The list is loading"),
            tagKey: "list_loading"
        )
        PantrixPagination(page: $page, pageCount: 10, tagKey: "while_loading")
            .disabled(isLoading)
            .onChange(of: page) { log(String(localized: "Page \(page) was asked for")) }
    }
}

/// A table's foot: `PantrixPageSize` chooses how many orders a page shows, `PantrixPagination` moves between the pages,
/// and `PantrixPageJump` goes to the page whose number is typed. The three are in a `FlowRow`: where there is room they
/// stand side by side, and in a narrow place the one that does not fit goes down to the next line; on a phone held
/// upright the three stand one under another. An `HStack` takes nothing down a line: it squeezes what it holds into the
/// room there is. The three may not be the same height: the `FlowRow` lines them up by their middles.
///
/// All three read the screen's state, and none knows of the others. Change the page size: forty-eight orders make
/// sixteen pages three at a time, and five pages ten at a time; the row's numbers and the number of digits the field
/// takes follow the new number of pages. As the size changes the first order shown stays on screen: the page that is
/// opened is the one that order falls on at the new size. On the fourth page, with orders 16–20 shown, choose 10: the
/// second page comes, orders 11–20. For forty-eight orders the sizes are small: 3 and 5, before the first of the ready
/// sizes (`PantrixPageSize.defaultPageSizes`), 10.
///
/// Type a number in the field and press the return key: that page is opened, and the field is emptied. A number larger
/// than the last page opens the last page; the field takes nothing but digits. The page that was asked for, whatever
/// asked for it, is written on the card's "Last event" line.
private struct PaginationFootSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var pageSize = 5
    @State private var page = 1

    var body: some View {
        let first = (page - 1) * pageSize + 1
        let last = min(page * pageSize, OrderRows.count)
        let pageCount = (OrderRows.count + pageSize - 1) / pageSize
        OrderRows(first: first, last: last, rows: pageSize, tagKey: "row")
        PantrixText(
            String(localized: "\(first)–\(last) of \(OrderRows.count) orders"),
            color: theme.colors.textSecondary,
            tagKey: "foot_shown"
        )
        FlowRow(spacing: theme.spacing.lg) {
            PantrixPageSize(
                pageSize: chosenSize,
                pageSizes: [3, 5] + PantrixPageSize.defaultPageSizes.prefix(1),
                tagKey: "foot"
            )
            PantrixPagination(page: openPage, pageCount: pageCount, tagKey: "foot")
            PantrixPageJump(pageCount: pageCount, tagKey: "foot") { open($0) }
        }
    }

    private var openPage: Binding<Int> {
        Binding {
            page
        } set: {
            open($0)
        }
    }

    /// The page that is opened is the one the first order shown falls on at the new size: the order stays on screen.
    private var chosenSize: Binding<Int> {
        Binding {
            pageSize
        } set: { size in
            let kept = (page - 1) * pageSize / size + 1
            pageSize = size
            page = kept
            log(String(localized: "\(size) orders to a page: page \(kept) was opened"))
        }
    }

    private func open(_ asked: Int) {
        page = asked
        log(String(localized: "Page \(asked) was asked for"))
    }
}

/// The same row in an Arabic section: the inner theme is given `locale` alone, `PantrixLocale.arabic`. The row starts
/// on the right: previous is on the right, the arrows turn round, and the numbers grow towards the left. The numbers
/// are written in Arabic digits: the language's pack carries its digits too (`digits` of `PantrixStrings.Words`). The
/// one below is the short row: its words are Arabic, and its numbers are written in the same digits.
///
/// Press a page: the card's "Last event" line writes the page that was asked for in the app's language. The digits
/// change the writing alone: `page` is the same number in every language. The names VoiceOver says are Arabic too, and
/// are written in the same digits.
///
/// On a phone held upright the row at the top, by the phone's width, also shows fewer numbers or is short.
private struct PaginationArabicSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var page = 3

    var body: some View {
        PantrixTheme(locale: .arabic) {
            VStack(alignment: .leading, spacing: theme.spacing.md) {
                PantrixPagination(page: $page, pageCount: 10, tagKey: "arabic")
                PantrixPagination(
                    page: $page,
                    pageCount: 10,
                    style: PantrixPaginationStyle(layout: .compact),
                    tagKey: "arabic_short"
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .onChange(of: page) { log(String(localized: "Page \(page) was asked for")) }
    }
}

/// `colors` takes the colour of the numbers and of the short row's words (`content`), of previous, next and the gaps'
/// marks (`control`), and of the fill and the number of the page on screen (`selectedContainer`, `selectedContent`) one
/// by one; one that is left out stays the theme's. In the first row the arrows and the fill of the page on screen are
/// in the app's own purple, which is in none of the theme's roles. The theme cannot know what reads on a fill it does
/// not have: the colour of its number is given too. The other numbers are given no colour, and stay in the theme's text
/// colour.
///
/// The second row is on a fill that is not one of the theme's grounds, and no colour is given: the fill says what is
/// written on it, and all of the row is written in that colour. The page on screen is told by its fill, a share of the
/// same colour.
private struct PaginationOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var page = 2

    var body: some View {
        let own = theme.ownColor
        PantrixPagination(
            page: $page,
            pageCount: 3,
            colors: PantrixPaginationColors(
                control: own.color,
                selectedContainer: own.color,
                selectedContent: own.onColor
            ),
            tagKey: "own"
        )
        PantrixSurface(color: theme.colors.primary.color) {
            PantrixPagination(page: $page, pageCount: 3, tagKey: "filled")
                .padding(.horizontal, theme.spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// `style` gives the row's sizes; only the fields that are set change. `itemSize` is the size of a number, of previous
/// and of next, `itemShape` their corners, and `itemGap` the room between two neighbours. The arrows' icon grows and
/// shrinks with its item: it is 4 points more than half of it.
///
/// The middle row is as it is with nothing given. The one above it is built with 24-point items, fully round and with
/// no room put between them; the one below it with 48-point items, medium corners and 8 points between them. The 44
/// points a finger needs are kept free around the small items too: the items shrink, but come no closer to each other
/// than that.
///
/// A larger item is not written larger by itself: the bottom row is also given the theme's `title` style, with
/// `textStyle`.
private struct PaginationSizesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var page = 2

    var body: some View {
        PantrixPagination(
            page: $page,
            pageCount: 3,
            style: PantrixPaginationStyle(itemSize: 24, itemShape: .full, itemGap: 0),
            tagKey: "small"
        )
        PantrixPagination(page: $page, pageCount: 3, tagKey: "usual")
        PantrixPagination(
            page: $page,
            pageCount: 3,
            textStyle: theme.typography.title,
            style: PantrixPaginationStyle(itemSize: 48, itemShape: .medium, itemGap: 8),
            tagKey: "large"
        )
    }
}
