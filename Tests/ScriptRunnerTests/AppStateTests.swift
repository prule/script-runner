#if os(macOS)
    import AppKit
    import ScriptRunnerCore
    import Testing

    @testable import ScriptRunner

    /// Runs real scripts, with its own folder, settings and event centre for each test.
    @MainActor
    @Suite(.timeLimit(.minutes(1)))
    final class AppStateTests {
        private struct Banner: Equatable {
            let title: String
            let body: String
        }

        private let root = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        private let suite = "AppStateTests-\(UUID().uuidString)"
        private let events = NotificationCenter()
        private let banners = AsyncStream.makeStream(of: Banner.self)
        private let defaults: UserDefaults
        private var folder: URL { root.appendingPathComponent("scripts") }
        private var logs: URL { root.appendingPathComponent("logs") }

        init() throws {
            defaults = try #require(UserDefaults(suiteName: suite))
            try FileManager.default.createDirectory(
                at: root.appendingPathComponent("scripts"), withIntermediateDirectories: true)
        }

        deinit {
            UserDefaults.standard.removePersistentDomain(forName: suite)
            try? FileManager.default.removeItem(at: root)
        }

        private func makeState(logsDir: URL? = nil) -> AppState {
            let banners = banners.continuation
            return AppState(defaults: defaults, logsDir: logsDir ?? logs, events: events) { title, body in
                banners.yield(Banner(title: title, body: body))
            }
        }

        private func nextBanner() async -> Banner? {
            await banners.stream.first { @Sendable _ in true }
        }

        private func writeMenu(_ name: String, modified: Date = Date(timeIntervalSince1970: 1000)) throws {
            let file = folder.appendingPathComponent(Config.fileName)
            try "items:\n  - name: \(name)\n    script: x.sh\n".write(to: file, atomically: true, encoding: .utf8)
            try FileManager.default.setAttributes([.modificationDate: modified], ofItemAtPath: file.path)
        }

        private func writeScript(_ name: String, _ body: String) throws {
            let file = folder.appendingPathComponent(name)
            try "#!/bin/sh\n\(body)\n".write(to: file, atomically: true, encoding: .utf8)
            try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: file.path)
        }

        private func menu(_ name: String) -> [MenuNode] { [.script(name: name, script: "x.sh", args: [])] }

        // MARK: Loading the menu

        @Test func startsEmptyWhenNoFolderWasChosen() {
            let state = makeState()
            #expect(state.scriptsDir == nil)
            #expect(state.nodes.isEmpty)
            #expect(state.loadError == nil)
        }

        @Test func remembersTheChosenFolderForTheNextLaunch() throws {
            try writeMenu("Hello")
            makeState().use(folder: folder)
            let relaunched = makeState()
            #expect(relaunched.scriptsDir?.path == folder.path)
            #expect(relaunched.nodes == menu("Hello"))
        }

        @Test func saysWhichFolderHasNoMenuFile() {
            let state = makeState()
            state.use(folder: folder)
            #expect(state.loadError == "scripts.yaml not found in \(folder.path)")
        }

        @Test func replacesTheMenuWithTheErrorWhenTheFileBreaks() throws {
            try writeMenu("Hello")
            let state = makeState()
            state.use(folder: folder)
            try "foo: bar".write(
                to: folder.appendingPathComponent(Config.fileName), atomically: true, encoding: .utf8)
            state.reload()
            #expect(state.nodes.isEmpty)
            #expect(state.loadError == "Top level must be a mapping with an 'items' list")
        }

        @Test func reloadsAChangedFileWhenTheMenuOpens() throws {
            try writeMenu("Old")
            let state = makeState()
            state.use(folder: folder)
            try writeMenu("New", modified: Date(timeIntervalSince1970: 2000))
            events.post(name: NSMenu.didBeginTrackingNotification, object: nil)
            #expect(state.nodes == menu("New"))
        }

        @Test func keepsTheMenuWhenTheFileDateIsUnchanged() throws {
            try writeMenu("Old")
            let state = makeState()
            state.use(folder: folder)
            try writeMenu("New")
            events.post(name: NSMenu.didBeginTrackingNotification, object: nil)
            #expect(state.nodes == menu("Old"))
        }

        // MARK: Running scripts

        @Test func reportsTheLastLineOfASuccessfulScriptAndLogsAllOfIt() async throws {
            try writeScript("ok.sh", "echo first; echo \"$1\"; echo")
            let state = makeState()
            state.use(folder: folder)
            state.run(name: "Say hi", script: "ok.sh", args: ["a b"])
            #expect(state.jobs.map(\.name) == ["Say hi"])
            #expect(await nextBanner() == Banner(title: "✅ Say hi", body: "a b"))
            #expect(state.jobs.isEmpty)
            let log = try #require(try FileManager.default.contentsOfDirectory(at: logs, includingPropertiesForKeys: nil).first)
            #expect(log.lastPathComponent.hasSuffix("-Say_hi.log"))
            #expect(try String(contentsOf: log, encoding: .utf8).hasSuffix("first\na b\n\n"))
        }

        @Test func reportsTheExitCodeAndErrorOutputOfAFailedScript() async throws {
            try writeScript("fail.sh", "echo oops >&2; exit 3")
            let state = makeState()
            state.use(folder: folder)
            state.run(name: "Fail", script: "fail.sh", args: [])
            #expect(await nextBanner() == Banner(title: "❌ Fail (exit 3)", body: "oops"))
        }

        @Test func findsTheLastLineOfALongLog() async throws {
            try writeScript("long.sh", "printf '%09000d\\n' 1; echo done")
            let state = makeState()
            state.use(folder: folder)
            state.run(name: "Long", script: "long.sh", args: [])
            #expect(await nextBanner() == Banner(title: "✅ Long", body: "done"))
        }

        @Test func reportsAStoppedScriptAsStoppedNotFailed() async throws {
            try writeScript("wait.sh", "exec sleep 60")
            let state = makeState()
            state.use(folder: folder)
            state.run(name: "Wait", script: "wait.sh", args: [])
            state.stop(try #require(state.jobs.first))
            #expect(await nextBanner() == Banner(title: "⏹ Wait", body: "Stopped"))
            #expect(state.jobs.isEmpty)
        }

        @Test func stopsRunningScriptsWhenTheAppQuits() async throws {
            try writeScript("wait.sh", "exec sleep 60")
            let state = makeState()
            state.use(folder: folder)
            state.run(name: "Wait", script: "wait.sh", args: [])
            let process = try #require(state.jobs.first).process
            events.post(name: NSApplication.willTerminateNotification, object: nil)
            _ = await nextBanner()
            #expect(process.terminationReason == .uncaughtSignal)
        }

        @Test func reportsALogThatCannotBeCreated() async throws {
            let file = root.appendingPathComponent("file")
            try "".write(to: file, atomically: true, encoding: .utf8)
            let state = makeState(logsDir: file.appendingPathComponent("logs"))
            state.use(folder: folder)
            state.run(name: "Any", script: "x.sh", args: [])
            let banner = try #require(await nextBanner())
            #expect(banner.title == "❌ Any")
            #expect(banner.body.hasPrefix("Could not create log: "))
            #expect(state.jobs.isEmpty)
        }

        @Test func reportsAScriptThatCannotStart() async throws {
            let state = makeState()
            state.use(folder: root.appendingPathComponent("deleted"))
            state.run(name: "Gone", script: "x.sh", args: [])
            #expect(await nextBanner()?.title == "❌ Gone")
            #expect(state.jobs.isEmpty)
        }
    }
#endif
