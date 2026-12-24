import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The trail of pages above the one on screen: each a link back to it, the last the page on screen itself. In a path of
/// folders, in the sections of a document or in a catalogue, it tells the reader where they are and how to go up one.
/// The row at the top of this page is a `PantrixBreadcrumb` too.
///
/// A trail is one line, and never wraps. When it does not fit its row it folds by itself: the pages after the first go
/// behind a button, as few of them as it takes, and the button opens them as a menu.
///
/// - **Links and the page on screen.** The pages above are links, each underlined; when one is pressed, `onSelect` is
///   given its key. The last page is the page on screen: it is a text, it is not pressed, and its key is never given.
/// - **It folds by itself.** Where the row is too narrow, the trail keeps its first page and its last ones, and those
///   between them go into the menu that the three-dot button opens. Where the first page and the last do not fit beside
///   the button either, the long names are cut to one width, and a short one stays as it is.
/// - **The most pages.** With `maxItems` the row shows no more pages than that, even where it has room. It has to be at
///   least two: a trail always shows its first page and its last.
/// - **Icons.** `PantrixBreadcrumbItem(icon:)` stands before the page's name; with `iconOnly` it takes the name's
///   place, and the page is a link that says its name to VoiceOver.
/// - **Type and sizes.** `textStyle` is the names' type, the theme's `label` where it is not given.
///   `PantrixBreadcrumbStyle` gives the room between the names and the marks, and the size of the mark and of the icon.
///   `minHeight` makes the row lower than the 44 points a finger needs. `separator` chooses what the mark is: a
///   chevron, or a slash as a path is written.
/// - **Colours.** `PantrixBreadcrumbColors` paints the links, the page on screen and the marks one by one. On a fill,
///   all of a trail that is given no colour is in the colour that is written on the fill.
/// - **VoiceOver.** The row is a group named "Breadcrumb", the last page is read with the value "Current page", and the
///   marks in between are not read.
/// - **Right to left.** In languages read from right to left the trail starts on the right, and the chevrons turn
///   round; a slash is the same in every language.
/// - **Automation.** In a trail that is given a `tagKey`, the pages and the button for the folded pages are named
///   inside it: `Breadcrumb_docs.Item_components`, `Breadcrumb_docs.More_pages`.
enum BreadcrumbSamples: DemoSamples {
    static let api = [
        "PantrixBreadcrumb", "PantrixBreadcrumbItem", "PantrixBreadcrumbStyle", "PantrixBreadcrumbSeparator",
        "PantrixBreadcrumbColors"
    ]

    static let examples = [
        DemoExample("Navigating folders") { BreadcrumbFoldersSample() },
        DemoExample("A row that shows three pages at the most") { BreadcrumbMaxItemsSample() },
        DemoExample("Icons: before the name or in its place") { BreadcrumbIconsSample() },
        DemoExample("A path too long for its row folds by itself") { BreadcrumbFoldsByItselfSample() },
        DemoExample("On a fill") { BreadcrumbOnAFillSample() },
        DemoExample("Text style and sizes") { BreadcrumbTextStyleAndSizesSample() },
        DemoExample("Over a title, low") { BreadcrumbOverATitleSample() },
        DemoExample("Slashes in place of chevrons") { BreadcrumbSlashesSample() },
        DemoExample("With its own colours, a small type and small marks") { BreadcrumbOwnColorsSample() }
    ]
}

/// At its plainest: the trail's pages (`items`) and what happens when one of them is pressed (`onSelect`, the closure
/// after them). Which page the app is on is the screen's state; the trail does not hold it, and only gives the key of
/// the page that was pressed.
///
/// Press a folder above: the app goes up to it, and the trail ends in that folder. "Go deeper" makes the path longer
/// again. The last page is not pressed: that is where the app already is.
private struct BreadcrumbFoldersSample: View {
    @State private var folder = Folder.design

    var body: some View {
        PantrixBreadcrumb(items: folder.path, tagKey: "folders") { key in
            if let chosen = Folder(rawValue: key) { folder = chosen }
        }
        FolderControls(folder: $folder, tagKey: "folders_deeper")
    }
}

/// The folders of the examples, each inside the one before it.
private enum Folder: String, CaseIterable {
    case home, documents, projects, pantrix, design

    var name: String {
        switch self {
        case .home: String(localized: "Home")
        case .documents: String(localized: "Documents")
        case .projects: String(localized: "Projects")
        case .pantrix: "Pantrix"
        case .design: String(localized: "Design")
        }
    }

    /// The folder inside this one.
    var inner: Folder? { Folder.allCases.drop { $0 != self }.dropFirst().first }

    /// The trail that ends in this folder.
    var path: [PantrixBreadcrumbItem] {
        let above = Folder.allCases.prefix { $0 != self }
        return (above + [self]).map { PantrixBreadcrumbItem(key: $0.rawValue, label: $0.name) }
    }
}

/// The row under a trail: a button that makes the path a folder longer, and the name of the folder the app is in.
private struct FolderControls: View {
    @Environment(\.pantrixTheme) private var theme
    @Binding var folder: Folder
    let tagKey: String

    var body: some View {
        HStack(spacing: theme.spacing.md) {
            PantrixButton(String(localized: "Go deeper"), variant: .soft, size: .small, tagKey: tagKey) {
                if let inner = folder.inner { folder = inner }
            }
            .disabled(folder.inner == nil)
            PantrixText(String(localized: "You are here: \(folder.name)"), color: theme.colors.textSecondary)
        }
    }
}

/// `maxItems: 3`: the row shows no more than three pages, even where it has room. The first page and the last two stay;
/// those between them are behind the three-dot button.
///
/// Press the button: the folded folders open as a menu, in the order of the trail. A folder chosen in the menu is given
/// to `onSelect` as one pressed in the row is, and the app goes up to it. When the path is down to three pages the
/// button goes.
private struct BreadcrumbMaxItemsSample: View {
    @State private var folder = Folder.design

    var body: some View {
        PantrixBreadcrumb(items: folder.path, maxItems: 3, tagKey: "folded") { key in
            if let chosen = Folder(rawValue: key) { folder = chosen }
        }
        FolderControls(folder: $folder, tagKey: "folded_deeper")
    }
}

/// `icon` stands before the page's name, in the name's colour. The icon and the name are one link: a press on the icon
/// is a press on the name, and the icon is no second stop for the keyboard and no second thing for VoiceOver.
///
/// In the first trail the first page is shown by its icon alone, with `iconOnly`: it is a link that says its name to
/// VoiceOver. A page without an icon is written by its name whatever `iconOnly` says.
///
/// In the second trail two pages that are shown by their icons alone are folded away. Press the three-dot button: the
/// menu writes each page's name beside its icon.
private struct BreadcrumbIconsSample: View {
    var body: some View {
        let files = String(localized: "Files")
        let starred = String(localized: "Starred")
        let calendar = String(localized: "Calendar")
        PantrixBreadcrumb(
            items: [
                PantrixBreadcrumbItem(key: "files", label: files, icon: .folder, iconOnly: true),
                PantrixBreadcrumbItem(key: "starred", label: starred, icon: .star),
                PantrixBreadcrumbItem(key: "schedule", label: calendar, icon: .calendar)
            ],
            tagKey: "icons"
        ) { _ in }
        PantrixBreadcrumb(
            items: [
                PantrixBreadcrumbItem(key: "files", label: files, icon: .folder, iconOnly: true),
                PantrixBreadcrumbItem(key: "starred", label: starred, icon: .star, iconOnly: true),
                PantrixBreadcrumbItem(key: "schedule", label: calendar, icon: .calendar, iconOnly: true),
                PantrixBreadcrumbItem(key: "today", label: String(localized: "Today"))
            ],
            maxItems: 2,
            tagKey: "icons_folded"
        ) { _ in }
    }
}

/// No `maxItems` is given: the trail folds to the width that is left to it. First the pages after the first go behind
/// the button, as few of them as it takes; the trail keeps its first page, where it began, and its last ones, where it
/// is. Where the first page and the last do not fit beside the button either, the long names are cut to one width, and
/// a short one stays as it is.
///
/// The same path at three widths: the first as wide as the example, the others in frames 480 and 240 points wide at the
/// most. In a frame of 480 points the page in between is behind the button; in the narrow frame the last page's name is
/// cut as well. An iPhone held upright has not 480 points for a card: turn it on its side, or look on an iPad.
private struct BreadcrumbFoldsByItselfSample: View {
    var body: some View {
        PantrixBreadcrumb(items: longPath, tagKey: "long") { _ in }
        FramedTrail(items: longPath, width: 480, tagKey: "long_medium")
        FramedTrail(items: longPath, width: 240, tagKey: "long_narrow")
    }

    private var longPath: [PantrixBreadcrumbItem] {
        [
            PantrixBreadcrumbItem(key: "home", label: String(localized: "Home")),
            PantrixBreadcrumbItem(key: "systems", label: String(localized: "Design systems and component libraries")),
            PantrixBreadcrumbItem(
                key: "navigation",
                label: String(localized: "Navigation for wide and narrow windows")
            )
        ]
    }
}

/// A trail in a frame, as wide as it is given at the most.
private struct FramedTrail: View {
    @Environment(\.pantrixTheme) private var theme
    let items: [PantrixBreadcrumbItem]
    let width: CGFloat
    let tagKey: String

    var body: some View {
        PantrixSurface(border: theme.colors.divider) {
            PantrixBreadcrumb(items: items, tagKey: tagKey) { _ in }
                .padding(.horizontal, theme.spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: width)
    }
}

/// A trail on a fill that is not one of the theme's grounds. No colour is given: the fill says what is written on it,
/// and all of the trail, its links, the page on screen and the marks, is written in that colour. The theme's link and
/// text colours are for the theme's own grounds; here a link is told from the page on screen by its underline.
private struct BreadcrumbOnAFillSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(color: theme.colors.primary.color, shape: theme.shapes.md) {
            PantrixBreadcrumb(items: Folder.design.path, maxItems: 3, tagKey: "filled") { _ in }
                .padding(.horizontal, theme.spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// `textStyle` is the type the names are set in: a trail that is given none is written in the theme's `label` style.
/// `style` gives the sizes: `itemGap` is the room between a name and the mark beside it, and between an icon and its
/// name; `separatorSize` is the size of the mark and of the button for the folded pages; `iconSize` is the size of a
/// page's own icon. Only the fields that are set change.
///
/// The middle trail is as it is with nothing given: 16-point marks and icons, 4 points from the names. The one above it
/// is the same trail set small, and the one below it the same trail set large. The rows of all three are at least as
/// tall as the 44 points a finger needs.
private struct BreadcrumbTextStyleAndSizesSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixBreadcrumb(
            items: Place.path,
            textStyle: theme.typography.footnote,
            style: PantrixBreadcrumbStyle(itemGap: 2, separatorSize: 12, iconSize: .extraSmall),
            tagKey: "small"
        ) { _ in }
        PantrixBreadcrumb(items: Place.path, tagKey: "usual") { _ in }
        PantrixBreadcrumb(
            items: Place.path,
            textStyle: theme.typography.callout,
            style: PantrixBreadcrumbStyle(itemGap: 8, separatorSize: 20, iconSize: .large),
            tagKey: "large"
        ) { _ in }
    }
}

/// The places of an app, each with its icon.
private enum Place {
    static var path: [PantrixBreadcrumbItem] {
        [
            PantrixBreadcrumbItem(key: "files", label: String(localized: "Files"), icon: .folder),
            PantrixBreadcrumbItem(key: "starred", label: String(localized: "Starred"), icon: .star),
            PantrixBreadcrumbItem(key: "schedule", label: String(localized: "Calendar"), icon: .calendar)
        ]
    }
}

/// The trail over a documentation page's title: as low as a line of text. `minHeight` is the row's least height; where
/// it is not given, it is the 44 points a finger needs. In a lower row a touch above or under a page still reaches it:
/// a page is pressed in those 44 points, which take no room in the layout.
private struct BreadcrumbOverATitleSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PantrixBreadcrumb(
                items: Place.path,
                textStyle: theme.typography.footnote,
                style: PantrixBreadcrumbStyle(minHeight: 20),
                tagKey: "over_a_title"
            ) { _ in }
            PantrixText(String(localized: "Calendar"), style: theme.typography.headline)
        }
    }
}

/// `separator: .slash` in the style: between the pages stands a slash, as a path is written, in place of a chevron. The
/// slash is written in the trail's type and in the marks' colour, and takes a mark's room (`separatorSize`): the trail
/// folds where it folds with chevrons. VoiceOver does not read it either.
///
/// The trail above is written with the default chevrons, the one below with the same pages and slashes.
private struct BreadcrumbSlashesSample: View {
    var body: some View {
        PantrixBreadcrumb(items: Folder.projects.path, tagKey: "chevrons") { _ in }
        PantrixBreadcrumb(
            items: Folder.projects.path,
            style: PantrixBreadcrumbStyle(separator: .slash),
            tagKey: "slashes"
        ) { _ in }
    }
}

/// `colors` takes the colour of the links (`link`), of the page on screen (`current`) and of the marks (`separator`)
/// one by one; one that is left out stays the theme's. Here the links and the marks are in the app's own purple, which
/// is in none of the theme's roles; the page on screen is given no colour, and stays in the theme's text colour.
///
/// The type is `footnote`, and the marks are 12 points large and 6 from the names: the colour, the text style and the
/// sizes are given independently of each other.
private struct BreadcrumbOwnColorsSample: View {
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let own = theme.ownColor
        PantrixBreadcrumb(
            items: Folder.projects.path,
            textStyle: theme.typography.footnote,
            style: PantrixBreadcrumbStyle(itemGap: 6, separatorSize: 12),
            colors: PantrixBreadcrumbColors(link: own.color, separator: own.color),
            tagKey: "own"
        ) { _ in }
    }
}
