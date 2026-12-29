#if os(macOS)
    import ScriptRunnerCore
    import ServiceManagement
    import SwiftUI

    @main
    struct ScriptRunnerApp: App {
        @StateObject private var state = AppState(notify: Notifier().post)

        var body: some Scene {
            MenuBarExtra {
                MenuContent(state: state)
            } label: {
                Image(systemName: state.jobs.isEmpty ? "terminal" : "hourglass")
            }
        }
    }

    struct MenuContent: View {
        @ObservedObject var state: AppState

        var body: some View {
            if state.scriptsDir == nil {
                Text("No scripts folder chosen")
            } else if let error = state.loadError {
                Text("⚠️ \(error)")
            } else {
                NodeList(nodes: state.nodes, state: state)
            }
            Divider()
            if !state.jobs.isEmpty {
                ForEach(state.jobs) { job in
                    Button("Stop \(job.name)") { state.stop(job) }
                }
                Divider()
            }
            Button("Reload") { state.reload() }
            Button("Choose Scripts Folder…") { state.chooseFolder() }
            Button("Open Logs") { NSWorkspace.shared.open(state.logsDir) }
            Toggle(
                "Launch at Login",
                isOn: Binding(
                    get: { SMAppService.mainApp.status == .enabled },
                    set: { state.setLaunchAtLogin($0) }))
            Divider()
            Button("About ScriptRunner") {
                // LSUIElement app: activate first or the panel opens behind other windows.
                NSApp.activate(ignoringOtherApps: true)
                let centered = NSMutableParagraphStyle()
                centered.alignment = .center
                // A constant, valid URL.
                // swift-format-ignore: NeverForceUnwrap
                let repoURL = URL(string: "https://github.com/prule/script-runner")!
                let credits = NSAttributedString(
                    string: "github.com/prule/script-runner",
                    attributes: [
                        .link: repoURL,
                        .paragraphStyle: centered,
                    ])
                NSApp.orderFrontStandardAboutPanel(options: [.credits: credits])
            }
            Button("Send Feedback…") { FeedbackWindow.show() }
            Button("Quit") { NSApp.terminate(nil) }.keyboardShortcut("q")
        }
    }

    struct NodeList: View {
        let nodes: [MenuNode]
        let state: AppState

        var body: some View {
            ForEach(Array(nodes.enumerated()), id: \.offset) { _, node in
                switch node {
                case .separator:
                    Divider()
                case .script(let name, let script, let args):
                    Button(name) { state.run(name: name, script: script, args: args) }
                case .submenu(let name, let items):
                    // AnyView breaks the recursive opaque type.
                    Menu(name) { AnyView(NodeList(nodes: items, state: state)) }
                }
            }
        }
    }
#else
    @main
    enum Unsupported {
        static func main() { print("ScriptRunner only runs on macOS.") }
    }
#endif
