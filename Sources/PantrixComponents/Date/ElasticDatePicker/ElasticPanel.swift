import PantrixFoundation
import SwiftUI

/// How a panel of an elastic date picker is laid out.
struct ElasticPanelLook {
    /// How wide what it holds is, or nil for as wide as the popover gets.
    var width: CGFloat?
    /// The widest and the tallest the popover gets.
    let popover: PantrixPopoverStyle
    /// How tall it is on its tallest tab.
    var tallest: CGFloat = 0

    /// The quick menu's: Elastic UI's width, and as tall as ten ranges used lately.
    static let quickMenu = ElasticPanelLook(popover: PantrixPopoverStyle(maxWidth: 400, maxHeight: 640))

    /// An end's: as wide as its calendar and the times of a day beside it, and as tall as its calendar's tab.
    @MainActor
    static func end(in theme: PantrixThemeValues) -> ElasticPanelLook {
        let calendar = theme.style(PantrixDatePickerStyle.self)
        return ElasticPanelLook(
            width: calendar.width + theme.spacing.sm + TimeSlots.width,
            popover: PantrixPopoverStyle(maxWidth: 560, maxHeight: 640),
            // The calendar's title, its days' names and its six weeks, and over and under it the tabs, the moment's
            // field and the room between them.
            tallest: (calendar.cellSize ?? 0) * 7.75 + (calendar.padding ?? 0) * 2 + 104
        )
    }
}

/// A part of the picker and the panel it opens: in a popover beside it, a sheet or a dialog.
///
/// A panel is set close: its controls are a step lower than a form's, and the theme's `sm` is between its parts and
/// inside its edge.
struct ElasticPanel: ViewModifier {
    let model: ElasticModel
    let kind: ElasticPanelKind
    let look: ElasticPanelLook
    let panel: () -> AnyView
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixOverlayWindow) private var overlay
    @State private var kept = KeptWhileOpen<PantrixDatePickerPresentation>()

    func body(content: Content) -> some View {
        let isOpen = model.panel == kind
        let shown = kept.taking(model.options.presentation.shown(in: overlay), isOpen: isOpen)
        let key = model.key(kind.rawValue)
        let gap = theme.spacing.sm
        func opened(_ way: PantrixDatePickerPresentation) -> Binding<Bool> {
            Binding {
                isOpen && shown == way
            } set: {
                if !$0 { model.close(kind) }
            }
        }
        return
            content
            .modifier(
                PopoverModifier(
                    visible: opened(.popover),
                    traits: PopoverTraits(
                        alignment: .start,
                        style: look.popover,
                        tagKey: key,
                        // A press outside goes on to what it lands on, as one outside Elastic UI's does.
                        passesPresses: true,
                        padding: gap,
                        tallest: look.tallest
                    )
                ) {
                    controls.frame(maxWidth: look.width ?? .infinity, alignment: .leading)
                }
            )
            .modifier(
                SheetModifier(visible: opened(.sheet), sheet: SheetTraits(paneTitle: name), tagKey: key) {
                    controls.frame(maxWidth: .infinity, alignment: .leading).padding(.horizontal, theme.spacing.lg)
                }
            )
            .modifier(
                DialogModifier(
                    visible: opened(.dialog),
                    head: DialogHead(),
                    isDismissible: true,
                    style: PantrixDialogStyle(maxWidth: look.width.map { $0 + gap * 2 } ?? look.popover.maxWidth),
                    colors: nil,
                    padding: gap,
                    paneTitle: name,
                    tagKey: key
                ) {
                    EmptyView()
                } extra: {
                    controls.frame(maxWidth: .infinity, alignment: .leading)
                }
            )
    }

    private var controls: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) { panel() }
            // 8 lower than a form's, since one panel holds many of them.
            .pantrixStyles(
                PantrixTextFieldStyle(height: 36, verticalPadding: 6, iconPadding: 8),
                PantrixTabsStyle(height: 36)
            )
    }

    /// What a screen reader announces as a sheet or a dialog appears, which has no title on show.
    private var name: String {
        switch kind {
        case .start: theme.strings.startDate
        case .end: theme.strings.endDate
        case .quickMenu:
            model.options.layout == .autoRefreshOnly ? theme.strings.autoRefresh : theme.strings.quickSelect
        }
    }
}

/// A button of a panel: as tall as the panel's text fields, in its words, or its icon alone where there is no room for
/// them.
struct PanelButton: View {
    let text: String
    let tagKey: String?
    var variant = PantrixButtonVariant.soft
    var fullWidth = false
    /// What stands for the words, or nil to show them.
    var icon: PantrixVector?
    let action: () -> Void
    private var around = Surroundings()

    init(
        _ text: String,
        variant: PantrixButtonVariant = .soft,
        fullWidth: Bool = false,
        icon: PantrixVector? = nil,
        tagKey: String?,
        action: @escaping () -> Void
    ) {
        self.text = text
        self.tagKey = tagKey
        self.variant = variant
        self.fullWidth = fullWidth
        self.icon = icon
        self.action = action
    }

    var body: some View {
        let theme = around.theme
        let style = theme.style(PantrixButtonStyle.self)
        // The largest of the sizes that is no taller than the panel's text fields.
        let field = theme.style(PantrixTextFieldStyle.self).height ?? 0
        let size = PantrixButtonSize.allCases.last { style[$0].height ?? 0 <= field } ?? .extraSmall
        let shape = theme.shape(style.shape ?? .medium)
        let colors = variant.colors(in: around.colors, on: around.written)
        if let icon {
            IconButtonCore(
                accessibilityLabel: text,
                variant: variant,
                size: .medium,
                shape: shape,
                colors: colors,
                tag: around.tag("Button", tagKey),
                touchTarget: 0,
                // As tall as the button of words it stands for.
                style: PantrixIconButtonStyle(medium: .init(size: style[size].height)),
                action: action
            ) {
                PantrixIcon(icon, size: theme.iconSize(style[size].iconSize ?? .medium))
            }
        } else {
            ButtonCore(
                accessibilityLabel: nil,
                variant: variant,
                size: size,
                loading: false,
                fill: fullWidth ? .horizontal : [],
                style: style,
                shape: shape,
                colors: colors,
                tag: around.tag("Button", tagKey),
                touchTarget: 0,
                action: action
            ) { isLoading in
                ButtonLabel(text: text, size: size, style: style, isLoading: isLoading) {
                    EmptyView()
                } trailing: {
                    EmptyView()
                }
            }
        }
    }
}

/// A panel's Apply: its word where there is room for it, and its tick alone where there is not. A screen reader hears
/// the one that is shown.
struct ApplyButton: View {
    let tagKey: String?
    let canApply: Bool
    let action: () -> Void
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        ViewThatFits(in: .horizontal) {
            PanelButton(theme.strings.apply, tagKey: tagKey, action: action).fixedSize()
            PanelButton(theme.strings.apply, icon: .check, tagKey: tagKey, action: action).fixedSize()
        }
        .disabled(!canApply)
    }
}

/// A section's name over it.
struct SectionName: View {
    let name: String
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        PantrixText(
            name,
            style: theme.typography.label.merged(with: PantrixTextStyle(weight: .semibold)),
            role: .heading(level: 3)
        )
    }
}
