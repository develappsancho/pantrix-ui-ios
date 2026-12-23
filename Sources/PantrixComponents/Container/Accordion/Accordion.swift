import PantrixFoundation
import SwiftUI

/// How the sections of a `PantrixAccordion` are told apart.
public enum PantrixAccordionVariant: CaseIterable, Hashable, Sendable {
    /// A line between one section and the next, and nothing round the set: for a page's own column.
    case plain
    /// One edge round the whole set, with a line between the sections inside it.
    case bordered
    /// Each section a card of its own, with a gap between one and the next.
    case separated
}

/// One section of a `PantrixAccordion`: its header, and what the header opens.
public struct PantrixAccordionSection: Identifiable {
    /// What the accordion's `expanded` holds for this section, the same in every language. No two sections have one
    /// key.
    public let key: String
    /// The header's text, and the section's name for a screen reader.
    public let title: String
    /// A second line under the title, or nil for none.
    public let subtitle: String?
    /// What stands before the title, or nil for nothing.
    public let icon: PantrixVector?
    /// Whether the header can be pressed. One that cannot holds its section as it is.
    public let enabled: Bool
    /// The section's automation key, where it is not `key`.
    public let tagKey: String?
    let trailing: (@MainActor () -> AnyView)?
    let content: @MainActor () -> AnyView

    /// The section's key.
    public var id: String { key }

    /// - Parameters:
    ///   - key: What the accordion's `expanded` holds for this section.
    ///   - title: The header's text.
    ///   - subtitle: A second line under the title, or nil.
    ///   - icon: What stands before the title, or nil for nothing.
    ///   - enabled: Whether the header can be pressed.
    ///   - tagKey: The section's automation key, where it is not `key`: the header is `Header_<tagKey>` and what it
    ///     opens `Content_<tagKey>`, inside the tag of an accordion that has a key.
    ///   - content: What the section shows while it is open, one thing under another.
    ///   - trailing: What stands between the title and the chevron: a count, a badge. It is a part of the header's
    ///     button.
    public init<Content: View, Trailing: View>(
        key: String,
        title: String,
        subtitle: String? = nil,
        icon: PantrixVector? = nil,
        enabled: Bool = true,
        tagKey: String? = nil,
        @ViewBuilder content: @escaping @MainActor () -> Content,
        @ViewBuilder trailing: @escaping @MainActor () -> Trailing = { EmptyView() }
    ) {
        self.key = key
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.enabled = enabled
        self.tagKey = tagKey
        self.content = { AnyView(content()) }
        self.trailing = heldSlot(trailing)
    }
}

/// Sections whose content folds away under their headers, so that a long page can be read a part at a time.
///
/// Which sections are open is the caller's: that is what lets a screen open the section a link points at, or close
/// everything by a button of its own. A header is a button and a heading, and says whether its section is open.
///
/// ```swift
/// PantrixAccordion(
///     sections: [
///         .init(key: "delivery", title: String(localized: "When will it arrive?")) {
///             PantrixText(String(localized: "Within three days."))
///         }
///     ],
///     expanded: $open,
///     tagKey: "faq"
/// )
/// ```
public struct PantrixAccordion: View {
    private var around = Surroundings()
    private let sections: [PantrixAccordionSection]
    @Binding private var expanded: Set<String>
    private let variant: PantrixAccordionVariant
    private let singleExpanded: Bool
    private let style: PantrixAccordionStyle?
    private let colors: PantrixAccordionColors?
    private let tagKey: String?

    /// - Parameters:
    ///   - sections: The sections, in the order they are shown.
    ///   - expanded: The keys of the sections that are open.
    ///   - variant: How the sections are told apart.
    ///   - singleExpanded: Whether opening a section closes whichever was open.
    ///   - style: This accordion's own changes to the theme's `PantrixAccordionStyle`.
    ///   - colors: The accordion's own colours, in place of the theme's.
    ///   - tagKey: The accordion's automation key: it is `Accordion_<tagKey>`, a header in it
    ///     `Accordion_<tagKey>.Header_<key>` and what it opens `Accordion_<tagKey>.Content_<key>`.
    public init(
        sections: [PantrixAccordionSection],
        expanded: Binding<Set<String>>,
        variant: PantrixAccordionVariant = .plain,
        singleExpanded: Bool = false,
        style: PantrixAccordionStyle? = nil,
        colors: PantrixAccordionColors? = nil,
        tagKey: String? = nil
    ) {
        assert(Set(sections.map(\.key)).count == sections.count, "No two sections of an accordion have one key")
        self.sections = sections
        _expanded = expanded
        self.variant = variant
        self.singleExpanded = singleExpanded
        self.style = style
        self.colors = colors
        self.tagKey = tagKey
    }

    public var body: some View {
        let resolved = around.theme.style(PantrixAccordionStyle.self, override: style)
        let paint = AccordionPaint(colors, variant, around: around.written, in: around.colors)
        let look = AccordionLook(
            style: resolved,
            paint: paint,
            variant: variant,
            edge: around.theme.shape(resolved.shape ?? .large),
            tag: around.tag("Accordion", tagKey)
        )
        VStack(spacing: variant == .separated ? resolved.sectionGap ?? 0 : 0) {
            ForEach(Array(sections.enumerated()), id: \.element.key) { index, section in
                VStack(spacing: 0) {
                    if variant != .separated, index > 0 {
                        PantrixHorizontalDivider(color: paint.divider, thickness: resolved.borderWidth ?? 0)
                    }
                    AccordionSectionView(
                        section: section,
                        isOpen: expanded.contains(section.key),
                        isFirst: index == 0,
                        isLast: index == sections.count - 1,
                        look: look
                    ) { toggle(section.key, look.tag) }
                }
            }
        }
        .background(variant == .plain ? paint.container : .clear)
        .modifier(Edged(look: variant == .bordered ? look : nil))
        .checkContrast("Accordion") {
            [
                .init("title on container", paint.title, on: paint.container, need: .text),
                .init("quiet text on container", paint.quiet, on: paint.container, need: .text)
            ]
        }
        .accessibilityElement(children: .contain)
        .pantrixTestTag(look.tag)
    }

    private func toggle(_ key: String, _ tag: String?) {
        let wasOpen = expanded.contains(key)
        around.track("Accordion", wasOpen ? "collapse" : "expand", tag: tag, props: ["section": key])
        let motion = around.theme.motion
        withAnimation(motion.animation(motion.normal)) {
            if wasOpen {
                expanded.remove(key)
            } else if singleExpanded {
                expanded = [key]
            } else {
                expanded.insert(key)
            }
        }
    }
}

/// What the sections of an accordion are drawn with.
private struct AccordionLook {
    let style: PantrixAccordionStyle
    let paint: AccordionPaint
    let variant: PantrixAccordionVariant
    let edge: PantrixShape
    let tag: String?
}

/// The edge round a set of sections, or round one, and the fill inside it.
private struct Edged: ViewModifier {
    let look: AccordionLook?

    func body(content: Content) -> some View {
        if let look {
            let width = look.style.borderWidth ?? 0
            content
                .padding(width)
                .background(look.paint.container)
                .clipShape(look.edge)
                .edge(look.paint.divider, width: width, in: look.edge)
        } else {
            content
        }
    }
}

private struct AccordionSectionView: View {
    let section: PantrixAccordionSection
    let isOpen: Bool
    let isFirst: Bool
    let isLast: Bool
    let look: AccordionLook
    let toggle: () -> Void
    private var around = Surroundings()

    init(
        section: PantrixAccordionSection,
        isOpen: Bool,
        isFirst: Bool,
        isLast: Bool,
        look: AccordionLook,
        toggle: @escaping () -> Void
    ) {
        self.section = section
        self.isOpen = isOpen
        self.isFirst = isFirst
        self.isLast = isLast
        self.look = look
        self.toggle = toggle
    }

    var body: some View {
        VStack(spacing: 0) {
            header.disabled(!section.enabled)
            if isOpen {
                let room = look.style.contentPadding ?? 0
                VStack(alignment: .leading, spacing: around.theme.spacing.sm) { section.content() }
                    .environment(\.pantrixContentColor, look.paint.slots)
                    .padding([.horizontal, .bottom], room)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .contain)
                    .pantrixTestTag(tag("Content"))
                    .transition(.opacity)
            }
        }
        .clipped()
        .modifier(Edged(look: look.variant == .separated ? look : nil))
    }

    private func tag(_ part: String) -> String? {
        around.partTag(part, section.tagKey ?? section.key, at: 0, in: look.tag)
    }

    private var isEnabled: Bool { around.isEnabled && section.enabled }

    private var header: some View {
        let theme = around.theme
        let ink = isEnabled ? look.paint.title : look.paint.disabled
        let outline = headerShape
        return Button(action: toggle) { line(ink) }
            .buttonStyle(
                PressStyle { label, state in
                    label
                        .overlay { PressCover(state: state, ink: ink, shape: .rectangle) }
                        .focusRing(
                            state.isFocused,
                            shape: outline,
                            color: look.paint.ring,
                            width: theme.platform.focusRingWidth,
                            inset: true
                        )
                        .contentShape(.rect)
                }
            )
            .accessibilityAddTraits(.isHeader)
            .accessibilityValue(isOpen ? theme.strings.expanded : theme.strings.collapsed)
            .pantrixTestTag(tag("Header"))
    }

    /// The header's outline for its ring, which follows the edge's corners where the header meets them.
    private var headerShape: PantrixShape {
        let isSeparated = look.variant == .separated
        let isBordered = look.variant == .bordered
        let meetsTheTop = isSeparated || (isBordered && isFirst)
        let meetsTheBottom = !isOpen && (isSeparated || (isBordered && isLast))
        return look.edge.part(isFirst: meetsTheTop, isLast: meetsTheBottom, along: .vertical)
    }

    private func line(_ ink: Color) -> some View {
        let theme = around.theme
        let style = look.style
        let quiet = isEnabled ? look.paint.quiet : look.paint.disabled
        let size = theme.iconSize(style.iconSize ?? .extraLarge)
        return HStack(spacing: style.iconGap) {
            if let icon = section.icon { PantrixIcon(icon, size: size, tint: ink) }
            VStack(alignment: .leading, spacing: 0) {
                PantrixText(
                    section.title,
                    style: theme.typography.body.merged(with: PantrixTextStyle(weight: .semibold)),
                    color: ink,
                    role: .label
                )
                if let subtitle = section.subtitle {
                    PantrixText(subtitle, style: theme.typography.footnote, color: quiet)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            section.trailing?()
                .environment(\.pantrixContentColor, isEnabled ? look.paint.slots : look.paint.disabled)
            PantrixIcon(.chevronDown, size: size, tint: quiet)
                .rotationEffect(.degrees(isOpen ? 180 : 0))
                .animation(theme.motion.animation(theme.motion.normal), value: isOpen)
        }
        .padding(.horizontal, style.horizontalPadding)
        .padding(.vertical, style.verticalPadding)
        .frame(minHeight: max(style.headerMinHeight ?? 0, theme.platform.minTouchTarget))
    }
}
