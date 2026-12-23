import PantrixFoundation
import SwiftUI

/// Where a modal's content stands in the window, which also says how it comes and goes.
public enum PantrixModalPosition: CaseIterable, Hashable, Sendable {
    /// In the middle of the window's safe area, fading and growing in, as a dialog does.
    case center
    /// Near the top of the window's safe area: a search or a palette, whose field stays where it is while what is under
    /// it grows and shrinks.
    case top
}

extension View {
    /// Shows a modal of the app's own over the window: a scrim, and over it content the app draws.
    ///
    /// It is what a dialog and the command palette stand on, for a layer neither of them draws: a search with filters
    /// of its own, a picture shown large, an editor that fills a phone.
    ///
    /// ```swift
    /// .pantrixModal(visible: $isSearching, position: .top, paneTitle: String(localized: "Search")) {
    ///     PantrixSurface(shape: theme.shapes.lg) { SearchPanel() }.frame(maxWidth: 640)
    /// }
    /// ```
    ///
    /// - Parameters:
    ///   - visible: Whether the modal is shown. It is set to false as the person closes it.
    ///   - position: Where the content stands: in the middle of the window, or near its top.
    ///   - margin: The room kept between the content and the window's safe area, the theme's `xl` on every side unless
    ///     given. It is part of the scrim: a press in it closes the modal. None, with content that fills what it is
    ///     given, makes the content the whole safe area.
    ///   - paneTitle: What a screen reader says as the modal appears: what it is, in a word or two.
    ///   - dismissOnScrimClick: Whether a press on the scrim closes it.
    ///   - dismissOnBack: Whether Escape and a screen reader's own way out close it.
    ///   - scrimColor: What is drawn over the app while the modal is shown: the theme's `scrim` unless given. The
    ///     theme's background makes the modal a page of its own.
    ///   - tagKey: The modal's automation key: its content is `Modal_<tagKey>`. Without one it has no tag.
    ///   - content: What the modal shows, drawn by the app.
    public func pantrixModal(
        visible: Binding<Bool>,
        position: PantrixModalPosition = .center,
        margin: EdgeInsets? = nil,
        paneTitle: String? = nil,
        dismissOnScrimClick: Bool = true,
        dismissOnBack: Bool = true,
        scrimColor: Color? = nil,
        tagKey: String? = nil,
        @ViewBuilder content: @escaping () -> some View
    ) -> some View {
        modifier(
            ModalModifier(
                visible: visible,
                position: position,
                margin: margin,
                paneTitle: paneTitle,
                dismissOnScrim: dismissOnScrimClick,
                dismissOnBack: dismissOnBack,
                scrim: scrimColor,
                tagKey: tagKey,
                modal: content
            )
        )
    }
}

private struct ModalModifier<Modal: View>: ViewModifier {
    @Binding var visible: Bool
    let position: PantrixModalPosition
    let margin: EdgeInsets?
    let paneTitle: String?
    let dismissOnScrim: Bool
    let dismissOnBack: Bool
    let scrim: Color?
    let tagKey: String?
    @ViewBuilder let modal: () -> Modal
    var around = Surroundings()

    func body(content: Content) -> some View {
        let tag = around.tag("Modal", tagKey)
        let room = around.theme.spacing.xl
        content.modalHost(
            isShown: visible,
            traits: ModalTraits(
                scrim: scrim ?? around.colors.scrim,
                placement: position == .center ? .center : .top,
                margin: margin ?? EdgeInsets(top: room, leading: room, bottom: room, trailing: room),
                dismissOnScrim: dismissOnScrim,
                dismissOnBack: dismissOnBack,
                paneTitle: paneTitle,
                tag: tag
            ),
            onDismiss: { dismissal in
                around.track("Modal", "dismiss", tag: tag, props: ["via": dismissal.rawValue])
                visible = false
            },
            content: modal
        )
    }
}
