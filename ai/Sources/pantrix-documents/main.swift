import Foundation
import PantrixDocuments

let help = """
    Writes Pantrix UI iOS for coding assistants, out of the sources this package stands beside.

      pantrix-documents write <folder> [--address <address>]
          Every document: an index (llms.txt), a page for each component, the API, the guides, the library as data and
          the skill. --address is where they are to be served from, and makes the index's links whole.
      pantrix-documents skill <folder>
          The skill alone, into <folder>/pantrix-ui-ios: a project's .claude/skills, or the folder another assistant
          reads its skills from.
    """

var arguments = Array(CommandLine.arguments.dropFirst())
var address = ""
if let option = arguments.firstIndex(of: "--address"), option + 1 < arguments.count {
    address = arguments[option + 1]
    arguments.removeSubrange(option...(option + 1))
}

do {
    switch (arguments.first, arguments.dropFirst().first) {
    case ("write", let folder?):
        let documents = try await Documents(servedFrom: address)
        try Documents.write(documents.files, to: URL(filePath: folder))
        print("✔ \(documents.files.count) documents in \(folder)")
    case ("skill", let folder?):
        try Documents.write(try await Documents.skill(), to: URL(filePath: folder))
        print("✔ The skill in \(folder)/pantrix-ui-ios")
    default:
        print(help)
        exit(arguments.isEmpty || arguments == ["help"] || arguments == ["--help"] ? 0 : 2)
    }
} catch {
    print("✘ \(error)")
    exit(1)
}
