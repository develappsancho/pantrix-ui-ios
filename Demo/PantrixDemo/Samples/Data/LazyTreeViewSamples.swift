import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A hierarchy of thousands of rows that scrolls in a room of its own: a document's values, a project's files, an
/// outline of thousands of headings. Only the rows in view are made; a tree of a hundred thousand open rows builds what
/// the screen shows. A tree of a few dozen rows that stands in a page that scrolls is a `PantrixTreeView`.
///
/// - **Its sibling.** Its rows are `PantrixTreeView`'s: the open branches and the chosen rows are the screen's state
///   (`expanded`, `selected`), and choosing, checkboxes, loading as a branch opens (`loading`), filtering (`filter`)
///   and guides (`guides`) are here as they are there.
/// - **Scrolling.** `PantrixTreeViewState` is what moves the rows. `scrollToKey(_:)` brings a shown row into view by
///   the shorter way: a row below comes to the foot, one above to the top, and one in view stays where it is. A row
///   inside a closed branch is brought once the branch is open and the tree shows it: the branch can be opened and the
///   row asked for in one go.
/// - **What a row holds.** `PantrixTreeNode(styledLabel:)` draws the label in styles of its own, as a document's syntax
///   colours; its text is `label`'s, and the letters a filter finds are marked over it.
///   `PantrixTreeViewStyle(labelRole:)` sets the labels in another type, the code's. The tree's `trailing` draws
///   something at each row's end, after the node's own text: a tag, a value's kind. It is read with the row and has no
///   press of its own.
/// - **A row's action.** `rowAction` gives a row a button at its end, a `PantrixTreeRowAction`: a press on it does not
///   choose the row. On an attached keyboard `⇧↩` runs it, and VoiceOver finds it among the row's actions.
/// - **Keyboard.** To an attached keyboard the tree is one stop: the row the keys were on last, and else the chosen row
///   or the first one. The arrows, Home, End, the letters and `*` walk as in its sibling, and the tree scrolls to the
///   row they reach.
/// - **Motion.** The rows of branches that open and close come and go with the theme's motion, and the rows under them
///   move with it. In a tree that shows more than two thousand rows they are there at once.
/// - **Size.** The tree is as wide as the room it is given. It is as tall as its open rows up to the room it is given,
///   and its rows scroll inside that. In a column that scrolls it is given a height of its own, `.frame(height:)`.
/// - **From a source.** A tree too large to be given as a list takes a `source`: a `PantrixTreeSource` gives how many
///   children each open branch has and each child in turn, and the tree asks for the nodes of the rows in view alone. A
///   filter and checkboxes would read every node, so this form has none.
/// - **Automation.** With a `tagKey` the tree is `LazyTreeView_<tagKey>` and a row of it
///   `LazyTreeView_<tagKey>.Node_<key>`, with the node's own `tagKey` or, without one, its key: a
///   tag writes it in small letters and digits. Presses are reported as `LazyTreeView` events with the node's key.
enum LazyTreeViewSamples: DemoSamples {
    static let api = [
        "PantrixLazyTreeView", "PantrixTreeViewState", "PantrixTreeNode", "PantrixTreeViewStyle",
        "PantrixTreeRowAction", "PantrixTreeSource"
    ]

    static let examples = [
        DemoExample("A document of ten thousand rows") { LazyTreeViewOrdersSample() },
        DemoExample("Keys in the code's type, their kinds at the end") { LazyTreeViewDocumentSample() },
        DemoExample("A filter over ten thousand rows") { LazyTreeViewFilteredSample() },
        DemoExample("A hundred thousand records from a source") { LazyTreeViewSourceSample() }
    ]
}

/// A hundred items in each of a hundred orders: more than ten thousand rows, of which only those in view are made. "Go
/// to the chosen one" brings the chosen item into view. "Order 73, item 42" opens that order's branch, chooses the item
/// and asks for it in one go: the tree scrolls there once it shows it.
private struct LazyTreeViewOrdersSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var orders = ShopOrders.nodes
    @State private var open: Set<String> = ["orders"]
    @State private var chosen: Set<String> = [ShopOrders.itemKey(order: 2, item: 5)]
    @State private var tree = PantrixTreeViewState()

    var body: some View {
        PantrixLazyTreeView(
            nodes: orders,
            expanded: $open,
            state: tree,
            selection: .single,
            selected: $chosen,
            guides: true,
            tagKey: "orders"
        )
        .frame(height: 360, alignment: .top)
        FlowRow(spacing: theme.spacing.sm) {
            PantrixButton(String(localized: "Go to the chosen one"), variant: .outline, tagKey: "reveal") {
                if let key = chosen.first { tree.scrollToKey(key) }
            }
            PantrixButton(String(localized: "Order 73, item 42"), variant: .outline, tagKey: "jump") {
                let key = ShopOrders.itemKey(order: 73, item: 42)
                open.formUnion(["orders", "order73"])
                chosen = [key]
                tree.scrollToKey(key)
            }
        }
        PantrixText(
            String(localized: "Chosen: \(chosen.first ?? String(localized: "none"))"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
    }
}

/// A person's JSON document: the keys in the theme's primary colour (`styledLabel`), the labels in the code's type
/// (`PantrixTreeViewStyle(labelRole: .code)`), and each value's kind at its row's end in a tag (`trailing`).
///
/// The row of the value that is a link has an action (`rowAction`): the button at its end opens the link and does not
/// choose the row. On an attached keyboard `⇧↩` on the row that has the focus does the same, and with VoiceOver the
/// row's actions. The example opens no link: it writes the address it would open under the tree.
private struct LazyTreeViewDocumentSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var open: Set<String> = ["$", "$.address"]
    @State private var asked: String?

    var body: some View {
        let kinds = PersonDocument.kinds
        PantrixLazyTreeView(
            nodes: PersonDocument.nodes(keysIn: theme.colors.primary.color),
            expanded: $open,
            guides: true,
            style: PantrixTreeViewStyle(labelRole: .code),
            tagKey: "person",
            rowAction: { node in
                PersonDocument.links[node.key].map { address in
                    PantrixTreeRowAction(.externalLink, label: String(localized: "Open link")) { asked = address }
                }
            },
            trailing: { node in
                if let kind = kinds[node.key] { PantrixTag(kind) }
            }
        )
        .frame(height: 320, alignment: .top)
        PantrixText(
            String(localized: "Link to open: \(asked ?? String(localized: "none"))"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
    }
}

/// A filter over ten thousand rows: what is typed in the field is looked for in the labels; the items found and the
/// orders they stand in show, and the letters found are marked. Typing "item 42" leaves one item of each of the hundred
/// orders.
private struct LazyTreeViewFilteredSample: View {
    @State private var orders = ShopOrders.nodes
    @State private var query = ""
    @State private var open: Set<String> = ["orders"]

    var body: some View {
        PantrixTextField(
            text: $query,
            placeholder: String(localized: "Search the items"),
            showClearButton: true,
            accessibilityLabel: String(localized: "Search the items"),
            tagKey: "order_search"
        )
        PantrixLazyTreeView(nodes: orders, expanded: $open, filter: query, tagKey: "orders_filtered")
            .frame(height: 320, alignment: .top)
    }
}

/// A hundred thousand records from a source (`source`, `PantrixTreeSource`): the tree asks the source how many children
/// each open branch has and for each child in turn, and makes a node only as its row is about to be shown; the rows
/// scrolled past are never made. "Go to record 50000" finds where that record stands by the index the source reads from
/// its key (`index(of:under:)`).
///
/// "Archive"'s children are not loaded yet: its node says how many there will be (`PantrixTreeNode(childCount:)`), and
/// VoiceOver hears it on the closed row. Opened, a spinner turns in its chevron's place.
private struct LazyTreeViewSourceSample: View {
    @State private var open: Set<String> = ["records"]
    @State private var tree = PantrixTreeViewState()

    var body: some View {
        PantrixLazyTreeView(
            source: RecordsSource(count: 100_000),
            expanded: $open,
            state: tree,
            loading: open.intersection(["archive"]),
            tagKey: "records"
        )
        .frame(height: 320, alignment: .top)
        PantrixButton(String(localized: "Go to record 50000"), variant: .outline, tagKey: "go_to_record") {
            tree.scrollToKey("record/49999")
        }
    }
}

/// The source of a hundred thousand records: at the top "Records" and "Archive", which is not loaded yet, and three
/// fields in each record. The number in a record's key says where it stands.
private struct RecordsSource: PantrixTreeSource {
    let count: Int
    private let fields = ["name", "city", "amount"]

    init(count: Int) { self.count = count }

    func childCount(of parent: PantrixTreeNode?) -> Int {
        guard let parent else { return 2 }
        switch parent.key {
        case "records": return count
        case "archive": return 0
        default: return parent.hasChildren ? fields.count : 0
        }
    }

    func child(of parent: PantrixTreeNode?, at index: Int) -> PantrixTreeNode {
        guard let parent else {
            return index == 0
                ? PantrixTreeNode(
                    key: "records",
                    label: String(localized: "Records"),
                    trailing: "\(count)",
                    hasChildren: true
                )
                : PantrixTreeNode(
                    key: "archive",
                    label: String(localized: "Archive"),
                    hasChildren: true,
                    childCount: 1200
                )
        }
        if parent.key == "records" {
            return PantrixTreeNode(
                key: "record/\(index)",
                label: String(localized: "Record \(index + 1)"),
                hasChildren: true
            )
        }
        let names = [String(localized: "name"), String(localized: "city"), String(localized: "amount")]
        return PantrixTreeNode(key: "\(parent.key)/\(fields[index])", label: names[index])
    }

    func index(of key: String, under parent: PantrixTreeNode?) -> Int? {
        guard let parent else { return ["records", "archive"].firstIndex(of: key) }
        let last = String(key.split(separator: "/").last ?? "")
        if parent.key == "records" {
            return Int(last).flatMap { key == "record/\($0)" && $0 < count ? $0 : nil }
        }
        return key == "\(parent.key)/\(last)" ? fields.firstIndex(of: last) : nil
    }
}

/// A shop's hundred orders, with a hundred items and their prices in each.
private enum ShopOrders {
    /// Made once by whoever shows them, and kept: they are more than ten thousand nodes.
    static var nodes: [PantrixTreeNode] {
        // The word is read once, and not for each of the ten thousand items.
        let name = String(localized: "Item")
        let orders = (1...100).map { order in
            PantrixTreeNode(
                key: "order\(order)",
                label: String(localized: "Order \(order)"),
                children: (1...100).map { item in
                    PantrixTreeNode(
                        key: itemKey(order: order, item: item),
                        label: "\(name) \(item)",
                        trailing: "\(order * item % 90 + 10) TL"
                    )
                }
            )
        }
        return [PantrixTreeNode(key: "orders", label: String(localized: "Orders"), children: orders)]
    }

    /// The key of an order's item.
    static func itemKey(order: Int, item: Int) -> String { "order\(order).item\(item)" }
}

/// A person's document, the kind of each value in it, and the values that are links.
private enum PersonDocument {
    static func nodes(keysIn color: Color) -> [PantrixTreeNode] {
        func value(
            _ key: String,
            _ name: String,
            _ value: String? = nil,
            children: [PantrixTreeNode] = [],
            tagKey: String? = nil
        ) -> PantrixTreeNode {
            let rest = value.map { ": \($0)" } ?? ""
            var styled = AttributedString(name)
            styled.foregroundColor = color
            return PantrixTreeNode(
                key: key,
                label: name + rest,
                children: children,
                styledLabel: styled + AttributedString(rest),
                tagKey: tagKey
            )
        }
        return [
            value(
                "$",
                String(localized: "person"),
                children: [
                    value("$.name", String(localized: "name"), "\"Ada\""),
                    value("$.web", "web", "\"https://example.com/ada\"", tagKey: "web"),
                    value("$.born", String(localized: "born"), "1815"),
                    value(
                        "$.address",
                        String(localized: "address"),
                        children: [
                            value("$.address.city", String(localized: "city"), String(localized: "\"London\"")),
                            value("$.address.zip", String(localized: "postcode"), "\"W1\"")
                        ]
                    ),
                    value(
                        "$.tags",
                        String(localized: "tags"),
                        children: [value("$.tags[0]", "0", String(localized: "\"mathematics\""))]
                    ),
                    value("$.alive", String(localized: "alive"), "false")
                ]
            )
        ]
    }

    /// What each value is, by its key.
    static var kinds: [String: String] {
        let object = String(localized: "object")
        let text = String(localized: "string")
        return [
            "$": object,
            "$.name": text,
            "$.web": String(localized: "link"),
            "$.born": String(localized: "number"),
            "$.address": object,
            "$.address.city": text,
            "$.address.zip": text,
            "$.tags": String(localized: "array"),
            "$.tags[0]": text,
            "$.alive": String(localized: "boolean")
        ]
    }

    /// The addresses of the values that are links, by their keys.
    static let links = ["$.web": "https://example.com/ada"]
}
