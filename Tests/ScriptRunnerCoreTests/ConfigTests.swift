import Foundation
import XCTest
@testable import ScriptRunnerCore

final class ConfigTests: XCTestCase {
    func testParsesNestedMenu() throws {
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
        XCTAssertEqual(try Config.parse(yaml), [
            .submenu(name: "Deploy", items: [
                .script(name: "Staging", script: "deploy.sh", args: ["--env", "staging", "8080", "true"])
            ]),
            .separator,
            .script(name: "Clean", script: "clean.sh", args: []),
        ])
    }

    func testReportsWhereTheErrorIs() {
        let yaml = """
        items:
          - name: Deploy
            items:
              - name: Broken
        """
        XCTAssertThrowsError(try Config.parse(yaml)) { error in
            XCTAssertEqual("\(error)", "items[0].items[0] ('Broken') needs a 'script' or 'items'")
        }
    }

    func testRejectsMissingItemsAndBadYaml() {
        XCTAssertThrowsError(try Config.parse("foo: bar"))
        XCTAssertThrowsError(try Config.parse("items: [unclosed"))
        XCTAssertThrowsError(try Config.parse("items:\n  - name: X\n    script: x.sh\n    args: notalist"))
    }

    func testShellArgumentsPassArgsUnquoted() {
        let dir = URL(fileURLWithPath: "/scripts")
        XCTAssertEqual(
            Config.shellArguments(script: "a b.sh", args: ["it's", "$HOME"], scriptsDir: dir),
            ["-l", "-c", "exec \"$0\" \"$@\"", "/scripts/a b.sh", "it's", "$HOME"])
        XCTAssertEqual(
            Config.shellArguments(script: "/usr/bin/true", args: [], scriptsDir: dir)[3], "/usr/bin/true")
    }

    func testShellArgumentsActuallyRun() throws {
        // Uses sh, which treats -l -c the same way, so this runs on Linux CI without zsh.
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        let script = dir.appendingPathComponent("echo args.sh")
        try "#!/bin/sh\nprintf '%s|' \"$@\"\n".write(to: script, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: script.path)

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = Array(Config.shellArguments(
            script: "echo args.sh", args: ["it's", "$HOME", "a b"], scriptsDir: dir).dropFirst())
        let pipe = Pipe()
        process.standardOutput = pipe
        try process.run()
        process.waitUntilExit()
        let output = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8)
        XCTAssertEqual(output, "it's|$HOME|a b|")
    }

    /// Keeps the folders shipped in the repo loadable: every script they name exists and is executable.
    func testShippedFoldersAreValid() throws {
        let repo = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        for folder in ["example", "recipes"] {
            let dir = repo.appendingPathComponent(folder)
            let text = try String(contentsOf: dir.appendingPathComponent(Config.fileName), encoding: .utf8)
            for script in scripts(in: try Config.parse(text)) where !script.hasPrefix("/") {
                let path = dir.appendingPathComponent(script).path
                XCTAssertTrue(FileManager.default.isExecutableFile(atPath: path), "\(folder)/\(script) is not executable")
            }
        }
    }

    private func scripts(in nodes: [MenuNode]) -> [String] {
        nodes.flatMap { node -> [String] in
            switch node {
            case let .script(_, script, _): return [script]
            case let .submenu(_, items): return scripts(in: items)
            case .separator: return []
            }
        }
    }
}
