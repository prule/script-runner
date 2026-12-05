// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "ScriptRunner",
    platforms: [.macOS(.v13)],
    dependencies: [
        .package(url: "https://github.com/jpsim/Yams.git", exact: "5.1.3")
    ],
    targets: [
        // Platform-neutral config parsing, so it can be tested on Linux too.
        .target(name: "ScriptRunnerCore", dependencies: ["Yams"]),
        .executableTarget(name: "ScriptRunner", dependencies: ["ScriptRunnerCore"]),
        .testTarget(name: "ScriptRunnerCoreTests", dependencies: ["ScriptRunnerCore"]),
    ]
)
