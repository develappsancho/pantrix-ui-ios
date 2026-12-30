import PantrixFoundation
import SwiftUI

/// What each pane of a `PantrixListDetailScaffold` is told of the scaffold it is in.
@MainActor
public struct PantrixListDetailScope {
    /// The scaffold's state: what a pane opens an item, shows the extra pane and goes back with.
    public let state: PantrixListDetailState
    /// How many panes the scaffold has room for side by side: one, two, or three where it was given an extra pane.
    public let paneCount: Int

    /// Whether the scaffold shows one pane at a time, the detail in the list's place: the detail's own bar shows a back
    /// button then.
    public var isSinglePane: Bool { paneCount == 1 }

    /// Whether the extra pane is shown over the detail, in the scaffold's side sheet with a title and a close button of
    /// its own: an extra pane that draws its own header leaves it out then.
    public var isExtraInSheet: Bool { paneCount < 3 }
}

/// A list and the detail of the item that is opened in it: side by side where the room has space for both, the detail
/// in the list's place where it has not, and an extra pane beside the detail, or over it in a side sheet.
///
/// The scaffold counts its own room, not the window's: one pane in a compact or a medium one, two in an expanded one,
/// and three from a large one on where there is an extra pane. The style's `besideFrom` starts the two in a narrower
/// room, where the list and the detail both have their least widths. A fold that parts it from top to bottom makes them
/// two at the least, and so does one that is opened flat, where both have those.
///
/// ```swift
/// PantrixListDetailScaffold(state: inbox, tagKey: "inbox") { _ in
///     MessageList { inbox.select($0.id) }
/// } detail: { key, scaffold in
///     Message(id: key, onBack: scaffold.isSinglePane ? { inbox.back() } : nil)
/// }
/// ```
public struct PantrixListDetailScaffold<List: View, Detail: View, EmptyDetail: View, Extra: View>: View {
    private var around = Surroundings()
    @Environment(\.pantrixWindow) private var window
    @Environment(\.layoutDirection) private var direction
    @State private var kept = KeptWhileOpen<String?>()
    @State private var grip = PaneGrip()
    @FocusState private var focused: PaneLevel?
    private let state: PantrixListDetailState
    private let listTitle: String?
    private let detailTitle: ((String) -> String)?
    private let extraTitle: String?
    private let resizable: Bool
    private let style: PantrixListDetailScaffoldStyle?
    private let handleColors: PantrixPaneHandleColors?
    private let tagKey: String?
    private let list: (PantrixListDetailScope) -> List
    private let detail: (String, PantrixListDetailScope) -> Detail
    private let emptyDetail: (PantrixListDetailScope) -> EmptyDetail
    private let extra: (String, PantrixListDetailScope) -> Extra

    /// - Parameters:
    ///   - state: What is open.
    ///   - listTitle: What a screen reader calls the list: "Inbox".
    ///   - detailTitle: What a screen reader calls the detail of an item, given the item's key.
    ///   - extraTitle: What a screen reader calls the extra pane, which is the title of the side sheet it is shown in
    ///     as well.
    ///   - resizable: Whether a handle between the list and the detail makes the list wider and narrower.
    ///   - style: This scaffold's own changes to the theme's `PantrixListDetailScaffoldStyle`.
    ///   - handleColors: The colours of the handle's bar, each one left out the theme's.
    ///   - tagKey: The automation key: the scaffold is `ListDetailScaffold_<tagKey>`, its panes `ListDetailList_…`,
    ///     `ListDetailDetail_…` and `ListDetailExtra_…`, its handle `ListDetailHandle_…`, and its sheet's scrim and
    ///     close button `ListDetailScrim_…` and `ListDetailClose_…`.
    ///   - list: The list. It opens an item with the state's `select`.
    ///   - detail: The detail of the item whose key it is given. A new key makes it anew.
    ///   - emptyDetail: What stands in the detail's place beside the list while no item is open.
    ///   - extra: A third pane for the open item: the contact's history, a file's properties. It is shown once the
    ///     state's `showExtra` is called.
    public init(
        state: PantrixListDetailState,
        listTitle: String? = nil,
        detailTitle: ((_ key: String) -> String)? = nil,
        extraTitle: String? = nil,
        resizable: Bool = false,
        style: PantrixListDetailScaffoldStyle? = nil,
        handleColors: PantrixPaneHandleColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder list: @escaping (_ scaffold: PantrixListDetailScope) -> List,
        @ViewBuilder detail: @escaping (_ key: String, _ scaffold: PantrixListDetailScope) -> Detail,
        @ViewBuilder emptyDetail: @escaping (_ scaffold: PantrixListDetailScope) -> EmptyDetail = emptySlot,
        @ViewBuilder extra: @escaping (_ key: String, _ scaffold: PantrixListDetailScope) -> Extra = emptySlot
    ) {
        self.state = state
        self.listTitle = listTitle
        self.detailTitle = detailTitle
        self.extraTitle = extraTitle
        self.resizable = resizable
        self.style = style
        self.handleColors = handleColors
        self.tagKey = tagKey
        self.list = list
        self.detail = detail
        self.emptyDetail = emptyDetail
        self.extra = extra
    }

    private var hasExtra: Bool { Extra.self != EmptyView.self }

    public var body: some View {
        PantrixFoldsReader { folds in
            GeometryReader { place in
                let size = place.size
                let strip = PaneStretch.strip(
                    of: folds,
                    isSideBySide: true,
                    length: size.width,
                    direction: direction
                )
                let room = PantrixWindow(size: size, breakpoints: window.breakpoints)
                let count = resolved.paneCount(in: room, folds: folds, gap: gap, maxPanes: hasExtra ? 3 : 2)
                let scope = PantrixListDetailScope(state: state, paneCount: count)
                panes(scope, size: size, strip: strip)
                    .scaffoldSheet(
                        isOpen: isSheetOpen(scope),
                        sheet: sheet,
                        insets: place.safeAreaInsets,
                        scrimTag: around.tag("ListDetailScrim", tagKey),
                        focused: $focused,
                        onClose: state.hideExtra
                    ) {
                        // As the item it was opened for while it leaves.
                        if let key = kept.last(state.selectedKey, isOpen: isSheetOpen(scope)) {
                            extra(key, scope).id(key)
                        }
                    }
                    .keysFollow($focused, top: top(scope), layout: scope.paneCount)
            }
        }
        .accessibilityElement(children: .contain)
        .pantrixTestTag(around.tag("ListDetailScaffold", tagKey))
    }

    private func isSheetOpen(_ scope: PantrixListDetailScope) -> Bool {
        hasExtra && scope.isExtraInSheet && state.isExtraVisible && state.selectedKey != nil
    }

    /// What the keys go to: the sheet while it is open, and the detail in the list's place.
    private func top(_ scope: PantrixListDetailScope) -> PaneLevel {
        if isSheetOpen(scope) { return .sheet }
        return scope.isSinglePane && state.selectedKey != nil ? .over : .panes
    }

    private var sheet: SheetTraits {
        var sheet = SheetTraits(title: extraTitle, edge: .end)
        sheet.style = PantrixSheetStyle(sideWidth: resolved.extraWidth)
        sheet.tag = around.tag("ListDetailExtra", tagKey)
        sheet.closeTag = around.tag("ListDetailClose", tagKey)
        return sheet
    }

    private var resolved: PantrixListDetailScaffoldStyle {
        around.theme.style(PantrixListDetailScaffoldStyle.self, override: style)
    }

    private var gap: CGFloat { resolved.gap ?? around.theme.layout(for: window).gutter }

    /// The panes, the same views however many there is room for: a list keeps where it was scrolled to as the window
    /// grows.
    private func panes(_ scope: PantrixListDetailScope, size: CGSize, strip: PaneStretch?) -> some View {
        let isCovered = isSheetOpen(scope)
        let isSingle = scope.isSinglePane
        let isOver = isSingle && state.selectedKey != nil
        let style = resolved
        let isExtraBeside = hasExtra && !scope.isExtraInSheet && state.isExtraVisible && state.selectedKey != nil
        let extraRoom = isExtraBeside ? (style.extraWidth ?? 0) + gap : 0
        let span = PaneWidth(
            state.listWidth ?? style.listWidth ?? 0,
            in: size.width,
            gap: gap,
            least: style.minListWidth ?? 0,
            otherLeast: style.minDetailWidth ?? 0,
            extra: extraRoom
        )
        let panes = PanePair(length: size.width, first: span.width, gap: gap, strip: strip)
        let detailWidth = isSingle ? size.width : max(0, panes.second.length - extraRoom)
        return ZStack(alignment: .topLeading) {
            listPane(scope, isCovered || isOver)
                .frame(width: isSingle ? size.width : panes.first.length, height: size.height)
            if !isSingle || isOver {
                detailPane(scope, isCovered)
                    .modifier(SlidesOver(isOn: isSingle, width: size.width, onBack: state.back))
                    .focused($focused, equals: isSingle ? .over : .panes)
                    .frame(width: detailWidth, height: size.height)
                    .offset(x: isSingle ? 0 : panes.second.start)
                    .transition(isSingle ? .move(edge: .trailing) : .identity)
            }
            if isExtraBeside, let key = state.selectedKey {
                ZStack(alignment: .topLeading) { extra(key, scope) }
                    .id(key)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .scaffoldPane(tag: around.tag("ListDetailExtra", tagKey), title: extraTitle)
                    .frame(width: style.extraWidth, height: size.height)
                    .offset(x: panes.second.start + detailWidth + gap)
            }
            if resizable, !isSingle, strip == nil {
                let target = style.handleTarget ?? 0
                PaneHandle(
                    span: span,
                    room: size.width,
                    growsTowardsEnd: true,
                    gap: gap,
                    grip: grip,
                    name: around.theme.strings.listWidth,
                    look: style.handle(handleColors),
                    tag: around.tag("ListDetailHandle", tagKey)
                ) {
                    state.listWidth = $0
                }
                .frame(width: target, height: size.height)
                .offset(x: panes.middle - target / 2)
            }
        }
        // As wide as the room, wherever in it the panes are moved to.
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .gripped(by: grip)
        .slidesPanes(isOver: isOver, isCovered: isCovered, onBack: state.back)
    }

    private func listPane(_ scope: PantrixListDetailScope, _ isCovered: Bool) -> some View {
        ZStack(alignment: .topLeading) { list(scope) }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .scaffoldPane(tag: around.tag("ListDetailList", tagKey), title: listTitle, isCovered: isCovered)
            .focused($focused, equals: .panes)
    }

    private func detailPane(_ scope: PantrixListDetailScope, _ isCovered: Bool) -> some View {
        let key = state.selectedKey
        return ZStack {
            if let key {
                ZStack(alignment: .topLeading) { detail(key, scope) }.id(key)
            } else if !scope.isSinglePane {
                emptyDetail(scope)
            }
        }
        // What stands in for a detail that is not chosen yet is in the middle of its room.
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: key == nil ? .center : .topLeading)
        .scaffoldPane(
            tag: around.tag("ListDetailDetail", tagKey),
            title: key.flatMap { detailTitle?($0) },
            isCovered: isCovered
        )
    }
}
