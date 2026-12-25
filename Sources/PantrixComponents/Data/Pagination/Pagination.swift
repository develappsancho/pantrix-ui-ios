import PantrixFoundation
import SwiftUI

/// Moves between the pages of a long list or a table.
///
/// A row of numbers has previous, the first and the last `boundaryCount` pages, `siblingCount` pages on each side of
/// the page on screen with the pages between folded into gaps, and next. It has as many items whichever page is on
/// screen, so the row stands still as the page moves.
///
/// The row fits itself to the room it is given: where the numbers do not fit as they are asked for it shows fewer pages
/// beside the page on screen, and then fewer at its ends. Where no row of numbers fits it is previous, "Page 3 of 10"
/// and next. In a place narrower than its buttons that short row is drawn smaller, and nothing of it is cut.
///
/// A page's number is a button a screen reader calls by what it opens, "Page 4". The page on screen offers no press and
/// is said to be the current one. A button that has taken the row to its end can no longer be pressed, and gives the
/// keyboard's focus to the page on screen, or in the short row to the button on the other side.
///
/// ```swift
/// PantrixPagination(page: $page, pageCount: orders.pages, tagKey: "orders")
/// ```
public struct PantrixPagination: View {
    private var around = Surroundings()
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding private var page: Int
    /// What of the row has the keyboard's focus.
    @FocusState private var held: PaginationStop?
    private let pageCount: Int
    private let fold: PaginationFold
    private let firstAndLast: Bool
    private let textStyle: PantrixTextStyle?
    private let style: PantrixPaginationStyle?
    private let colors: PantrixPaginationColors?
    private let tagKey: String?

    /// - Parameters:
    ///   - page: The page on screen, counted from one, as it is written on the row. A number outside the pages is taken
    ///     as the nearest page.
    ///   - pageCount: How many pages there are. A list with nothing in it has one page, an empty one.
    ///   - siblingCount: How many pages are shown on each side of the page on screen where there is room for them.
    ///   - boundaryCount: How many pages are always shown at each end where there is room for them.
    ///   - firstAndLast: Whether the row has, outside previous and next, the two buttons that go to the first page and
    ///     to the last.
    ///   - textStyle: What the numbers and the words are set in: the theme's `label` unless given.
    ///   - style: This row's own changes to the theme's `PantrixPaginationStyle`.
    ///   - colors: The row's own colours, in place of the theme's.
    ///   - tagKey: The row's automation key: it is `Pagination_<tagKey>`, and its parts are named inside it: `Page_4`,
    ///     `Step_first`, `Step_previous`, `Step_next`, `Step_last`, and `Text_position` for the words of a row without
    ///     numbers.
    public init(
        page: Binding<Int>,
        pageCount: Int,
        siblingCount: Int = 1,
        boundaryCount: Int = 1,
        firstAndLast: Bool = false,
        textStyle: PantrixTextStyle? = nil,
        style: PantrixPaginationStyle? = nil,
        colors: PantrixPaginationColors? = nil,
        tagKey: String? = nil
    ) {
        precondition(
            siblingCount >= 0 && boundaryCount >= 0,
            "A pagination shows none or more pages: \(siblingCount) beside the page, \(boundaryCount) at each end"
        )
        _page = page
        // What a list of nothing has is one empty page.
        self.pageCount = max(1, pageCount)
        // More pages to show than there are is all of them.
        fold = PaginationFold(
            siblings: min(siblingCount, self.pageCount),
            boundaries: min(boundaryCount, self.pageCount)
        )
        self.firstAndLast = firstAndLast
        self.textStyle = textStyle
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
    }

    public var body: some View {
        let theme = around.theme
        let resolved = theme.style(PantrixPaginationStyle.self, override: style)
        let paint = PaginationPaint(colors, isEnabled: around.isEnabled, around: around.written, in: theme.colors)
        let tag = around.tag("Pagination", tagKey)
        let look = PaginationLook(
            style: resolved,
            paint: paint,
            shape: theme.shape(resolved.itemShape ?? .full),
            type: textStyle ?? theme.typography.label,
            ring: around.ring,
            tag: tag
        )
        ViewThatFits(in: .horizontal) {
            if resolved.layout != .compact {
                ForEach(fold.narrower(than: pageCount), id: \.self) { fold in
                    AsksForTheWidest(width: widest(fold, look)) { numbered(fold, look) }
                }
            }
            compact(look).modifier(DrawnToFit())
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(theme.strings.pagination)
        .checkContrast("Pagination") { [isEnabled = around.isEnabled] in
            // What is turned off is faint on purpose.
            guard isEnabled else { return [] }
            return [
                .init("content on its ground", paint.content, on: .clear, need: .text),
                .init("control on its ground", paint.control, on: .clear, need: .mark),
                .init(
                    "selectedContent on selectedContainer",
                    paint.selectedContent,
                    on: paint.selectedContainer,
                    need: .text
                )
            ]
        }
        .pantrixTestTag(tag)
    }

    private var current: Int { min(max(1, page), pageCount) }

    /// How wide a row of numbers is on its widest page, every item a number as long as the last page's: a row that has
    /// the room on one page has it on all of them.
    private func widest(_ fold: PaginationFold, _ look: PaginationLook) -> CGFloat {
        let theme = around.theme
        let slot = max(look.size, theme.platform.minTouchTarget)
        let last = measured(theme.strings.number(pageCount), in: look.type, width: .infinity, typeSize).width.rounded(
            .up
        )
        let item = max(slot, last + theme.spacing.xs * 2)
        let count = CGFloat(fold.count(of: pageCount))
        let buttons: CGFloat = firstAndLast ? 4 : 2
        return buttons * slot + count * item + (buttons + count - 1) * (look.style.itemGap ?? 0)
    }

    private func numbered(_ fold: PaginationFold, _ look: PaginationLook) -> some View {
        let items = fold.items(page: current, of: pageCount)
        let place = items.firstIndex(of: current) ?? 0
        // A page keeps what it is as the row moves under it, and with that the focus it has. A gap is known by the side
        // of the page on screen it is on, of which there is one at the most.
        let known = items.enumerated().map { $1 ?? ($0 < place ? -1 : -2) }
        return HStack(spacing: look.style.itemGap) {
            steps(back: true, look)
            ForEach(known, id: \.self) { number in
                if number > 0 {
                    PageNumber(number: number, isCurrent: number == current, look: look) { go(to: number, via: "page") }
                        .focused($held, equals: .page(number))
                } else {
                    PaginationMark(icon: .moreHorizontal, look: look).accessibilityHidden(true)
                }
            }
            steps(back: false, look)
        }
        .modifier(keepsTheFocus(isNumbered: true))
    }

    private func compact(_ look: PaginationLook) -> some View {
        let strings = around.theme.strings
        func words(_ page: Int) -> some View {
            PantrixText(
                strings.pageOf(page, count: pageCount),
                style: look.type,
                color: look.paint.content,
                textAlign: .center,
                maxLines: 1,
                role: .label
            )
        }
        return HStack(spacing: look.style.itemGap) {
            steps(back: true, look).layoutPriority(1)
            // As wide as they are on the last page, where they are longest: next stands still as the page moves.
            words(pageCount).hidden()
                .overlay { words(current).pantrixTestTag(look.tag.map { "\($0).Text_position" }) }
                .padding(.horizontal, around.theme.spacing.sm)
            steps(back: false, look).layoutPriority(1)
        }
        .modifier(keepsTheFocus(isNumbered: false))
        // No page is chosen here for a screen reader to tell: the words between the buttons change, and are said.
        .onChange(of: current) { announce(strings.pageOf(current, count: pageCount), isUrgent: false) }
    }

    private func keepsTheFocus(isNumbered: Bool) -> KeepsTheFocus {
        KeepsTheFocus(held: $held, page: current, pageCount: pageCount, isNumbered: isNumbered)
    }

    /// The buttons before the pages, previous and the one to the first page, or the ones after them.
    @ViewBuilder
    private func steps(back isBack: Bool, _ look: PaginationLook) -> some View {
        let goes = around.isEnabled && (isBack ? current > 1 : current < pageCount)
        HStack(spacing: look.style.itemGap) {
            if firstAndLast, isBack { step(.first, look) { 1 } }
            step(isBack ? .previous : .next, look) { current + (isBack ? -1 : 1) }
            if firstAndLast, !isBack { step(.last, look) { pageCount } }
        }
        .disabled(!goes)
    }

    private func step(_ step: PaginationStep, _ look: PaginationLook, to page: @escaping () -> Int) -> some View {
        PageStep(step: step, look: look) { go(to: page(), via: step.rawValue) }.focused($held, equals: .step(step))
    }

    private func go(to number: Int, via way: String) {
        around.track(
            "Pagination",
            "select",
            tag: around.tag("Pagination", tagKey),
            props: ["page": "\(number)", "via": way]
        )
        page = number
    }
}

/// What every part of a row is drawn with.
private struct PaginationLook {
    let style: PantrixPaginationStyle
    let paint: PaginationPaint
    let shape: PantrixShape
    let type: PantrixTextStyle
    let ring: Color
    let tag: String?

    var size: CGFloat { style.itemSize ?? 0 }
    /// The icon of a button and of a gap: half an item and 4 points.
    var iconSize: CGFloat { size / 2 + 4 }
}

/// Asks for the width a row has on its widest page while it is asked how much it would like, and is as wide as it is
/// where it is laid out.
private struct AsksForTheWidest: Layout {
    let width: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        var size = subviews.first?.sizeThatFits(.unspecified) ?? .zero
        if proposal.width == nil { size.width = max(size.width, width) }
        return size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, proposal: .unspecified)
    }
}

/// A page's number: a button named by the page it opens, or the page on screen, which is pressed by nothing.
private struct PageNumber: View {
    let number: Int
    let isCurrent: Bool
    let look: PaginationLook
    let open: () -> Void
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let ink = isCurrent ? look.paint.selectedContent : look.paint.content
        Button {
            if !isCurrent { open() }
        } label: {
            PantrixText(theme.strings.number(number), style: look.type, color: ink, maxLines: 1, role: .decorative)
                .fixedSize()
                .padding(.horizontal, theme.spacing.xs)
                .frame(minWidth: look.size, minHeight: look.size)
        }
        .buttonStyle(
            PressStyle { label, state in
                label
                    .background(isCurrent ? look.paint.selectedContainer : .clear, in: look.shape)
                    .overlay { if !isCurrent { PressCover(state: state, ink: ink, shape: look.shape) } }
                    .focusRing(
                        state.isFocused,
                        shape: look.shape,
                        color: look.ring,
                        width: theme.platform.focusRingWidth
                    )
                    .minTouchTarget(theme.platform.minTouchTarget)
            }
        )
        .accessibilityLabel(theme.strings.page(number))
        .accessibilityValue(isCurrent ? theme.strings.currentPage : "")
        .accessibilityRemoveTraits(isCurrent ? .isButton : [])
        .accessibilityAddTraits(isCurrent ? .isSelected : [])
        .pantrixTestTag(look.tag.map { "\($0).Page_\(number)" })
    }
}

/// A button of the row: one of the pages' size with an arrow in it.
private struct PageStep: View {
    let step: PaginationStep
    let look: PaginationLook
    let go: () -> Void
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        Button(action: go) { PaginationMark(icon: icon, look: look) }
            .buttonStyle(
                PressStyle { label, state in
                    label
                        .overlay {
                            PressCover(state: state, ink: look.paint.control, shape: look.shape)
                                .frame(width: look.size, height: look.size)
                        }
                        .overlay {
                            Color.clear.frame(width: look.size, height: look.size)
                                .focusRing(
                                    state.isFocused,
                                    shape: look.shape,
                                    color: look.ring,
                                    width: theme.platform.focusRingWidth
                                )
                        }
                        .contentShape(.rect)
                }
            )
            .accessibilityLabel(name)
            .pantrixTestTag(look.tag.map { "\($0).Step_\(step.rawValue)" })
    }

    private var icon: PantrixVector {
        switch step {
        case .first: .firstPage
        case .previous: .chevronBack
        case .next: .chevronForward
        case .last: .lastPage
        }
    }

    private var name: String {
        switch step {
        case .first: theme.strings.firstPage
        case .previous: theme.strings.previousPage
        case .next: theme.strings.nextPage
        case .last: theme.strings.lastPage
        }
    }
}

/// Keeps the keyboard's focus in the row as the button that has it comes to the row's end and can no longer be pressed.
private struct KeepsTheFocus: ViewModifier {
    let held: FocusState<PaginationStop?>.Binding
    let page: Int
    let pageCount: Int
    let isNumbered: Bool
    @Environment(\.isEnabled) private var isEnabled

    func body(content: Content) -> some View {
        content
            .onChange(of: page) { handOver(held.wrappedValue) }
            // What can no longer be pressed may have dropped it already.
            .onChange(of: held.wrappedValue) { before, now in if now == nil { handOver(before) } }
    }

    private func handOver(_ stop: PaginationStop?) {
        guard isEnabled, let next = stop?.onward(at: page, of: pageCount, isNumbered: isNumbered) else { return }
        held.wrappedValue = next
    }
}

/// Draws a row that has no room even at its narrowest smaller, from the side it starts at, so that nothing of it is
/// cut.
private struct DrawnToFit: ViewModifier {
    func body(content: Content) -> some View {
        NoWiderThanItsRoom {
            content.visualEffect { row, place in
                let room = place.bounds(of: .named(Self.room))?.width ?? place.size.width
                return row.scaleEffect(place.size.width > room ? room / place.size.width : 1, anchor: .leading)
            }
        }
        .coordinateSpace(.named(Self.room))
    }

    private nonisolated static let room = "PantrixPagination.room"
}

/// As wide as what it holds, and no wider than the room it is given: what needs more goes on past its end.
private struct NoWiderThanItsRoom: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        var size = subviews.first?.sizeThatFits(proposal) ?? .zero
        size.width = min(size.width, proposal.width ?? .infinity)
        return size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
    }
}

/// An arrow, or the mark of the pages folded away between the ones shown, in the room of an item.
private struct PaginationMark: View {
    let icon: PantrixVector
    let look: PaginationLook
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.pantrixContentColor) private var contentColor

    var body: some View {
        let room = max(look.size, theme.platform.minTouchTarget)
        PantrixIcon(icon, size: look.iconSize, tint: isEnabled ? look.paint.control : faint)
            .frame(width: room, height: room)
    }

    /// What a button that has nowhere to go is drawn in: the theme's disabled ink, or a share of what is written there.
    private var faint: Color {
        let inks = [theme.colors.onSurface, theme.colors.textPrimary, theme.colors.textSecondary]
        guard let contentColor, !inks.contains(contentColor) else { return theme.colors.textDisabled }
        return contentColor.disabledOnAFill
    }
}
