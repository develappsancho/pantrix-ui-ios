import PantrixFoundation
import SwiftUI

/// How often an elastic date picker reads its range again by itself: every so many of a unit while it is not paused.
///
/// The picker counts the time and does what Refresh does at each turn: `onRefresh`, which is waited for before the next
/// turn is counted, or the same range set again where it has none.
public struct PantrixAutoRefresh: Hashable, Sendable {
    /// How many of the unit come between two refreshes: one at the least.
    public var every: Int
    /// What `every` counts.
    public var unit: PantrixAutoRefreshUnit
    /// Whether it waits: the picker counts nothing.
    public var paused: Bool

    /// - Parameters:
    ///   - every: How many of the unit come between two refreshes: one at the least.
    ///   - unit: What `every` counts.
    ///   - paused: Whether it waits.
    public init(every: Int, unit: PantrixAutoRefreshUnit = .seconds, paused: Bool = true) {
        precondition(every >= 1, "A refresh by itself comes every one unit at least: \(every)")
        self.every = every
        self.unit = unit
        self.paused = paused
    }

    /// How long the picker waits between two refreshes.
    public var interval: Duration {
        switch unit {
        case .seconds: .seconds(every)
        case .minutes: .seconds(every * 60)
        case .hours: .seconds(every * 3600)
        }
    }

    /// What a picker's menu starts at where it was given none: one second, or the least refresh that is no shorter than
    /// the picker's least, in the largest unit it is a whole number of.
    static func starting(at least: Duration) -> PantrixAutoRefresh {
        func rounded(by unit: Double) -> Int { Int((least / .seconds(unit)).rounded(.up)) }
        if least <= .seconds(1) { return PantrixAutoRefresh(every: 1) }
        if least < .seconds(60) { return PantrixAutoRefresh(every: rounded(by: 1)) }
        if least < .seconds(3600) { return PantrixAutoRefresh(every: rounded(by: 60), unit: .minutes) }
        return PantrixAutoRefresh(every: rounded(by: 3600), unit: .hours)
    }
}

/// What a refresh by itself is counted in.
public enum PantrixAutoRefreshUnit: CaseIterable, Hashable, Sendable {
    /// Seconds.
    case seconds
    /// Minutes.
    case minutes
    /// Hours.
    case hours

    /// The unit of time it is, for its words.
    var timeUnit: PantrixTimeUnit {
        switch self {
        case .seconds: .seconds
        case .minutes: .minutes
        case .hours: .hours
        }
    }
}

extension PantrixStrings {
    /// How often a refresh comes, written short: "5 s", "5 dk".
    func short(_ refresh: PantrixAutoRefresh) -> String {
        let unit =
            switch refresh.unit {
            case .seconds: self.secondsShort
            case .minutes: self.minutesShort
            case .hours: self.hoursShort
            }
        return "\(number(refresh.every)) \(unit)"
    }

    /// How often it comes, in words: "5 seconds", "5 saniye".
    func inWords(_ refresh: PantrixAutoRefresh) -> String {
        "\(number(refresh.every)) \(self.timeWords.unit(refresh.unit.timeUnit, count: refresh.every))"
    }

    /// A difference from UTC as it is written: "UTC+03:00", "UTC-05:30".
    func utcName(_ offset: TimeInterval) -> String {
        let minutes = Int(offset / 60)
        let clock = "\(inTwoDigits(abs(minutes) / 60)):\(inTwoDigits(abs(minutes) % 60))"
        return "UTC\(minutes < 0 ? "-" : "+")\(clock)"
    }
}

/// The quick menu's refresh by itself: a switch that turns it on, before how many of a unit come between two refreshes.
/// Each change is handed over at once. An amount of nothing, or a refresh shorter than the picker's least, draws the
/// amount as wrong and changes nothing.
struct AutoRefreshSection: View {
    let model: ElasticModel
    let change: (PantrixAutoRefresh) -> Void
    @State private var typed: String?
    @State private var unit: PantrixAutoRefreshUnit?
    @Environment(\.pantrixTheme) private var theme

    private var refresh: PantrixAutoRefresh {
        model.options.autoRefresh ?? .starting(at: model.options.minAutoRefresh)
    }

    private var amount: Int? { (typed.map { Int($0) } ?? refresh.every).flatMap { $0 >= 1 ? $0 : nil } }

    /// What the amount and the unit make, where that is a refresh the picker takes.
    private var made: PantrixAutoRefresh? {
        let made = amount.map { PantrixAutoRefresh(every: $0, unit: unit ?? refresh.unit, paused: refresh.paused) }
        return made.flatMap { $0.interval >= model.options.minAutoRefresh ? $0 : nil }
    }

    var body: some View {
        let strings = theme.strings
        AutoRefreshRow(gap: theme.spacing.sm) {
            PantrixSwitchButton(
                checked: Binding {
                    !refresh.paused
                } set: { isOn in
                    var next = made ?? refresh
                    next.paused = !isOn
                    change(next)
                },
                label: strings.refreshEvery,
                tagKey: model.key("auto_refresh")
            )
            .fixedSize()
            PantrixTextField(
                text: Binding {
                    typed ?? "\(refresh.every)"
                } set: { text in
                    typed = String(digits(of: text).prefix(4))
                    handOver()
                },
                error: made == nil,
                style: PantrixTextFieldStyle(horizontalPadding: theme.spacing.sm),
                accessibilityLabel: "\(strings.refreshEvery), \(strings.timeValue)",
                tagKey: model.key("auto_refresh_amount")
            )
            .numberKeyboard(withReturnKey: true)
            .submitLabel(.done)
            PantrixSelect(
                options: PantrixAutoRefreshUnit.allCases.map {
                    .init(value: $0, label: strings.timeWords.unit($0.timeUnit, count: amount ?? refresh.every))
                },
                selected: Binding {
                    unit ?? refresh.unit
                } set: { chosen in
                    unit = chosen
                    handOver()
                },
                accessibilityLabel: "\(strings.refreshEvery), \(strings.timeUnit)",
                tagKey: model.key("auto_refresh_unit")
            )
        }
        .onChange(of: model.options.autoRefresh) { (typed, unit) = (nil, nil) }
    }

    private func handOver() { if let made, made != refresh { change(made) } }
}

/// At the field's end while the range refreshes by itself: a line, and a button with the refresh's mark and how often,
/// written short. A press opens the quick menu, where it is set.
struct AutoRefreshBadge: View {
    let model: ElasticModel
    let refresh: PantrixAutoRefresh
    @Environment(\.pantrixTheme) private var theme

    var body: some View {
        let ink = model.ink(model.paint.content)
        model.paint.border.frame(width: hairline)
        ElasticButton(model: model, key: "auto_refresh", ink: ink, action: { model.open(.quickMenu) }) {
            HStack(spacing: theme.spacing.xs) {
                PantrixIcon(.refresh, size: 16, tint: model.ink(model.paint.icon))
                PantrixText(
                    theme.strings.short(refresh),
                    style: theme.typography.label,
                    color: ink,
                    maxLines: 1,
                    role: .decorative
                )
                .fixedSize()
            }
            .padding(.horizontal, model.style.padding)
        }
        .accessibilityLabel("\(theme.strings.autoRefresh), \(theme.strings.inWords(refresh))")
    }
}
