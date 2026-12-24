import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing

@testable import PantrixComponents

struct ChipBadgeTests {
    @Test func `a chip is pressed, and its cross takes it away`() async throws {
        let done = Box<[String]>([])
        let stage = try await Stage {
            PantrixChip("Swift", tagKey: "swift", action: { done.value.append("open") }) {
                done.value.append("remove")
            }
            PantrixChip("Only text", leadingIcon: .check, tagKey: "text")
        }
        try await stage.activate("Chip_swift")
        try await stage.activate("ChipRemove_swift")
        #expect(done.value == ["open", "remove"])
        #expect(try stage.element("ChipRemove_swift").label == "Remove Swift")
        #expect(try !stage.element("Chip_text").traits.contains(.button))
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a filter turns, and a choice is chosen`() async throws {
        let isOn = Box(false)
        let choice = Box("a")
        let stage = try await Stage {
            PantrixChip("Vegan", selected: Bindable(isOn).value, tagKey: "vegan")
            ForEach(["a", "b"], id: \.self) { key in
                PantrixChoiceChip(key, selected: choice.value == key, tagKey: key) { choice.value = key }
            }
        }
        try await stage.activate("Chip_vegan")
        #expect(isOn.value)
        #expect(try stage.element("Chip_vegan").traits.contains(.selected))
        try await stage.activate("Chip_b")
        #expect(choice.value == "b")
        #expect(try stage.element("Chip_b").traits.contains(.selected))
        #expect(try !stage.element("Chip_a").traits.contains(.selected))
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a mark before a chip's label takes no room from it`() async throws {
        let widths = Box<[String: CGFloat]>([:])
        func chip(_ side: CGFloat) -> some View {
            PantrixChoiceChip("Active", selected: false) {
            } leading: {
                Circle().frame(width: side, height: side)
            } trailing: {
                PantrixText("9")
            }
        }
        let stage = try await Stage {
            chip(6).sized { widths.value["asked"] = $0.width }.fixedSize()
            HStack { chip(6).sized { widths.value["drawn"] = $0.width } }
            chip(10).sized { widths.value["larger"] = $0.width }
            chip(200).sized { widths.value["bound"] = $0.width }
        }
        let asked = try #require(widths.value["asked"])
        #expect(widths.value["drawn"] == asked)
        #expect(widths.value["larger"] == asked + 4)
        #expect((widths.value["bound"] ?? 0) < asked + 20)
        _ = stage
    }

    @Test func `a disabled chip does nothing`() async throws {
        let presses = Box(0)
        let stage = try await Stage {
            PantrixChip("A", tagKey: "a", action: { presses.value += 1 }) { presses.value += 1 }.disabled(true)
        }
        #expect(try !stage.element("Chip_a").isEnabled)
        try? await stage.activate("ChipRemove_a")
        #expect(presses.value == 0)
    }

    @Test func `a badge counts up to its most, and is read`() async throws {
        let stage = try await Stage {
            PantrixBadge(count: 120, accessibilityLabel: "Unread", tagKey: "many")
            PantrixBadge(count: 120, maxCount: 999, accessibilityLabel: "120 unread", tagKey: "said")
            PantrixBadge(count: -4, accessibilityLabel: "Unread", tagKey: "less")
            PantrixBadge(count: 1, accessibilityLabel: "Unread in room 12", tagKey: "other")
            PantrixBadge(count: 120, accessibilityLabel: "More than 99 unread", tagKey: "more")
            PantrixBadge(count: 7)
            PantrixBadge(accessibilityLabel: "New", pulse: true, tagKey: "dot")
        }
        #expect(try stage.element("Badge_many").value == "99+")
        #expect(try stage.element("Badge_said").label == "120 unread")
        #expect(try stage.element("Badge_said").value.isEmpty, "the words say how many themselves")
        #expect(try stage.element("Badge_other").value == "1")
        #expect(try stage.element("Badge_more").value.isEmpty)
        #expect(try stage.element("Badge_less").value == "0")
        #expect(!stage.view.elements.contains { $0.value == "7" }, "one without a name is for the eye alone")
        #expect(try stage.element("Badge_dot").label == "New")
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a badge stands on the corner of what it is on`() {
        let box = CGSize(width: 100, height: 40)
        let badge = CGSize(width: 20, height: 16)
        let corner = BadgePlace(alignment: .topTrailing, overlap: .rectangular).frame(of: badge, on: box)
        #expect(corner.midX >= 100)
        #expect(corner.contains(CGPoint(x: 99.5, y: 0.5)), "it covers the corner")
        let low = BadgePlace(alignment: .bottomLeading, overlap: .rectangular).frame(of: badge, on: box)
        #expect(low.midX == 100 - corner.midX)
        #expect(low.midY == 40 - corner.midY)
        let middle = BadgePlace(alignment: .center, overlap: .rectangular).frame(of: badge, on: box)
        #expect(middle.midX == 50)
        #expect(middle.midY == 20)
        let round = CGSize(width: 40, height: 40)
        let onALine = BadgePlace(alignment: .topTrailing, overlap: .circular).frame(of: badge, on: round)
        #expect(onALine.midX < 40)
        #expect(onALine.midX > 30)
        #expect(onALine.midY > 0)
    }

    @Test func `what has a badge is as large as it is without`() async throws {
        let sizes = Box<[String: CGSize]>([:])
        let stage = try await Stage {
            PantrixBadgedBox(alignment: .topTrailing) {
                Color.clear.frame(width: 40, height: 40)
            } badge: {
                PantrixBadge(count: 8, accessibilityLabel: "Unread", tagKey: "eight")
            }
            .sized { sizes.value["box"] = $0 }
        }
        #expect(sizes.value["box"] == CGSize(width: 40, height: 40))
        #expect(try stage.element("Badge_eight").value == "8")
    }

    @Test(arguments: PantrixBadgeTone.allCases) func `a badge reads in every tone`(_ tone: PantrixBadgeTone)
        async throws
    {
        for dark in [false, true] {
            let stage = try await Stage(dark: dark) { PantrixBadge(count: 5, tone: tone) }
            #expect(await stage.findings.settled().isEmpty)
        }
    }
}
