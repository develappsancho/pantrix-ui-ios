import Foundation

/// The sample's `Transport`, with no product behind it: it writes each batch as the JSON a product's servers would
/// receive, and hands that to the sample's network.
nonisolated struct LogTransport: Transport {
    let network: SampleNetwork

    @concurrent func send(_ batch: [ProductEvent]) async throws {
        try await network.receive(Payload(events: batch).json())
    }
}

/// The network the sample plays: what the panel's switch turns off, and what got through it.
@Observable
final class SampleNetwork {
    /// Whether the network is there.
    var isOnline = true
    /// The JSON of the last batch that got through, or nil before the first.
    private(set) var lastPayload: String?

    /// Takes a batch, or fails as a request does without a network.
    func receive(_ json: String) throws {
        guard isOnline else { throw URLError(.notConnectedToInternet) }
        lastPayload = json
    }
}

/// A batch as one JSON object a product's servers take: the events in the order they happened.
nonisolated struct Payload: Encodable {
    let events: [ProductEvent]

    func json() throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        // The encoder's own ISO 8601 has whole seconds, and two presses often fall in one.
        encoder.dateEncodingStrategy = .custom { date, encoder in
            var value = encoder.singleValueContainer()
            try value.encode(date.formatted(Date.ISO8601FormatStyle(includingFractionalSeconds: true)))
        }
        return String(decoding: try encoder.encode(self), as: UTF8.self)
    }
}
