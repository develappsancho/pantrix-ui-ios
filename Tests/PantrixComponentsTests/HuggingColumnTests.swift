import PantrixFoundation
import SwiftUI
import Testing

@testable import PantrixComponents

/// What a card, a dialog or a sheet gives the views in it.
@MainActor
struct HuggingColumnTests {
    /// How tall some texts are, by what they say.
    @Observable
    final class Heights { var known: [String: CGFloat] = [:] }

    private struct Lines: View {
        let heights: Heights
        let texts: [String]

        var body: some View {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(texts, id: \.self) { text in
                    PantrixText(text, style: PantrixTypography.standard.body).onGeometryChange(
                        for: CGFloat.self,
                        of: \.size.height
                    ) {
                        heights.known[text] = $0
                    }
                }
            }
        }
    }

    /// Short lines, and lines a little too long for the card.
    private let lines = (1...6).flatMap { ["Line \($0)", "\($0) A text that is a little longer than the narrow card"] }
    /// Many lines in one text: of the two stacks this is the one that could give way the most.
    private let paragraph = String(repeating: "A paragraph over what the card shows. ", count: 7)

    @Test func `every text in a card has all of its lines`() async throws {
        let (alone, carded) = (Heights(), Heights())
        _ = try await HostedView {
            PantrixTheme { ScrollView { Lines(heights: alone, texts: lines).frame(width: 268) } }
        }
        let view = try await HostedView {
            PantrixTheme {
                ScrollView {
                    LazyVStack {
                        PantrixCard {
                            // Told a height, the stack would offer each of the two half of it, and the lines need more.
                            VStack(alignment: .leading, spacing: 0) {
                                Lines(heights: carded, texts: [paragraph])
                                Lines(heights: carded, texts: lines)
                            }
                        }
                        .frame(width: 300)
                    }
                }
            }
        }
        await view.settle()
        for text in lines { #expect(carded.known[text] == alone.known[text], "\(text)") }
        #expect(try #require(alone.known[lines[1]]) > #require(alone.known[lines[0]]) * 1.5)
    }
}
