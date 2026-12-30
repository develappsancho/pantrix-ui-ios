import PantrixFoundation
import SwiftUI

/// One tab of `PantrixTabs`: its label, an icon or a slot before it, a slot and a badge after it, and a key for
/// automation.
public struct PantrixTabItem {
    /// The tab's text, and its name for a screen reader.
    public let label: String
    /// What stands before the label, in the label's colour, or nil for nothing.
    public let icon: PantrixVector?
    /// Whether the tab can be selected.
    public let enabled: Bool
    /// A count or a dot after the label, or nil for none.
    public let badge: PantrixItemBadge?
    /// Whether the tab's document has changes that are not saved: a dot at the tab's end.
    public let unsaved: Bool
    /// The tab's automation key, the same in every language: it is `Tab_<tagKey>`, or `Tab_<index>` without one, inside
    /// the tag of a row that has a key.
    public let tagKey: String?
    /// Closes the tab, as a document's: a cross at its end, and the Delete key while the tab has the keyboard's focus.
    /// Nil for a tab that is not closed.
    public let onClose: (@MainActor () -> Void)?
    let leading: (@MainActor () -> AnyView)?
    let trailing: (@MainActor () -> AnyView)?

    /// - Parameters:
    ///   - label: The tab's text.
    ///   - icon: What stands before the label, or nil for nothing.
    ///   - enabled: Whether the tab can be selected.
    ///   - badge: A count or a dot after the label, or nil for none.
    ///   - unsaved: Whether the tab's document has changes that are not saved.
    ///   - tagKey: The tab's automation key.
    ///   - onClose: Closes the tab, or nil for one that is not closed.
    ///   - leading: What stands before the label in place of an icon, no larger than one: a status's dot, a person's
    ///     face.
    ///   - trailing: What stands after the label, in its colour and its type: a word, a tag.
    public init<Leading: View, Trailing: View>(
        label: String,
        icon: PantrixVector? = nil,
        enabled: Bool = true,
        badge: PantrixItemBadge? = nil,
        unsaved: Bool = false,
        tagKey: String? = nil,
        onClose: (@MainActor () -> Void)? = nil,
        @ViewBuilder leading: @escaping @MainActor () -> Leading = { EmptyView() },
        @ViewBuilder trailing: @escaping @MainActor () -> Trailing = { EmptyView() }
    ) {
        self.label = label
        self.icon = icon
        self.enabled = enabled
        self.badge = badge
        self.unsaved = unsaved
        self.tagKey = tagKey
        self.onClose = onClose
        self.leading = heldSlot(leading)
        self.trailing = heldSlot(trailing)
    }
}

/// A row of tabs that switches between views of the same content: one is selected, and a mark slides to the one that is
/// selected next.
///
/// The arrows of a keyboard select the tab beside the one that has the focus, and Home and End the first and the last.
///
/// ```swift
/// PantrixTabs(
///     tabs: [.init(label: String(localized: "Orders")), .init(label: String(localized: "Returns"))],
///     selectedIndex: $tab,
///     tagKey: "orders"
/// )
/// ```
public struct PantrixTabs<Trailing: View>: View {
    private var around = Surroundings()
    @Binding private var selectedIndex: Int
    private let tabs: [PantrixTabItem]
    private let scrollable: Bool
    private let style: PantrixTabsStyle?
    private let colors: PantrixTabsColors?
    private let tagKey: String?
    private let trailing: Trailing

    /// - Parameters:
    ///   - tabs: The tabs, in order.
    ///   - selectedIndex: The selected tab's place. Outside `tabs` none is selected.
    ///   - scrollable: Whether each tab is as wide as its label, in a row that scrolls sideways and keeps the selected
    ///     tab in view. Without it the tabs share the row's width.
    ///   - style: This row's own changes to the theme's `PantrixTabsStyle`.
    ///   - colors: The row's own colours, in place of the theme's.
    ///   - tagKey: The row's automation key: it is `Tabs_<tagKey>`, and its tabs are named inside it.
    ///   - trailing: What stands right after the last tab: a button that opens a new one.
    public init(
        tabs: [PantrixTabItem],
        selectedIndex: Binding<Int>,
        scrollable: Bool = false,
        style: PantrixTabsStyle? = nil,
        colors: PantrixTabsColors? = nil,
        tagKey: String? = nil,
        @ViewBuilder trailing: () -> Trailing = { EmptyView() }
    ) {
        self.tabs = tabs
        _selectedIndex = selectedIndex
        self.scrollable = scrollable
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
        self.trailing = trailing()
    }

    public var body: some View {
        TabRow(
            tabs: tabs,
            selectedIndex: $selectedIndex,
            isScrollable: scrollable,
            style: around.theme.style(PantrixTabsStyle.self, override: style),
            colors: colors,
            tag: around.tag("Tabs", tagKey),
            touchTarget: around.theme.platform.minTouchTarget
        ) {
            trailing
        }
    }
}

/// A row of tabs, for the library's own bars as well.
struct TabRow<Trailing: View>: View {
    let tabs: [PantrixTabItem]
    @Binding var selectedIndex: Int
    let isScrollable: Bool
    let style: PantrixTabsStyle
    let colors: PantrixTabsColors?
    let tag: String?
    let touchTarget: CGFloat
    @ViewBuilder let trailing: Trailing
    private var around = Surroundings()
    @Namespace private var mark
    @Environment(\.layoutDirection) private var direction
    @FocusState private var focused: Int?
    /// Whether the selected tab has been brought into view once: it glides there from then on.
    @State private var isOpened = false

    init(
        tabs: [PantrixTabItem],
        selectedIndex: Binding<Int>,
        isScrollable: Bool,
        style: PantrixTabsStyle,
        colors: PantrixTabsColors?,
        tag: String?,
        touchTarget: CGFloat,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.tabs = tabs
        _selectedIndex = selectedIndex
        self.isScrollable = isScrollable
        self.style = style
        self.colors = colors
        self.tag = tag
        self.touchTarget = touchTarget
        self.trailing = trailing()
    }

    private var indicator: PantrixTabIndicator { style.indicator ?? .underline }

    var body: some View {
        let paint = TabsPaint(colors, isPill: indicator == .pill, around)
        Group {
            if isScrollable { scrolled(paint) } else { row(paint) }
        }
        .background(alignment: .bottom) {
            if indicator != .pill { paint.divider.frame(height: style.dividerWidth ?? 0) }
        }
        .arrowKeys(among: $focused, count: tabs.count, isEnabled: { tabs[$0].enabled }) { select($0, "key") }
        .tabKeys(on: $focused, of: tabs, selected: selectedIndex) { select($0, "key") }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isTabBar)
        .checkContrast("Tabs") { [indicator] in
            let chosen: [PantrixContrastPair] =
                indicator == .pill
                ? [.init("selectedContent on indicator", paint.selectedContent, on: paint.indicator, need: .text)]
                : [.init("selectedContent on its ground", paint.selectedContent, on: .clear, need: .text)]
            return chosen + [
                .init("unselectedContent on its ground", paint.unselectedContent, on: .clear, need: .text)
            ]
        }
        .pantrixTestTag(tag)
    }

    private func scrolled(_ paint: TabsPaint) -> some View {
        ScrollViewReader { reader in
            ScrollView(.horizontal, showsIndicators: false) {
                row(paint).padding(.horizontal, style.edgePadding)
            }
            .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
            // A row that gets narrower or wider, in a window that is made smaller or on a device that is folded or
            // turned, has the tab back in its middle at once.
            .onGeometryChange(for: CGFloat.self, of: \.size.width) { _ in
                reader.scrollTo(selectedIndex, anchor: .center)
            }
            // A row that turns round with the language keeps its place from the side it began at.
            .onChange(of: direction) { reader.scrollTo(selectedIndex, anchor: .center) }
            .onChange(of: selectedIndex, initial: true) {
                let motion = around.theme.motion
                withAnimation(isOpened ? motion.animation(motion.normal) : nil) {
                    reader.scrollTo(selectedIndex, anchor: .center)
                }
                isOpened = true
            }
        }
    }

    private func row(_ paint: TabsPaint) -> some View {
        let motion = around.theme.motion
        return HStack(spacing: style.gap ?? 0) {
            ForEach(tabs.indices, id: \.self) { index in
                TabView(
                    tab: tabs[index],
                    isSelected: index == selectedIndex,
                    isScrollable: isScrollable,
                    style: style,
                    paint: paint,
                    tag: around.partTag("Tab", tabs[index].tagKey, at: index, in: tag),
                    touchTarget: touchTarget,
                    mark: mark
                ) { select(index, "click") }
                .focused($focused, equals: index)
                .id(index)
            }
            trailing
        }
        .animation(motion.animation(motion.normal), value: selectedIndex)
    }

    private func select(_ index: Int, _ via: String) {
        around.track("Tabs", "select", tag: tag, props: ["index": "\(index)", "via": via])
        selectedIndex = index
    }
}

/// One tab.
private struct TabView: View {
    let tab: PantrixTabItem
    let isSelected: Bool
    let isScrollable: Bool
    let style: PantrixTabsStyle
    let paint: TabsPaint
    let tag: String?
    let touchTarget: CGFloat
    let mark: Namespace.ID
    let select: () -> Void
    private var around = Surroundings()

    init(
        tab: PantrixTabItem,
        isSelected: Bool,
        isScrollable: Bool,
        style: PantrixTabsStyle,
        paint: TabsPaint,
        tag: String?,
        touchTarget: CGFloat,
        mark: Namespace.ID,
        select: @escaping () -> Void
    ) {
        self.tab = tab
        self.isSelected = isSelected
        self.isScrollable = isScrollable
        self.style = style
        self.paint = paint
        self.tag = tag
        self.touchTarget = touchTarget
        self.mark = mark
        self.select = select
    }

    /// A tab has no fill of its own: the label of one that cannot be chosen is a disabled text on what the tabs stand
    /// on.
    private var ink: Color {
        if !tab.enabled { return around.colors.textDisabled }
        return isSelected ? paint.selectedContent : paint.unselectedContent
    }

    private var indicator: PantrixTabIndicator { style.indicator ?? .underline }
    private var isMarkedByContent: Bool { style.indicatorWidth == .content }

    var body: some View {
        let theme = around.theme
        Button(action: select) { line }
            .buttonStyle(
                PressStyle { label, state in
                    label
                        .background { if isSelected, indicator == .pill { pill } }
                        .overlay { PressCover(state: state, ink: ink, shape: .rectangle) }
                        .overlay(alignment: indicator == .top ? .top : .bottom) {
                            if isSelected, !isMarkedByContent { markLine }
                        }
                        .focusRing(
                            state.isFocused,
                            shape: .rectangle,
                            color: around.ring,
                            width: theme.platform.focusRingWidth,
                            inset: true
                        )
                        .contentShape(.rect)
                }
            )
            .disabled(!tab.enabled)
            .accessibilityAddTraits(isSelected ? .isSelected : [])
            .accessibilityValue(tab.unsaved ? theme.strings.unsaved : "")
            .modifier(ClosedByAScreenReader(name: theme.strings.close, close: tab.onClose))
            .checkName("Tab", name: tab.label)
            .pantrixTestTag(tag)
    }

    private var line: some View {
        let theme = around.theme
        let iconSize = theme.iconSize(style.iconSize ?? .extraLarge)
        let type = style.label(isSelected: isSelected, in: theme.typography)
        return HStack(spacing: style.iconGap) {
            if let leading = tab.leading {
                slot(leading, type).inPlaceOfAnIcon(iconSize)
            } else if let icon = tab.icon {
                PantrixIcon(icon, size: iconSize, tint: ink)
            }
            PantrixText(tab.label, style: type, color: ink, maxLines: 1, role: .label)
            // It takes its room before the label, which is cut where the tab is narrow.
            if let trailing = tab.trailing { slot(trailing, type).layoutPriority(1) }
            if let badge = tab.badge { ItemBadgeMark(badge: badge) }
            if tab.onClose != nil || tab.unsaved { end(iconSize) }
        }
        .frame(minHeight: max(style.height ?? 0, touchTarget))
        .overlay(alignment: indicator == .top ? .top : .bottom) { if isSelected, isMarkedByContent { markLine } }
        .padding(.horizontal, style.horizontalPadding)
        .frame(
            minWidth: isScrollable ? style.minTabWidth : nil,
            maxWidth: isScrollable ? nil : .infinity
        )
    }

    /// What stands in a slot is drawn as the label is, unless it says otherwise.
    private func slot(_ content: () -> AnyView, _ type: PantrixTextStyle) -> some View {
        content().environment(\.pantrixContentColor, ink).environment(\.pantrixTextStyle, type)
    }

    @ViewBuilder
    private var markLine: some View {
        if indicator == .underline || indicator == .top {
            let height = style.indicatorHeight ?? 0
            PantrixShape.rounded(height)
                .part(isFirst: indicator == .underline, isLast: indicator == .top, along: .vertical)
                .fill(paint.indicator)
                .frame(height: height)
                .matchedGeometryEffect(id: "mark", in: mark)
                .allowsHitTesting(false)
        }
    }

    private var pill: some View {
        Capsule().fill(paint.indicator).matchedGeometryEffect(id: "mark", in: mark).padding(style.indicatorPadding ?? 0)
    }

    /// The cross a document's tab is closed by, or the dot that says it has changes.
    @ViewBuilder
    private func end(_ size: CGFloat) -> some View {
        let dot = Circle().fill(ink).frame(width: size * 0.4, height: size * 0.4)
        if let close = tab.onClose {
            Button(action: close) {
                Group {
                    if tab.unsaved { dot } else { PantrixIcon(.close, size: size * 0.75, tint: ink) }
                }
                .frame(width: size, height: size)
            }
            .buttonStyle(
                PressStyle { label, state in
                    label
                        .background { PressCover(state: state, ink: ink, shape: .capsule) }
                        .contentShape(Rectangle().inset(by: -8))
                }
            )
            // The tab itself offers a screen reader to be closed.
            .accessibilityHidden(true)
        } else {
            dot.frame(width: size, height: size)
        }
    }
}

/// Offers a screen reader to close a tab.
private struct ClosedByAScreenReader: ViewModifier {
    let name: String
    let close: (() -> Void)?

    func body(content: Content) -> some View {
        if let close { content.accessibilityAction(named: name, close) } else { content }
    }
}
