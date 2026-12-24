import Foundation
import PantrixTools

let help = """
    Reads an app's sources for the rules an app built on Pantrix UI keeps:

      FixedSide                a side that does not turn with the language: an error
      ImageWithoutDescription  a picture that does not say what it shows: a warning
      UntaggedControl          a control with no `tagKey`: a warning

      pantrix-lint [options] <file or folder>…

          --strict               Every finding is an error, and ends the command as one that failed.
          --without <rule>       Leaves a rule out.
          --control <component>  Holds a control of the app's own, which takes a `tagKey`, to it as the library's are.
          --exclude <pattern>    Leaves out the paths a pattern matches; a star stands for any run of characters.

    A finding is let off where it stands, with its reason:

      label.textAlignment = .left  // lint:allow FixedSide: Code is written from the left in every language.
    """

/// Ends the command with what is wrong with how it was called.
func stop(_ message: String) -> Never {
    FileHandle.standardError.write(Data("\(message)\n\n\(help)\n".utf8))
    exit(2)
}

var options: [String: [String]] = [:]
var paths: [String] = []
var isStrict = false
var rest = CommandLine.arguments.dropFirst()
while let argument = rest.popFirst() {
    switch argument {
    case "--strict":
        isStrict = true
    case "--without", "--control", "--exclude":
        guard let value = rest.popFirst() else { stop("\(argument) is given nothing.") }
        options[argument, default: []].append(value)
    case "-h", "--help":
        print(help)
        exit(0)
    case _ where argument.hasPrefix("-"):
        stop("There is no \(argument).")
    default:
        paths.append(argument)
    }
}
let without = Set(options["--without"] ?? [])
if let unknown = without.subtracting(AppLint.ruleNames).min() { stop("There is no rule \(unknown).") }
if paths.isEmpty { stop("Say which files or folders to read.") }

do {
    let lint = AppLint(
        isStrict: isStrict,
        controls: options["--control"] ?? [],
        without: without,
        excluded: options["--exclude"] ?? []
    )
    let findings = try lint.findings(in: paths)
    findings.forEach { print($0) }
    exit(findings.contains { $0.weight == .error } ? 1 : 0)
} catch {
    stop("\(error.localizedDescription)")
}
