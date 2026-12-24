import PantrixComponents
import PantrixFoundation
import SwiftUI

/// The windows an example that lays itself out by one is tried in: the app's own, four sizes, and the three a phone
/// that folds has.
enum ExampleWindow: String, CaseIterable {
    case real, narrow, medium, short, wide, book, tabletop, cover

    /// The ones an example is offered.
    static func offered(folds: Bool) -> [ExampleWindow] {
        folds ? allCases : [.real, .narrow, .medium, .short, .wide]
    }

    var title: String {
        switch self {
        case .real: String(localized: "Real")
        case .narrow: String(localized: "Narrow")
        case .medium: String(localized: "Medium")
        case .short: String(localized: "Short")
        case .wide: String(localized: "Wide")
        case .book: String(localized: "Book")
        case .tabletop: String(localized: "Table")
        case .cover: String(localized: "Cover")
        }
    }

    /// The window's size, or nil for the app's own.
    var size: CGSize? {
        switch self {
        case .real: nil
        case .narrow: CGSize(width: 360, height: 800)
        case .medium: CGSize(width: 768, height: 1024)
        case .short: CGSize(width: 880, height: 400)
        case .wide: CGSize(width: 1280, height: 800)
        case .book: CGSize(width: 951, height: 669)
        case .tabletop: CGSize(width: 669, height: 951)
        case .cover: CGSize(width: 466, height: 678)
        }
    }

    /// The window an example is told it is in, or nil for the app's own.
    func window(breakpoints: PantrixBreakpoints) -> PantrixWindow? {
        guard let size else { return nil }
        return PantrixWindow(
            size: size,
            posture: PantrixWindowPosture(folds: fold(in: size).map { [$0] } ?? []),
            breakpoints: breakpoints,
            verticalBar: self == .cover ? bar(in: size) : nil
        )
    }

    /// The fold of a phone that is half open, in its middle, with the room it keeps clear on either side.
    private func fold(in size: CGSize) -> PantrixWindowFold? {
        let margin: CGFloat = 20
        switch self {
        case .book:
            let bounds = CGRect(x: size.width / 2, y: 0, width: 0, height: size.height)
            return PantrixWindowFold(
                bounds: bounds,
                orientation: .vertical,
                isHalfOpened: true,
                isSeparating: true,
                isOccluding: false,
                clearance: bounds.insetBy(dx: -margin, dy: 0)
            )
        case .tabletop:
            let bounds = CGRect(x: 0, y: size.height / 2, width: size.width, height: 0)
            return PantrixWindowFold(
                bounds: bounds,
                orientation: .horizontal,
                isHalfOpened: true,
                isSeparating: true,
                isOccluding: false,
                clearance: bounds.insetBy(dx: 0, dy: -margin)
            )
        default: return nil
        }
    }

    /// The column a folding iPhone's outer screen keeps for bars.
    private func bar(in size: CGSize) -> PantrixWindowVerticalBar {
        PantrixWindowVerticalBar(
            bounds: CGRect(x: size.width - 84, y: 0, width: 84, height: size.height),
            barBounds: CGRect(x: size.width - 90, y: 174, width: 84, height: size.height - 174 - 34)
        )
    }

    /// How a window is shown in the room there is: whole, drawn smaller, or as it is and moved under the finger where
    /// it would be too small to read.
    fileprivate func picture(in room: CGFloat) -> (scale: CGFloat, scrolls: Bool) {
        guard let size, room > 0 else { return (1, false) }
        let fitting = room / size.width
        if fitting >= 1 { return (1, false) }
        return fitting >= 0.6 ? (fitting, false) : (1, true)
    }
}

/// Which window an example is in, and what that window is to it.
struct WindowChoice: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var around
    @State private var room: CGFloat = 0
    @Binding var window: ExampleWindow
    let key: String
    let folds: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.xs) {
            // Side by side where the names fit, and under a finger that moves them where they do not.
            ViewThatFits(in: .horizontal) {
                choice.fixedSize()
                ScrollView(.horizontal) { choice.fixedSize() }.scrollIndicators(.hidden)
            }
            PantrixAutoText(
                now,
                style: theme.typography.footnote,
                minFontSize: 10,
                color: theme.colors.textSecondary,
                maxLines: 2,
                tagKey: "now_\(key)"
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { room = $0 }
    }

    private var choice: some View {
        PantrixSegmentButton(
            options: ExampleWindow.offered(folds: folds).map {
                PantrixSegmentOption(value: $0, label: $0.title, tagKey: $0.rawValue)
            },
            selected: $window,
            fullWidth: false,
            accessibilityLabel: String(localized: "Window"),
            tagKey: "win_\(key)"
        )
    }

    /// What the window is: its classes, how it is folded, and how much smaller it is drawn.
    private var now: String {
        let given = window.window(breakpoints: around.breakpoints) ?? around
        let (width, height) = ("\(given.widthClass)", "\(given.heightClass)")
        var line = String(localized: "Now: \(width) width · \(height) height")
        if given.posture.isBook { line += String(localized: " · book posture") }
        if given.posture.isTabletop { line += String(localized: " · tabletop posture") }
        let scale = window.picture(in: room - 2 * theme.spacing.md).scale
        if scale < 1 {
            let locale = Locale(identifier: DemoSpeech.shared.language.rawValue)
            let percent = Double((scale * 100).rounded(.down) / 100).formatted(.percent.locale(locale))
            line += String(localized: " · \(percent)\u{A0}scale")
        }
        return line
    }
}

/// An example in its window: framed, and drawn smaller where the page has less room than the window.
struct ExampleWindowFrame<Content: View>: View {
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindow) private var around
    @State private var room: CGFloat = 0
    let window: ExampleWindow
    @ViewBuilder let content: Content

    var body: some View {
        Group {
            if let size = window.size {
                let picture = window.picture(in: room - 2 * theme.spacing.md)
                // The same views for every window, so that what is typed in the example stays from one to the next.
                ScrollView(.horizontal) { framed(size, picture.scrolls ? 1 : picture.scale) }
                    .scrollDisabled(!picture.scrolls)
                    .scrollClipDisabled(!picture.scrolls)
            } else {
                content
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { room = $0 }
        .padding(theme.spacing.lg)
    }

    private func framed(_ size: CGSize, _ scale: CGFloat) -> some View {
        let given = window.window(breakpoints: around.breakpoints)
        return DrawnSmaller(width: size.width, scale: scale) {
            PantrixWindowFrame(given) { content }
                .overlay { FoldDrawing(window: given) }
                .scaleEffect(scale, anchor: .topLeading)
        }
        .padding(theme.spacing.md)
        .overlay { theme.shapes.md.stroke(theme.colors.border) }
    }
}

/// Lays its content out at a width and takes the room it has once it is drawn smaller.
private struct DrawnSmaller: Layout {
    let width: CGFloat
    let scale: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) -> CGSize {
        let size = subviews.first?.sizeThatFits(ProposedViewSize(width: width, height: nil)) ?? .zero
        return CGSize(width: size.width * scale, height: size.height * scale)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Void) {
        subviews.first?.place(at: bounds.origin, proposal: ProposedViewSize(width: width, height: nil))
    }
}

/// Where the fold of a window is, and the column its bars are in: drawn over the example, which has to keep clear of
/// them.
private struct FoldDrawing: View {
    @Environment(\.pantrixTheme) private var theme
    let window: PantrixWindow?

    var body: some View {
        Canvas { context, size in
            let strip = GraphicsContext.Shading.color(theme.colors.textPrimary.opacity(0.08))
            for fold in window?.posture.folds ?? [] {
                context.fill(Path(fold.clearance), with: strip)
                let middle = CGPoint(x: fold.bounds.midX, y: fold.bounds.midY)
                let line = Path { path in
                    let isUpright = fold.orientation == .vertical
                    path.move(to: isUpright ? CGPoint(x: middle.x, y: 0) : CGPoint(x: 0, y: middle.y))
                    path.addLine(
                        to: isUpright ? CGPoint(x: middle.x, y: size.height) : CGPoint(x: size.width, y: middle.y)
                    )
                }
                let style = StrokeStyle(lineWidth: 1, dash: [4, 4])
                context.stroke(line, with: .color(theme.colors.textSecondary), style: style)
            }
            if let bar = window?.verticalBar {
                let top = CGRect(
                    x: bar.bounds.minX,
                    y: bar.bounds.minY,
                    width: bar.bounds.width,
                    height: bar.barBounds.minY - bar.bounds.minY
                )
                context.fill(Path(top), with: strip)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
