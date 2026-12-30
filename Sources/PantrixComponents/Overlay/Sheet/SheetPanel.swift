import PantrixFoundation
import SwiftUI

/// What a sheet is drawn as: its handle and its title over what it holds.
struct SheetPanel<Trailing: View, Content: View>: View {
    let sheet: SheetTraits
    let style: PantrixSheetStyle
    let paint: SheetPaint
    /// How much of the sheet's top lies under the status bar.
    var topInset: CGFloat = 0
    /// What the window's bars and the keyboard take of the sheet.
    var insets = EdgeInsets()
    /// What moves the sheet by its header alone.
    var headerPan: SheetPan?
    /// What opens a half open sheet fully by what it holds, where the header alone moves it otherwise.
    var contentPan: SheetPan?
    let drag: SheetDrag
    let onClose: () -> Void
    @ViewBuilder let titleTrailing: () -> Trailing
    @ViewBuilder let content: () -> Content
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let shape = sheet.outline(theme.shape(style.shape ?? .large))
        PantrixSurface(
            color: paint.container,
            // Its top corners square off as it slides under the status bar.
            shape: topInset > 0 ? .rectangle : shape,
            elevation: style.shadow == nil ? style.elevation ?? 0 : 0,
            shadow: style.shadow.map(theme.shadow) ?? .none
        ) {
            HuggingColumn {
                header
                    .padding(.top, topInset)
                    .contentShape(.rect)
                    .modifier(MovedByPan(pan: headerPan))
                contents
                    // For the drag alone: a screen reader would take it for the frame of a single thing in the sheet.
                    .contentShape(.interaction, .rect)
                    .modifier(MovedByPan(pan: contentPan))
                    .layoutPriority(-1)
            }
            .padding(reached)
            .frame(
                maxWidth: .infinity,
                maxHeight: sheet.fillsTheHeight ? .infinity : nil,
                alignment: .topLeading
            )
        }
        .checkContrast("Sheet") { [paint, isNamed = sheet.name != nil] in
            isNamed ? [.init("title on container", paint.title, on: paint.container, need: .text)] : []
        }
    }

    /// What the sheet keeps clear at the edges it reaches. The status bar is the header's.
    private var reached: EdgeInsets {
        var reached = insets
        if sheet.isAtTheBottom { reached.top = 0 }
        return reached
    }

    @ViewBuilder
    private var header: some View {
        let spacing = theme.spacing
        let hasHandle = sheet.isAtTheBottom && sheet.isDraggable
        VStack(spacing: 0) {
            if hasHandle { SheetHandle(style: style, color: paint.handle, drag: drag) }
            if sheet.name != nil || sheet.hasCloseButton {
                HStack(spacing: 0) {
                    title
                    if sheet.hasCloseButton { close.padding(.trailing, sides) }
                }
                .padding(.top, hasHandle ? spacing.sm : spacing.lg)
                .clearOfWindowControls(.leading)
            } else if !hasHandle {
                // With no line here and no handle the content stands at the sheet's padding from its top, as a title
                // would.
                Color.clear.frame(height: spacing.lg - spacing.sm)
            }
        }
        .frame(maxWidth: .infinity)
    }

    /// How far the header's line stands from the sheet's sides.
    private var sides: CGFloat { style.horizontalPadding ?? theme.spacing.lg }

    @ViewBuilder
    private var close: some View {
        if let shape = style.closeButtonShape {
            let button = theme.style(PantrixIconButtonStyle.self)
            let side = button[.medium].size ?? 0
            IconButtonCore(
                accessibilityLabel: theme.strings.close,
                variant: .outline,
                size: .medium,
                shape: theme.shape(shape),
                colors: PantrixButtonColors(
                    container: paint.closeContainer,
                    content: paint.closeIcon,
                    border: paint.closeBorder
                ),
                tag: sheet.closeTag,
                touchTarget: theme.platform.minTouchTarget,
                style: button,
                action: onClose
            ) {
                PantrixIcon(.close, size: theme.iconSize(button[.medium].iconSize ?? .medium))
            }
            // Its edge lines up with the title's, and the room a finger needs reaches past it.
            .padding(min(0, side - theme.platform.minTouchTarget) / 2)
        } else {
            CloseButton(size: .medium, ink: paint.closeIcon, tag: sheet.closeTag, action: onClose)
        }
    }

    @ViewBuilder
    private var title: some View {
        let spacing = theme.spacing
        if let name = sheet.name {
            PantrixText(name, style: theme.typography.title, color: paint.title, role: .heading(level: 2))
                .padding(.horizontal, sides)
                .frame(maxWidth: .infinity, alignment: .leading)
            if Trailing.self != EmptyView.self {
                titleTrailing()
                    .environment(\.pantrixContentColor, paint.title)
                    .environment(\.pantrixTextStyle, theme.typography.title)
                    .padding(.trailing, sheet.hasCloseButton ? spacing.sm : sides)
            }
        } else {
            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var contents: some View {
        let spacing = theme.spacing
        let column = VStack(alignment: .leading, spacing: 0) { content() }
            .frame(maxWidth: .infinity, alignment: .leading)
            .written(in: paint.content, on: paint.container, theme.colors)
        if sheet.scrolls {
            // Its sides are the content's own to keep, and its foot has room.
            HuggingScroll(reach: EdgeInsets(top: theme.platform.focusRingReach, leading: 0, bottom: 0, trailing: 0)) {
                column.padding(.bottom, spacing.lg)
            }
            .padding(.top, spacing.sm)
        } else {
            column.frame(maxHeight: sheet.fillsTheHeight ? .infinity : nil, alignment: .top)
                // A pane has its own room at its edges.
                .padding(.top, sheet.isPane ? 0 : spacing.sm)
        }
    }
}

/// Has a finger on the view move a sheet, where there is a way to.
struct MovedByPan: ViewModifier {
    let pan: SheetPan?

    func body(content: Content) -> some View {
        if let pan { content.gesture(pan) } else { content }
    }
}

/// The mark a sheet along the bottom edge is dragged by. Where the sheet opens half, a screen reader opens and closes
/// that half with it.
private struct SheetHandle: View {
    let style: PantrixSheetStyle
    let color: Color
    let drag: SheetDrag
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let mark = Capsule()
            .fill(color)
            .frame(width: style.handleWidth, height: style.handleHeight)
            .padding(.vertical, style.handlePadding)
            .frame(maxWidth: .infinity)
        if drag.hasHalfStop {
            let isHalf = drag.stop == .half
            mark
                .accessibilityElement(children: .ignore)
                .accessibilityAddTraits(.isButton)
                .accessibilityLabel(isHalf ? theme.strings.collapsed : theme.strings.expanded)
                .accessibilityAction {
                    withAnimation(theme.motion.animation(theme.motion.normal)) {
                        if isHalf { drag.expand() } else { drag.collapse() }
                    }
                }
        } else {
            mark
        }
    }
}
