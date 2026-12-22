import SwiftUI

/// Pantrix's theme as a preview shows a screen: in the dark or the light, in the window and at the moment the preview
/// chooses.
///
/// The app's own theme goes inside it, and keeps what this one sets unless it sets it itself. Nothing moves, so that
/// nothing is drawn halfway.
///
/// ```swift
/// #Preview("Dark") {
///     PantrixPreviewTheme(dark: true) { AppTheme { CheckoutScreen(state: .filled) } }
/// }
/// ```
public struct PantrixPreviewTheme<Content: View>: View {
    @Environment(\.pantrixClock) private var deviceClock
    private let dark: Bool
    private let window: PantrixWindow?
    private let clock: PantrixClock?
    private let content: Content

    /// - Parameters:
    ///   - dark: Whether the screen is in the dark theme.
    ///   - window: The window the screen is told it is in, its size and its folds, or nil for the preview's own.
    ///   - clock: The time the screen reads, or nil for the device's.
    ///   - content: The screen, in the app's own theme.
    public init(
        dark: Bool = false,
        window: PantrixWindow? = nil,
        clock: PantrixClock? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.dark = dark
        self.window = window
        self.clock = clock
        self.content = content()
    }

    public var body: some View {
        PantrixTheme(
            darkTheme: dark,
            colors: dark ? .dark : .light,
            motion: PantrixMotion(reduceMotion: true),
            platform: PantrixPlatform()
        ) {
            PantrixWindowFrame(window) { content }
        }
        .environment(\.pantrixClock, clock ?? deviceClock)
    }
}
