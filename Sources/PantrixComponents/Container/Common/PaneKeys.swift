import PantrixFoundation
import SwiftUI
import UIKit

/// How far up something stands among what a scaffold shows.
enum PaneLevel: Int, Comparable {
    /// The panes themselves.
    case panes
    /// A pane that stands in the others' place.
    case over
    /// The scaffold's sheet.
    case sheet

    static func < (one: PaneLevel, other: PaneLevel) -> Bool { one.rawValue < other.rawValue }
}

extension View {
    /// Has the keyboard go along with what opens over a scaffold's panes: into it, and back as it goes. What is covered
    /// takes no keys meanwhile.
    ///
    /// - Parameters:
    ///   - level: Where the focus is. What stands on a level says so with `focused(_:equals:)`.
    ///   - top: The level that is on top now.
    ///   - layout: How the panes stand. As that changes, a window grows or is turned and nothing was opened or closed.
    func keysFollow(
        _ level: FocusState<PaneLevel?>.Binding,
        top: PaneLevel,
        layout: some Hashable
    ) -> some View {
        modifier(PaneKeys(level: level, cover: PaneCover(top: top, layout: AnyHashable(layout))))
    }
}

private struct PaneCover: Equatable {
    let top: PaneLevel
    let layout: AnyHashable
}

private struct PaneKeys: ViewModifier {
    /// The fields that were typed into as something came over them.
    private final class Covered {
        private struct Field { weak var view: UIView? }

        private var fields: [PaneLevel: Field] = [:]

        func keep(_ view: UIView, on level: PaneLevel) { fields[level] = Field(view: view) }

        /// The field on a level that is on top again. What stood over it is gone, with its own.
        func take(on level: PaneLevel) -> UIView? {
            defer { fields = fields.filter { $0.key < level } }
            return fields[level]?.view
        }

        func forget() { fields = [:] }
    }

    let level: FocusState<PaneLevel?>.Binding
    let cover: PaneCover
    @Environment(\.pantrixWindowRoot) private var root
    @State private var covered = Covered()

    func body(content: Content) -> some View {
        content
            .onChange(of: cover) { before, now in
                if before.layout != now.layout {
                    covered.forget()
                } else if now.top > before.top {
                    opened(over: before.top)
                } else {
                    closed(from: before.top)
                }
            }
            .onChange(of: level.wrappedValue) { _, place in
                // The Tab key goes on from the last field on top to one that is covered. It begins again on top.
                guard let place, place < cover.top else { return }
                let field = typedInto
                Task {
                    // Not at once: SwiftUI is still on its way with the focus that is moving.
                    level.wrappedValue = cover.top
                    // Where there is nothing on top to go to, the field lets go all the same.
                    try? await Task.sleep(for: .milliseconds(100))
                    if let field, field.isFirstResponder, place < cover.top { field.resignFirstResponder() }
                }
            }
    }

    private var typedInto: UIView? { root?.window?.typedInto }

    private func opened(over under: PaneLevel) {
        guard let place = level.wrappedValue, place <= under else { return }
        if let field = typedInto {
            // Not into a field on top: that would bring the keyboard up over what was just opened.
            covered.keep(field, on: under)
            field.resignFirstResponder()
        } else {
            level.wrappedValue = cover.top
        }
    }

    private func closed(from top: PaneLevel) {
        let field = covered.take(on: cover.top)
        let isLeft = level.wrappedValue == top
        if let typed = typedInto {
            // Something else on the page is typed into, which is no concern of the panes.
            guard isLeft else { return }
            typed.resignFirstResponder()
        }
        if let field, field.window != nil {
            field.becomeFirstResponder()
        } else if isLeft, field == nil {
            level.wrappedValue = cover.top
        }
    }
}

extension UIView {
    /// The view in this one that is typed into, or nil while nothing is.
    fileprivate var typedInto: UIView? {
        if isFirstResponder { return self is any UITextInput ? self : nil }
        for view in subviews { if let found = view.typedInto { return found } }
        return nil
    }
}
