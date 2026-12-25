import PantrixFoundation
import SwiftUI

/// How a `PantrixSupportingPaneScaffold` shows its supporting pane where there is no room beside the main content.
public enum PantrixSupportingPanePresentation: CaseIterable, Hashable, Sendable {
    /// In a sheet over the main content, under the supporting pane's title: from the bottom in a room as narrow as a
    /// phone, and from the pane's side in a wider one.
    case sheet
    /// In the main content's place, sliding in over it: the supporting pane's own bar has a back button then.
    case pane
}

/// Where a `PantrixSupportingPaneScaffold`'s supporting pane is, as the scaffold's room stands.
public enum PantrixSupportingPanePlace: CaseIterable, Hashable, Sendable {
    /// Beside the main content, or under it at the fold of a folding iPhone laid on a table.
    case beside
    /// Over the main content, in the scaffold's sheet under its title and close button: it draws no header itself.
    case sheet
    /// In the main content's place: its own bar has a back button that calls the state's `hide`.
    case inPlaceOfMain
}

/// What each pane of a `PantrixSupportingPaneScaffold` is told of the scaffold it is in.
@MainActor
public struct PantrixSupportingPaneScope {
    /// The scaffold's state: what a pane shows and hides the supporting pane with.
    public let state: PantrixSupportingPaneState
    /// Where the supporting pane is as the room stands.
    public let supportingPlace: PantrixSupportingPanePlace
    /// Whether the supporting pane is in view where it is: what a button that shows and hides it says.
    public let isSupportingShown: Bool
}

/// A screen's main content and a pane that supports it: a document and its comments, a chart and its filters. Side by
/// side where the room has space for both; over the main content, or in its place, where it has not.
///
/// ```swift
/// PantrixSupportingPaneScaffold(state: comments, supportingTitle: String(localized: "Comments")) { _ in
///     Report()
/// } supporting: { _ in
///     Comments()
/// }
/// ```
public struct PantrixSupportingPaneScaffold<Main: View, Supporting: View>: View {
    private var around = Surroundings()
    @Environment(\.pantrixWindow) private var window
    @Environment(\.layoutDirection) private var direction
    @State private var grip = PaneGrip()
    @FocusState private var focused: PaneLevel?
    private let state: PantrixSupportingPaneState
    private let mainTitle: String?
    private let supportingTitle: String?
    private let presentation: PantrixSupportingPanePresentation
    private let resizable: Bool
    private let style: PantrixSupportingPaneScaffoldStyle?
    private let handleColors: PantrixPaneHandleColors?
    private let tagKey: String?
    private let main: (PantrixSupportingPaneScope) -> Main
    private let supporting: (PantrixSupportingPaneScope) -> Supporting

    /// - Parameters:
    ///   - state: Whether the supporting pane is shown, and its width.
    ///   - mainTitle: What a screen reader calls the main content.
    ///   - supportingTitle: What a screen reader calls the supporting pane, which is the title of the sheet it is
    ///     shown in as well.
    ///   - presentation: How the supporting pane is shown where there is no room beside the main content.
    ///   - resizable: Whether a handle between the two makes the supporting pane wider and narrower.
    ///   - style: This scaffold's own changes to the theme's `PantrixSupportingPaneScaffoldStyle`.
    ///   - handleColors: The colours of the handle's bar, each one left out the theme's.
    ///   - tagKey: The automation key: the scaffold is `SupportingPaneScaffold_<tagKey>`, its panes
    ///     `SupportingPaneMain_…` and `SupportingPaneSupporting_…`, its handle `SupportingPaneHandle_…`, and its
    ///     sheet's scrim and close button `SupportingPaneScrim_…` and `SupportingPaneClose_…`.
    ///   - main: The screen's main content.
    ///   - supporting: What supports it. It goes from beside the main content into a sheet and back as the window
    ///     changes, and what it remembers by itself stays behind: keep a text that is typed in it with the screen.
    public init(
        state: PantrixSupportingPaneState,
        mainTitle: String? = nil,
        supportingTitle: String? = nil,
        presentation: PantrixSupportingPanePresentation = .sheet,
        resizable: Bool = false,
        style: PantrixSupportingPaneScaffoldStyle? = nil,
        handleColors: PantrixPaneHandleColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder main: @escaping (_ scaffold: PantrixSupportingPaneScope) -> Main,
        @ViewBuilder supporting: @escaping (_ scaffold: PantrixSupportingPaneScope) -> Supporting
    ) {
        self.state = state
        self.mainTitle = mainTitle
        self.supportingTitle = supportingTitle
        self.presentation = presentation
        self.resizable = resizable
        self.style = style
        self.handleColors = handleColors
        self.tagKey = tagKey
        self.main = main
        self.supporting = supporting
    }

    public var body: some View {
        let resolved = around.theme.style(PantrixSupportingPaneScaffoldStyle.self, override: style)
        PantrixFoldsReader { folds in
            GeometryReader { place in
                let room = PantrixWindow(size: place.size, breakpoints: window.breakpoints)
                let rules = SupportingRules(
                    style: resolved,
                    gap: resolved.gap ?? around.theme.layout(for: window).gutter
                )
                let arrangement = rules.arrangement(in: room, folds: folds, presentation: presentation)
                panes(arrangement, rules, size: place.size, folds: folds, insets: place.safeAreaInsets)
                    .onChange(of: arrangement.isBeside, initial: true) { _, isBeside in
                        state.laidOut(isBeside: isBeside)
                    }
            }
        }
        .accessibilityElement(children: .contain)
        .pantrixTestTag(around.tag("SupportingPaneScaffold", tagKey))
    }

    private func scope(_ arrangement: SupportingArrangement) -> PantrixSupportingPaneScope {
        PantrixSupportingPaneScope(
            state: state,
            supportingPlace: arrangement.isBeside ? .beside : arrangement == .inPlace ? .inPlaceOfMain : .sheet,
            isSupportingShown: arrangement.isBeside ? state.isShownBeside : state.isOpenOver
        )
    }

    /// The panes, the same main one however the other stands: it keeps what it remembers as the window grows.
    private func panes(
        _ arrangement: SupportingArrangement,
        _ rules: SupportingRules,
        size: CGSize,
        folds: [PantrixWindowFold],
        insets: EdgeInsets
    ) -> some View {
        let scope = scope(arrangement)
        let isInPlace = arrangement == .inPlace
        let isOver = isInPlace && state.isOpenOver
        let isInSheet = !isInPlace && !arrangement.isBeside
        let isBeside = arrangement.isBeside && state.isShownBeside
        let isSideBySide = arrangement != .stacked
        let length = isSideBySide ? size.width : size.height
        let strip =
            arrangement.isBeside
            ? PaneStretch.strip(of: folds, isSideBySide: isSideBySide, length: length, direction: direction) : nil
        let span = rules.span(state.supportingWidth, in: length)
        let isFirst = rules.isAtTheStart && isSideBySide
        let pair = PanePair(
            length: length,
            first: isFirst ? span.width : length - rules.gap - span.width,
            gap: rules.gap,
            strip: strip
        )
        let whole = PaneStretch(start: 0, end: length)
        return ZStack(alignment: .topLeading) {
            mainPane(scope, isCovered: state.isOpenOver && !arrangement.isBeside)
                .stretched(isBeside ? (isFirst ? pair.second : pair.first) : whole, isSideBySide, size)
            if isBeside || isOver {
                supportingPane(scope)
                    .modifier(SlidesOver(isOn: isInPlace, width: size.width, onBack: state.hide))
                    .focused($focused, equals: isInPlace ? .over : .panes)
                    .stretched(isBeside ? (isFirst ? pair.first : pair.second) : whole, isSideBySide, size)
                    .transition(isInPlace ? .move(edge: .trailing) : .identity)
            }
            if isBeside, resizable, isSideBySide, strip == nil { handle(rules, span, pair, length, size.height) }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .gripped(by: grip)
        .slidesPanes(isOver: isOver, onBack: state.hide)
        .scaffoldSheet(
            isOpen: isInSheet && state.isOpenOver,
            sheet: sheet(arrangement, rules),
            insets: insets,
            scrimTag: around.tag("SupportingPaneScrim", tagKey),
            focused: $focused,
            onClose: state.hide
        ) {
            supporting(scope)
        }
        .keysFollow(
            $focused,
            top: arrangement.isBeside || !state.isOpenOver ? .panes : isInPlace ? .over : .sheet,
            layout: arrangement
        )
    }

    private func handle(
        _ rules: SupportingRules,
        _ span: PaneWidth,
        _ pair: PanePair,
        _ room: CGFloat,
        _ height: CGFloat
    ) -> some View {
        let target = rules.style.handleTarget ?? 0
        return PaneHandle(
            span: span,
            room: room,
            growsTowardsEnd: rules.isAtTheStart,
            gap: rules.gap,
            grip: grip,
            name: around.theme.strings.supportingPaneWidth,
            look: PaneHandleLook(
                width: rules.style.handleWidth ?? 0,
                height: rules.style.handleHeight ?? 0,
                target: target,
                colors: handleColors
            ),
            tag: around.tag("SupportingPaneHandle", tagKey)
        ) {
            state.supportingWidth = $0
        }
        .frame(width: target, height: height)
        .offset(x: pair.middle - target / 2)
    }

    private func sheet(_ arrangement: SupportingArrangement, _ rules: SupportingRules) -> SheetTraits {
        var sheet = SheetTraits(title: supportingTitle)
        sheet.edge = arrangement == .bottomSheet ? .bottom : rules.isAtTheStart ? .start : .end
        sheet.style = PantrixSheetStyle(sideWidth: rules.style.supportingWidth)
        sheet.tag = around.tag("SupportingPaneSupporting", tagKey)
        sheet.closeTag = around.tag("SupportingPaneClose", tagKey)
        return sheet
    }

    private func mainPane(_ scope: PantrixSupportingPaneScope, isCovered: Bool = false) -> some View {
        ZStack(alignment: .topLeading) { main(scope) }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .scaffoldPane(tag: around.tag("SupportingPaneMain", tagKey), title: mainTitle, isCovered: isCovered)
            .focused($focused, equals: .panes)
    }

    private func supportingPane(_ scope: PantrixSupportingPaneScope) -> some View {
        ZStack(alignment: .topLeading) { supporting(scope) }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .scaffoldPane(tag: around.tag("SupportingPaneSupporting", tagKey), title: supportingTitle)
    }
}

extension View {
    /// Puts a pane at its stretch of a room.
    fileprivate func stretched(_ stretch: PaneStretch, _ isSideBySide: Bool, _ size: CGSize) -> some View {
        frame(
            width: isSideBySide ? stretch.length : size.width,
            height: isSideBySide ? size.height : stretch.length
        )
        .offset(x: isSideBySide ? stretch.start : 0, y: isSideBySide ? 0 : stretch.start)
    }
}

/// How the panes of a supporting pane scaffold stand in its room.
enum SupportingArrangement: Hashable {
    case sideBySide
    /// One above the other, at a fold laid flat.
    case stacked
    case bottomSheet
    case sideSheet
    case inPlace

    var isBeside: Bool { self == .sideBySide || self == .stacked }
}

/// What a supporting pane scaffold lays its panes out by.
struct SupportingRules {
    let style: PantrixSupportingPaneScaffoldStyle
    let gap: CGFloat

    var isAtTheStart: Bool { style.side == .start }

    func span(_ wanted: CGFloat?, in room: CGFloat) -> PaneWidth {
        PaneWidth(
            wanted ?? style.supportingWidth ?? 0,
            in: room,
            gap: gap,
            least: style.minSupportingWidth ?? 0,
            otherLeast: style.minMainWidth ?? 0
        )
    }

    /// Side by side, or one above the other at a fold laid flat, where the room has space for both, and otherwise as
    /// the presentation says.
    func arrangement(
        in room: PantrixWindow,
        folds: [PantrixWindowFold],
        presentation: PantrixSupportingPanePresentation
    ) -> SupportingArrangement {
        if let fold = folds.first(where: \.isSeparating) {
            return fold.orientation == .vertical ? .sideBySide : .stacked
        }
        let isWide = room.paneCount() > 1 || room.widthClass >= style.besideFrom ?? .expanded
        let isRoomy =
            room.size.width - gap - (style.minSupportingWidth ?? 0) >= style.minMainWidth ?? 0
        if isWide, isRoomy { return .sideBySide }
        if presentation == .pane { return .inPlace }
        return room.isNarrow ? .bottomSheet : .sideSheet
    }
}
