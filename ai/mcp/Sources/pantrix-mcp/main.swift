import Foundation
import MCP
import PantrixDocuments
import PantrixMCP

let help = """
    Answers a coding assistant's questions about Pantrix UI iOS, over the Model Context Protocol on standard input and
    output. An assistant starts it; its documents are read out of the library's sources.

      pantrix-mcp [--library <folder>]
          --library is the checkout of the library the app takes. Without it, it is the one this was built in.
    """

func fail(_ words: String) -> Never {
    FileHandle.standardError.write(Data("pantrix-mcp: \(words)\n".utf8))
    exit(1)
}

var folder = LibraryFolder.around
switch Array(CommandLine.arguments.dropFirst()) {
case []: break
case let given where given.count == 2 && given[0] == "--library": folder = LibraryFolder(root: URL(filePath: given[1]))
case ["--help"], ["help"]:
    print(help)
    exit(0)
default: fail("it takes --library <folder> and nothing else")
}

do {
    let server = try await PantrixServer.make(from: folder)
    try await server.start(transport: StdioTransport())
    try await server.waitUntilFinished()
} catch {
    fail("\(error)")
}
