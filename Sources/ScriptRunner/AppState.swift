#if os(macOS)
    import AppKit
    import ScriptRunnerCore
    import ServiceManagement
    import UserNotifications

    struct Job: Identifiable {
        let id = UUID()
        let name: String
        let process: Process
    }

    @MainActor
    final class AppState: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
        static let logsDir = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Logs/ScriptRunner")
        private static let dirKey = "scriptsDir"

        @Published private(set) var nodes: [MenuNode] = []
        @Published private(set) var loadError: String?
        @Published private(set) var jobs: [Job] = []
        @Published private(set) var scriptsDir: URL? =
            UserDefaults.standard.string(forKey: dirKey).map { URL(fileURLWithPath: $0) }

        private var stopped: Set<UUID> = []
        private var lastModified: Date?

        override init() {
            super.init()
            let center = UNUserNotificationCenter.current()
            center.delegate = self
            center.requestAuthorization(options: [.alert, .sound]) { _, _ in }
            reload()
            // Check the file's date each time the menu opens, rather than watching it: a file
            // descriptor watch misses editors that save by replacing the file. This app has no
            // other menus, so any menu starting to track is ours.
            NotificationCenter.default.addObserver(
                forName: NSMenu.didBeginTrackingNotification, object: nil, queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated { self?.reloadIfChanged() }
            }
            // Child processes outlive their parent on macOS, so stop running scripts on quit.
            NotificationCenter.default.addObserver(
                forName: NSApplication.willTerminateNotification, object: nil, queue: .main
            ) { [weak self] _ in
                MainActor.assumeIsolated { self?.stopAll() }
            }
        }

        private func stopAll() {
            for job in jobs { job.process.terminate() }
        }

        private var configURL: URL? { scriptsDir?.appendingPathComponent(Config.fileName) }

        private func modificationDate() -> Date? {
            guard let path = configURL?.path else { return nil }
            return (try? FileManager.default.attributesOfItem(atPath: path))?[.modificationDate] as? Date
        }

        private func reloadIfChanged() {
            if modificationDate() != lastModified { reload() }
        }

        func reload() {
            lastModified = modificationDate()
            guard let configURL else { return }
            do {
                guard let text = try? String(contentsOf: configURL, encoding: .utf8) else {
                    throw ConfigError("\(Config.fileName) not found in \(configURL.deletingLastPathComponent().path)")
                }
                nodes = try Config.parse(text)
                loadError = nil
            } catch {
                nodes = []
                loadError = "\(error)"
            }
        }

        func chooseFolder() {
            let panel = NSOpenPanel()
            panel.canChooseDirectories = true
            panel.canChooseFiles = false
            panel.prompt = "Choose"
            NSApp.activate(ignoringOtherApps: true)
            guard panel.runModal() == .OK, let url = panel.url else { return }
            UserDefaults.standard.set(url.path, forKey: Self.dirKey)
            scriptsDir = url
            reload()
        }

        func run(name: String, script: String, args: [String]) {
            guard let dir = scriptsDir else { return }
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/bin/zsh")
            process.arguments = Config.shellArguments(script: script, args: args, scriptsDir: dir)
            process.currentDirectoryURL = dir
            process.standardInput = FileHandle.nullDevice

            let logURL: URL
            do {
                logURL = try Self.createLog(for: name)
                let log = try FileHandle(forWritingTo: logURL)
                process.standardOutput = log
                process.standardError = log
            } catch {
                notify(title: "❌ \(name)", body: "Could not create log: \(error.localizedDescription)")
                return
            }

            let job = Job(name: name, process: process)
            // Runs off the main actor, so it passes on only Sendable values, never the Job or Process.
            let id = job.id
            process.terminationHandler = { [weak self] proc in
                let status = proc.terminationStatus
                Task { @MainActor in self?.finished(id: id, name: name, status: status, logURL: logURL) }
            }
            do {
                try process.run()
                jobs.append(job)
            } catch {
                notify(title: "❌ \(name)", body: error.localizedDescription)
            }
        }

        func stop(_ job: Job) {
            stopped.insert(job.id)
            job.process.terminate()
        }

        private func finished(id: UUID, name: String, status: Int32, logURL: URL) {
            jobs.removeAll { $0.id == id }
            let lastLine = Self.lastLine(of: logURL) ?? ""
            if stopped.remove(id) != nil {
                notify(title: "⏹ \(name)", body: "Stopped")
            } else if status == 0 {
                notify(title: "✅ \(name)", body: lastLine)
            } else {
                notify(title: "❌ \(name) (exit \(status))", body: lastLine)
            }
        }

        func setLaunchAtLogin(_ enabled: Bool) {
            do {
                if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            } catch {
                notify(title: "Launch at Login failed", body: error.localizedDescription)
            }
            objectWillChange.send()
        }

        private func notify(title: String, body: String) {
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            UNUserNotificationCenter.current().add(
                UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil))
        }

        // Menu bar apps count as frontmost, so ask for banners explicitly.
        nonisolated func userNotificationCenter(
            _ center: UNUserNotificationCenter, willPresent notification: UNNotification,
            withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
        ) {
            completionHandler([.banner, .sound])
        }

        private static func createLog(for name: String) throws -> URL {
            try FileManager.default.createDirectory(at: logsDir, withIntermediateDirectories: true)
            let stamp = ISO8601DateFormatter().string(from: Date()).replacingOccurrences(of: ":", with: "-")
            let safeName = name.components(separatedBy: CharacterSet.alphanumerics.inverted).joined(separator: "_")
            let url = logsDir.appendingPathComponent("\(stamp)-\(safeName).log")
            FileManager.default.createFile(atPath: url.path, contents: nil)
            return url
        }

        /// Last non-empty line, reading only the tail so huge logs stay cheap.
        private static func lastLine(of url: URL) -> String? {
            guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
            defer { try? handle.close() }
            let size = (try? handle.seekToEnd()) ?? 0
            try? handle.seek(toOffset: size > 4096 ? size - 4096 : 0)
            guard let data = try? handle.readToEnd() else { return nil }
            // decoding: repairs a multi-byte character cut by the 4 KB boundary.
            return String(decoding: data, as: UTF8.self).split(whereSeparator: \.isNewline).last.map(String.init)
        }
    }
#endif
