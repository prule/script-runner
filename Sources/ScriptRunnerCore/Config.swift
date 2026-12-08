import Foundation
import Yams  // Why a dependency: docs/adr/0001-yams-for-the-yaml-menu-config.md

public enum MenuNode: Equatable, Sendable {
    case script(name: String, script: String, args: [String])
    case submenu(name: String, items: [MenuNode])
    case separator
}

public struct ConfigError: Error, Equatable, CustomStringConvertible {
    public let description: String
    public init(_ description: String) { self.description = description }
}

public enum Config {
    public static let fileName = "scripts.yaml"

    /// Parses the YAML text of `scripts.yaml` into a menu tree.
    public static func parse(_ yaml: String) throws -> [MenuNode] {
        let root: Any?
        do {
            root = try Yams.load(yaml: yaml)
        } catch {
            throw ConfigError("Invalid YAML: \(error)")
        }
        guard let dict = root as? [String: Any], let items = dict["items"] else {
            throw ConfigError("Top level must be a mapping with an 'items' list")
        }
        return try parseList(items, path: "items")
    }

    private static func parseList(_ value: Any, path: String) throws -> [MenuNode] {
        guard let list = value as? [Any] else { throw ConfigError("\(path) must be a list") }
        return try list.enumerated().map { try parseNode($1, path: "\(path)[\($0)]") }
    }

    private static func parseNode(_ value: Any, path: String) throws -> MenuNode {
        if let text = value as? String, text == "separator" { return .separator }
        guard let dict = value as? [String: Any] else {
            throw ConfigError("\(path) must be 'separator' or a mapping")
        }
        guard let name = dict["name"] as? String, !name.isEmpty else {
            throw ConfigError("\(path) needs a 'name'")
        }
        if let children = dict["items"] {
            return .submenu(name: name, items: try parseList(children, path: "\(path).items"))
        }
        guard let script = dict["script"] as? String, !script.isEmpty else {
            throw ConfigError("\(path) ('\(name)') needs a 'script' or 'items'")
        }
        var args: [String] = []
        if let rawArgs = dict["args"] {
            guard let list = rawArgs as? [Any] else { throw ConfigError("\(path).args must be a list") }
            // YAML turns 8080 or true into numbers/bools; pass them on as written.
            args = list.map { "\($0)" }
        }
        return .script(name: name, script: script, args: args)
    }

    /// Arguments for /bin/zsh: a login shell gives scripts the user's Terminal PATH.
    /// The script and its args go in as positional parameters, so nothing needs shell quoting.
    public static func shellArguments(script: String, args: [String], scriptsDir: URL) -> [String] {
        let path = script.hasPrefix("/") ? script : scriptsDir.appendingPathComponent(script).path
        return ["-l", "-c", "exec \"$0\" \"$@\"", path] + args
    }
}
