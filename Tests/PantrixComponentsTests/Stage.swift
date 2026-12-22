import PantrixFoundation
import PantrixTesting
import SwiftUI

@testable import PantrixComponents

/// Components on a screen in the library's test theme, with what they told the analytics and the haptics.
final class Stage {
    let analytics = PantrixRecordingAnalytics()
    let haptics = PantrixRecordingHaptics()
    let findings: PantrixFindings
    let view: HostedView

    init(
        dark: Bool = false,
        locale: PantrixLocale = .english,
        dynamicTypeSize: DynamicTypeSize = .large,
        filePicker: PantrixTestFilePicker? = nil,
        size: CGSize = CGSize(width: 402, height: 874),
        @ViewBuilder _ content: @escaping () -> some View
    ) async throws {
        let (analytics, haptics, findings) = (analytics, haptics, PantrixFindings())
        self.findings = findings
        view = try await HostedView(size: size) {
            PantrixTestTheme(
                dark: dark,
                locale: locale,
                dynamicTypeSize: dynamicTypeSize,
                findings: findings,
                analytics: analytics,
                haptics: haptics,
                filePicker: filePicker
            ) {
                // Not the screen's own root: a component is as large as it wants to be.
                VStack(alignment: .leading, spacing: 12) { content() }
            }
        }
    }

    func activate(_ tag: String) async throws { try await view.activate(tag) }

    func element(_ tag: String) throws -> HostedView.Element { try view.element(tagged: tag) }

    /// What the components told the analytics: `Button.click(tag)`.
    var told: [String] { analytics.events.map { "\($0.component).\($0.action)(\($0.testTag ?? ""))" } }
}

extension View {
    /// Tells how large a view is laid out.
    func sized(_ told: @escaping (CGSize) -> Void) -> some View {
        onGeometryChange(for: CGSize.self, of: \.size, action: told)
    }

    /// Tells where a view stands on the screen.
    func placed(_ told: @escaping (CGRect) -> Void) -> some View {
        onGeometryChange(for: CGRect.self) {
            $0.frame(in: .global)
        } action: {
            told($0)
        }
    }
}
