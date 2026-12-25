import PantrixFoundation
import SwiftUI
import Testing

@testable import PantrixComponents

/// Where the keys of a keyboard go in what is walked by them.
struct WalkLogicTests {
    private func walk(
        _ keys: [KeyEquivalent],
        from start: String = "b",
        along axis: Axis = .vertical,
        isRightToLeft: Bool = false
    ) -> [String?] {
        var place: String? = start
        return keys.map { key in
            let target = place.flatMap {
                walkTarget(key, from: $0, among: ["a", "b", "c"], along: axis, isRightToLeft: isRightToLeft)
            }
            place = target ?? place
            return target
        }
    }

    @Test func `the arrows go from one button to the next and stop at the ends`() {
        #expect(walk([.downArrow, .downArrow, .upArrow, .upArrow, .upArrow]) == ["c", "c", "b", "a", "a"])
        #expect(walk([.end, .home]) == ["c", "a"])
        #expect(walk([.leftArrow, .rightArrow, .return]) == [nil, nil, nil], "the ones across are somebody else's")
        #expect(walk([.downArrow], from: "gone") == [nil])
    }

    @Test func `along a row the arrows go as the language reads`() {
        #expect(walk([.rightArrow, .leftArrow, .leftArrow], along: .horizontal) == ["c", "b", "a"])
        #expect(walk([.rightArrow, .leftArrow], along: .horizontal, isRightToLeft: true) == ["a", "b"])
        #expect(walk([.upArrow, .downArrow], along: .horizontal) == [nil, nil])
        #expect(walk([.home, .end], along: .horizontal, isRightToLeft: true) == ["a", "c"])
    }

    @Test func `a toolbar is walked through the buttons it shows, and the one of its menu last`() {
        func press(_ key: String, isEnabled: Bool = true) -> PantrixToolbarItem {
            .button(key: key, label: key, enabled: isEnabled) {}
        }
        let items = [press("a"), .divider(key: "line"), press("b", isEnabled: false), press("c"), press("d")]
        let row = items.map { item in
            FoldEntry(key: item.key, isDivider: item.isDivider, isEnabled: item.isEnabled) { _ in AnyView(EmptyView()) }
        }
        let plans = FoldPlan.all(row, hasOwnMenu: false)
        #expect(plans[0].stops(of: row) == [.entry("a"), .entry("c"), .entry("d")])
        #expect(plans[1].stops(of: row) == [.entry("a"), .entry("c"), .menu], "“d” is in the menu")
    }

    @Test func `Home, End and Delete are heard by a tab`() {
        let tabs: [PantrixTabItem] = [
            .init(label: "Old", enabled: false), .init(label: "One"), .init(label: "Two", onClose: {}),
            .init(label: "Three")
        ]
        #expect(tabMove(.home, on: 3, of: tabs) == .select(1), "one that is off is passed over")
        #expect(tabMove(.end, on: 1, of: tabs) == .select(3))
        #expect(tabMove(.end, on: 3, of: tabs) == .stay)
        #expect(tabMove(.delete, on: 2, of: tabs) == .close(2))
        #expect(tabMove(.deleteForward, on: 2, of: tabs) == .close(2))
        #expect(tabMove(.delete, on: 1, of: tabs) == nil, "one that cannot be closed leaves the key alone")
        #expect(tabMove(.rightArrow, on: 1, of: tabs) == nil)
    }

    @Test func `a sidebar is walked through its open sections and what stays in view`() {
        let groups = [
            PantrixSidebarGroup(.init(key: "home", label: "Home")),
            PantrixSidebarGroup(items: [
                .init(
                    key: "work",
                    label: "Work",
                    children: [.init(key: "tasks", label: "Tasks"), .init(key: "old", label: "Old", enabled: false)]
                ),
                .init(key: "team", label: "Team", children: [.init(key: "people", label: "People")])
            ])
        ]
        let pinned = [PantrixSidebarItem(key: "settings", label: "Settings")]
        func walked(_ expanded: Set<String>, isRail: Bool = false) -> [String] {
            groups.walked(expanded: expanded, pinned: pinned, isRail: isRail)
        }
        #expect(walked([]) == ["home", "work", "team", "settings"])
        #expect(walked(["work"]) == ["home", "work", "tasks", "team", "settings"])
        #expect(walked(["work"], isRail: true) == ["home", "work", "team", "settings"])
    }
}
