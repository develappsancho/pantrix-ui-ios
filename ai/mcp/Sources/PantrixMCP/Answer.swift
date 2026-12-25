import MCP

/// What a tool answers: its text, in Markdown for an assistant to read, and the same as data where a program may read
/// it.
struct Answer: Sendable {
    let text: String
    let data: Value?
    /// Whether the call asked for something there is not: an assistant reads why, and asks again.
    let isMistake: Bool

    init(_ text: String) {
        self.text = text
        data = nil
        isMistake = false
    }

    init(_ text: String, data: some Encodable) throws {
        self.text = text
        self.data = try Value(encoding: data)
        isMistake = false
    }

    private init(mistake text: String) {
        self.text = text
        data = nil
        isMistake = true
    }

    static func mistake(_ text: String) -> Answer { Answer(mistake: text) }

    var result: CallTool.Result {
        isMistake ? .error(text) : CallTool.Result(content: [.text(text)], structuredContent: data)
    }
}
