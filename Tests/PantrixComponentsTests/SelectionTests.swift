import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing

@testable import PantrixComponents

struct SelectionTests {
    @Test func `a checkbox turns, and says what it is`() async throws {
        let isOn = Box(false)
        let stage = try await Stage {
            PantrixCheckbox(checked: Bindable(isOn).value, label: "Remember me", tagKey: "remember")
        }
        #expect(try stage.element("Checkbox_remember").label == "Remember me")
        #expect(try stage.element("Checkbox_remember").value == "Off")
        try await stage.activate("Checkbox_remember")
        #expect(isOn.value)
        #expect(try stage.element("Checkbox_remember").value == "On")
        #expect(stage.haptics.played == [.toggleOn])
        try await stage.activate("Checkbox_remember")
        #expect(!isOn.value)
        #expect(stage.haptics.played == [.toggleOn, .toggleOff])
        #expect(stage.told == Array(repeating: "Checkbox.toggle(Checkbox_remember)", count: 2))
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a checkbox of several says that some are chosen`() async throws {
        let state = Box(PantrixCheckboxState.indeterminate)
        let stage = try await Stage {
            PantrixTriStateCheckbox(state: state.value, label: "All", supportingText: "Two of five", tagKey: "all") {
                state.value = state.value == .on ? .off : .on
            }
            PantrixTriStateCheckbox(state: .on, error: true, accessibilityLabel: "Bare", tagKey: "bare") {}
        }
        let mixed = try stage.element("Checkbox_all").value
        try await stage.activate("Checkbox_all")
        #expect(state.value == .on)
        #expect(try stage.element("Checkbox_all").value != mixed)
        #expect(try stage.element("Checkbox_bare").label == "Bare")
        #expect(try stage.element("Checkbox_bare").value == "On, Invalid input")
    }

    @Test func `a switch turns, and one that is disabled does not`() async throws {
        let isOn = Box(true)
        let stage = try await Stage {
            PantrixSwitchButton(checked: Bindable(isOn).value, label: "Wi-Fi", controlPosition: .end, tagKey: "wifi")
            PantrixSwitchButton(checked: Bindable(isOn).value, accessibilityLabel: "Bare", tagKey: "off").disabled(true)
        }
        try await stage.activate("SwitchButton_wifi")
        #expect(!isOn.value)
        #expect(try stage.element("SwitchButton_wifi").value == "Off")
        try? await stage.activate("SwitchButton_off")
        #expect(!isOn.value)
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `one that is read only shows what was chosen, and takes no press`() async throws {
        let presses = Box(0)
        let isOn = Binding {
            true
        } set: { (_: Bool) in
            presses.value += 1
        }
        let stage = try await Stage {
            PantrixCheckbox(checked: isOn, readOnly: true, label: "Terms", supportingText: "In 2026", tagKey: "a")
            PantrixTriStateCheckbox(state: .indeterminate, readOnly: true, label: "Some", tagKey: "b") {
                presses.value += 1
            }
            PantrixSwitchButton(checked: isOn, readOnly: true, label: "Wi-Fi", tagKey: "a")
            PantrixRadioButton(selected: true, readOnly: true, label: "Express", tagKey: "a") { presses.value += 1 }
            PantrixChip("Members only", selected: isOn, readOnly: true, tagKey: "a")
            PantrixChoiceChip("Daily", selected: false, readOnly: true, tagKey: "b") { presses.value += 1 }
            PantrixSwitchButton(checked: isOn, readOnly: true, accessibilityLabel: "Bare", tagKey: "b")
        }
        for tag in ["Checkbox_a", "Checkbox_b", "SwitchButton_a", "SwitchButton_b", "RadioButton_a", "Chip_a", "Chip_b"]
        {
            let element = try stage.element(tag)
            #expect(element.isEnabled && !element.traits.contains(.button), "\(tag)")
            try? await stage.activate(tag)
        }
        #expect(presses.value == 0)
        #expect(stage.haptics.played.isEmpty && stage.told.isEmpty)
        #expect(try stage.element("Checkbox_a").label == "Terms, In 2026")
        #expect(try stage.element("Checkbox_a").value == "On")
        #expect(try stage.element("Checkbox_b").value == "Partially selected")
        #expect(try stage.element("SwitchButton_b").label == "Bare")
        #expect(try stage.element("SwitchButton_b").value == "On")
        #expect(try stage.element("RadioButton_a").traits.contains(.selected))
        #expect(try stage.element("Chip_a").traits.contains(.selected))
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a control that is only read keeps no room for a finger, and one that is disabled does`() async throws {
        let heights = Box<[String: CGFloat]>([:])
        let stage = try await Stage {
            ForEach([false, true], id: \.self) { readOnly in
                PantrixCheckbox(checked: .constant(true), readOnly: readOnly).sized {
                    heights.value["checkbox \(readOnly)"] = $0.height
                }
                PantrixRadioButton(selected: true, readOnly: readOnly) {}.sized {
                    heights.value["radio \(readOnly)"] = $0.height
                }
                PantrixSwitchButton(checked: .constant(true), readOnly: readOnly).sized {
                    heights.value["switch \(readOnly)"] = $0.height
                }
            }
            PantrixCheckbox(checked: .constant(true)).disabled(true).sized { heights.value["disabled"] = $0.height }
        }
        for control in ["checkbox", "radio", "switch"] {
            #expect(heights.value["\(control) false"] ?? 0 >= 44)
            #expect((1..<44).contains(heights.value["\(control) true"] ?? 0), "\(control) \(heights.value)")
        }
        #expect(heights.value["disabled"] ?? 0 >= 44)
        _ = stage
    }

    @Test func `a thumb goes with the finger and ends at the nearer side`() {
        var drag = ThumbDrag(isOn: false)
        drag.move(by: 6, of: 20)
        #expect(drag.place == 0.3)
        #expect(!drag.endsOn)
        drag.move(by: 50, of: 20)
        #expect(drag.place == 1)
        #expect(drag.endsOn)
        drag.move(by: -50, of: 20)
        #expect(drag.place == 0)
        drag = ThumbDrag(isOn: true)
        drag.move(by: -4, of: 20)
        #expect(drag.endsOn)
        drag.move(by: 5, of: 0)
        #expect(drag.place == 0.8, "a line with no way to go moves nothing")
    }

    @Test func `one of a radio group is chosen, and a disabled one is not`() async throws {
        let plan = Box<String?>(nil)
        let stage = try await Stage {
            PantrixRadioGroup(
                options: [
                    .init(value: "free", label: "Free", tagKey: "free"),
                    .init(value: "pro", label: "Pro", supportingText: "9 a month", tagKey: "pro"),
                    .init(value: "team", label: "Team", enabled: false, tagKey: "team")
                ],
                selected: Bindable(plan).value,
                label: "Plan",
                supportingText: "Change it any time",
                tagKey: "plan"
            )
        }
        try await stage.activate("RadioGroup_plan.RadioButton_pro")
        #expect(plan.value == "pro")
        #expect(try stage.element("RadioGroup_plan.RadioButton_pro").traits.contains(.selected))
        #expect(try !stage.element("RadioGroup_plan.RadioButton_free").traits.contains(.selected))
        #expect(try !stage.element("RadioGroup_plan.RadioButton_team").isEnabled)
        #expect(stage.haptics.played == [.selection])
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `a radio group of a value that is always there takes it as it is`() async throws {
        let size = Box(2)
        let stage = try await Stage {
            PantrixRadioGroup(
                options: [1, 2, 3].map { .init(value: $0, label: "\($0)") },
                selected: Bindable(size).value,
                orientation: .horizontal,
                error: true,
                tagKey: "size"
            )
            PantrixRadioButton(selected: size.value == 3, label: "Alone", tagKey: "alone") { size.value = 3 }
        }
        try await stage.activate("RadioGroup_size.RadioButton_0")
        #expect(size.value == 1)
        try await stage.activate("RadioButton_alone")
        #expect(size.value == 3)
        #expect(try stage.element("RadioButton_alone").traits.contains(.selected))
    }

    @Test func `a segment is chosen once`() async throws {
        let sort = Box("new")
        let stage = try await Stage {
            PantrixSegmentButton(
                options: [
                    .init(value: "new", label: "Newest", icon: .clock, tagKey: "new"),
                    .init(value: "old", label: "Oldest", tagKey: "old"),
                    .init(value: "top", label: "Top", tagKey: "top") { PantrixBadge(count: 3) },
                    .init(value: "off", label: "Off", enabled: false, tagKey: "off")
                ],
                selected: Bindable(sort).value,
                accessibilityLabel: "Sort by",
                tagKey: "sort"
            )
        }
        #expect(try stage.element("SegmentButton_sort.Segment_new").traits.contains(.selected))
        try await stage.activate("SegmentButton_sort.Segment_old")
        #expect(sort.value == "old")
        try await stage.activate("SegmentButton_sort.Segment_old")
        #expect(stage.analytics.events.map(\.props) == [["segment": "old"]], "the chosen one again is no choice")
        #expect(try !stage.element("SegmentButton_sort.Segment_off").isEnabled)
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test func `segments with none chosen, and with no width of their own to share`() async throws {
        let choice = Box<Int?>(nil)
        let size = Box(CGSize.zero)
        let stage = try await Stage {
            PantrixSegmentButton(
                options: [1, 2].map { .init(value: $0, label: "\($0)") },
                selected: Bindable(choice).value,
                fullWidth: false,
                tagKey: "n"
            )
            .sized { size.value = $0 }
            PantrixSegmentButton(options: [], selected: Bindable(choice).value)
        }
        #expect(size.value.width < 200)
        try await stage.activate("SegmentButton_n.Segment_1")
        #expect(choice.value == 2)
    }

    @Test func `an arrow goes to the next that can be chosen, round the ends`() {
        func target(_ key: KeyEquivalent, from index: Int, rtl: Bool = false, off: Set<Int> = []) -> Int? {
            arrowTarget(key, from: index, count: 4, isRightToLeft: rtl) { !off.contains($0) }
        }
        #expect(target(.rightArrow, from: 0) == 1)
        #expect(target(.rightArrow, from: 3) == 0)
        #expect(target(.leftArrow, from: 0) == 3)
        #expect(target(.rightArrow, from: 1, rtl: true) == 0)
        #expect(target(.downArrow, from: 1, rtl: true) == 2)
        #expect(target(.upArrow, from: 2, off: [1, 0]) == 3)
        #expect(target(.downArrow, from: 2, off: [0, 1, 3]) == 2)
        #expect(target(.return, from: 2) == nil)
        #expect(arrowTarget(.downArrow, from: 0, count: 1, isRightToLeft: false) { _ in true } == 0)
    }

    @Test func `widths are shared so that the short keep theirs`() {
        #expect(fairWidths([30, 40], room: 100, equal: false) == [30, 40])
        #expect(fairWidths([30, 40], room: 100, equal: true) == [50, 50])
        #expect(fairWidths([20, 90, 90], room: 120, equal: false) == [20, 50, 50])
        #expect(fairWidths([90, 90], room: .infinity, equal: true) == [90, 90])
        #expect(fairWidths([], room: 10, equal: true).isEmpty)
    }

    @Test func `the controls read in both themes, chosen, wrong and disabled`() async throws {
        for dark in [false, true] {
            let stage = try await Stage(dark: dark) {
                ForEach([false, true], id: \.self) { isOn in
                    PantrixCheckbox(checked: .constant(isOn), label: "A", supportingText: "Help", error: isOn)
                    PantrixSwitchButton(checked: .constant(isOn), label: "B", error: isOn)
                    PantrixRadioButton(selected: isOn, label: "C", error: isOn) {}
                    PantrixCheckbox(checked: .constant(isOn), label: "A").disabled(true)
                    PantrixSwitchButton(checked: .constant(isOn), label: "B").disabled(true)
                    PantrixRadioButton(selected: isOn, label: "C") {}.disabled(true)
                }
            }
            #expect(await stage.findings.settled().isEmpty, "\(dark ? "dark" : "light")")
        }
    }
}
