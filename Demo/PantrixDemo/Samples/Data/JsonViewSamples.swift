import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A JSON text set out to be read: one value to a line, each level set in from the one that holds it, each kind of
/// value in a colour of its own. Objects and arrays fold away behind their first lines. A server's response, a document
/// of settings, a long export are read this way.
///
/// What an open document shows is the document: the names and the strings in their quotes, the brackets and the commas
/// in their places, as a pretty-printer writes them. A number is shown as the text wrote it, to its last digit. An
/// object or an array that is folded is one line: an ellipsis between its brackets and, after them, how many things it
/// holds.
///
/// The view keeps what is open by itself: at first as much as `expandedDepth` says, and from then on what its reader
/// folds and unfolds, which stays so while the text changes under it. A screen that opens the document from a button of
/// its own, or keeps what was open somewhere, holds that state itself: with the form that takes `expanded`.
///
/// - **Folding.** A line that folds is a button with a chevron before it, which points down while the line is open and
///   forward while it is folded. A press folds and unfolds the line; in a view whose lines are selected, a press
///   selects and the chevron folds.
/// - **Guides.** A thin line runs down from every open object and array, under its chevron, past everything it holds:
///   it tells one level from the next where the indent is narrow. Its width is `PantrixJsonViewStyle.guideWidth` and
///   its colour `PantrixJsonViewColors.guide`; a width of zero draws none.
/// - **Keyboard.** To an attached keyboard the document is one stop: the focus comes to the line it was on last, and
///   the arrows walk from there. The down and up arrows go through the lines a value starts on, one after another, and
///   Home and End go to the first line and the last. The right arrow unfolds a folded line and, on an open one, goes in
///   to the first thing it holds; the left arrow folds an open line and, on any other, goes out to the line that opened
///   what holds it. Return and the space bar fold and unfold the line.
/// - **Opening.** `expandedDepth` says how many levels are open at first: `1` opens the text's own value and leaves
///   what is in it folded, and `2` opens those too. Without it every level is open. Giving another depth starts the
///   view again from it.
/// - **The screen's state.** In the form that takes `expanded` the paths of the objects and arrays that are open are
///   the screen's state: when a line is pressed the new set that is to be open is written to the binding, and the view
///   changes nothing by itself.
/// - **Paths.** A path is a JSON Pointer (RFC 6901): the text's own value is the empty string, its member `user` is
///   `/user`, and the first of that one's `tags` is `/user/tags/0`. `PantrixJsonView.paths(of:depth:)` gives the paths
///   that open a document down to a depth.
/// - **Selection.** In a view given `onSelect`, a line where a value starts is selected, as a tree's row is: a press on
///   the line selects it, and a press on the chevron at the start of a line that folds, or a little past it, folds and
///   unfolds it. On a keyboard Return selects the line the focus is on and the space bar folds it. The line of
///   `selectedPath` is drawn filled from side to side, in the one colour that reads there, VoiceOver hears that it is
///   selected, and the keys start on it while they have not yet been in the document. The view selects nothing by
///   itself: the path selected is told through `onSelect`. The fill is `PantrixJsonViewColors.selectedContainer`, the
///   writing `selectedContent`.
/// - **Scrolling to a line.** `PantrixJsonViewState` is what moves the view: `scrollToPath(_:)` brings the line of a
///   value into view the shorter way; a line above comes to the view's top, one below to its foot, and one in view
///   stays where it is. The way to a line inside a folded value is opened first: the view that keeps what is open opens
///   it itself, and the view that takes `expanded` asks its binding for it. A tree of another format, or of nodes an
///   app builds itself, is `PantrixLazyTreeView`'s.
/// - **Search.** `search` marks what it looks for in the names and the values, in capitals or in small letters; a
///   folded value that holds some of it is marked whole. Where the view scrolls, it brings the first of what was found
///   on the screen. A view that keeps what is open by itself also opens the values that hold some of it; what its
///   reader folds stays folded. In the form that takes `expanded`, opening is the screen's to do:
///   `PantrixJsonView.paths(of:holding:language:)` gives the paths to open. The fill of a mark is
///   `PantrixJsonViewColors.match`.
/// - **Line numbers.** `lineNumbers` writes each line's number before it: the number the line has while the whole
///   document is open. A folded value keeps the number of the line it opens with, and the line after it goes on from
///   where the folded lines would have ended. The numbers are not copied with a line, and VoiceOver passes them over.
/// - **Width.** The view fills the width it is given, and a line too long for it goes on under itself. However deep a
///   line is, it is set in by no more than half the view's width.
/// - **Lines that do not wrap.** `softWrap: false` keeps every value on one line: the view keeps its width, and the
///   document scrolls sideways. A line that does not wrap is not held back at half the width: it is set in by its whole
///   indent.
/// - **Height.** In a view given a height, `.frame(height:)`, the document scrolls inside it. Of a document of more
///   than 300 lines only the lines on the screen are built: that is how one of thousands is shown. A view given no
///   height, in a page that scrolls, is as tall as the lines it shows where the document, all open, has no more than
///   300; with a longer document it is no taller than the window, and scrolls in it.
/// - **Scroll bars.** While the document moves the view shows thin bars, as iOS's own lists do: at its side, and at its
///   foot where the document scrolls sideways. A bar shows how much of the document is on the screen, and where in it
///   that is.
/// - **Copying and selecting.** The button in the view's top right corner copies the whole document as an open view
///   writes it: a value to a line and two spaces a level, whatever is folded on the screen. After a copy it shows a
///   tick for two seconds, and says so to VoiceOver too; `onCopy` reports whether the document got to the clipboard. A
///   finger held on a line that is not pressed brings the system's own menu, which copies that whole line.
///   `copyable: false` takes the button away, and `selectable: false` that menu.
/// - **Reading direction.** A document is written from left to right in every language, as code is.
/// - **A text that is not JSON.** It is shown as it is; the line over it says where the reading stopped, by line and
///   column, in the theme's language.
/// - **Colour.** On the theme's own grounds each kind of value has a colour of its own, from the theme's roles: a
///   number is told from a string that holds digits before its quotes are read. On one of the theme's role colours the
///   whole document is written in the one colour that reads there. A colour given with `PantrixJsonViewColors` is used,
///   and one that is not stays the theme's.
/// - **Size.** A line has 4 points over and under its words, which makes it 28 points tall in the theme's code type;
///   Dynamic Type makes it taller. A level is set in by 12 points. The corners are the card's. `PantrixJsonViewStyle`
///   changes each of them.
/// - **VoiceOver.** A line that folds is a button, and says whether it is expanded or collapsed. It says its name, how
///   many things it holds if it is folded, and how deep it is, the last two in the theme's words: "items, Items: 2,
///   Level 2". The text's own value has no name: open, it says "Level 1" alone. The other lines are read as they are
///   written; the line that closes an open value is passed over.
/// - **Automation.** With a `tagKey` the view is `JsonView_<tagKey>` and a line in it `JsonView_<tagKey>.Row_<path>`:
///   the path is as it is written (`Row_/user/tags/0`), and the text's own value is `Row_root`. The line over a text
///   that is not JSON is `JsonView_<tagKey>.Note_fault`, and the button that copies `JsonView_<tagKey>.Button_copy`. A
///   press is reported as `expand` or `collapse`, with the line's level; a selection as `select`, with the line's
///   level; a copy as `copy`, with whether it got to the clipboard. Nothing of the document is reported.
enum JsonViewSamples: DemoSamples {
    static let api = [
        "PantrixJsonView", "PantrixJsonView.paths", "PantrixJsonViewState", "PantrixJsonViewStyle",
        "PantrixJsonViewColors"
    ]

    static let examples = [
        DemoExample("A response") { JsonViewResponseSample() },
        DemoExample("How much is open at first") { JsonViewDepthSample() },
        DemoExample("A long document in a height it is given") { JsonViewLongDocumentSample() },
        DemoExample("Search") { JsonViewSearchSample() },
        DemoExample("Line numbers, and lines that do not wrap") { JsonViewLineNumbersSample() },
        DemoExample("Copying and selecting") { JsonViewCopySample() },
        DemoExample("From the screen's own buttons") { JsonViewControlledSample() },
        DemoExample("Search, with the screen's own state") { JsonViewSearchControlledSample() },
        DemoExample("The selected line, and scrolling to it") { JsonViewSelectionSample() },
        DemoExample("A text that is not JSON") { JsonViewNotJsonSample() },
        DemoExample("In a card, in colours of its own") { JsonViewInACardSample() }
    ]
}

/// Its plainest form: a JSON text and an automation key. The view sets the text out to be read: one value to a line,
/// each level set in from the one that holds it. The names and the strings keep their quotes, and the brackets and the
/// commas their places: what an open document shows is the document. Numbers are as the text wrote them, and `249.90`
/// keeps its last zero.
///
/// Each kind of value is in a colour of its own: strings, numbers, and `true`, `false` and `null`. The first line of an
/// object or an array is a button: press the `"items"` line and the array folds onto one line, which says how many
/// things it holds. Press it again and it opens.
private struct JsonViewResponseSample: View {
    var body: some View {
        PantrixJsonView(ShippedOrder.json, tagKey: "response")
    }
}

/// `expandedDepth` says how many levels of the document are open at first. `1` opens the text's own value and leaves
/// everything in it folded; `2` opens those too; without it every level is open.
///
/// The view keeps what is open by itself: what you fold or unfold by pressing a line stays so. Given another depth, the
/// view starts again from it: press the `"customer"` line, then choose another depth.
private struct JsonViewDepthSample: View {
    @State private var depth = 1

    var body: some View {
        PantrixSegmentButton(
            options: [
                PantrixSegmentOption(value: 1, label: String(localized: "1 level"), tagKey: "one"),
                PantrixSegmentOption(value: 2, label: String(localized: "2 levels"), tagKey: "two"),
                PantrixSegmentOption(value: Int.max, label: String(localized: "All"), tagKey: "all")
            ],
            selected: $depth,
            fullWidth: false,
            tagKey: "depth"
        )
        PantrixJsonView(ShippedOrder.json, expandedDepth: depth, tagKey: "by_depth")
    }
}

/// A document of a few hundred lines, in a room 280 points tall. The height was given to the view with
/// `.frame(height:)`: the document scrolls inside that height, and only the lines on the screen are built. A document
/// of thousands of lines is shown this way too.
///
/// Given no height, in a page that scrolls as this one does, the view would take the window's height with this document
/// of more than 300 lines, and scroll in it. With a document of no more than 300 lines it would be as tall as the lines
/// it shows: it is so in the other examples that are given no height. The text is read again only when it changes; here
/// it is built once and kept in a `@State`.
private struct JsonViewLongDocumentSample: View {
    @State private var readings = SensorReadings.json(count: 60)

    var body: some View {
        PantrixJsonView(readings, tagKey: "readings")
            .frame(height: 280, alignment: .top)
    }
}

/// `search` finds what it looks for in the names and the values, in capitals or in small letters, and does three
/// things: it marks what it finds, opens the values that hold it, and brings the first of it on the screen where the
/// view scrolls.
///
/// The document is an array of forty-eight orders, in a room 240 points tall, with its first level alone open: each
/// order is folded onto one line. Type `returned` into the field: the four orders that were returned open, the word is
/// marked in all four, and the view scrolls to the first of them, the twelfth order. Empty the field: the marks go, and
/// the orders the search opened fold again.
private struct JsonViewSearchSample: View {
    @State private var query = ""
    @State private var orders = OrderExport.json(count: 48)

    var body: some View {
        PantrixTextField(
            text: $query,
            placeholder: String(localized: "Search the orders"),
            showClearButton: true,
            accessibilityLabel: String(localized: "Search the orders"),
            tagKey: "order_search"
        )
        PantrixJsonView(orders, expandedDepth: 1, search: query, tagKey: "orders")
            .frame(height: 240, alignment: .top)
    }
}

/// `lineNumbers` writes each line's number before it: the number the line has while the whole document is open. Press
/// the `"request"` line: the folded value keeps the number of the line it opens with, 4, and the line after it goes on
/// from 9.
///
/// The `"signature"` value is too long for the card. At first its line goes on under itself, and carries one number.
/// Turn the switch off: `softWrap: false` keeps every value on one line, the view keeps its width, and the document
/// scrolls sideways.
private struct JsonViewLineNumbersSample: View {
    @State private var wraps = true

    var body: some View {
        PantrixSwitchButton(
            checked: $wraps,
            label: String(localized: "A long line goes on under itself"),
            tagKey: "soft_wrap"
        )
        PantrixJsonView(FailedPayment.json, softWrap: wraps, lineNumbers: true, tagKey: "webhook")
    }
}

/// The button in the view's top right corner copies the whole document: what is folded on the screen too, as an open
/// view writes it, a value to a line and two spaces a level. After a copy the button shows a tick for two seconds.
///
/// `onCopy` reports whether the document got to the clipboard: here it is written on the card's "Last event" line.
/// VoiceOver hears of a copy by itself, and the screen need not tell it.
///
/// In the upper view a line that does not fold can be copied by itself too: hold a finger on it, and the system's own
/// menu copies that whole line. The lower view is the same document: `copyable: false` takes the button away, and
/// `selectable: false` turns that menu off.
private struct JsonViewCopySample: View {
    @Environment(\.exampleLog) private var log

    var body: some View {
        PantrixJsonView(
            AppSettings.json,
            expandedDepth: 1,
            tagKey: "copyable",
            onCopy: { copied in
                log(
                    copied
                        ? String(localized: "Document copied to the clipboard")
                        : String(localized: "The document could not be copied")
                )
            }
        )
        PantrixJsonView(
            AppSettings.json,
            expandedDepth: 1,
            selectable: false,
            copyable: false,
            tagKey: "not_copyable"
        )
    }
}

/// In the form that takes `expanded` the screen holds what is open, as it does an accordion's sections: the view is
/// given a binding to the paths of the objects and arrays that are open, and when a line is pressed it writes the new
/// set that is to be open there. The view changes nothing by itself.
///
/// The state was made with `PantrixJsonView.paths(of:depth:)` and a depth of 1: the text's own value alone is open.
/// "Open all" puts all the document's paths there, and "Close all" empties the set: nothing is left open, and the
/// document comes down to one line. Each change is written on the card's "Last event" line, with how many paths are
/// open.
///
/// A path is a JSON Pointer: the text's own value is the empty string, its member `notifications` is `/notifications`,
/// and the first of `shortcuts` is `/shortcuts/0`.
private struct JsonViewControlledSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var open = PantrixJsonView.paths(of: AppSettings.json, depth: 1)

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixButton(
                String(localized: "Open all"),
                variant: .outline,
                size: .small,
                tagKey: "json_open_all"
            ) {
                open = PantrixJsonView.paths(of: AppSettings.json)
                log(String(localized: "All opened, open paths: \(open.count)"))
            }
            PantrixButton(
                String(localized: "Close all"),
                variant: .text,
                size: .small,
                tagKey: "json_close_all"
            ) {
                open = []
                log(String(localized: "All closed, open paths: \(open.count)"))
            }
        }
        PantrixJsonView(AppSettings.json, expanded: pressed, tagKey: "settings")
    }

    /// The open paths, told of on the card when a line changes them.
    private var pressed: Binding<Set<String>> {
        Binding {
            open
        } set: { paths in
            open = paths
            log(String(localized: "Line pressed, open paths: \(paths.count)"))
        }
    }
}

/// In the form that takes `expanded` a search only marks; opening what it finds is the screen's to do.
/// `PantrixJsonView.paths(of:holding:language:)` gives the paths of the values that hold some of what is looked for,
/// and the screen adds them to its own set.
///
/// Type `ctrl` into the field: the `shortcuts` array and the two objects in it open, and `Ctrl` is marked in both.
/// While the search is there these lines do not fold: the search's paths are added to the set again each time. Empty
/// the field: what is open is the screen's set alone again.
private struct JsonViewSearchControlledSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var query = ""
    @State private var open = PantrixJsonView.paths(of: AppSettings.json, depth: 1)

    var body: some View {
        PantrixTextField(
            text: $query,
            placeholder: String(localized: "Search the settings"),
            showClearButton: true,
            accessibilityLabel: String(localized: "Search the settings"),
            tagKey: "settings_search"
        )
        PantrixJsonView(AppSettings.json, expanded: shown, search: query, tagKey: "searched_settings")
    }

    /// What the screen has open, and what the search opens beside it, which is never the screen's own.
    private var shown: Binding<Set<String>> {
        let found = PantrixJsonView.paths(of: AppSettings.json, holding: query, language: theme.locale.language)
        return Binding {
            open.union(found)
        } set: { paths in
            open = paths.subtracting(found.subtracting(open))
        }
    }
}

/// The selected line, and scrolling to it: this is how a view walks beside a text. The value the text's caret stands in
/// is the view's selected line, and the line selected in the view is where the caret goes. Here two buttons stand in
/// for the text.
///
/// The document is an array of forty orders, in a room 240 points tall, with only its first level open. Press
/// `/36/status`: the thirty-seventh order opens, the view scrolls the shorter way to its `status` line, and the line is
/// drawn selected, filled from side to side. Press `/7/total`: the line above comes to the view's top. A press on a
/// line selects it, and the chevron at its start folds and unfolds it; the path selected is written on the card's "Last
/// event" line.
private struct JsonViewSelectionSample: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.exampleLog) private var log
    @State private var orders = OrderExport.json(count: 40)
    @State private var path: String?
    @State private var view = PantrixJsonViewState()

    var body: some View {
        HStack(spacing: theme.spacing.sm) {
            PantrixButton("/36/status", variant: .outline, size: .small, tagKey: "json_go_status") {
                path = "/36/status"
            }
            PantrixButton("/7/total", variant: .outline, size: .small, tagKey: "json_go_total") {
                path = "/7/total"
            }
        }
        PantrixJsonView(
            orders,
            expandedDepth: 1,
            selectedPath: path,
            state: view,
            tagKey: "selected_orders",
            onSelect: { selected in
                path = selected
                let name = selected.isEmpty ? String(localized: "root") : selected
                log(String(localized: "Selected path: \(name)"))
            }
        )
        .frame(height: 240, alignment: .top)
        .onChange(of: path) {
            if let path { view.scrollToPath(path) }
        }
    }
}

/// A text with a comma left after its last member: it is not JSON. The view does not keep back a text it could not
/// read: it shows it as it is, line by line. The line over it says, in the theme's language, where the reading stopped:
/// a line and a column, both counted from one.
///
/// Here the reading stops at the first character of the fourth line: after the comma a name is expected, and the
/// closing bracket comes.
private struct JsonViewNotJsonSample: View {
    var body: some View {
        PantrixJsonView(BrokenOrder.text, tagKey: "not_json")
    }
}

/// The view has a fill and an edge of its own: the fill is the theme's `surface`, and the edge the theme's `divider`.
/// In a card that has both, `colors` makes the two clear. A colour that is given is used, and one that is not stays the
/// theme's: the names are the theme's `textPrimary`, and the brackets and the commas its `textSecondary`; strings are
/// in the colour of the `success` role, numbers in that of `warning`, and `true`, `false` and `null` in that of
/// `primary`.
///
/// `style` changes the view's geometry; only the fields that are given change. Here `horizontalPadding` is zero, so
/// that the lines start where the card's padding ends, and each level is set in by 24 points: `indent`.
private struct JsonViewInACardSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixCard(variant: .outlined) {
            VStack(alignment: .leading, spacing: theme.spacing.sm) {
                PantrixText(String(localized: "Last order"), style: theme.typography.title)
                PantrixJsonView(
                    ShippedOrder.json,
                    style: PantrixJsonViewStyle(horizontalPadding: 0, indent: 24),
                    colors: PantrixJsonViewColors(container: .clear, border: .clear),
                    tagKey: "in_a_card"
                )
            }
        }
    }
}

/// An order, as a server answers with it.
private enum ShippedOrder {
    static let json = """
        {
          "id": 4821,
          "status": "shipped",
          "total": 249.90,
          "paid": true,
          "coupon": null,
          "customer": {
            "name": "Ada Yılmaz",
            "city": "İzmir"
          },
          "items": [
            { "sku": "KB-104", "quantity": 1, "price": 189.90 },
            { "sku": "MS-220", "quantity": 2, "price": 30.00 }
          ]
        }
        """
}

/// An app's settings.
private enum AppSettings {
    static let json = """
        {
          "theme": "dark",
          "fontScale": 1.15,
          "notifications": {
            "email": true,
            "push": false,
            "quietHours": { "from": "22:00", "to": "07:00" }
          },
          "shortcuts": [
            { "keys": "Ctrl+K", "action": "search" },
            { "keys": "Ctrl+S", "action": "save" }
          ]
        }
        """
}

/// A webhook's delivery: its signature is one value too long for any card.
private enum FailedPayment {
    static let json = """
        {
          "event": "payment.failed",
          "order": 4821,
          "request": {
            "method": "POST",
            "url": "https://api.example.com/v2/payments",
            "attempts": 3
          },
          "signature": "\(String(repeating: "9f2c41d7a0b35e68", count: 14))",
          "handled": false
        }
        """
}

/// An order with a comma left after its last member.
private enum BrokenOrder {
    static let text = """
        {
          "id": 4821,
          "status": "shipped",
        }
        """
}

/// An array of readings, all on one line: each is an object of four members, six lines when it is open.
private enum SensorReadings {
    static func json(count: Int) -> String {
        let readings = (1...count).map { n in
            """
            {"id": \(n), "sensor": "T-\(n % 4 + 1)", "celsius": \(18 + n % 7).\(n % 10), "ok": \(n % 9 != 0)}
            """
        }
        return "[\(readings.joined(separator: ","))]"
    }
}

/// An array of orders, all on one line: each is an object of three members, five lines when it is open. Every twelfth
/// was returned.
private enum OrderExport {
    static func json(count: Int) -> String {
        let orders = (1...count).map { n in
            let status = n % 12 == 0 ? "returned" : "shipped"
            return """
                {"id": \(4800 + n), "status": "\(status)", "total": \(30 + n * 4).50}
                """
        }
        return "[\(orders.joined(separator: ","))]"
    }
}
