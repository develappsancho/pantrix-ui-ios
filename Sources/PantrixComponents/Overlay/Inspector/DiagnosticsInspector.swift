import PantrixFoundation
import SwiftUI

/// Shows over an app what its theme's diagnostics have found: a button with the number of findings, and on its press a
/// sheet that lists them, each with its check, where it was found and what puts it right.
///
/// A finding that is chosen in the list is outlined where it stands, until the screen is next pressed. While nothing
/// has been found, nothing is shown. It is for development: leave it out of what people are given.
///
/// ```swift
/// @State private var findings = PantrixFindings()
///
/// PantrixTheme(diagnostics: findings) {
///     PantrixDiagnosticsInspector(findings: findings) { App() }
/// }
/// ```
public struct PantrixDiagnosticsInspector<Content: View>: View {
    private var around = Surroundings()
    @State private var isListed = false
    /// Where the chosen finding stood as it was chosen, in the window.
    @State private var outlined: CGRect?
    private let findings: PantrixFindings
    private let alignment: Alignment
    private let tagKey: String?
    private let content: Content
    @Environment(\.layoutDirection) private var direction

    /// - Parameters:
    ///   - findings: What the theme's diagnostics have found: the `diagnostics` of the theme around `content`.
    ///   - alignment: Where the button stands over `content`.
    ///   - tagKey: The inspector's automation key: it is `DiagnosticsInspector_<tagKey>`, and its button's, its list's
    ///     and its findings' tags are made from the key.
    ///   - content: The app's screen.
    public init(
        findings: PantrixFindings,
        alignment: Alignment = .bottomTrailing,
        tagKey: String? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.findings = findings
        self.alignment = alignment
        self.tagKey = tagKey
        self.content = content()
    }

    private var key: String { tagKey ?? "inspector" }

    public var body: some View {
        let count = findings.all.count
        let danger = around.colors.danger
        let strings = around.theme.strings
        ZStack(alignment: alignment) {
            content.frame(maxWidth: .infinity, maxHeight: .infinity)
            // Out of the column the system keeps for its bars on the outer screen of a folding iPhone.
            PantrixVerticalBarReader { bar in
                ZStack(alignment: alignment) {
                    Color.clear.allowsHitTesting(false)
                    if count > 0 {
                        PantrixButton(
                            strings.number(count),
                            size: .small,
                            colors: PantrixButtonColors(container: danger.color, content: danger.onColor),
                            accessibilityLabel: strings.findingCount(count),
                            tagKey: derivedTagKey(key, part: "findings")
                        ) {
                            isListed = true
                        } leadingIcon: {
                            PantrixIcon(.warning)
                        }
                        .padding(around.theme.spacing.md)
                    }
                }
                .padding(clear(of: bar))
            }
        }
        .overlay { outline(danger.color) }
        .simultaneousGesture(TapGesture().onEnded { outlined = nil }, isEnabled: outlined != nil)
        .accessibilityElement(children: .contain)
        .pantrixTestTag(around.tag("DiagnosticsInspector", tagKey))
        .pantrixSheet(visible: $isListed, title: strings.diagnostics, tagKey: derivedTagKey(key, part: "list")) {
            FindingList(findings: findings, key: key) { bounds in
                outlined = bounds
                isListed = false
            }
        }
    }

    /// What keeps the button out of the system's column, on the side that is on.
    private func clear(of bar: PantrixWindowVerticalBar?) -> EdgeInsets {
        guard let bar else { return EdgeInsets() }
        let isAtTheStart = (bar.bounds.minX <= 0) == (direction == .leftToRight)
        return EdgeInsets(
            top: 0,
            leading: isAtTheStart ? bar.bounds.width : 0,
            bottom: 0,
            trailing: isAtTheStart ? 0 : bar.bounds.width
        )
    }

    @ViewBuilder
    private func outline(_ color: Color) -> some View {
        if let outlined {
            GeometryReader { place in
                let own = place.frame(in: .global)
                Rectangle()
                    .strokeBorder(color, lineWidth: outlineWidth)
                    .frame(width: outlined.width, height: outlined.height)
                    .position(x: outlined.midX - own.minX, y: outlined.midY - own.minY)
            }
            .environment(\.layoutDirection, .leftToRight)
            .allowsHitTesting(false)
        }
    }
}

/// The findings one under the other, as cards, and the button that forgets them.
struct FindingList: View {
    let findings: PantrixFindings
    let key: String
    /// Shows where a finding stands, or closes the list.
    let onShow: (CGRect?) -> Void
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: theme.spacing.sm) {
            ForEach(Array(findings.all.enumerated()), id: \.offset) { index, finding in
                card(finding, tagKey: derivedTagKey(key, part: "finding_\(index + 1)"))
            }
            PantrixButton(
                theme.strings.clear,
                variant: .outline,
                fullWidth: true,
                tagKey: derivedTagKey(key, part: "clear")
            ) {
                findings.clear()
                onShow(nil)
            }
        }
        .padding(.horizontal, theme.spacing.lg)
    }

    private func card(_ finding: PantrixFinding, tagKey: String) -> some View {
        let bounds = findings.boundsOf(finding)
        let quiet = theme.colors.textSecondary
        let place = [finding.component, finding.testTag, finding.screen].compactMap(\.self)
        return PantrixCard(variant: .outlined, tagKey: tagKey, action: { onShow(bounds) }) {
            PantrixText("\(finding.check)", style: theme.typography.callout)
            if !place.isEmpty {
                PantrixText(place.joined(separator: " · "), style: theme.typography.footnote, color: quiet)
            }
            PantrixText(finding.message, style: theme.typography.body)
                // Every card is as wide as the list.
                .frame(maxWidth: .infinity, alignment: .leading)
            if bounds == nil {
                PantrixText(theme.strings.notOnScreen, style: theme.typography.footnote, color: quiet)
            }
        }
        .disabled(bounds == nil)
    }
}

/// How thick the line round a component that was found out is.
private let outlineWidth: CGFloat = 2
