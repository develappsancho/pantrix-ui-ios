import PantrixFoundation
import SwiftUI

/// Which way a `PantrixDivider` runs.
public enum PantrixDividerOrientation: CaseIterable, Hashable, Sendable {
    /// Across its container.
    case horizontal
    /// Down its container.
    case vertical
}

/// Where a horizontal divider's label sits along the line. At the start or the end, a short stretch of line stays on
/// the label's side.
public enum PantrixDividerAlign: CaseIterable, Hashable, Sendable {
    /// Near the start of the line: the left, and the right in a language read from the right.
    case start
    /// In the middle of the line.
    case center
    /// Near the end of the line.
    case end
}

/// A line that separates content, across its container or down it.
///
/// Given no colour, the line is the theme's `divider` on the theme's own grounds. On a fill, where that line would not
/// read, it is a share of the colour that is written there. A line without a label is decoration, and a screen reader
/// passes it by.
public struct PantrixDivider: View {
    private let orientation: PantrixDividerOrientation
    private let color: Color?
    private let label: String?
    private let align: PantrixDividerAlign
    private let thickness: CGFloat
    private let startIndent: CGFloat
    private let dash: PantrixDividerDash?

    /// - Parameters:
    ///   - orientation: Which way the line runs.
    ///   - color: The line's colour, or nil for the theme's.
    ///   - label: What stands on a horizontal line, `or`, or nil for a line alone.
    ///   - align: Where the label sits along the line.
    ///   - thickness: How thick the line is.
    ///   - startIndent: The gap before a horizontal line without a label, or over a vertical one.
    ///   - dash: How the line is broken into dashes, or nil for a solid one.
    public init(
        orientation: PantrixDividerOrientation = .horizontal,
        color: Color? = nil,
        label: String? = nil,
        align: PantrixDividerAlign = .center,
        thickness: CGFloat = 1,
        startIndent: CGFloat = 0,
        dash: PantrixDividerDash? = nil
    ) {
        self.orientation = orientation
        self.color = color
        self.label = label
        self.align = align
        self.thickness = thickness
        self.startIndent = startIndent
        self.dash = dash
    }

    public var body: some View {
        switch orientation {
        case .horizontal:
            PantrixHorizontalDivider(
                color: color,
                label: label,
                align: align,
                thickness: thickness,
                startIndent: startIndent,
                dash: dash
            )
        case .vertical:
            PantrixVerticalDivider(color: color, thickness: thickness, startIndent: startIndent, dash: dash)
        }
    }
}

/// A line as wide as its container, alone or with a label on it.
public struct PantrixHorizontalDivider: View {
    private var around = Surroundings()
    private let color: Color?
    private let label: String?
    private let align: PantrixDividerAlign
    private let thickness: CGFloat
    private let startIndent: CGFloat
    private let dash: PantrixDividerDash?

    /// - Parameters:
    ///   - color: The line's colour, or nil for the theme's.
    ///   - label: What stands on the line, or nil for a line alone.
    ///   - align: Where the label sits along the line.
    ///   - thickness: How thick the line is.
    ///   - startIndent: The gap before a line without a label.
    ///   - dash: How the line is broken into dashes, or nil for a solid one.
    public init(
        color: Color? = nil,
        label: String? = nil,
        align: PantrixDividerAlign = .center,
        thickness: CGFloat = 1,
        startIndent: CGFloat = 0,
        dash: PantrixDividerDash? = nil
    ) {
        self.color = color
        self.label = label
        self.align = align
        self.thickness = thickness
        self.startIndent = startIndent
        self.dash = dash
    }

    public var body: some View {
        let line = Line(axis: .horizontal, color: color ?? around.line, thickness: thickness, dash: dash)
        if let label {
            LabelOnALine(align: align) {
                line
                PantrixText(
                    label,
                    style: around.theme.typography.label,
                    // The theme writes a second text for its own grounds alone. On a fill the label is what is written
                    // there.
                    color: around.written ?? around.colors.textSecondary
                )
                .padding(.horizontal, around.theme.spacing.lg)
                line
            }
        } else {
            line.padding(.leading, startIndent)
        }
    }
}

/// A line as tall as its container.
public struct PantrixVerticalDivider: View {
    private var around = Surroundings()
    private let color: Color?
    private let thickness: CGFloat
    private let startIndent: CGFloat
    private let dash: PantrixDividerDash?

    /// - Parameters:
    ///   - color: The line's colour, or nil for the theme's.
    ///   - thickness: How thick the line is.
    ///   - startIndent: The gap over the line.
    ///   - dash: How the line is broken into dashes, or nil for a solid one.
    public init(
        color: Color? = nil,
        thickness: CGFloat = 1,
        startIndent: CGFloat = 0,
        dash: PantrixDividerDash? = nil
    ) {
        self.color = color
        self.thickness = thickness
        self.startIndent = startIndent
        self.dash = dash
    }

    public var body: some View {
        Line(axis: .vertical, color: color ?? around.line, thickness: thickness, dash: dash).padding(.top, startIndent)
    }
}

/// A line drawn from its start, along the room it is given.
struct Line: View {
    let axis: Axis
    let color: Color
    let thickness: CGFloat
    let dash: PantrixDividerDash?

    var body: some View {
        Along(axis: axis)
            .stroke(color, style: StrokeStyle(lineWidth: thickness, dash: dash?.pattern ?? []))
            .frame(width: axis == .vertical ? thickness : nil, height: axis == .horizontal ? thickness : nil)
            .accessibilityHidden(true)
    }

    private struct Along: Shape {
        let axis: Axis

        func path(in rect: CGRect) -> Path {
            var path = Path()
            switch axis {
            case .horizontal:
                path.move(to: CGPoint(x: rect.minX, y: rect.midY))
                path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            case .vertical:
                path.move(to: CGPoint(x: rect.midX, y: rect.minY))
                path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
            }
            return path
        }
    }
}

/// Puts a label between two stretches of line, which share the room it leaves.
private struct LabelOnALine: Layout {
    let align: PantrixDividerAlign

    /// How much of that room is the line before the label.
    private var share: CGFloat {
        switch align {
        case .start: 0.1
        case .center: 0.5
        case .end: 0.9
        }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let label = subviews[1].sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        return CGSize(width: proposal.width ?? label.width, height: label.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let label = subviews[1].sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
        let room = max(0, bounds.width - label.width)
        let before = room * share
        func place(_ index: Int, at x: CGFloat, width: CGFloat) {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + x, y: bounds.midY),
                anchor: .leading,
                proposal: ProposedViewSize(width: width, height: nil)
            )
        }
        place(0, at: 0, width: before)
        place(1, at: before, width: label.width)
        place(2, at: before + label.width, width: room - before)
    }
}
