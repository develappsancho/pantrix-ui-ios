import SwiftUI
import Synchronization
import Testing

@testable import PantrixFoundation

struct ThemeTests {
    /// The environment inside a view, once it is on a screen.
    private func environment(
        @ViewBuilder of content: @escaping (Probe) -> some View
    ) async throws -> EnvironmentValues {
        let seen = Heard<EnvironmentValues>()
        let view = try await HostedView {
            content(
                Probe {
                    // A view is drawn again for what it reads while it is drawn.
                    _ = ($0.pantrixTheme, $0.pantrixWindow, $0.pantrixTextStyle, $0.colorScheme, $0.layoutDirection)
                    seen.append($0)
                }
            )
        }
        // The outermost theme reads the window once it stands in one.
        try await view.settle { seen.last?.pantrixWindow.isSizeKnown == true }
        return try #require(seen.last)
    }

    @Test func `a theme that comes to the same draws none of its readers again`() async throws {
        let turn = Box(0)
        let density = Box(PantrixDensity.comfortable)
        let themed = Heard<PantrixDensity>()
        let drawn = Heard<Int>()
        let view = try await HostedView {
            PantrixTheme(density: density.value) {
                // Drawn again with each turn, as the content of a theme whose screen changes is.
                Color(white: 0.01 * Double(turn.value)).onChange(of: turn.value, initial: true) { drawn.append($1) }
                ThemeReader { themed.append($0) }.equatable()
            }
        }
        let first = themed.all.count
        for _ in 0..<3 {
            turn.value += 1
            await view.settle()
        }
        #expect(drawn.last == 3)
        #expect(themed.all.count == first)
        density.value = .compact
        await view.settle()
        #expect(themed.last == .compact)
    }

    @Test func `two themes are one where all they hold is`() {
        final class Quiet: PantrixHaptics { func perform(_ type: PantrixHapticType) {} }
        let quiet = Quiet()
        var one = PantrixThemeValues.Values()
        var other = one
        #expect(one.isSame(as: other))
        one.haptics = quiet
        #expect(!one.isSame(as: other))
        other.haptics = quiet
        #expect(one.isSame(as: other))
        other.haptics = Quiet()
        #expect(!one.isSame(as: other))
        other = one
        other.colors = .dark
        #expect(!one.isSame(as: other))
    }

    @Test func `a theme given nothing is Pantrix's own, in the appearance around it`() async throws {
        let light = try await environment { probe in PantrixTheme { probe }.environment(\.colorScheme, .light) }
        #expect(light.pantrixTheme.colors == .light)
        #expect(!light.pantrixTheme.isDark)
        #expect(light.pantrixTheme.typography == .standard)
        #expect(light.pantrixTextStyle == PantrixTypography.standard.label, "the base text is the scale's label")
        #expect(light.pantrixTheme.testTagPolicy == .stable)
        let dark = try await environment { probe in PantrixTheme { probe }.environment(\.colorScheme, .dark) }
        #expect(dark.pantrixTheme.colors == .dark)
        #expect(dark.pantrixTheme.isDark)
    }

    @Test func `a theme told to be dark is dark, and so is what the system draws in it`() async throws {
        let inside = try await environment { probe in
            PantrixTheme(darkTheme: true) { probe }.environment(\.colorScheme, .light)
        }
        #expect(inside.pantrixTheme.colors == .dark)
        #expect(inside.colorScheme == .dark)
    }

    @Test func `a theme inside another keeps what it is not given`() async throws {
        let analytics = SilentAnalytics()
        let inside = try await environment { probe in
            PantrixTheme(
                darkTheme: true,
                density: .compact,
                shapes: .sharp,
                locale: .turkish,
                testTagPolicy: .off,
                analytics: analytics
            ) {
                PantrixTheme(shapes: .pill) { probe }
            }
        }
        let theme = inside.pantrixTheme
        #expect(theme.colors == .dark)
        #expect(theme.density == .compact)
        #expect(theme.shapes == .pill)
        #expect(theme.locale == .turkish)
        #expect(theme.strings == .turkish)
        #expect(theme.testTagPolicy == .off)
        #expect(theme.analytics as? SilentAnalytics === analytics)
    }

    @Test func `a density scales the spacing once, however many themes are around`() async throws {
        let inside = try await environment { probe in
            PantrixTheme(density: .compact) { PantrixTheme { PantrixTheme { probe } } }
        }
        #expect(inside.pantrixTheme.spacing.lg == PantrixSpacing().lg * PantrixDensity.compact.scale)
        #expect(inside.pantrixTheme.density == .compact)
    }

    @Test func `a preset gives its own and each part given goes over it`() async throws {
        let inside = try await environment { probe in
            PantrixTheme(preset: SharpPreset(), darkTheme: false, density: .spacious) { probe }
        }
        #expect(inside.pantrixTheme.shapes == .sharp)
        #expect(inside.pantrixTheme.density == .spacious)
        let over = try await environment { probe in PantrixTheme(preset: SharpPreset(), shapes: .pill) { probe } }
        #expect(over.pantrixTheme.shapes == .pill)
    }

    @Test func `the language lays the content out in its direction and speaks its words`() async throws {
        let inside = try await environment { probe in PantrixTheme(locale: .arabic) { probe } }
        #expect(inside.layoutDirection == .rightToLeft)
        #expect(inside.pantrixTheme.strings == .arabic)
        let own = PantrixStrings.english.copy { $0.close = "Dismiss" }
        let told = try await environment { probe in PantrixTheme(locale: .turkish, strings: own) { probe } }
        #expect(told.pantrixTheme.strings.close == "Dismiss")
    }

    @Test func `the window is the one the theme is drawn in, unless it is given one`() async throws {
        let inside = try await environment { probe in PantrixTheme { probe } }
        #expect(inside.pantrixWindow.size == CGSize(width: 402, height: 874))
        let given = PantrixWindow(size: CGSize(width: 1300, height: 900))
        let told = try await environment { probe in PantrixTheme(window: given) { PantrixTheme { probe } } }
        #expect(told.pantrixWindow == given)
        #expect(told.pantrixTheme.layout(for: told.pantrixWindow) == PantrixLayouts().large)
    }

    @Test func `an app's own breakpoints class the window, and what opens over it`() async throws {
        let window = PantrixWindow(size: CGSize(width: 700, height: 900))
        let own = PantrixBreakpoints(medium: 720, expanded: 900)
        let outer = try await environment { probe in PantrixTheme(window: window, breakpoints: own) { probe } }
        #expect(outer.pantrixWindow.size == window.size)
        #expect(outer.pantrixWindow.widthClass == .compact)
        #expect(outer.pantrixOverlayWindow.window.widthClass == .compact)
        let inner = try await environment { probe in
            PantrixTheme(window: window) { PantrixTheme(breakpoints: own) { PantrixTheme { probe } } }
        }
        #expect(inner.pantrixWindow.breakpoints == own)
        #expect(inner.pantrixOverlayWindow.window.breakpoints == own)
        let without = try await environment { probe in PantrixTheme(window: window) { probe } }
        #expect(without.pantrixWindow.widthClass == .medium)
    }

    @Test func `the styles around are added to and not replaced`() async throws {
        let inside = try await environment { probe in
            PantrixTheme(styles: PantrixStyles(ThemeProbeStyle(height: 60, padding: 2))) {
                PantrixTheme { probe.pantrixStyles(ThemeProbeStyle(height: 70)) }
            }
        }
        #expect(inside.pantrixTheme.style(ThemeProbeStyle.self) == ThemeProbeStyle(height: 70, padding: 2))
    }

    @Test func `a theme inside a section keeps the section's styles`() async throws {
        let inside = try await environment { probe in
            PantrixTheme {
                PantrixTheme(density: .compact) { probe }.pantrixStyles(ThemeProbeStyle(height: 70))
            }
        }
        #expect(inside.pantrixTheme.density == .compact)
        #expect(inside.pantrixTheme.style(ThemeProbeStyle.self) == ThemeProbeStyle(height: 70, padding: 10))
    }

    @Test func `the system's bars are as dark as a theme that was told, and as the device otherwise`() async throws {
        let device = UIScreen.main.traitCollection.userInterfaceStyle
        let other: UIUserInterfaceStyle = device == .dark ? .light : .dark
        let colors: PantrixColors = device == .dark ? .light : .dark
        let isDark = other == .dark
        #expect(try await HostedView { PantrixTheme { Color.clear } }.appearance == device)
        #expect(try await HostedView { PantrixTheme(darkTheme: isDark) { Color.clear } }.appearance == other)
        #expect(try await HostedView { PantrixTheme(colors: colors) { Color.clear } }.appearance == other)
        let own = try await HostedView { PantrixTheme(darkTheme: isDark, followSystemBars: false) { Color.clear } }
        #expect(own.appearance == device)
    }

    @Test func `a text style provided goes over the one around it`() async throws {
        let inside = try await environment { probe in
            PantrixTheme {
                probe.pantrixTextStyle(PantrixTextStyle(letterSpacing: 1))
                    .pantrixTextStyle(PantrixTextStyle(weight: .bold))
            }
        }
        let style = inside.pantrixTextStyle
        #expect(style.weight == .bold)
        #expect(style.letterSpacing == 1)
        #expect(style.size == PantrixTypography.standard.label.size)
    }

    @Test func `a preview's theme does not move and shows what it is given`() async throws {
        let now = moment("2026-10-17T11:25:30Z")
        let clock = PantrixClock(now: { now }, utcOffset: { _ in 0 })
        let window = PantrixWindow(size: CGSize(width: 900, height: 700))
        let inside = try await environment { probe in
            PantrixPreviewTheme(dark: true, window: window, clock: clock) { probe }
        }
        #expect(inside.pantrixTheme.motion.reduceMotion)
        #expect(inside.pantrixTheme.isDark)
        #expect(inside.pantrixWindow == window)
        #expect(inside.pantrixClock.today().description == "2026-10-17")
    }

    @Test func `a screen reads the day and is given the next one at midnight`() async throws {
        let start = moment("2026-10-17T23:59:58.900Z")
        let started = Date()
        let shown = Heard<String>()
        let clock = PantrixClock(
            now: { start.addingTimeInterval(Date().timeIntervalSince(started)) },
            utcOffset: { _ in 0 }
        )
        let view = try await HostedView {
            PantrixToday { today in
                let _ = shown.append(today.description)
                Color.clear
            }
            .environment(\.pantrixClock, clock)
        }
        #expect(shown.last == "2026-10-17")
        try await Task.sleep(for: .milliseconds(1500))
        await view.settle()
        #expect(shown.last == "2026-10-18")
    }

    @Test func `a screen given another clock shows its day, and a device whose time was set the new one`() async throws
    {
        let set = TimeOfTest(moment("2026-03-14T02:00:00Z"))
        func clock(_ hours: Double) -> PantrixClock {
            PantrixClock(now: { set.now }, utcOffset: { _ in hours * hour })
        }
        let given = Box(clock(3))
        let shown = Heard<String>()
        let view = try await HostedView {
            PantrixToday { today in
                let _ = shown.append(today.description)
                Color.clear
            }
            .environment(\.pantrixClock, given.value)
        }
        #expect(shown.last == "2026-03-14")
        given.value = clock(-4)
        try await view.settle { shown.last == "2026-03-13" }
        set.now = moment("2026-05-01T12:00:00Z")
        NotificationCenter.default.post(name: UIApplication.significantTimeChangeNotification, object: nil)
        try await view.settle { shown.last == "2026-05-01" }
    }
}

/// A time a test sets, which a clock reads from any actor.
private nonisolated final class TimeOfTest: Sendable {
    private let moment: Mutex<Date>

    init(_ now: Date) { moment = Mutex(now) }

    var now: Date {
        get { moment.withLock { $0 } }
        set { moment.withLock { $0 = newValue } }
    }
}

private final class SilentAnalytics: PantrixAnalytics {
    func track(_ event: PantrixUIEvent) {}
}

private struct SharpPreset: PantrixDesignPreset {
    let name = "Sharp"
    func colors(dark: Bool) -> PantrixColors { dark ? .dark : .light }
    func shapes() -> PantrixShapes { .sharp }
}

private struct ThemeProbeStyle: PantrixStyleKey {
    var height: CGFloat?
    var padding: CGFloat?

    static var name: String { "themeProbe" }
    static var preset: ThemeProbeStyle { ThemeProbeStyle(height: 40, padding: 10) }
    func merged(with other: ThemeProbeStyle?) -> ThemeProbeStyle {
        ThemeProbeStyle(height: other?.height ?? height, padding: other?.padding ?? padding)
    }
    func scaled(by scale: CGFloat) -> ThemeProbeStyle { self }
}

/// Reads the theme alone, and tells when it is drawn.
private struct ThemeReader: View {
    @Environment(\.pantrixTheme) private var theme
    let told: (PantrixDensity) -> Void

    init(_ told: @escaping (PantrixDensity) -> Void) { self.told = told }

    var body: some View {
        let _ = told(theme.density)
        Color.clear
    }
}

extension ThemeReader: @MainActor Equatable {
    static func == (first: ThemeReader, second: ThemeReader) -> Bool { true }
}
