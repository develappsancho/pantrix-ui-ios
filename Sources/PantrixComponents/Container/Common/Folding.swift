import SwiftUI

/// Something in a row that gives way as the room runs short: it is drawn in a narrower form where it has one, and goes
/// into the row's menu after that.
struct FoldEntry {
    let key: String
    /// How long it stays in the row: the one of the lowest priority gives way first, and of two that have the same the
    /// one that stands last.
    var priority = 0
    /// How many forms it has, the widest first.
    var forms = 1
    /// Whether it is a line between two others, which stands only where something stands on both its sides.
    var isDivider = false
    /// Whether it stands in the menu alone.
    var isAlwaysFolded = false
    /// Whether it can be pressed, for a row that a keyboard's arrows walk.
    var isEnabled = true
    let content: (_ form: Int) -> AnyView
}

/// A place in a row that a keyboard's arrows come to.
enum FoldStop: Hashable {
    case entry(String)
    case menu
}

/// What of a row is shown, and in which form.
struct FoldPlan: Equatable {
    /// The form of each entry that is shown.
    var forms: [String: Int]
    /// The entries that are in the menu, in the row's order.
    var folded: [String]
    var hasMenu: Bool

    /// Every way a row can be drawn, from the widest to the narrowest: at each step one entry gives way.
    ///
    /// - Parameters:
    ///   - entries: The row's entries, in its order.
    ///   - hasOwnMenu: Whether the row has a menu though nothing is folded.
    static func all(_ entries: [FoldEntry], hasOwnMenu: Bool) -> [FoldPlan] {
        var forms: [String: Int] = [:]
        for entry in entries where !entry.isDivider && !entry.isAlwaysFolded { forms[entry.key] = 0 }
        func plan() -> FoldPlan {
            let folded = entries.filter { !$0.isDivider && forms[$0.key] == nil }.map(\.key)
            return FoldPlan(forms: forms, folded: folded, hasMenu: hasOwnMenu || !folded.isEmpty)
        }
        var plans = [plan()]
        let order = entries.enumerated()
            .filter { forms[$0.element.key] != nil }
            .sorted { ($0.element.priority, -$0.offset) < ($1.element.priority, -$1.offset) }
            .map(\.element)
        for entry in order {
            for form in 1..<max(entry.forms, 1) + 1 {
                forms[entry.key] = form < entry.forms ? form : nil
                plans.append(plan())
            }
        }
        return plans
    }

    /// The entries of a group that are drawn: a line only between two others that are.
    func shown(of group: [FoldEntry]) -> [FoldEntry] {
        var drawn: [FoldEntry] = []
        for (index, entry) in group.enumerated() {
            if entry.isDivider {
                let isFollowed = group[(index + 1)...].contains { !$0.isDivider && forms[$0.key] != nil }
                if let last = drawn.last, !last.isDivider, isFollowed { drawn.append(entry) }
            } else if forms[entry.key] != nil {
                drawn.append(entry)
            }
        }
        return drawn
    }

    /// The buttons that are shown and can be pressed, in the row's order, and the menu's after them.
    func stops(of entries: [FoldEntry]) -> [FoldStop] {
        let buttons = entries.filter { $0.isEnabled && !$0.isDivider && forms[$0.key] != nil }
        return buttons.map { .entry($0.key) } + (hasMenu ? [.menu] : [])
    }
}

/// A row that shows as much of itself as there is room for, and has a menu for the rest.
struct FoldingRow<More: View, Trailing: View>: View {
    let start: [FoldEntry]
    var end: [FoldEntry] = []
    var gap: CGFloat = 0
    /// Whether the menu is there though nothing is folded.
    var hasOwnMenu = false
    /// Whether the row fills the room it is given, its end at the room's.
    var fills = true
    /// Whether a keyboard's arrows walk its buttons.
    var isWalked = false
    @ViewBuilder let more: (_ folded: [String]) -> More
    @ViewBuilder let trailing: () -> Trailing
    @FocusState private var focused: FoldStop?

    var body: some View {
        let plans = FoldPlan.all(start + end, hasOwnMenu: hasOwnMenu)
        ViewThatFits(in: .horizontal) {
            ForEach(plans.indices, id: \.self) { row(plans[$0]) }
        }
        .frame(maxWidth: fills ? .infinity : nil, alignment: .leading)
    }

    private func row(_ plan: FoldPlan) -> some View {
        let head = plan.shown(of: start)
        let isParted = !end.isEmpty && fills
        return HStack(spacing: gap) {
            // What is left of the room is the first group's, and no space of its own: that would ask for a gap on both
            // its sides, and something would fold a gap too early.
            if !head.isEmpty {
                HStack(spacing: gap) { entries(head, plan) }
                    .frame(maxWidth: isParted ? .infinity : nil, alignment: .leading)
            }
            entries(plan.shown(of: end), plan)
            if plan.hasMenu { more(plan.folded).focused($focused, equals: .menu) }
            if Trailing.self != EmptyView.self { trailing() }
        }
        .frame(maxWidth: isParted ? .infinity : nil, alignment: .trailing)
        // Here, where it is known what of the row is shown.
        .walkedByArrows($focused, among: isWalked ? plan.stops(of: start + end) : [], along: .horizontal)
    }

    private func entries(_ shown: [FoldEntry], _ plan: FoldPlan) -> some View {
        ForEach(shown, id: \.key) { entry in
            entry.content(plan.forms[entry.key] ?? 0).focused($focused, equals: .entry(entry.key))
        }
    }
}
