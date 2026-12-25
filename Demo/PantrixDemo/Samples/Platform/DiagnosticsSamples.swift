import PantrixComponents
import PantrixFoundation
import SwiftUI

/// Defects only a running screen can show: a theme whose diagnostics are on looks for them and hands what it finds to a
/// sink. Pantrix does not know what kind of build it runs in; the app turns the diagnostics on in its own debug build.
/// In this app the diagnostics are on, and they are turned off in "Settings".
///
/// - **Sink.** `PantrixTheme(diagnostics:)`: `.off`, the default, looks for nothing; `.log` writes to the system's log,
///   under the subsystem `com.pantrixui`; `PantrixFindings` keeps the findings for tests and for the inspector. A theme
///   inside can take a sink of its own; `theme.diagnostics` is the sink at that point.
/// - **Seven checks.** `PantrixCheck`: one tag on two views, colours that do not read, a squeezed touch target, a blank
///   name, a theme with no words for its language, a shortcut in the shadow of another, and a graph whose links run in
///   a circle.
/// - **Finding.** `PantrixFinding`: its check, component, tag, section, English message and the values it measured.
/// - **When.** A finding is reported once while it lasts. A squeezed target has to last half a second, a blank name and
///   a repeated tag a second and a half: a page transition shows two pages with the same tags together.
/// - **Your own component.** `checkName(_:name:)`, `checkContrast(_:pairs:)` (`PantrixContrastPair`,
///   `PantrixContrastNeed`), `checkGraphCycles(_:cycles:)`, and `checkTouchTarget(min:beyond:)` for a control pressed
///   past what it draws, bring a component into the checks; `contrastRatio(of:on:)` is two colours' WCAG ratio.
enum DiagnosticsSamples: DemoSamples {
    static let api = [
        "PantrixDiagnostics", "PantrixFindings", "PantrixFinding", "PantrixCheck", "PantrixThemeValues.diagnostics",
        "PantrixContrastPair", "PantrixContrastNeed", "View.checkContrast", "View.checkName", "View.checkGraphCycles",
        "View.checkTouchTarget", "contrastRatio"
    ]

    static let examples = [
        DemoExample("Colours that do not read") { DiagnosticsLowContrastSample() },
        DemoExample("A blank name") { DiagnosticsMissingNameSample() },
        DemoExample("A squeezed touch target") { DiagnosticsSmallTouchTargetSample() },
        DemoExample("One tag on two views") { DiagnosticsDuplicateTagSample() },
        DemoExample("A theme with no strings for its language") { DiagnosticsNoStringsSample() },
        DemoExample("A shadowed shortcut") { DiagnosticsShadowedShortcutSample() },
        DemoExample("Links that run in a circle") { DiagnosticsGraphCycleSample() },
        DemoExample("Pressed past what it draws") { DiagnosticsPressReachSample() },
        DemoExample("Checking a component of your own") { DiagnosticsOwnComponentSample() },
        DemoExample("To the log and to a test") { DiagnosticsLogSample() }
    ]
}

/// A brand's pale colour with white written on it: the button's words are hard to read. The example's own theme keeps
/// what it finds in a sink of its own and writes it underneath: the ratio, and the ratio needed. The two colours are in
/// the finding's `values`.
private struct DiagnosticsLowContrastSample: View {
    @State private var findings = PantrixFindings()

    var body: some View {
        PantrixTheme(diagnostics: findings) {
            PantrixButton(
                String(localized: "Send"),
                colors: PantrixButtonColors(container: PantrixPalette.amber.shade200, content: .white),
                tagKey: "send"
            ) {}
        }
        Found(findings: findings)
    }
}

/// A name that came blank from a source: the icon button has nothing to tell VoiceOver. Every component of Pantrix that
/// takes a name says so when its name is blank.
private struct DiagnosticsMissingNameSample: View {
    @State private var findings = PantrixFindings()

    var body: some View {
        PantrixTheme(diagnostics: findings) {
            PantrixIconButton(.close, accessibilityLabel: " ", tagKey: "close") {}
        }
        Found(findings: findings)
    }
}

/// A status bar whose items were set too close together, 4 points apart. Its buttons are drawn 24 points tall and are
/// pressed past what they draw, to the sides only up to the middle of the gap: these two are pressed in less than the
/// 44 points a finger needs. What the layout finds is reported once it has lasted half a second: a screen that opens
/// squeezes what it holds for a moment.
///
/// A button or a checkbox that stands by itself is not squeezed so: it keeps its 44 points in a lower frame too, and
/// reaches past it.
private struct DiagnosticsSmallTouchTargetSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var findings = PantrixFindings()

    var body: some View {
        PantrixTheme(diagnostics: findings) {
            PantrixStatusBar(
                start: [.text(key: "zoom", theme.strings.percent(1))],
                end: [
                    .button(key: "zoom_out", "−", accessibilityLabel: String(localized: "Zoom out")) {},
                    .button(key: "zoom_in", "+", accessibilityLabel: String(localized: "Zoom in")) {}
                ],
                style: PantrixStatusBarStyle(gap: 4),
                tagKey: "zoom"
            )
        }
        Found(findings: findings)
    }
}

/// Two buttons with the same key: both are tagged `Button_save`, and a test cannot tell which one it found. Each is
/// given a key of its own, or a section of its own (`PantrixTestScope`).
private struct DiagnosticsDuplicateTagSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var findings = PantrixFindings()

    var body: some View {
        PantrixTheme(diagnostics: findings) {
            FlowRow(spacing: theme.spacing.sm) {
                PantrixButton(String(localized: "Save"), tagKey: "save") {}
                PantrixButton(String(localized: "Save and close"), tagKey: "save") {}
            }
        }
        Found(findings: findings)
    }
}

/// A German theme: Pantrix has no German strings, and the components speak English. Once the app gives that language's
/// strings with `PantrixTheme(strings:)`, the finding goes away.
private struct DiagnosticsNoStringsSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var findings = PantrixFindings()

    var body: some View {
        PantrixTheme(locale: PantrixLocale("de"), diagnostics: findings) {
            PantrixText(String(localized: "A German screen"), style: theme.typography.footnote)
        }
        Found(findings: findings)
    }
}

/// A screen's root and a field inside it listen for the same shortcut, ⌘F: when the keys are pressed the outer one
/// runs, and the inner one never does.
private struct DiagnosticsShadowedShortcutSample: View {
    @State private var findings = PantrixFindings()

    var body: some View {
        let search = PantrixShortcut("f", command: true)
        PantrixTheme(diagnostics: findings) {
            VStack(alignment: .leading) {
                PantrixText(String(localized: "The inner field listens for the same shortcut too"))
                    .onShortcut(search) {}
                    .pantrixTestTag(pantrixTestTagOf("SearchBox", tagKey: "inner"))
            }
            .onShortcut(search, title: String(localized: "Search")) {}
        }
        Found(findings: findings)
    }
}

/// The steps of a job; the link from the last back to the first closes a circle. The graph draws that link backwards
/// and reports it as a finding: the graph may have been meant to have no circle. The row under it is the app's own
/// drawing of the same steps: it tells of its circle itself, with `checkGraphCycles`.
private struct DiagnosticsGraphCycleSample: View {
    @State private var findings = PantrixFindings()

    /// The steps by their keys, which are the same in every language.
    private var steps: [(key: String, label: String)] {
        [
            ("draft", String(localized: "Draft")), ("review", String(localized: "Review")),
            ("publish", String(localized: "Publish"))
        ]
    }

    private let links = [
        PantrixGraphLink(from: "draft", to: "review"), PantrixGraphLink(from: "review", to: "publish"),
        PantrixGraphLink(from: "publish", to: "draft")
    ]

    var body: some View {
        PantrixTheme(diagnostics: findings) {
            PantrixGraph(
                nodes: steps.map {
                    PantrixGraphNode(key: $0.key, label: $0.label, size: CGSize(width: 96, height: 32))
                },
                links: links,
                zoomButtons: false,
                tagKey: "steps"
            ) { node in
                PantrixText(node.label, maxLines: 1).frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(height: 120)
            PantrixText((steps + steps.prefix(1)).map(\.label).joined(separator: " → "))
                .checkGraphCycles("StepRow", cycles: ["publish → draft"])
        }
        Found(findings: findings)
    }
}

/// The app's own dense row: swatches of 24 points, pressed past what they draw too, but with only 4 points between
/// them. Each tells the room it is pressed in with `checkTouchTarget`: it reaches at most 2 points to either side, so
/// it is narrower than the touch target and a finding.
private struct DiagnosticsPressReachSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var findings = PantrixFindings()
    private let colors = [
        PantrixPalette.blue.shade600, PantrixPalette.green.shade600, PantrixPalette.red.shade600
    ]

    var body: some View {
        let target = theme.platform.minTouchTarget
        PantrixTheme(diagnostics: findings) {
            HStack(spacing: 4) {
                ForEach(Array(colors.enumerated()), id: \.offset) { index, color in
                    Circle()
                        .fill(color)
                        .frame(width: 24, height: 24)
                        .checkTouchTarget(min: target, beyond: CGSize(width: 2, height: target))
                        .pantrixTestTag("Swatch_\(index)")
                }
            }
        }
        Found(findings: findings)
    }
}

/// A component of the app's own takes part in the checks too: `Swatch` tells its name with `checkName`, and the pair of
/// its text and its ground with `checkContrast`. The line under it writes the ratio of the two colours with
/// `contrastRatio`.
private struct DiagnosticsOwnComponentSample: View {
    @State private var findings = PantrixFindings()

    var body: some View {
        PantrixTheme(diagnostics: findings) {
            Swatch(
                name: String(localized: "Sand"),
                fill: PantrixPalette.amber.shade100,
                label: PantrixPalette.amber.shade600
            )
        }
        Found(findings: findings)
    }
}

/// A sample of a colour: its name written on it, with checks of its own.
private struct Swatch: View {
    @Environment(\.pantrixTheme) private var theme
    let name: String
    let fill: Color
    let label: Color

    var body: some View {
        PantrixText(name, color: label)
            .padding(12)
            .background(fill)
            .checkName("Swatch", name: name)
            .checkContrast("Swatch") { [PantrixContrastPair("label", label, on: fill, need: .text)] }
        // Cut to its hundredths and not rounded, as the finding writes it.
        let ratio = (contrastRatio(of: label, on: fill) * 100).rounded(.down) / 100
        PantrixText(
            String(localized: "Ratio: \(theme.strings.decimal(ratio))"),
            style: theme.typography.footnote,
            color: theme.colors.textSecondary
        )
    }
}

/// For a test or a log: `PantrixFindings(then: .log)` both keeps the findings and writes them to the log.
/// `theme.diagnostics` is the theme's sink at that point; a finding's fields are read one by one. A test waits for the
/// checks with `settled()` of PantrixTesting: `#expect(await findings.settled().isEmpty)`.
private struct DiagnosticsLogSample: View {
    @Environment(\.pantrixTheme) private var theme
    @State private var findings = PantrixFindings(then: .log)

    var body: some View {
        PantrixTheme(diagnostics: findings) {
            PantrixIconButton(.search, accessibilityLabel: "", tagKey: "search") {}
            SinkHere(findings: findings)
        }
        ForEach(findings.all, id: \.self) { finding in
            let parts = ["\(finding.check)", finding.component ?? "-", finding.testTag ?? "-"].joined(separator: " · ")
            PantrixText(
                finding.check == .missingName
                    ? String(localized: "\(parts) · blank name: yes") : String(localized: "\(parts) · blank name: no"),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary
            )
        }
    }
}

/// Reads the sink of the theme it stands in.
private struct SinkHere: View {
    @Environment(\.pantrixTheme) private var theme
    let findings: PantrixFindings

    var body: some View {
        let isTheSame = theme.diagnostics as? PantrixFindings === findings
        PantrixText(
            isTheSame
                ? String(localized: "Is the sink here the one that keeps the findings: yes")
                : String(localized: "Is the sink here the one that keeps the findings: no"),
            style: theme.typography.footnote
        )
    }
}

/// What the example's own diagnostics found: each with its check and its message.
private struct Found: View {
    @Environment(\.pantrixTheme) private var theme
    let findings: PantrixFindings

    var body: some View {
        if findings.all.isEmpty {
            PantrixText(
                String(localized: "No findings yet."),
                style: theme.typography.footnote,
                color: theme.colors.textSecondary
            )
        }
        ForEach(findings.all, id: \.self) { finding in
            VStack(alignment: .leading, spacing: theme.spacing.xs) {
                PantrixText("\(finding.check)", style: theme.typography.callout)
                PantrixText(finding.message, style: theme.typography.footnote, color: theme.colors.textSecondary)
            }
        }
    }
}
