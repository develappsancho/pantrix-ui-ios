import PantrixFoundation
import SwiftUI

/// What an elastic date picker offers and how it says it, apart from the range, the calls and the looks.
struct ElasticOptions {
    var commonlyUsed: [PantrixQuickRange]?
    var recentlyUsed: PantrixRecentRanges?
    var updateButton = PantrixElasticDatePickerUpdateButton.text
    var presentation = PantrixDatePickerPresentation.adaptive
    var isLoading = false
    var minDate: PantrixDate?
    var maxDate: PantrixDate?
    var roundsUnits = true
    var firstDayOfWeek: Int?
    var is24Hour = true
    var autoRefresh: PantrixAutoRefresh?
    var minAutoRefresh = Duration.zero
    var layout = PantrixElasticDatePickerLayout.full
    var timeWindowButtons: PantrixElasticTimeWindowButtons?
    var quickPanels: [PantrixElasticQuickPanel] = []
    var quickMenu: ((PantrixElasticQuickMenu) -> AnyView)?
    var timeZoneName: String?
    var utcOffset: PantrixUTCOffset?
    var disabledText: String?
    var style: PantrixElasticDatePickerStyle?
    var colors: PantrixElasticDatePickerColors?
    var tagKey: String?
}

/// What an elastic date picker does for its caller.
struct ElasticCalls {
    var change: (PantrixTimeRange) -> Void
    var refresh: (() async throws -> Void)?
    var changeAutoRefresh: ((PantrixAutoRefresh) -> Void)?
}

/// An end of a range, and its key among a picker's parts.
enum ElasticEnd: String {
    case start
    case end

    var panel: ElasticPanelKind { self == .start ? .start : .end }

    /// What the end is called.
    @MainActor
    func name(in strings: PantrixStrings) -> String { self == .start ? strings.startDate : strings.endDate }
}

/// A panel of a picker, and its key.
enum ElasticPanelKind: String {
    case quickMenu = "quick_menu"
    case start
    case end
}

/// What a picker keeps of its own: the panel that is open, the edit of each end that waits, and whether it refreshes.
@Observable
@MainActor
final class ElasticDesk {
    fileprivate(set) var panel: ElasticPanelKind?
    /// The edit of an end that waits, or nil where the end is as the range has it.
    fileprivate var start: PantrixTimePoint?
    fileprivate var end: PantrixTimePoint?
    fileprivate(set) var isRefreshing = false
    /// Whether the field shows the range's two ends though no panel is open: until the press that closed one is done,
    /// for the end it lands on to be there still.
    fileprivate(set) var lingers = false
    /// The panel a press beside it closed, and which press that was.
    @ObservationIgnored fileprivate var closed: (panel: ElasticPanelKind, press: Int)?
    /// The picker as it was drawn last, for what runs by itself.
    @ObservationIgnored weak var latest: ElasticModel?
    @ObservationIgnored weak var presses: PressWatcher?

    func dropTheEdit() { (start, end) = (nil, nil) }
}

/// What a picker's parts are drawn and said with at one moment, and what they do.
///
/// It is one object that all of them point at: as a value each part, and each closure in it, would have code of its own
/// to copy the whole of it.
@MainActor
final class ElasticModel {
    let range: PantrixTimeRange
    let desk: ElasticDesk
    let options: ElasticOptions
    let calls: ElasticCalls
    let isEnabled: Bool
    let wording: TimeWording
    let style: PantrixElasticDatePickerStyle
    let paint: ElasticPaint
    let tag: String?
    /// Tells the theme's analytics what was done.
    let track: (String) -> Void

    init(
        range: PantrixTimeRange,
        desk: ElasticDesk,
        options: ElasticOptions,
        calls: ElasticCalls,
        isEnabled: Bool,
        wording: TimeWording,
        style: PantrixElasticDatePickerStyle,
        paint: ElasticPaint,
        tag: String?,
        track: @escaping (String) -> Void
    ) {
        self.range = range
        self.desk = desk
        self.options = options
        self.calls = calls
        self.isEnabled = isEnabled
        self.wording = wording
        self.style = style
        self.paint = paint
        self.tag = tag
        self.track = track
    }

    var now: Date { wording.now }
    var firstDayOfWeek: Int { wording.firstDayOfWeek }
    var offsetAt: PantrixUTCOffset { wording.offsetAt }

    /// The panel that is open.
    var panel: ElasticPanelKind? { isEnabled ? desk.panel : nil }
    var isBusy: Bool { options.isLoading || desk.isRefreshing }
    var commonlyUsed: [PantrixQuickRange] { options.commonlyUsed ?? PantrixQuickRange.commonlyUsed(wording.strings) }
    var fillsItsPlace: Bool { style.fillsWidth != false }

    /// The range with the edits that wait.
    var drafted: PantrixTimeRange { PantrixTimeRange(start: desk.start ?? range.start, end: desk.end ?? range.end) }

    /// The range with its edits as moments, or nil where its ends are out of order.
    var resolved: ClosedRange<Date>? {
        drafted.resolve(now: now, firstDayOfWeek: firstDayOfWeek, offsetAt: offsetAt)
    }

    var waits: Bool { isEdited(.start) || isEdited(.end) }

    func isEdited(_ end: ElasticEnd) -> Bool {
        end == .start ? desk.start.map { $0 != range.start } ?? false : desk.end.map { $0 != range.end } ?? false
    }

    /// The range's name, where it has one and no end is open or edited: what the field shows in place of the ends.
    var name: String? {
        guard panel != .start, panel != .end, !waits, !desk.lingers else { return nil }
        return wording.name(of: range, among: commonlyUsed)
    }

    /// An end of the range as it is drawn: with its edit.
    func point(_ end: ElasticEnd) -> PantrixTimePoint { end == .start ? drafted.start : drafted.end }

    /// The moment an end falls on now.
    func moment(_ end: ElasticEnd, of point: PantrixTimePoint? = nil) -> Date {
        (point ?? self.point(end))
            .resolve(now: now, asEnd: end == .end, firstDayOfWeek: firstDayOfWeek, offsetAt: offsetAt)
    }

    // MARK: Looks and names

    /// The field's ground: faint where it takes no choice, then the danger colour, the success colour, or its own.
    var ground: Color {
        !isEnabled
            ? paint.disabledContainer
            : resolved == nil ? paint.invalidContainer : waits ? paint.pendingContainer : paint.container
    }

    /// The colour of words and of the arrow in the field: their own where nothing is the matter.
    func ink(_ own: Color) -> Color {
        !isEnabled ? paint.disabled : resolved == nil ? paint.invalidContent : waits ? paint.pendingContent : own
    }

    var edge: Color { isEnabled ? paint.border : paint.disabled }

    /// The key of a control inside the picker, from the picker's own: `dashboard_update`.
    func key(_ part: String) -> String? { options.tagKey.map { derivedTagKey($0, part: part) } }

    /// The tag of a part of the picker.
    func tag(of part: String, _ key: String) -> String? {
        tag.map { "\($0).\(pantrixTestTagOf(part, tagKey: key))" }
    }

    // MARK: What it does

    /// Hands a range over and records it, the edit dropped.
    func apply(_ chosen: PantrixTimeRange, closes: Bool) {
        options.recentlyUsed?.record(chosen)
        track("select")
        desk.dropTheEdit()
        if closes { desk.panel = nil }
        calls.change(chosen)
    }

    /// Keeps an edit of an end. With no button beside the field it is handed over at once where it can be taken.
    func edit(_ end: ElasticEnd, _ point: PantrixTimePoint) {
        keep(end, point)
        if options.updateButton == .none, resolved != nil { apply(drafted, closes: false) }
    }

    /// Makes an end what is given and takes it, where the range can be taken.
    func setAndTake(_ end: ElasticEnd, _ point: PantrixTimePoint) {
        keep(end, point)
        if resolved != nil { apply(drafted, closes: true) }
    }

    private func keep(_ end: ElasticEnd, _ point: PantrixTimePoint) {
        if end == .start { desk.start = point } else { desk.end = point }
    }

    /// Takes the edit that waits where it can be taken. Where none waits it reads the range again, or for a panel's own
    /// button closes the panel.
    func update(inPanel: Bool = false) {
        if waits {
            if resolved != nil { apply(drafted, closes: true) }
        } else if inPanel {
            desk.panel = nil
        } else {
            refresh()
        }
    }

    func open(_ panel: ElasticPanelKind) {
        defer {
            desk.lingers = false
            desk.closed = nil
        }
        // One press on the open end's button closes its panel, and does not open it again.
        if let closed = desk.closed, closed.panel == panel, closed.press == desk.presses?.count { return }
        if desk.panel != panel { track("open") }
        desk.panel = panel
    }

    /// Closes a panel that a press beside it, Escape or a drag asks to close.
    ///
    /// The press goes on to what it lands on. On the field that is another end, which has to be there until the finger
    /// leaves it: the field goes on showing the ends for a while.
    func close(_ panel: ElasticPanelKind) {
        guard desk.panel == panel else { return }
        desk.panel = nil
        guard let presses = desk.presses, let last = presses.lastTime, last.duration(to: .now) < .milliseconds(100)
        else { return }
        desk.closed = (panel, presses.count)
        guard panel != .quickMenu else { return }
        desk.lingers = true
        let press = presses.count
        Task { [desk] in
            try? await Task.sleep(for: .milliseconds(800))
            if desk.closed?.press == press { desk.lingers = false }
        }
    }

    private func refresh() {
        track("refresh")
        guard let refresh = calls.refresh else { return calls.change(range) }
        Task { [desk] in
            desk.isRefreshing = true
            // What went wrong is the caller's to tell: the picker is left as it was.
            try? await refresh()
            desk.isRefreshing = false
        }
    }

    /// One turn of the refresh by itself, which one that fails pauses.
    func refreshByItself() async {
        guard !desk.isRefreshing else { return }
        track("autoRefresh")
        guard let refresh = calls.refresh else { return calls.change(range) }
        do {
            try await refresh()
        } catch is CancellationError {
            return
        } catch {
            guard var paused = desk.latest?.options.autoRefresh else { return }
            paused.paused = true
            desk.latest?.calls.changeAutoRefresh?(paused)
        }
    }

    // MARK: Moving the range

    /// The range on show moved its own length on, or back where the times are less than nought, as moments. Nil where
    /// the range is out of order.
    func moved(_ times: Double) -> PantrixTimeRange? {
        guard let resolved else { return nil }
        // A rounded end is a unit's last millisecond: the length is taken to the second, a whole day for today.
        let length = max(1, (resolved.upperBound.timeIntervalSince(resolved.lowerBound) + 0.5).rounded(.down)) * times
        return PantrixTimeRange(
            start: .absolute(resolved.lowerBound + length),
            end: .absolute(resolved.upperBound + length)
        )
    }

    /// The range on show as moments, with a share of its length added at its ends, half at each, or taken from them. A
    /// range of no length is widened by half a second at each end, and not narrowed.
    func zoomed(by factor: Double, narrows: Bool) -> PantrixTimeRange? {
        guard let resolved else { return nil }
        let length = resolved.upperBound.timeIntervalSince(resolved.lowerBound)
        guard length > 0 || !narrows else { return nil }
        let half = length > 0 ? length * factor / 2 : 0.5
        let step = narrows ? half : -half
        return PantrixTimeRange(
            start: .absolute(resolved.lowerBound + step),
            end: .absolute(resolved.upperBound - step)
        )
    }
}
