import PantrixFoundation
import SwiftUI

/// What a date control opens what it shows in: a field's calendar, or an elastic date picker's panels. A sheet and a
/// dialog stand over a scrim, and none of them has a title over what it holds.
public enum PantrixDatePickerPresentation: CaseIterable, Hashable, Sendable {
    /// A popover beside the part that was pressed: under a field's box, or beside a part of an elastic date picker.
    case popover
    /// A sheet from the bottom edge.
    case sheet
    /// A dialog in the middle of the window, as wide as what it holds.
    case dialog
    /// A sheet in a window as narrow as a phone, within the thumb's reach, and a popover in a wider one. It is chosen
    /// as the picker opens, and stays while it is open.
    case adaptive

    /// How a picker asked to open so opens in a window.
    @MainActor
    func shown(in overlay: PantrixOverlayWindow) -> PantrixDatePickerPresentation {
        self == .adaptive ? (overlay.window.isNarrow ? .sheet : .popover) : self
    }
}

/// Shows what a date control opens: in a popover, a sheet or a dialog.
struct PickerHost<Picker: View>: ViewModifier {
    @Binding var isOpen: Bool
    let presentation: PantrixDatePickerPresentation
    /// What a screen reader calls it.
    let name: String
    /// Where the part stands that a popover goes beside.
    let place: AnchorPlace
    let tagKey: String?
    /// The picker, by whether it fills the width it is given: a sheet's.
    @ViewBuilder let picker: (_ fills: Bool) -> Picker
    private var around = Surroundings()
    @Environment(\.pantrixOverlayWindow) private var overlay
    @State private var kept = KeptWhileOpen<PantrixDatePickerPresentation>()

    init(
        isOpen: Binding<Bool>,
        presentation: PantrixDatePickerPresentation,
        name: String,
        place: AnchorPlace,
        tagKey: String?,
        @ViewBuilder picker: @escaping (_ fills: Bool) -> Picker
    ) {
        _isOpen = isOpen
        self.presentation = presentation
        self.name = name
        self.place = place
        self.tagKey = tagKey
        self.picker = picker
    }

    func body(content: Content) -> some View {
        let shown = kept.taking(presentation.shown(in: overlay), isOpen: isOpen)
        // The picker's own room stands inside the popover's edge, and the window is the only bound.
        let style = around.theme.style(
            PantrixPopoverStyle.self,
            override: PantrixPopoverStyle(maxWidth: .infinity, maxHeight: .infinity)
        )
        content
            .anchoredOverlay(
                isShown: isOpen && shown == .popover,
                traits: AnchoredTraits(
                    placement: AnchoredPlacement(alignment: .start, gap: style.gap ?? 0, margin: style.margin ?? 0),
                    paneTitle: name,
                    tag: around.tag("Popover", tagKey)
                ),
                place: place,
                onDismiss: { isOpen = false }
            ) { _ in
                let paint = PopoverPaint(nil, in: around.colors)
                PopoverSurface(title: nil, style: style, paint: paint, padding: 0) { picker(false) }
            }
            .modifier(
                SheetModifier(visible: opened(shown == .sheet), sheet: SheetTraits(paneTitle: name), tagKey: tagKey) {
                    picker(true).frame(maxWidth: .infinity)
                }
            )
            .modifier(
                DialogModifier(
                    visible: opened(shown == .dialog),
                    head: DialogHead(),
                    isDismissible: true,
                    style: nil,
                    colors: nil,
                    padding: around.theme.spacing.sm,
                    paneTitle: name,
                    tagKey: tagKey
                ) {
                    EmptyView()
                } extra: {
                    picker(false).frame(maxWidth: .infinity)
                }
            )
            .environment(\.isOfAField, true)
    }

    /// Whether the picker is open in one of its ways.
    private func opened(_ isWay: Bool) -> Binding<Bool> {
        Binding {
            isOpen && isWay
        } set: {
            isOpen = $0
        }
    }
}
