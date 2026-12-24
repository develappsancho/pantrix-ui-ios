import PantrixComponents
import PantrixFoundation
import SwiftUI

/// A hierarchy whose branches open and close: folders and files, categories, a document's headings.
///
/// Which branches are open is the screen's state: the tree is given a binding to the keys of the open branches
/// (`expanded`), and when a branch is opened or closed it writes the new set there. So is which rows are chosen
/// (`selected`). The tree changes nothing by itself.
///
/// - **Nodes.** A `PantrixTreeNode`'s `key` is the same in every language, and no two nodes of a tree have one key. A
///   row has its `icon` first, then its `label`, and at its end a short text (`trailing`: a number, a file's size).
/// - **Choosing.** `PantrixTreeSelection.none` opens or closes a branch when its row is pressed. `.single` chooses the
///   row pressed; `.checkbox` checks the row's checkbox. While rows are chosen, the chevron at a row's start opens and
///   closes the branch by a press of its own. A branch's checkbox checks everything under it that can be checked, and
///   clears it where all of it is checked; a branch with only some of what is under it checked shows a dash. `selected`
///   holds every checked node.
/// - **Disabled.** A node with `enabled: false` cannot be chosen or checked and is written faint; its branch still
///   opens and closes.
/// - **Loading when opened.** A node with `hasChildren: true` and no children yet has its chevron drawn; when it is
///   opened, the screen loads its children. While its key is in `loading`, a spinner stands in the chevron's place.
/// - **Filtering.** While `filter` holds more than spaces, the tree shows the rows whose labels hold it and the
///   branches they stand in; the letters found are marked, and capital and small letters are compared in the theme's
///   language (in Turkish İ with i, and I with ı). These branches are open while the filter is given, and the reader
///   can still close them. Everything under a node that holds what is looked for shows. Where nothing is found the tree
///   shows no row; what to say then is the screen's.
/// - **Guides.** `guides` draws a faint line down from each open branch's chevron along what stands under it.
/// - **Keyboard.** To an attached keyboard the tree is one stop. The arrows down and up go from row to row, Home and
///   End to the first and the last row. The arrow along the row opens a branch, and on an open branch goes to its first
///   child; the other arrow closes an open branch, and on another row goes to the branch over it. A letter goes to the
///   next row that starts with it, and `*` opens every branch beside it. Return and the space bar press the row.
/// - **VoiceOver.** A row says its name, what stands at its end, for a branch whether it is expanded and how many
///   children a closed one has, and at which level it stands, in the theme's words. A row that does something is a
///   button, and one that is chosen or checked is selected; while rows are chosen, opening and closing the branch is
///   among the row's actions.
/// - **What a row holds.** `PantrixTreeNode(styledLabel:)` draws the label in styles of its own;
///   `PantrixTreeViewStyle(labelRole:)` sets the labels in another type; the tree's `trailing` draws something at each
///   row's end. All three are shown on the "Lazy Tree View" page.
/// - **Size.** The tree is as wide as the room it is given and as tall as its open rows, and does not scroll: it stands
///   in a page that scrolls. Every open row is made; a tree with thousands of open rows is a `PantrixLazyTreeView`,
///   which makes only the rows in view. A branch's children come and go with the theme's motion.
/// - **A row's size.** A row is a row of iOS's own list: 44 points tall, and never lower than that, which is what a
///   finger needs; Dynamic Type makes it taller. Each level steps in by 20 points.
/// - **Colour.** `PantrixTreeViewColors` gives the fill, the text, the chosen row, the guides and the ground of the
///   letters found. A tree with no fill stands on what is behind it, and on a fill it is written in the colour that
///   fill gives.
/// - **Automation.** With a `tagKey` the tree is `TreeView_<tagKey>` and a row `TreeView_<tagKey>.Node_<key>`, the
///   node's key in small letters and digits. Presses are reported with the node's key as `expand`, `collapse`,
///   `select`, `check` and `uncheck`.
enum TreeViewSamples: DemoSamples {
    static let api = [
        "PantrixTreeView", "PantrixTreeNode", "PantrixTreeSelection", "PantrixTreeViewStyle", "PantrixTreeViewColors"
    ]

    static let examples = [
        DemoExample("Folders and files") { TreeViewFilesSample() },
        DemoExample("Permissions with checkboxes") { TreeViewPermissionsSample() },
        DemoExample("Filtering and guides") { TreeViewFilteredSample() },
        DemoExample("Branches loaded when they open") { TreeViewLazySample() },
        DemoExample("A document's headings") { TreeViewOutlineSample() },
        DemoExample("On a fill, with sizes of its own") { TreeViewOnAFillSample() },
        DemoExample("In its own colours") { TreeViewOwnColorsSample() }
    ]
}

/// A project's folders and files, one of them chosen. A press on a row chooses it; the chevron before a folder opens it
/// or closes it. Each file's size is written at the row's end. The open folders and the chosen file are the screen's
/// state: two sets of keys, each in a `@State`.
private struct TreeViewFilesSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var open: Set<String> = ["app", "app/src"]
    @State private var chosen: Set<String> = ["app/src/App.kt"]

    var body: some View {
        PantrixTreeView(
            nodes: ProjectFiles.nodes,
            expanded: $open,
            selection: .single,
            selected: $chosen,
            tagKey: "files"
        )
        PantrixText(
            String(localized: "Chosen: \(chosen.first ?? String(localized: "none"))"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
    }
}

/// Permissions with checkboxes. Checking a branch checks every permission under it; a branch with only some of them
/// checked shows a dash. "Delete users" is disabled: it cannot be checked, its branch does not change it, and because
/// of it the Users branch is never wholly checked.
private struct TreeViewPermissionsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var open: Set<String> = ["users", "billing"]
    @State private var granted: Set<String> = ["billing.view"]

    var body: some View {
        PantrixTreeView(
            nodes: PanelPermissions.nodes,
            expanded: $open,
            selection: .checkbox,
            selected: $granted,
            tagKey: "permissions"
        )
        PantrixText(
            String(localized: "Checked: \(granted.count)"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
    }
}

/// `filter` looks for what is typed in the field in the labels: the rows found and the branches they stand in show, and
/// the letters found are marked. Capital and small letters are compared in the theme's language: in Turkish, typing "ı"
/// finds "Işıklandırma" (lighting). The guides (`guides`) link what stands under an open branch.
private struct TreeViewFilteredSample: View {
    @State private var query = ""
    @State private var open: Set<String> = ["home"]

    var body: some View {
        PantrixTextField(
            text: $query,
            placeholder: String(localized: "Search the categories"),
            showClearButton: true,
            accessibilityLabel: String(localized: "Search the categories"),
            tagKey: "category_search"
        )
        PantrixTreeView(
            nodes: ShopCategories.nodes,
            expanded: $open,
            filter: query,
            guides: true,
            tagKey: "categories"
        )
    }
}

/// Branches loaded when they open. The folders' children are not known at first (`hasChildren: true`, `children`
/// empty); when a folder is opened the screen puts it in `loading` and loads its children, and meanwhile a spinner
/// stands in its chevron's place. Here the loading is mimicked by waiting half a second.
private struct TreeViewLazySample: View {
    @State private var open: Set<String> = []
    @State private var loaded: Set<String> = []
    @State private var loading: Set<String> = []

    var body: some View {
        PantrixTreeView(
            nodes: [
                folder("documents", String(localized: "Documents")),
                folder("pictures", String(localized: "Pictures")),
                folder("music", String(localized: "Music"))
            ],
            expanded: $open,
            loading: loading,
            tagKey: "lazy"
        )
        .onChange(of: open) { before, now in
            loading.formUnion(now.subtracting(before).subtracting(loaded))
        }
        .task(id: loading) {
            guard !loading.isEmpty else { return }
            try? await Task.sleep(for: .milliseconds(500))
            guard !Task.isCancelled else { return }
            loaded.formUnion(loading)
            loading = []
        }
    }

    /// A folder with its three files once they are loaded, and with nothing yet before that.
    private func folder(_ key: String, _ label: String) -> PantrixTreeNode {
        let files = loaded.contains(key) ? 1...3 : nil
        return PantrixTreeNode(
            key: key,
            label: label,
            children: files?.map { PantrixTreeNode(key: "\(key)/\($0)", label: "\(label) \($0)") } ?? [],
            icon: .folder,
            hasChildren: true
        )
    }
}

/// A tree with no choosing, a document's headings: a press on a row opens the section or closes it. With a keyboard
/// attached the arrows walk the rows, a letter goes to the heading that starts with it, and `*` opens every section
/// beside it.
private struct TreeViewOutlineSample: View {
    @State private var open: Set<String> = ["setup"]

    var body: some View {
        PantrixTreeView(nodes: DocumentOutline.nodes, expanded: $open, guides: true, tagKey: "outline")
    }
}

/// On a fill and with sizes of its own: the tree has no fill of its own, and on the primary role's soft fill it is
/// written in the colour that fill gives. `PantrixTreeViewStyle` makes the rows taller and the indent larger; a
/// `rowHeight` under 44 points would not make them lower, since a finger needs that much.
private struct TreeViewOnAFillSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var open: Set<String> = ["setup", "parts"]

    var body: some View {
        PantrixSurface(color: theme.colors.primary.container) {
            PantrixTreeView(
                nodes: DocumentOutline.nodes,
                expanded: $open,
                guides: true,
                style: PantrixTreeViewStyle(rowHeight: 52, indent: 28),
                tagKey: "on_a_fill"
            )
        }
    }
}

/// In its own colours: `PantrixTreeViewColors` paints the tree's ground, its text, the selected row, the indent guides
/// and the text a filter found. Here the selected row and the guides are in the colour of information, not the brand's.
private struct TreeViewOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var open: Set<String> = ["app"]
    @State private var chosen: Set<String> = ["app/build.gradle.kts"]

    var body: some View {
        let info = theme.colors.info
        PantrixTreeView(
            nodes: ProjectFiles.nodes,
            expanded: $open,
            selection: .single,
            selected: $chosen,
            guides: true,
            colors: PantrixTreeViewColors(
                selectedContainer: info.container,
                selectedContent: info.onContainer,
                guide: info.color
            ),
            tagKey: "info_files"
        )
    }
}

/// A project's folders and files.
private enum ProjectFiles {
    static let nodes = [
        PantrixTreeNode(
            key: "app",
            label: "app",
            children: [
                PantrixTreeNode(
                    key: "app/src",
                    label: "src",
                    children: [
                        PantrixTreeNode(key: "app/src/App.kt", label: "App.kt", trailing: "4 KB"),
                        PantrixTreeNode(key: "app/src/Theme.kt", label: "Theme.kt", trailing: "2 KB"),
                        PantrixTreeNode(key: "app/src/Screens.kt", label: "Screens.kt", trailing: "9 KB")
                    ],
                    icon: .folder
                ),
                PantrixTreeNode(
                    key: "app/test",
                    label: "test",
                    children: [PantrixTreeNode(key: "app/test/AppTest.kt", label: "AppTest.kt", trailing: "3 KB")],
                    icon: .folder
                ),
                PantrixTreeNode(key: "app/build.gradle.kts", label: "build.gradle.kts", trailing: "1 KB")
            ],
            icon: .folder
        ),
        PantrixTreeNode(
            key: "docs",
            label: "docs",
            children: [
                PantrixTreeNode(key: "docs/README.md", label: "README.md", trailing: "6 KB"),
                PantrixTreeNode(key: "docs/CHANGELOG.md", label: "CHANGELOG.md", trailing: "12 KB")
            ],
            icon: .folder
        ),
        PantrixTreeNode(key: "settings.gradle.kts", label: "settings.gradle.kts", trailing: "1 KB")
    ]
}

/// The permissions of an admin panel; deleting users cannot be turned on in this account.
private enum PanelPermissions {
    static var nodes: [PantrixTreeNode] {
        [
            PantrixTreeNode(
                key: "users",
                label: String(localized: "Users"),
                children: [
                    PantrixTreeNode(key: "users.view", label: String(localized: "View users")),
                    PantrixTreeNode(key: "users.edit", label: String(localized: "Edit users")),
                    PantrixTreeNode(key: "users.delete", label: String(localized: "Delete users"), enabled: false)
                ]
            ),
            PantrixTreeNode(
                key: "billing",
                label: String(localized: "Invoices"),
                children: [
                    PantrixTreeNode(key: "billing.view", label: String(localized: "View invoices")),
                    PantrixTreeNode(key: "billing.pay", label: String(localized: "Pay an invoice")),
                    PantrixTreeNode(key: "billing.refund", label: String(localized: "Refund"))
                ]
            ),
            PantrixTreeNode(
                key: "settings",
                label: String(localized: "Settings"),
                children: [
                    PantrixTreeNode(key: "settings.general", label: String(localized: "General")),
                    PantrixTreeNode(key: "settings.security", label: String(localized: "Security"))
                ]
            )
        ]
    }
}

/// A shop's categories, with how many products each has.
private enum ShopCategories {
    static var nodes: [PantrixTreeNode] {
        [
            PantrixTreeNode(
                key: "home",
                label: String(localized: "Home and living"),
                children: [
                    PantrixTreeNode(key: "home.kitchen", label: String(localized: "Kitchen"), trailing: "128"),
                    PantrixTreeNode(key: "home.light", label: String(localized: "Lighting"), trailing: "64"),
                    PantrixTreeNode(key: "home.bath", label: String(localized: "Bathroom"), trailing: "41")
                ]
            ),
            PantrixTreeNode(
                key: "tech",
                label: String(localized: "Electronics"),
                children: [
                    PantrixTreeNode(key: "tech.phone", label: String(localized: "Phones"), trailing: "212"),
                    PantrixTreeNode(
                        key: "tech.computer",
                        label: String(localized: "Computers"),
                        children: [
                            PantrixTreeNode(
                                key: "tech.computer.laptop",
                                label: String(localized: "Laptops"),
                                trailing: "96"
                            ),
                            PantrixTreeNode(
                                key: "tech.computer.desktop",
                                label: String(localized: "Desktops"),
                                trailing: "38"
                            ),
                            PantrixTreeNode(
                                key: "tech.computer.tablet",
                                label: String(localized: "Tablets"),
                                trailing: "57"
                            )
                        ]
                    )
                ]
            ),
            PantrixTreeNode(
                key: "wear",
                label: String(localized: "Clothing"),
                children: [
                    PantrixTreeNode(key: "wear.women", label: String(localized: "Women"), trailing: "340"),
                    PantrixTreeNode(key: "wear.men", label: String(localized: "Men"), trailing: "295"),
                    PantrixTreeNode(key: "wear.inner", label: String(localized: "Underwear"), trailing: "87")
                ]
            )
        ]
    }
}

/// A document's sections and the sections inside them.
private enum DocumentOutline {
    static var nodes: [PantrixTreeNode] {
        [
            PantrixTreeNode(key: "intro", label: String(localized: "Introduction")),
            PantrixTreeNode(
                key: "setup",
                label: String(localized: "Setup"),
                children: [
                    PantrixTreeNode(key: "setup.gradle", label: "Gradle"),
                    PantrixTreeNode(key: "setup.theme", label: String(localized: "Theme"))
                ]
            ),
            PantrixTreeNode(
                key: "parts",
                label: String(localized: "Components"),
                children: [
                    PantrixTreeNode(key: "parts.buttons", label: String(localized: "Buttons")),
                    PantrixTreeNode(
                        key: "parts.data",
                        label: String(localized: "Data"),
                        children: [
                            PantrixTreeNode(key: "parts.data.table", label: String(localized: "Table")),
                            PantrixTreeNode(key: "parts.data.tree", label: String(localized: "Tree"))
                        ]
                    )
                ]
            ),
            PantrixTreeNode(key: "faq", label: String(localized: "Frequently asked"))
        ]
    }
}
