import PantrixFoundation
import SwiftUI

/// A layer beside something, holding more about it than the thing itself can show: what a status means, what a field
/// expects, a few controls for one row.
///
/// It is anchored and dims nothing. It stands on `side` of its anchor while the window has room for it there and on the
/// opposite side otherwise, follows the anchor as the page scrolls, and never comes closer to the window's edges, its
/// bars or the keyboard than the style's margin. What it holds wraps, and scrolls under the title.
///
/// A press outside it and Escape close it unless `dismissible` is false. The first press outside does only that: what
/// is under it is not pressed, so a press on the anchor closes the popover and does not open it again. With
/// `passesPresses` it is what it lands on's as well.
///
/// ```swift
/// PantrixPopover(visible: $isExplained, title: String(localized: "Awaiting payment"), tagKey: "status") {
///     PantrixButton(String(localized: "Status")) { isExplained = true }
/// } content: {
///     PantrixText(String(localized: "The order leaves once the payment is in."))
/// }
/// ```
public struct PantrixPopover<Anchor: View, Content: View>: View {
    private let visible: Binding<Bool>
    private let traits: PopoverTraits
    private let anchor: Anchor
    private let content: () -> Content

    /// - Parameters:
    ///   - visible: Whether the popover is shown. It is set to false as the person closes it, and as its anchor is
    ///     scrolled out of view.
    ///   - side: The side of the anchor the popover prefers.
    ///   - alignment: How the popover lines up with the anchor along that side.
    ///   - title: A heading at the top of the popover, which stays in view while what is under it scrolls, and what a
    ///     screen reader says as the popover appears.
    ///   - dismissible: Whether a press outside, Escape and an anchor scrolled out of view close it. Turn it off only
    ///     for a popover that something in `content` closes.
    ///   - style: This popover's own changes to the theme's `PantrixPopoverStyle`.
    ///   - colors: The popover's own colours, in place of the theme's.
    ///   - presentation: How the popover is shown: beside its anchor, as a sheet from the bottom of the window, or the
    ///     one in a narrow window and the other in a wider one.
    ///   - passesPresses: Whether a press outside the popover goes on to what it lands on as well as closing it: with
    ///     several popovers side by side, a filter bar's, one press goes from one to the next. A sheet passes none.
    ///   - tagKey: The popover's automation key: it is `Popover_<tagKey>`. Without one it has no tag.
    ///   - anchor: What the popover stands beside: the control that opens it.
    ///   - content: What the popover holds, one under the other.
    public init(
        visible: Binding<Bool>,
        side: PantrixPopoverSide = .bottom,
        alignment: PantrixPopoverAlignment = .center,
        title: String? = nil,
        dismissible: Bool = true,
        style: PantrixPopoverStyle? = nil,
        colors: PantrixPopoverColors? = nil,
        presentation: PantrixOverlayPresentation = .popover,
        passesPresses: Bool = false,
        tagKey: String? = nil,
        @ViewBuilder anchor: () -> Anchor,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.visible = visible
        traits = PopoverTraits(
            side: side,
            alignment: alignment,
            title: title,
            isDismissible: dismissible,
            style: style,
            colors: colors,
            presentation: presentation,
            tagKey: tagKey,
            passesPresses: passesPresses
        )
        self.anchor = anchor()
        self.content = content
    }

    public var body: some View {
        anchor.modifier(PopoverModifier(visible: visible, traits: traits, popover: content))
    }
}

/// What a popover is told.
struct PopoverTraits {
    var side = PantrixPopoverSide.bottom
    var alignment = PantrixPopoverAlignment.center
    var title: String?
    var isDismissible = true
    var style: PantrixPopoverStyle?
    var colors: PantrixPopoverColors?
    var presentation = PantrixOverlayPresentation.popover
    var tagKey: String?
    /// Whether a press outside it reaches what is there.
    var passesPresses = false
    /// The room inside the popover's edge, or nil for the style's.
    var padding: CGFloat?
    /// How tall it gets while it is open, where it opens lower.
    var tallest: CGFloat = 0
}

/// A popover on its anchor, for the library's own ones as well.
struct PopoverModifier<Popover: View>: ViewModifier {
    @Binding var visible: Bool
    let traits: PopoverTraits
    @ViewBuilder let popover: () -> Popover
    var around = Surroundings()
    @Environment(\.pantrixOverlayWindow) private var overlay
    @State private var kept = KeptWhileOpen<Bool>()

    func body(content: Content) -> some View {
        let theme = around.theme
        let style = theme.style(PantrixPopoverStyle.self, override: traits.style)
        let paint = PopoverPaint(traits.colors, in: around.colors)
        let tag = around.tag("Popover", traits.tagKey)
        let isSheet = kept.taking(traits.presentation.isSheet(in: overlay), isOpen: visible)
        let padding = traits.padding ?? style.padding ?? theme.spacing.lg
        content
            .anchoredOverlay(
                isShown: visible && !isSheet,
                traits: AnchoredTraits(
                    placement: AnchoredPlacement(
                        side: traits.side,
                        alignment: traits.alignment,
                        gap: style.gap ?? 0,
                        margin: style.margin ?? 0,
                        tallest: traits.tallest
                    ),
                    isDismissible: traits.isDismissible,
                    passesPresses: traits.passesPresses,
                    paneTitle: traits.title,
                    tag: tag
                ),
                onDismiss: { dismiss(tag) }
            ) { _ in
                PopoverSurface(title: traits.title, style: style, paint: paint, padding: padding, content: popover)
                    .checkName("Popover", name: traits.title)
            }
            .sheetHost(
                isShown: visible && isSheet,
                sheet: SheetTraits(
                    title: traits.title,
                    isDismissible: traits.isDismissible,
                    colors: PantrixSheetColors(container: paint.container, title: paint.title, content: paint.content),
                    tag: tag
                ),
                onDismiss: { _ in dismiss(tag) }
            ) {
                PopoverContent(content: popover).padding(.horizontal, padding)
            }
            .onChange(of: visible, initial: true) { if visible { around.track("Popover", "open", tag: tag) } }
    }

    private func dismiss(_ tag: String?) {
        around.track("Popover", "dismiss", tag: tag)
        visible = false
    }
}

/// The popover itself, as it stands beside its anchor.
struct PopoverSurface<Content: View>: View {
    let title: String?
    let style: PantrixPopoverStyle
    let paint: PopoverPaint
    let padding: CGFloat
    @ViewBuilder let content: () -> Content
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixSurface(
            color: paint.container,
            shape: theme.shape(style.shape ?? .medium),
            border: paint.border,
            elevation: style.shadow == nil ? style.elevation ?? 0 : 0,
            shadow: style.shadow.map(theme.shadow) ?? .none
        ) {
            HuggingFrame(
                minWidth: style.minWidth ?? 0,
                maxWidth: style.maxWidth ?? .infinity,
                maxHeight: style.maxHeight ?? .infinity
            ) {
                HuggingColumn {
                    if let title {
                        PantrixText(
                            title,
                            // As large as what is under it, and told from it by its weight.
                            style: theme.typography.body.merged(with: PantrixTextStyle(weight: .semibold)),
                            color: paint.title,
                            role: .heading(level: 2)
                        )
                        .padding(.bottom, theme.spacing.sm)
                    }
                    HuggingScroll(reach: EdgeInsets(all: theme.platform.focusRingReach)) {
                        PopoverContent(content: content)
                    }
                    .written(in: paint.content, on: paint.container, theme.colors)
                    .layoutPriority(-1)
                }
                .padding(padding)
            }
        }
        .checkContrast("Popover") { [title, paint] in
            title == nil ? [] : [.init("title on container", paint.title, on: paint.container, need: .text)]
        }
    }
}

private struct PopoverContent<Content: View>: View {
    @ViewBuilder let content: () -> Content
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) { content() }
            .environment(\.pantrixTextStyle, theme.typography.body)
    }
}
