import SwiftUI

/// How far apart two colours have to be, by what is drawn in the one on the other (WCAG 2.2, 1.4.3 and 1.4.11).
public enum PantrixContrastNeed: CaseIterable, Hashable, Sendable {
    /// Text of the usual sizes: 4.5 to 1.
    case text
    /// Text of 24 points and more, or 19 in bold: 3 to 1.
    case largeText
    /// The mark or the edge a control is told by: 3 to 1.
    case mark

    /// The least contrast that is enough.
    public var ratio: Double { self == .text ? 4.5 : 3 }

    fileprivate var word: String {
        switch self {
        case .text: "text"
        case .largeText: "large text"
        case .mark: "a mark"
        }
    }
}

/// Two colours a component draws the one of on the other.
public struct PantrixContrastPair: Hashable, Sendable {
    /// What is drawn, in a word: `label`.
    public var what: String
    /// The colour it is drawn in.
    public var foreground: Color
    /// The colour it stands on.
    public var background: Color
    /// How far apart the two have to be.
    public var need: PantrixContrastNeed

    /// - Parameters:
    ///   - what: What is drawn, in a word.
    ///   - foreground: The colour it is drawn in.
    ///   - background: The colour it stands on.
    ///   - need: How far apart the two have to be.
    public init(_ what: String, _ foreground: Color, on background: Color, need: PantrixContrastNeed) {
        self.what = what
        self.foreground = foreground
        self.background = background
        self.need = need
    }

    /// What the pair is suspected of on a theme's grounds, or nil where it reads.
    ///
    /// A background that lets what is under it through is measured on the ground it is told, or on each of the theme's
    /// own and the worse of the two is told. On a fill that nobody told it is not measured: what is under it is not
    /// known.
    func suspicion(
        of component: String?,
        in colors: PantrixColors,
        ground told: Color? = nil,
        isOnAGround: Bool = true,
        testTag: String? = nil,
        screen: String? = nil
    ) -> Suspicion? {
        let front = ColorComponents(foreground)
        let back = ColorComponents(background)
        var readings: [(ratio: Double, ground: String?)] = []
        if back.alpha >= 1 {
            readings = [(contrastRatio(of: front, on: back), nil)]
        } else if let told {
            let ground = ColorComponents(told).composited(over: ColorComponents(colors.background))
            readings = [(contrastRatio(of: front, on: back.composited(over: ground)), "told ground")]
        } else if isOnAGround {
            readings = [("background", colors.background), ("surface", colors.surface)].map { name, ground in
                (contrastRatio(of: front, on: back.composited(over: ColorComponents(ground))), name)
            }
        }
        guard let worst = readings.min(by: { $0.ratio < $1.ratio }), worst.ratio < need.ratio else { return nil }
        let read = Self.text(worst.ratio)
        let needed = Self.text(need.ratio)
        let place =
            switch worst.ground {
            case nil: ""
            case "told ground": " on the ground its fill tells"
            case let ground?: " on the theme's \(ground)"
            }
        var values = ["ratio": read, "needed": needed, "foreground": front.hex, "background": back.hex]
        values["ground"] = worst.ground
        return Suspicion(
            key: "lowContrast \(component ?? "") \(what) \(front.hex) \(back.hex) \(worst.ground ?? "")",
            lasting: .zero,
            finding: PantrixFinding(
                check: .lowContrast,
                component: component,
                testTag: testTag,
                screen: screen,
                message: "The \(what) of \(component ?? "the theme") reads at \(read):1\(place), under the \(needed):1 "
                    + "\(need.word) needs. Choose colours further apart.",
                values: values
            )
        )
    }

    /// A ratio to its hundredths, cut and not rounded: 4.499 is not 4.50.
    private static func text(_ ratio: Double) -> String {
        let hundredths = Int((ratio * 100).rounded(.down))
        return "\(hundredths / 100).\(twoDigits(hundredths % 100))"
    }
}

extension PantrixColors {
    /// What the set's own pairs are suspected of: each role's content on its fills, the roles and the texts on the
    /// grounds, and the marks that alone tell a control.
    func suspicions(screen: String?) -> [Suspicion] {
        let names = ["primary", "success", "info", "warning", "danger", "neutral"]
        var pairs: [PantrixContrastPair] = []
        for (name, role) in zip(names, roles) {
            pairs += [
                .init("\(name).onColor on \(name).color", role.onColor, on: role.color, need: .text),
                .init("\(name).onContainer on \(name).container", role.onContainer, on: role.container, need: .text),
                .init("\(name).color on background", role.color, on: background, need: .text),
                .init("\(name).color on surface", role.color, on: surface, need: .text)
            ]
        }
        for (name, ground) in [("background", background), ("surface", surface)] {
            pairs += [
                .init("onSurface on \(name)", onSurface, on: ground, need: .text),
                .init("textPrimary on \(name)", textPrimary, on: ground, need: .text),
                .init("textSecondary on \(name)", textSecondary, on: ground, need: .text),
                .init("borderStrong on \(name)", borderStrong, on: ground, need: .mark),
                .init("focusRing on \(name)", focusRing, on: ground, need: .mark)
            ]
        }
        return pairs.compactMap { $0.suspicion(of: nil, in: self, screen: screen) }
    }
}

extension View {
    /// Has the theme's diagnostics measure the colours a component draws in.
    ///
    /// - Parameters:
    ///   - component: The component's name.
    ///   - pairs: Gives the colours, and is asked only while the diagnostics are on.
    public func checkContrast(_ component: String, pairs: @escaping () -> [PantrixContrastPair]) -> some View {
        modifier(ContrastCheck(component: component, pairs: pairs))
    }

    /// Has the theme's diagnostics report a control whose name is blank for a second and a half.
    ///
    /// - Parameters:
    ///   - component: The component's name.
    ///   - name: What a screen reader calls it, or nil where it is not asked to have a name.
    public func checkName(_ component: String, name: String?) -> some View {
        modifier(NameCheck(component: component, name: name))
    }

    /// Has the theme's diagnostics report the links of a graph that run in a circle.
    ///
    /// - Parameters:
    ///   - component: The component's name.
    ///   - cycles: The links that close a circle, each written as a person reads it.
    public func checkGraphCycles(_ component: String, cycles: [String]) -> some View {
        modifier(CycleCheck(component: component, cycles: cycles))
    }
}

private struct ContrastCheck: ViewModifier {
    let component: String
    let pairs: () -> [PantrixContrastPair]
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixContentColor) private var contentColor
    @Environment(\.pantrixGround) private var ground
    @Environment(\.pantrixTestTag) private var tag
    @Environment(\.pantrixTestScope) private var screen

    func body(content: Content) -> some View {
        content.suspecting(theme.diagnostics.isOn ? suspicions : [])
    }

    private var suspicions: [Suspicion] {
        pairs().compactMap {
            $0.suspicion(
                of: component,
                in: theme.colors,
                ground: ground,
                // The theme's own grounds give no content colour; a fill of another colour gives its own.
                isOnAGround: contentColor == nil,
                testTag: tag,
                screen: screen
            )
        }
    }
}

private struct NameCheck: ViewModifier {
    let component: String
    let name: String?
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixTestTag) private var tag
    @Environment(\.pantrixTestScope) private var screen

    func body(content: Content) -> some View {
        let isBlank = name?.allSatisfy(\.isWhitespace) == true
        content.suspecting(
            theme.diagnostics.isOn && isBlank
                ? [
                    Suspicion(
                        key: "missingName \(component) \(tag ?? "") \(screen ?? "")",
                        lasting: .milliseconds(1500),
                        finding: PantrixFinding(
                            check: .missingName,
                            component: component,
                            testTag: tag,
                            screen: screen,
                            message:
                                "\(component) has a blank name, and a screen reader says nothing for it. Give it a "
                                + "name that says what it is or does, in the app's language."
                        )
                    )
                ] : []
        )
    }
}

private struct CycleCheck: ViewModifier {
    let component: String
    let cycles: [String]
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixTestTag) private var tag
    @Environment(\.pantrixTestScope) private var screen

    func body(content: Content) -> some View {
        let links = cycles.joined(separator: ", ")
        content.suspecting(
            !theme.diagnostics.isOn || cycles.isEmpty
                ? []
                : [
                    Suspicion(
                        key: "graphCycle \(component) \(tag ?? "") \(links)",
                        lasting: .zero,
                        finding: PantrixFinding(
                            check: .graphCycle,
                            component: component,
                            testTag: tag,
                            screen: screen,
                            message:
                                "\(component)'s links run in a circle: \(links) closes it, and is drawn backwards. "
                                + "Leave the link out, or turn it round, where the graph is meant to have no circle.",
                            values: ["cycles": links]
                        )
                    )
                ]
        )
    }
}
