import Foundation
import PantrixTools

let help = """
    The commands of this repository:

      ./pantrix check [--read-only] [--device <name or identifier>]
          Everything a change has to pass: format, lint, public content, the builds, the tests, the public API and
          parity.
          --read-only builds nothing.
      ./pantrix test [<suite>] [--device <name or identifier>]
          The library's tests, or one suite of them, in the test host.
      ./pantrix uitest [<class>] [--device <name or identifier>]
          The library pressed from outside, on a stage of its own: fingers, a pointer, keys, and VoiceOver as it is
          heard. The pointer needs an iPad: --device "iPad mini (A20 Pro)".
      ./pantrix maestro [<flow or folder>] [--device <name or identifier>]
          The demo pressed by its flows for Maestro, as a person goes through it: `foundations`, or
          `shell/settings.yaml`. Needs Maestro.
      ./pantrix speed [--device <name or identifier>]
          What the largest screens cost the main thread as they open and move, built as an app ships.
      ./pantrix screenshots [--record] [--device <name or identifier>]
          Draws every component and compares it with the picture kept in Screenshots/; --record keeps the ones that
          have changed. What sets them apart goes to build/screenshots.
      ./pantrix format
          Writes every Swift file the way swift-format does.
      ./pantrix lint
          The library's own rules, and over the demo the ones an app keeps. An app runs those over its own sources
          with `pantrix-lint`, a command of the package in Tools/.
      ./pantrix docs
          Reads the guides, the files at the root and the skill for coding assistants: their two languages against one
          another, their links, and the library's names and calls in them.
      ./pantrix ai
          Writes the library for coding assistants into ai/generated: an index, a page for each component, the API, the
          guides, the library as data and the skill.
      ./pantrix api [--update]
          Compares the public API with the dumps in API/; --update writes them anew, for a change that is meant, and
          names the calls that would no longer compile.
      ./pantrix measure [--device <name or identifier>]
          How many of each module's lines the tests run through, and what each module adds to an app.
      ./pantrix release prepare <version> [--with-additions]
          Writes the version into the changelogs, the readmes, the skill and the demo, and says what is left to do. It
          commits, tags and pushes nothing. A version that breaks a call within its major one is refused, and a patch
          that adds something unless --with-additions says that it may.
      ./pantrix release try <version> [--revision <commit>] [--stay] [--device <name or identifier>]
          Makes an app with nothing of its own that takes the package from GitHub, by the version's tag or by a commit,
          and opens it on a simulator. --stay leaves it open.
      ./pantrix release documents <version>
          Writes the tagged version's documents for coding assistants into one file, which is published with it.
      ./pantrix release notes <version>
          Writes the release's notes out of the changelog, and gives the command that publishes them.
      ./pantrix parity
          Compares the public API with the Compose Multiplatform library's; what is to write goes to build/parity.txt.
      ./pantrix parity follow [<commit>]
          Moves the pin to a commit and reads the library there, or reads the pinned one again. Needs a checkout of it
          in ../pantrix-ui-cmp, or in the folder $PANTRIX_CMP_DIR names.
    """

/// Takes an option and its value out of the arguments.
func take(_ option: String, from arguments: inout [String]) -> String? {
    guard let index = arguments.firstIndex(of: option), index + 1 < arguments.count else { return nil }
    let value = arguments[index + 1]
    arguments.removeSubrange(index...(index + 1))
    return value
}

/// Takes a switch out of the arguments and gives whether it was there.
func has(_ option: String, in arguments: inout [String]) -> Bool {
    guard let index = arguments.firstIndex(of: option) else { return false }
    arguments.remove(at: index)
    return true
}

var arguments = Array(CommandLine.arguments.dropFirst())
guard let repository = Repository.around(URL(filePath: FileManager.default.currentDirectoryPath)) else {
    print("Run this inside the repository.")
    exit(2)
}
setvbuf(stdout, nil, _IOLBF, 0)
let check = Check(repository: repository) { print($0) }
let xcode = Xcode(repository: repository)
let device = take("--device", from: &arguments) ?? Xcode.device

/// Builds the library and gives its public symbols, or ends the command where it does not build.
@MainActor
func builtSymbols() throws -> [String: [SwiftSymbol]] {
    let outcome = try xcode.buildLibrary()
    if !outcome.succeeded {
        check.report("Library", outcome)
        exit(1)
    }
    return try check.symbols(of: xcode)
}

do {
    var passed = true
    switch arguments.isEmpty ? "help" : arguments.removeFirst() {
    case "check":
        passed = try await check.run(on: device, builds: !has("--read-only", in: &arguments))
    case "test":
        passed = check.report("Tests", try xcode.test(on: device, only: arguments.first))
    case "uitest":
        passed = check.report("UI tests", try xcode.uiTest(on: device, only: arguments.first))
    case "maestro":
        passed = check.report("Maestro", try xcode.maestro(on: device, only: arguments.first))
    case "speed":
        let (outcome, lines) = try xcode.speed(on: device)
        passed = check.report("Speed", outcome)
        lines.forEach { print("  \($0)") }
    case "screenshots":
        let records = has("--record", in: &arguments)
        passed = check.report("Screenshots", try xcode.screenshots(on: device, records: records))
    case "format":
        try check.reformat()
        passed = check.report("Format", try check.format())
    case "lint":
        passed = check.report("Lint", try Lint.findings(in: repository) + check.demoFindings())
    case "docs":
        passed = check.report("Documents", try DocumentCheck.findings(in: repository))
    case "ai":
        let command = ["swift", "run", "pantrix-documents", "write", "ai/generated"]
        passed = check.report("Documents for assistants, in ai/generated", try check.assistantDocuments(command))
    case "api":
        let symbols = try builtSymbols()
        if has("--update", in: &arguments) {
            let broken = try PublicAPI(repository: repository).update(with: symbols)
            if !broken.isEmpty { print("Calls that no longer compile:\n" + broken.map { "  \($0)\n" }.joined()) }
        }
        passed = check.report("Public API", try PublicAPI(repository: repository).findings(for: symbols))
    case "measure":
        passed = try await check.measure(on: device)
    case "release" where arguments.count >= 2:
        let revision = take("--revision", from: &arguments)
        let stays = has("--stay", in: &arguments)
        let mayAdd = has("--with-additions", in: &arguments)
        let release = try Release(arguments[1], of: repository)
        switch arguments[0] {
        case "prepare":
            try release.prepare(mayAdd: mayAdd).enumerated().forEach { print("\($0.offset + 1). \($0.element)") }
        case "try":
            let taken = revision.map(EmptyApp.Requirement.revision) ?? .version(arguments[1])
            let (findings, said) = try EmptyApp(repository: repository).run(taken, on: device, stays: stays)
            passed = check.report("An app that takes it from GitHub", findings)
            if !said.isEmpty { print("  \(said)") }
        case "documents":
            let documents = try release.assistantDocuments()
            print("Written to \(documents). It goes up with the release; to one that is up already:")
            print("  gh release upload \(arguments[1]) \(documents)")
        case "notes":
            let notes = try release.notes()
            print("Written to \(notes). To publish it:")
            let title = "Pantrix UI iOS \(arguments[1])"
            print("  gh release create \(arguments[1]) --verify-tag --title \"\(title)\" --notes-file \(notes) \\")
            print("    build/release/\(release.documentsName)")
        default: throw Release.Problem(description: "it is release prepare, try, documents or notes")
        }
    case "parity" where arguments.first == "follow":
        try ParityStore(repository: repository).follow(arguments.dropFirst().first, in: repository.compose).forEach {
            print($0)
        }
    case "parity":
        let outcome = try check.parity(with: builtSymbols())
        passed = check.report("Parity", outcome.findings)
        print(outcome.report.split(separator: "\n").filter { !$0.hasPrefix("  ") }.joined(separator: "\n"))
    default:
        print(help)
    }
    exit(passed ? 0 : 1)
} catch {
    print("✘ \(error)")
    exit(1)
}
