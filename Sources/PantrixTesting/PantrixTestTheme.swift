import PantrixFoundation
import SwiftUI

/// The theme a screen is tested in: the library's own, and the same on every run.
///
/// The language is English and not the simulator's, nothing moves, and the system's windows are stood in for: a file is
/// picked, saved and shared, and a text is copied, without one opening. The standard diagnostics report to the console
/// unless a test gives findings of its own to read.
///
/// ```swift
/// let analytics = PantrixRecordingAnalytics()
/// let screen = PantrixTestTheme(analytics: analytics) { CheckoutScreen() }
/// ```
public struct PantrixTestTheme<Content: View>: View {
    @State private var ownClipboard = PantrixTestClipboard()
    @State private var ownPicker = PantrixTestFilePicker()
    @State private var ownSaver = PantrixTestFileSaver()
    @State private var ownShareSheet = PantrixTestShareSheet()
    @Environment(\.pantrixClock) private var deviceClock

    private let dark: Bool
    private let locale: PantrixLocale
    private let density: PantrixDensity
    private let dynamicTypeSize: DynamicTypeSize
    private let window: PantrixWindow?
    private let findings: PantrixFindings?
    private let analytics: any PantrixAnalytics
    private let haptics: any PantrixHaptics
    private let clipboard: PantrixTestClipboard?
    private let filePicker: (any PantrixFilePicker)?
    private let fileSaver: (any PantrixFileSaver)?
    private let shareSheet: (any PantrixShareSheet)?
    private let clock: PantrixTestClock?
    private let content: Content

    /// - Parameters:
    ///   - dark: Whether the screen is in the dark theme.
    ///   - locale: The language the components speak and lay out in.
    ///   - density: How much air the interface has.
    ///   - dynamicTypeSize: How large the person has set the text of the device.
    ///   - window: The window the screen is told it is in, its size and its folds, or nil for the one it is drawn in.
    ///   - findings: What gathers the findings of the diagnostics, for `settled()` to read.
    ///   - analytics: Where the components tell what a person did with them.
    ///   - haptics: What plays the components' haptics.
    ///   - clipboard: What the screen copies to and pastes from, or nil for one of the theme's own.
    ///   - filePicker: What the screen picks files with, or nil for one that gives none.
    ///   - fileSaver: What the screen saves files with, or nil for one of the theme's own.
    ///   - shareSheet: What the screen shares with, or nil for one of the theme's own.
    ///   - clock: The time the screen reads, or nil for the device's.
    ///   - content: The screen.
    public init(
        dark: Bool = false,
        locale: PantrixLocale = .english,
        density: PantrixDensity = .comfortable,
        dynamicTypeSize: DynamicTypeSize = .large,
        window: PantrixWindow? = nil,
        findings: PantrixFindings? = nil,
        analytics: any PantrixAnalytics = .noOp,
        haptics: any PantrixHaptics = .noOp,
        clipboard: PantrixTestClipboard? = nil,
        filePicker: (any PantrixFilePicker)? = nil,
        fileSaver: (any PantrixFileSaver)? = nil,
        shareSheet: (any PantrixShareSheet)? = nil,
        clock: PantrixTestClock? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.dark = dark
        self.locale = locale
        self.density = density
        self.dynamicTypeSize = dynamicTypeSize
        self.window = window
        self.findings = findings
        self.analytics = analytics
        self.haptics = haptics
        self.clipboard = clipboard
        self.filePicker = filePicker
        self.fileSaver = fileSaver
        self.shareSheet = shareSheet
        self.clock = clock
        self.content = content()
    }

    public var body: some View {
        PantrixTheme(
            darkTheme: dark,
            colors: dark ? .dark : .light,
            density: density,
            motion: PantrixMotion(reduceMotion: true),
            platform: PantrixPlatform(),
            locale: locale,
            analytics: analytics,
            haptics: haptics,
            diagnostics: findings.map { $0 as any PantrixDiagnostics } ?? .log
        ) {
            // Always the frame, given a window or not: a test that changes its window keeps the screen's state.
            PantrixWindowFrame(window) { content }
        }
        .environment(\.dynamicTypeSize, dynamicTypeSize)
        .environment(\.pantrixClipboard, clipboard ?? ownClipboard)
        .environment(\.pantrixFilePicker, filePicker ?? ownPicker)
        .environment(\.pantrixFileSaver, fileSaver ?? ownSaver)
        .environment(\.pantrixShareSheet, shareSheet ?? ownShareSheet)
        .environment(\.pantrixClock, clock?.clock ?? deviceClock)
    }
}
