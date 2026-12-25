import SwiftUI

/// Something a check suspects, which becomes a finding once it has lasted.
///
/// A page that goes and the one that comes stand side by side for a moment, a list is measured before it has its room:
/// what is over by the time it would be told is not told.
struct Suspicion: Hashable {
    /// What tells one suspicion from another: two views that suspect the same thing of the same colours are one.
    let key: String
    /// How long it has to last.
    let lasting: Duration
    let finding: PantrixFinding
    /// Whether it is of one place on the screen: what is wrong with a theme's own colours is of none.
    var hasPlace = true

    /// The same, of no place on the screen.
    var ofNoPlace: Suspicion {
        var suspicion = self
        suspicion.hasPlace = false
        return suspicion
    }
}

/// Keeps what the checks of one window suspect, and tells each thing once for as long as it lasts.
@MainActor
final class DiagnosticsDesk {
    private struct Open {
        var holders: [ObjectIdentifier: @MainActor () -> CGRect?] = [:]
        var watch: Task<Void, Never>?
    }

    private var open: [String: Open] = [:]
    /// The views that carry each tag, for the check that no two do.
    private var tags: [String: Set<ObjectIdentifier>] = [:]

    /// Raises a suspicion on behalf of a view.
    func raise(
        _ suspicion: Suspicion,
        by holder: AnyObject,
        to sink: any PantrixDiagnostics,
        bounds: @escaping @MainActor () -> CGRect?
    ) {
        var entry = open[suspicion.key] ?? Open()
        entry.holders[ObjectIdentifier(holder)] = bounds
        if entry.watch == nil {
            entry.watch = Task { [weak self] in
                try? await Task.sleep(for: suspicion.lasting)
                guard !Task.isCancelled, let self, let place = open[suspicion.key]?.holders.values.first else { return }
                PantrixFindings.placeInHand = suspicion.hasPlace ? place : nil
                sink.report(suspicion.finding)
                PantrixFindings.placeInHand = nil
            }
        }
        open[suspicion.key] = entry
    }

    /// Takes a view's suspicion back. It is over once no view holds it, and is told again if it comes back.
    func drop(_ key: String, by holder: AnyObject) {
        guard var entry = open[key] else { return }
        entry.holders[ObjectIdentifier(holder)] = nil
        if entry.holders.isEmpty {
            entry.watch?.cancel()
            open[key] = nil
        } else {
            open[key] = entry
        }
    }

    /// Counts a view that carries a tag, and gives how many there are now.
    func join(_ tag: String, _ holder: AnyObject) -> Int {
        tags[tag, default: []].insert(ObjectIdentifier(holder))
        return tags[tag]?.count ?? 0
    }

    /// Stops counting a view that carries a tag. With one left there is nothing to suspect any more, whichever view it
    /// was that raised it: the page that goes leaves its tags to the one that came.
    func leave(_ tag: String, _ holder: AnyObject) {
        tags[tag]?.remove(ObjectIdentifier(holder))
        if tags[tag]?.isEmpty == true { tags[tag] = nil }
        if tags[tag]?.count ?? 0 < 2 { open.removeValue(forKey: Self.duplicate(of: tag))?.watch?.cancel() }
    }

    /// The key of the suspicion that more than one view carries a tag.
    static func duplicate(of tag: String) -> String { "duplicateTestTag \(tag)" }
}

extension View {
    /// Raises what a check suspects of this view while it suspects it.
    func suspecting(_ suspicions: [Suspicion]) -> some View { modifier(SuspicionModifier(suspicions: suspicions)) }
}

/// Holds a view's place for the desk: the frame a finding is shown at.
@MainActor
private final class Place {
    var frame: CGRect?
    var raised: [String] = []
}

/// Keeps the frame of the view it is behind, for as long as it is asked for.
private struct PlaceReader: View {
    let place: Place

    var body: some View {
        Color.clear.onGeometryChange(for: CGRect.self) {
            $0.frame(in: .global)
        } action: {
            place.frame = $0
        }
    }
}

private struct SuspicionModifier: ViewModifier {
    let suspicions: [Suspicion]
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindowRoot) private var root
    @State private var place = Place()

    func body(content: Content) -> some View {
        content
            .background { if !suspicions.isEmpty { PlaceReader(place: place) } }
            .onChange(of: suspicions, initial: true) { tell() }
            .onDisappear { withdraw() }
    }

    private func tell() {
        withdraw()
        guard theme.diagnostics.isOn, let desk = root?.desk else { return }
        for suspicion in suspicions {
            desk.raise(suspicion, by: place, to: theme.diagnostics) { [weak place] in place?.frame }
        }
        place.raised = suspicions.map(\.key)
    }

    private func withdraw() {
        place.raised.forEach { root?.desk.drop($0, by: place) }
        place.raised = []
    }
}

/// Reports a tag that two views of a window carry for a second and a half.
struct DuplicateTagCheck: ViewModifier {
    let tag: String?
    let screen: String?
    @Environment(\.pantrixTheme) private var theme
    @Environment(\.pantrixWindowRoot) private var root
    @State private var place = Place()

    func body(content: Content) -> some View {
        content.background {
            if let tag, theme.diagnostics.isOn {
                PlaceReader(place: place)
                    .onChange(of: tag, initial: true) { before, now in
                        leave(before)
                        join(now)
                    }
                    .onDisappear { leave(tag) }
            }
        }
    }

    private func join(_ tag: String) {
        guard let desk = root?.desk, desk.join(tag, place) > 1 else { return }
        let suspicion = Suspicion(
            key: DiagnosticsDesk.duplicate(of: tag),
            lasting: .milliseconds(1500),
            finding: PantrixFinding(
                check: .duplicateTestTag,
                component: componentOf(tag),
                testTag: tag,
                screen: screen,
                message:
                    "More than one view carries the automation tag \(tag), and a test that looks for it finds them "
                    + "all. Give each its own tagKey, or put each in a PantrixTestScope of its own."
            )
        )
        desk.raise(suspicion, by: place, to: theme.diagnostics) { [weak place] in place?.frame }
        place.raised = [suspicion.key]
    }

    private func leave(_ tag: String) {
        root?.desk.leave(tag, place)
        place.raised.forEach { root?.desk.drop($0, by: place) }
        place.raised = []
    }
}

/// The component a tag names, or nil for an identifier that is none of Pantrix's: `Button` of `Checkout.Button_save`.
func componentOf(_ tag: String) -> String? {
    let last = tag.split(separator: ".").last ?? ""
    let name = last.prefix { $0 != "_" }
    guard name.first?.isUppercase == true, name.allSatisfy({ $0.isLetter || $0.isNumber }) else { return nil }
    return String(name)
}
