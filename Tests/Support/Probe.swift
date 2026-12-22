import SwiftUI

/// Reads the environment where it stands, for a test to look at.
struct Probe: View {
    @Environment(\.self) private var environment
    private let read: (EnvironmentValues) -> Void

    init(_ read: @escaping (EnvironmentValues) -> Void) { self.read = read }

    var body: some View {
        let _ = read(environment)
        Color.clear
    }
}

/// What a test holds of a view: something it changes, and what the view told it.
@Observable
final class Box<Value> {
    var value: Value
    init(_ value: Value) { self.value = value }
}

/// What a view told a test, in the order it did. A view may write to it while it is drawn: nothing is drawn again for
/// it.
final class Heard<Value> {
    private(set) var all: [Value] = []
    var last: Value? { all.last }

    func append(_ value: Value) { all.append(value) }
}
