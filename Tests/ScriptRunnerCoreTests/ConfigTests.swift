import Foundation
import Testing

@testable import ScriptRunnerCore

struct ConfigTests {
    @Test func parsesNestedMenu() throws {
        let yaml = """
            items:
              - name: Deploy
                items:
                  - name: Staging
                    script: deploy.sh
                    args: [--env, staging, 8080, true]
              - separator
              - name: Clean
                script: clean.sh
            """
        #expect(
            try Config.parse(yaml) == [
                .submenu(
                    name: "Deploy",
                    items: [
                        .script(name: "Staging", script: "deploy.sh", args: ["--env", "staging", "8080", "true"])
                    ]),
                .separator,
                .script(name: "Clean", script: "clean.sh", args: []),
            ])
    }

    @Test func reportsWhereTheErrorIs() {
        let yaml = """
            items:
              - name: Deploy
                items:
                  - name: Broken
            """
        #expect(throws: ConfigError("items[0].items[0] ('Broken') needs a 'script' or 'items'")) {
            try Config.parse(yaml)
        }
    }

    @Test(arguments: [
        "foo: bar",
        "items: [unclosed",
        "items:\n  - name: X\n    script: x.sh\n    args: notalist",
    ])
    func rejectsMissingItemsAndBadYaml(yaml: String) {
        #expect(throws: ConfigError.self) { try Config.parse(yaml) }
    }

    @Test func shellArgumentsPassArgsUnquoted() {
        let dir = URL(fileURLWithPath: "/scripts")
        #expect(
            Config.shellArguments(script: "a b.sh", args: ["it's", "$HOME"], scriptsDir: dir)
                == ["-l", "-c", "exec \"$0\" \"$@\"", "/scripts/a b.sh", "it's", "$HOME"])
        #expect(Config.shellArguments(script: "/usr/bin/true", args: [], scriptsDir: dir)[3] == "/usr/bin/true")
    }

    @Test func shellArgumentsActuallyRun() throws {
        // Uses sh, which treats -l -c the same way, so this runs on Linux without zsh.
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let script = dir.appendingPathComponent("echo args.sh")
        try "#!/bin/sh\nprintf '%s|' \"$@\"\n".write(to: script, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: script.path)

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = Array(
            Config.shellArguments(script: "echo args.sh", args: ["it's", "$HOME", "a b"], scriptsDir: dir).dropFirst())
        let pipe = Pipe()
        process.standardOutput = pipe
        try process.run()
        process.waitUntilExit()
        let output = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8)
        #expect(output == "it's|$HOME|a b|")
    }

    /// Keeps the folders shipped in the repo loadable: every script they name exists and is executable.
    @Test(arguments: ["example", "recipes"])
    func shippedFolderIsValid(folder: String) throws {
        let repo = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let dir = repo.appendingPathComponent(folder)
        let text = try String(contentsOf: dir.appendingPathComponent(Config.fileName), encoding: .utf8)
        for script in scripts(in: try Config.parse(text)) where !script.hasPrefix("/") {
            let path = dir.appendingPathComponent(script).path
            #expect(FileManager.default.isExecutableFile(atPath: path), "\(folder)/\(script) is not executable")
        }
    }

    private func scripts(in nodes: [MenuNode]) -> [String] {
        nodes.flatMap { node -> [String] in
            switch node {
            case .script(_, let script, _): return [script]
            case .submenu(_, let items): return scripts(in: items)
            case .separator: return []
            }
        }
    }
}
