/// Something the Kotlin library has and the Swift one is to have, by the name it is to have there.
struct ParityExpectation: Hashable {
    enum Kind: Hashable {
        /// A type of this path.
        case type
        /// A way to make the type of this path, with these labels among its own.
        case initializer([ParityMapping.Label])
        /// A function, a property or an enum's case of this path.
        case member
    }

    /// The Kotlin declaration's path, which findings and the lists of `Parity/` name it by.
    let id: String
    let package: String
    let kind: Kind
    let path: String

    /// What a Kotlin declaration asks of the Swift library. Empty for one the mapping leaves out.
    static func all(of declaration: KotlinDeclaration, mapping: ParityMapping) -> [ParityExpectation] {
        let id = declaration.path
        let said = mapping.name(for: id)
        if case .some(.none) = said { return [] }
        func expect(_ kind: Kind, _ path: String, id: String = id) -> ParityExpectation {
            ParityExpectation(id: id, package: declaration.package, kind: kind, path: path)
        }
        let labels = declaration.parameters.map { mapping.labels(of: $0, in: id) }
        func initializer(of path: String, _ labels: [ParityMapping.Label]) -> ParityExpectation {
            expect(.initializer(labels), path, id: "\(id)(\(labels.map(\.name).joined(separator: ", ")))")
        }
        switch declaration.kind {
        case .type, .enumeration, .interface, .object, .alias:
            // A companion's members are the type's own in Swift.
            if declaration.name.hasSuffix("Companion") { return [] }
            let path = said.flatMap { $0 } ?? mapping.type(declaration.name)
            var all = [expect(.type, path)]
            if let labels { all.append(initializer(of: path, labels)) }
            all += (declaration.entries ?? []).map {
                expect(.member, "\(path).\(mapping.member($0))", id: "\(id).\($0)")
            }
            return all
        case .function, .property:
            if let path = said.flatMap({ $0 }) {
                // `PantrixDate(epochDays:)`: an initializer takes the function's place.
                guard let bracket = path.firstIndex(of: "(") else { return [expect(.member, path)] }
                let labels = path[bracket...].dropFirst().dropLast().split(separator: ":")
                    .map { ParityMapping.Label(name: String($0), isClosure: false) }
                return [expect(.initializer(labels), String(path[..<bracket]))]
            }
            let parts = declaration.name.split(separator: ".").map(String.init)
            let name = parts.last ?? declaration.name
            let owner = parts.count > 1 ? parts.dropLast().joined(separator: ".") : nil
            if let receiver = declaration.receiver {
                let bare = String(receiver.prefix { $0 != "<" && $0 != "?" })
                return [expect(.member, "\(mapping.type(bare)).\(mapping.member(name))")]
            }
            if let owner { return [expect(.member, "\(mapping.type(owner)).\(mapping.member(name))")] }
            // A component is a function in Kotlin and a view in Swift.
            if declaration.kind == .function, declaration.isComposable == true, name.first?.isUppercase == true {
                let path = mapping.type(name)
                return [expect(.type, path), initializer(of: path, labels ?? [])]
            }
            if declaration.kind == .property, name.hasPrefix("Local") {
                return [expect(.member, "EnvironmentValues.\(mapping.member(String(name.dropFirst(5))))")]
            }
            // A function with a type's name makes the type.
            if declaration.kind == .function, name.first?.isUppercase == true {
                return [initializer(of: mapping.type(name), labels ?? [])]
            }
            return [expect(.member, mapping.member(name))]
        }
    }
}
