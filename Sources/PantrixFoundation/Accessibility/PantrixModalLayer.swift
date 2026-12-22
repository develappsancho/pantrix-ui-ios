import SwiftUI

/// Tells the rest of a window that something modal stands over it: a dialog, a sheet, or a layer of an app's own.
///
/// What stands under it draws no focus ring and knows that it cannot be reached. The library's own overlays say so by
/// themselves; an app that draws a modal of its own puts its content in this.
public struct PantrixModalLayer<Content: View>: View {
    @Environment(\.pantrixWindowRoot) private var root
    @State private var layer = ModalLayer()
    private let content: Content

    /// - Parameter content: What stands over the window.
    public init(@ViewBuilder content: () -> Content) { self.content = content() }

    public var body: some View {
        content
            .environment(\.pantrixModalLayer, layer)
            .onAppear { root?.modalLayers.show(layer) }
            .onDisappear { root?.modalLayers.hide(layer) }
    }
}

/// A modal layer, told from another by being itself.
@MainActor
final class ModalLayer {}

/// The modal layers over a window, the topmost last.
@Observable
@MainActor
final class ModalLayers {
    private var shown: [ModalLayer] = []

    func show(_ layer: ModalLayer) { shown.append(layer) }

    func hide(_ layer: ModalLayer) { shown.removeAll { $0 === layer } }

    /// Whether anything modal stands over a layer, or over the window's own content for nil.
    func isOver(_ layer: ModalLayer?) -> Bool {
        guard let layer else { return !shown.isEmpty }
        guard let place = shown.firstIndex(where: { $0 === layer }) else { return false }
        return place < shown.count - 1
    }
}

extension EnvironmentValues {
    /// The modal layer a view stands in, or nil for the window's own content.
    @Entry var pantrixModalLayer: ModalLayer?

    /// Whether something modal stands over the view: a dialog, a sheet, or a `PantrixModalLayer` of an app's own.
    @MainActor
    public var isUnderPantrixModal: Bool { pantrixWindowRoot?.modalLayers.isOver(pantrixModalLayer) ?? false }
}
