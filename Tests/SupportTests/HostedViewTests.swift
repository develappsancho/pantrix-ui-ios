import SwiftUI
import Testing

/// The tests' own ground: that a view on a screen is found by its tag, read and pressed.
@MainActor
struct HostedViewTests {
    @Test func `an element is found by its tag and read`() async throws {
        let view = try await HostedView {
            Button("Save") {}
                .disabled(true)
                .accessibilityIdentifier("Button_save")
        }
        let button = try view.element(tagged: "Button_save")
        #expect(button.label == "Save")
        #expect(button.traits.contains(.button))
        #expect(!button.isEnabled)
    }

    @Test func `a press changes what is shown`() async throws {
        let view = try await HostedView { Counter() }
        #expect(try view.element(tagged: "Text_count").label == "0")
        try await view.activate("Button_add")
        #expect(try view.element(tagged: "Text_count").label == "1")
    }

    /// SwiftUI copies a stack's identifier to what stands in it: a tag is found twice unless the stack holds its own.
    @Test func `a container keeps its tag to itself`() async throws {
        let view = try await HostedView {
            VStack {
                Text(verbatim: "a")
                Text(verbatim: "b")
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("Card_order")
        }
        #expect(view.elements.filter { $0.tag == "Card_order" }.count == 1)
    }

    @Test func `a tag nothing carries is said to be missing`() async throws {
        let view = try await HostedView { Text(verbatim: "a") }
        #expect(throws: HostedView.Missing.self) { try view.element(tagged: "Button_save") }
    }
}

private struct Counter: View {
    @State private var count = 0

    var body: some View {
        VStack {
            Text(verbatim: "\(count)").accessibilityIdentifier("Text_count")
            Button("Add") { count += 1 }.accessibilityIdentifier("Button_add")
        }
    }
}
