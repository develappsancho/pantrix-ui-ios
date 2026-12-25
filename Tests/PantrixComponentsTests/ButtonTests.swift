import PantrixFoundation
import PantrixTesting
import SwiftUI
import Testing

@testable import PantrixComponents

struct ButtonTests {
    @Test func `a press is told and does what it is for`() async throws {
        let presses = Box(0)
        let stage = try await Stage {
            PantrixButton("Save", tagKey: "save") { presses.value += 1 }
            PantrixIconButton(.close, accessibilityLabel: "Close", tagKey: "close") { presses.value += 10 }
        }
        try await stage.activate("Button_save")
        try await stage.activate("IconButton_close")
        #expect(presses.value == 11)
        #expect(stage.told == ["Button.click(Button_save)", "IconButton.click(IconButton_close)"])
        #expect(try stage.element("Button_save").label == "Save")
        #expect(try stage.element("IconButton_close").label == "Close")
        #expect(try stage.element("IconButton_close").traits.contains(.button))
    }

    @Test func `its look is told as the other library tells it`() async throws {
        let stage = try await Stage {
            PantrixButton("Pay", variant: .outline, tagKey: "pay") {}
            PantrixTriStateCheckbox(state: .indeterminate, accessibilityLabel: "All", tagKey: "all") {}
        }
        try await stage.activate("Button_pay")
        try await stage.activate("Checkbox_all")
        #expect(stage.analytics.events.map(\.props) == [["variant": "Outline"], ["state": "Indeterminate"]])
    }

    @Test func `one that is loading or disabled takes no press`() async throws {
        let presses = Box(0)
        let stage = try await Stage {
            PantrixButton("Pay", loading: true, tagKey: "pay") { presses.value += 1 }
            PantrixButton("Send", tagKey: "send") { presses.value += 1 }.disabled(true)
            PantrixIconButton(.close, accessibilityLabel: "Close", tagKey: "close") { presses.value += 1 }
                .disabled(true)
        }
        for tag in ["Button_pay", "Button_send", "IconButton_close"] {
            #expect(try !stage.element(tag).isEnabled, "\(tag)")
            try? await stage.activate(tag)
        }
        #expect(presses.value == 0)
        #expect(stage.told.isEmpty)
        #expect(try stage.element("Button_pay").value.contains("Loading"))
    }

    @Test func `it is as tall as its size says, and as wide as it is told`() async throws {
        let sizes = Heard<[PantrixButtonSize: CGSize]>()
        let all = Box<[PantrixButtonSize: CGSize]>([:])
        let wide = Box(CGSize.zero)
        let stage = try await Stage {
            ForEach(PantrixButtonSize.allCases, id: \.self) { size in
                PantrixButton("Go", size: size) {}.sized { all.value[size] = $0 }
            }
            PantrixButton("Go", fullWidth: true) {}.sized { wide.value = $0 }
        }
        sizes.append(all.value)
        let heights = PantrixButtonSize.allCases.compactMap { all.value[$0]?.height }
        #expect(heights.count == PantrixButtonSize.allCases.count)
        #expect(heights == heights.sorted())
        #expect(heights.allSatisfy { $0 >= 44 }, "a finger has its room")
        #expect(wide.value.width == 402)
        _ = stage
    }

    @Test func `its slots and an app's own content are drawn`() async throws {
        let stage = try await Stage {
            PantrixButton("Next", tagKey: "next") {
            } leadingIcon: {
                PantrixIcon(.check, accessibilityLabel: "tick", tagKey: "tick")
            } trailingIcon: {
                PantrixIcon(.chevronForward)
            }
            PantrixButton(accessibilityLabel: "Open the map", variant: .outline, tagKey: "map") {
            } content: {
                PantrixText("Map")
            }
            PantrixIconButton(accessibilityLabel: "Two", tagKey: "two") {
            } content: {
                PantrixText("2")
            }
        }
        #expect(try stage.element("Button_next").label.contains("Next"))
        #expect(try stage.element("Button_map").label == "Open the map")
        #expect(try stage.element("IconButton_two").label == "Two")
    }

    @Test(arguments: PantrixButtonVariant.allCases) func `what is written on a button reads, in both themes`(
        _ variant: PantrixButtonVariant
    ) async throws {
        for dark in [false, true] {
            let stage = try await Stage(dark: dark) {
                PantrixButton("Save", variant: variant, tagKey: "save") {}
                PantrixIconButton(.close, accessibilityLabel: "Close", variant: variant, tagKey: "close") {}
            }
            #expect(await stage.findings.settled().isEmpty, "\(dark ? "dark" : "light")")
        }
    }

    @Test func `an icon button without a name is found`() async throws {
        let stage = try await Stage { PantrixIconButton(.close, accessibilityLabel: " ", tagKey: "close") {} }
        #expect(await stage.findings.settled().contains { $0.component == "IconButton" })
    }

    @Test func `a group's buttons are named in it, and each is pressed by itself`() async throws {
        let pressed = Box<[String]>([])
        let stage = try await Stage {
            PantrixButtonGroup(
                buttons: [
                    .init("Copy", icon: .copy, tagKey: "copy") { pressed.value.append("copy") },
                    .init("Cut", enabled: false) { pressed.value.append("cut") },
                    .init(icon: .moreHorizontal, accessibilityLabel: "More", tagKey: "more") {
                        pressed.value.append("more")
                    }
                ],
                tagKey: "clipboard"
            )
        }
        try await stage.activate("ButtonGroup_clipboard.Button_copy")
        try await stage.activate("ButtonGroup_clipboard.IconButton_more")
        #expect(try !stage.element("ButtonGroup_clipboard.Button_1").isEnabled)
        #expect(pressed.value == ["copy", "more"])
        #expect(try stage.element("ButtonGroup_clipboard.IconButton_more").label == "More")
        #expect(await stage.findings.settled().isEmpty)
    }

    @Test(arguments: [Axis.horizontal, .vertical], [true, false])
    func `a group stands along its axis, attached or apart`(_ axis: Axis, _ attached: Bool) async throws {
        let size = Box(CGSize.zero)
        let one = Box(CGSize.zero)
        let buttons: [PantrixGroupButton] = ["One", "Two", "Three"].map { .init($0) {} }
        let stage = try await Stage {
            PantrixButtonGroup(buttons: buttons, orientation: axis, attached: attached, equalWidth: true)
                .fixedSize()
                .sized { size.value = $0 }
            PantrixButtonGroup(buttons: [buttons[2]], orientation: axis, attached: attached)
                .fixedSize()
                .sized { one.value = $0 }
            PantrixButtonGroup(buttons: [])
        }
        if axis == .horizontal {
            #expect(size.value.width > one.value.width * 2.5)
        } else {
            #expect(size.value.height > one.value.height * 2)
        }
        _ = stage
    }
}
