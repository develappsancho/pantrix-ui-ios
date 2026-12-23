import PantrixFoundation
import SwiftUI

/// The buttons beside an elastic date picker's field that move its range back and on by its own length, widen it by a
/// share of its length and narrow it by as much. The range they set is of moments.
public struct PantrixElasticTimeWindowButtons: Hashable, Sendable {
    /// Whether the two that move the range are there.
    public var shift: Bool
    /// Whether the one that widens it is there.
    public var zoomOut: Bool
    /// Whether the one that narrows it is there.
    public var zoomIn: Bool
    /// How much of the range's length a zoom adds or takes away, half at each end: more than nought, and one at the
    /// most.
    public var zoomFactor: Double

    /// Buttons that set what they are given of `shift`, `zoomOut`, `zoomIn` and `zoomFactor`.
    public init(shift: Bool = true, zoomOut: Bool = true, zoomIn: Bool = false, zoomFactor: Double = 0.5) {
        precondition(
            zoomFactor > 0 && zoomFactor <= 1,
            "A zoom adds or takes away a share of the range, more than nought and at most all of it: \(zoomFactor)"
        )
        self.shift = shift
        self.zoomOut = zoomOut
        self.zoomIn = zoomIn
        self.zoomFactor = zoomFactor
    }

    var isEmpty: Bool { !shift && !zoomOut && !zoomIn }
}

/// The time window buttons in a box of the field's height and edge, with a line between each two.
struct TimeWindowButtons: View {
    let model: ElasticModel
    let buttons: PantrixElasticTimeWindowButtons
    @Environment(\.pantrixTheme) private var theme

    private struct Part: Identifiable {
        let id: String
        let icon: PantrixVector
        let name: String
        let range: PantrixTimeRange?
    }

    /// The buttons that are asked for. Moving a range of no length, or narrowing it, would set the same range or one
    /// out of order, so those take nothing then.
    private var parts: [Part] {
        let strings = theme.strings
        let hasLength = model.resolved.map { $0.lowerBound < $0.upperBound } ?? false
        var parts: [Part] = []
        func add(_ isThere: Bool, _ id: String, _ icon: PantrixVector, _ name: String, _ range: PantrixTimeRange?) {
            if isThere { parts.append(Part(id: id, icon: icon, name: name, range: range)) }
        }
        let factor = buttons.zoomFactor
        add(buttons.shift, "previous", .chevronBack, strings.previousTimeWindow, hasLength ? model.moved(-1) : nil)
        add(buttons.zoomIn, "zoom_in", .zoomIn, strings.zoomIn, model.zoomed(by: factor, narrows: true))
        add(buttons.zoomOut, "zoom_out", .zoomOut, strings.zoomOut, model.zoomed(by: factor, narrows: false))
        add(buttons.shift, "next", .chevronForward, strings.nextTimeWindow, hasLength ? model.moved(1) : nil)
        return parts
    }

    var body: some View {
        let shape = theme.shape(model.style.shape ?? .medium)
        HStack(spacing: 0) {
            ForEach(parts) { part in
                let canPress = model.isEnabled && part.range != nil
                let tint = canPress ? model.paint.icon : model.paint.disabled
                if part.id != parts.first?.id { model.edge.frame(width: hairline) }
                ElasticButton(model: model, key: "window_\(part.id)", ink: tint) {
                    if let range = part.range { model.apply(range, closes: false) }
                } label: {
                    PantrixIcon(part.icon, size: 20, tint: tint).frame(width: model.style.height)
                }
                .accessibilityLabel(part.name)
                .disabled(!canPress)
            }
        }
        .frame(height: model.style.height)
        .background(model.isEnabled ? model.paint.container : model.paint.disabledContainer)
        .clipShape(shape)
        .edge(model.edge, width: hairline, in: shape)
        .fixedSize()
    }
}
