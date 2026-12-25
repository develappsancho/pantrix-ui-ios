import OSLog
import SwiftUI

/// What the diagnostics of a running screen look for.
public enum PantrixCheck: CaseIterable, Hashable, Sendable {
    /// Two views of a screen carry one automation tag.
    case duplicateTestTag
    /// A text or a mark is hard to tell from what it stands on.
    case lowContrast
    /// A control has less room than a finger needs.
    case smallTouchTarget
    /// A control has a blank name, and a screen reader says nothing for it.
    case missingName
    /// The theme's language has no words of its own, and the components speak English in it.
    case noStringsForLanguage
    /// A shortcut never runs, because a view around it has the same one.
    case shadowedShortcut
    /// A graph's links run in a circle.
    case graphCycle
}

/// Something the diagnostics found on a running screen.
public struct PantrixFinding: Hashable, Sendable {
    /// What was looked for.
    public var check: PantrixCheck
    /// The component, by its name, or nil where it is the theme.
    public var component: String?
    /// The component's automation tag.
    public var testTag: String?
    /// The screen or the section it stands in.
    public var screen: String?
    /// What is wrong, and what to do about it.
    public var message: String
    /// The numbers and the names the message is made of, for a tool that reads them.
    public var values: [String: String]

    /// - Parameters:
    ///   - check: What was looked for.
    ///   - component: The component, by its name.
    ///   - testTag: The component's automation tag.
    ///   - screen: The screen or the section it stands in.
    ///   - message: What is wrong, and what to do about it.
    ///   - values: The numbers and the names the message is made of.
    public init(
        check: PantrixCheck,
        component: String? = nil,
        testTag: String? = nil,
        screen: String? = nil,
        message: String,
        values: [String: String] = [:]
    ) {
        self.check = check
        self.component = component
        self.testTag = testTag
        self.screen = screen
        self.message = message
        self.values = values
    }

    /// The finding in a line, as a log takes it.
    var written: String {
        let places = [
            component.map { "component \($0)" }, testTag.map { "tag \($0)" }, screen.map { "screen \($0)" }
        ].compactMap { $0 }
        let where_ = places + values.sorted { $0.key < $1.key }.map { "\($0.key) \($0.value)" }
        return "Pantrix \(check): \(message)" + (where_.isEmpty ? "" : " (\(where_.joined(separator: ", ")))")
    }
}

/// Takes what the checks of the running screen find: colours that do not read, touch targets too small, tags carried
/// twice.
///
/// Give a theme one in a debug build: `PantrixTheme(diagnostics: .log) { … }`. Nothing is looked for while a theme has
/// none.
@MainActor
public protocol PantrixDiagnostics: Sendable {
    /// Takes a finding. The same thing is told once for as long as it lasts.
    ///
    /// - Parameter finding: What was found.
    func report(_ finding: PantrixFinding)
}

/// Looks for nothing: what a theme does unless it is given something else.
public struct PantrixNoDiagnostics: PantrixDiagnostics {
    /// Makes one.
    nonisolated public init() {}

    /// Leaves the `finding` be.
    public func report(_ finding: PantrixFinding) {}
}

/// Writes each finding into the system's log, under the subsystem `com.pantrixui` and the category `Pantrix`.
public struct PantrixLoggingDiagnostics: PantrixDiagnostics {
    private static let logger = Logger(subsystem: "com.pantrixui", category: "Pantrix")

    /// Makes one.
    nonisolated public init() {}

    /// Writes a `finding` as a warning.
    public func report(_ finding: PantrixFinding) {
        let line = finding.written
        Self.logger.warning("\(line, privacy: .public)")
    }
}

extension PantrixDiagnostics where Self == PantrixNoDiagnostics {
    /// Looks for nothing.
    public static var off: PantrixNoDiagnostics { PantrixNoDiagnostics() }
}

extension PantrixDiagnostics where Self == PantrixLoggingDiagnostics {
    /// Writes each finding into the system's log.
    public static var log: PantrixLoggingDiagnostics { PantrixLoggingDiagnostics() }
}

/// Keeps what the diagnostics find, for a list on the screen or for a test: what a diagnostics inspector shows.
@Observable
@MainActor
public final class PantrixFindings: PantrixDiagnostics {
    /// The findings, each once, in the order they came.
    public private(set) var all: [PantrixFinding] = []
    @ObservationIgnored private var places: [PantrixFinding: @MainActor () -> CGRect?] = [:]
    @ObservationIgnored private let next: any PantrixDiagnostics

    /// Where what is being told stands, while it is told. An app may stand between the theme and its findings, to let
    /// one off: it hands on the finding, and the findings take the place from here.
    static var placeInHand: (@MainActor () -> CGRect?)?

    /// - Parameter next: Takes each finding too, such as the log.
    public init(then next: any PantrixDiagnostics = .off) { self.next = next }

    /// Keeps a `finding`, once.
    public func report(_ finding: PantrixFinding) {
        if let place = Self.placeInHand { places[finding] = place }
        if !all.contains(finding) { all.append(finding) }
        next.report(finding)
    }

    /// Forgets everything that was found. What still lasts is not told again.
    public func clear() {
        all = []
        places = [:]
    }

    /// Where what was found stands in its window, or nil where it is gone or never stood anywhere.
    ///
    /// - Parameter finding: The finding.
    public func boundsOf(_ finding: PantrixFinding) -> CGRect? { places[finding]?() }
}

extension PantrixDiagnostics {
    /// Whether anything is looked for.
    var isOn: Bool { !(self is PantrixNoDiagnostics) }
}
