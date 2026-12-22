import SwiftSyntax

/// The library stands on Apple's frameworks and on its own modules, and draws its own charts.
enum ForeignImport: LintRule {
    static let name = "ForeignImport"
    private static let allowed: Set = [
        "Accessibility", "CoreGraphics", "CoreText", "Foundation", "Observation", "LinkPresentation", "OSLog",
        "PhotosUI", "SwiftUI",
        "Synchronization",
        "UIKit", "UniformTypeIdentifiers", "PantrixFoundation", "PantrixComponents"
    ]
    /// Apple's test frameworks, for the module that helps an app's tests.
    private static let testing: Set = ["Testing", "XCTest"]

    static func applies(to file: LintFile) -> Bool { file.module != nil }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        file.tree.all(ImportDeclSyntax.self).compactMap { statement in
            let module = statement.path.first?.name.text ?? ""
            if allowed.contains(module) || (file.module == "PantrixTesting" && testing.contains(module)) { return nil }
            return (Syntax(statement), "the library does not stand on `\(module)`")
        }
    }
}

/// What Apple has not made public never goes into the modules an app ships.
enum PrivateAPI: LintRule {
    static let name = "PrivateAPI"
    private static let calls: Set = ["dlopen", "dlsym", "NSClassFromString", "NSSelectorFromString", "perform"]

    static func applies(to file: LintFile) -> Bool {
        file.module != nil && file.module != "PantrixTesting"
    }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        file.tree.all(FunctionCallExprSyntax.self).filter { call in
            if call.calledName == "perform" { return !call.isBare && !isHaptic(call) }
            if calls.contains(call.calledName) { return true }
            let label = call.arguments.first?.label?.text
            return ["value", "setValue"].contains(call.calledName) && ["forKey", "forKeyPath"].contains(label)
        }
        .map { (Syntax($0), "`\($0.calledName)` reaches what Apple keeps to itself, and an app is turned down for it") }
    }

    /// Whether a `perform` is the theme's own: `theme.haptics.perform(.error)`.
    private static func isHaptic(_ call: FunctionCallExprSyntax) -> Bool {
        let receiver = call.calledExpression.as(MemberAccessExprSyntax.self)?.base?.trimmedDescription
        return receiver?.split(separator: ".").last == "haptics"
    }
}

/// Text goes through Pantrix's own wrappers, which give it the theme's type and colour.
enum BareText: LintRule {
    static let name = "BareText"
    private static let wrappers = [
        "Text": "PantrixText", "TextField": "PantrixTextField", "SecureField": "PantrixSecureTextField",
        "TextEditor": "PantrixTextArea"
    ]
    /// The files that hold the wrappers themselves.
    private static let homes: Set = ["Text.swift", "TextField.swift", "SecureTextField.swift", "TextArea.swift"]

    static func applies(to file: LintFile) -> Bool {
        file.module == "PantrixComponents" && !homes.contains(file.name) && !file.isPreviews
    }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        file.tree.all(FunctionCallExprSyntax.self).filter(\.isBare).compactMap { call in
            guard let wrapper = wrappers[call.calledName] else { return nil }
            return (Syntax(call), "`\(call.calledName)` knows nothing of the theme: `\(wrapper)`")
        }
    }
}

/// The library writes no words of its own but in its language packs.
enum LiteralText: LintRule {
    static let name = "LiteralText"
    private static let calls: Set = [
        "Text", "PantrixText", "accessibilityLabel", "accessibilityHint", "accessibilityValue", "accessibilityAction"
    ]

    static func applies(to file: LintFile) -> Bool {
        file.module != nil && !file.path.hasPrefix("Sources/PantrixFoundation/Languages/") && !file.isPreviews
    }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        file.tree.all(FunctionCallExprSyntax.self).filter { calls.contains($0.calledName) }.flatMap { call in
            call.arguments.compactMap { argument in
                guard let literal = argument.expression.as(StringLiteralExprSyntax.self) else { return nil }
                // A text of values and signs alone, such as "\(first) / \(count)", has no language.
                let words = literal.segments.compactMap { $0.as(StringSegmentSyntax.self)?.content.text }.joined()
                guard words.contains(where: \.isLetter) else { return nil }
                return (Syntax(argument), "a word is read out of `PantrixStrings`, which has it in each language")
            }
        }
    }
}

/// A layout has a leading and a trailing side; left and right are the same in every language.
enum FixedSide: LintRule {
    static let name = "FixedSide"
    private static let sides: Set = ["left", "right", "leftAnchor", "rightAnchor", "topLeft", "topRight"]

    static func applies(to file: LintFile) -> Bool {
        file.module == "PantrixFoundation" || file.module == "PantrixComponents"
    }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        // `.left` alone names a side; `frame.left` may be a value of the library's own.
        file.tree.all(MemberAccessExprSyntax.self)
            .filter { $0.base == nil && sides.contains($0.declName.baseName.text) }
            .map { (Syntax($0), "`\($0.trimmedDescription)` does not turn with the language: leading or trailing") }
    }
}

/// A component's sizes are written in its style, where a theme can change them.
enum SizeOutsideStyle: LintRule {
    static let name = "SizeOutsideStyle"
    private static let calls: Set = [
        "frame", "padding", "HStack", "VStack", "LazyHStack", "LazyVStack", "Grid", "Spacer", "offset", "strokeBorder",
        "stroke"
    ]

    static func applies(to file: LintFile) -> Bool {
        file.module == "PantrixComponents" && !file.isStyle && !file.isPreviews
    }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        file.tree.all(FunctionCallExprSyntax.self).filter { calls.contains($0.calledName) }.flatMap { call in
            call.arguments.compactMap { argument in
                var value = argument.expression
                if let signed = value.as(PrefixOperatorExprSyntax.self) { value = signed.expression }
                guard value.is(IntegerLiteralExprSyntax.self) || value.is(FloatLiteralExprSyntax.self) else {
                    return nil
                }
                guard Double(value.trimmedDescription.filter { $0 != "_" }) != 0 else { return nil }
                let size = argument.expression.trimmedDescription
                return (
                    Syntax(argument), "\(size) is the style's to say, or a named constant of the component's geometry"
                )
            }
        }
    }
}

/// A component's colours come from the theme or from its own colours.
enum ColorOutsideTokens: LintRule {
    static let name = "ColorOutsideTokens"
    private static let makers: Set = ["Color", "UIColor", "CGColor"]
    private static let named: Set = [
        "red", "orange", "yellow", "green", "mint", "teal", "cyan", "blue", "indigo", "purple", "pink", "brown",
        "white",
        "gray", "black", "primary", "secondary", "accentColor"
    ]

    static func applies(to file: LintFile) -> Bool {
        file.module == "PantrixComponents" && !file.isStyle && !file.isPreviews
    }

    static func check(_ file: LintFile) -> [(node: Syntax, message: String)] {
        let made = file.tree.all(FunctionCallExprSyntax.self)
            .filter { $0.isBare && makers.contains($0.calledName) }.map(Syntax.init)
        let read = file.tree.all(MemberAccessExprSyntax.self)
            .filter { $0.base?.trimmedDescription == "Color" && named.contains($0.declName.baseName.text) }
            .map(Syntax.init)
        return (made + read).map {
            ($0, "`\($0.trimmedDescription)` follows no theme: a colour comes from the theme's roles")
        }
    }
}
