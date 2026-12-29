// swift-tools-version:6.0
import PackageDescription

// A warning fails the build, for this package's own targets only.
let strict: [SwiftSetting] = [.unsafeFlags(["-warnings-as-errors"])]

let package = Package(
    name: "ScriptRunner",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/jpsim/Yams.git", exact: "5.1.3")
    ],
    targets: [
        // Platform-neutral config parsing, so it can be tested on Linux too.
        .target(name: "ScriptRunnerCore", dependencies: ["Yams"], swiftSettings: strict),
        .executableTarget(name: "ScriptRunner", dependencies: ["ScriptRunnerCore"], swiftSettings: strict),
        .testTarget(name: "ScriptRunnerCoreTests", dependencies: ["ScriptRunnerCore"], swiftSettings: strict),
        .testTarget(name: "ScriptRunnerTests", dependencies: ["ScriptRunner", "ScriptRunnerCore"], swiftSettings: strict),
    ]
)
