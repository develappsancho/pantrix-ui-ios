import Foundation

/// A command that ended with something other than success.
public struct ShellError: Error, CustomStringConvertible {
    public let command: String
    public let status: Int32
    public let output: String

    public var description: String { "`\(command)` ended with \(status):\n\(output)" }
}

/// Runs the commands the tools are built on.
public enum Shell {
    /// What a command printed, both its streams together, with its exit status.
    public struct Result: Sendable {
        public let status: Int32
        public let output: Data

        public var text: String { String(decoding: output, as: UTF8.self) }
    }

    /// Runs a command to its end and gives what it printed, whatever its status is.
    ///
    /// - Parameters:
    ///   - command: The command and its arguments. The command is looked up on the path.
    ///   - directory: The folder the command runs in: the current one unless given.
    ///   - mergesErrors: Whether what the command prints as errors is part of the output.
    ///   - log: A file that gets the output while the command runs, for one that runs long.
    public static func result(
        _ command: [String],
        in directory: URL? = nil,
        mergesErrors: Bool = true,
        log: URL? = nil
    ) throws -> Result {
        let process = Process()
        process.executableURL = URL(filePath: "/usr/bin/env")
        process.arguments = command
        if let directory { process.currentDirectoryURL = directory }
        // A file takes the output, not a pipe: a pipe that nobody empties stops the command once it is full.
        let file = log ?? FileManager.default.temporaryDirectory.appending(path: "pantrix-\(UUID().uuidString).log")
        try FileManager.default.createDirectory(
            at: file.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        FileManager.default.createFile(atPath: file.path, contents: nil)
        let handle = try FileHandle(forWritingTo: file)
        process.standardOutput = handle
        process.standardError = mergesErrors ? handle : FileHandle.nullDevice
        process.standardInput = FileHandle.nullDevice
        try process.run()
        process.waitUntilExit()
        try handle.close()
        let output = try Data(contentsOf: file)
        if log == nil { try? FileManager.default.removeItem(at: file) }
        return Result(status: process.terminationStatus, output: output)
    }

    /// Runs a command that has to succeed and gives what it printed.
    ///
    /// - Parameters:
    ///   - command: The command and its arguments.
    ///   - directory: The folder the command runs in: the current one unless given.
    @discardableResult
    public static func run(_ command: [String], in directory: URL? = nil) throws -> String {
        let result = try result(command, in: directory)
        guard result.status == 0 else {
            throw ShellError(command: command.joined(separator: " "), status: result.status, output: result.text)
        }
        return result.text
    }
}
