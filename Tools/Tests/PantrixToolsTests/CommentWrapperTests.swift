import Testing

@testable import PantrixTools

struct CommentWrapperTests {
    private func wrapped(_ source: String) -> String { CommentWrapper.wrapped(source, width: 20) }

    @Test func `a paragraph with a long line is broken again`() {
        #expect(
            wrapped("/// one two three four five\n/// six\nlet a = 1")
                == "/// one two three\n/// four five six\nlet a = 1"
        )
    }

    @Test func `a paragraph that fits is left as it was written`() {
        #expect(wrapped("/// one\n/// two") == "/// one\n/// two")
    }

    @Test func `an item keeps its indent and does not take the next one`() {
        #expect(
            wrapped("///   - a: one two three\n///   - b: four") == "///   - a: one two\n///     three\n///   - b: four"
        )
    }

    @Test func `code is left alone, in a comment and out of one`() {
        let source = "/// ```\n/// let name = value + other\n/// ```\nlet name = value + other"
        #expect(wrapped(source) == source)
    }
}
