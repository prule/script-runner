#if os(macOS)
import ScriptRunnerCore
import ServiceManagement
import SwiftUI

@main
struct ScriptRunnerApp: App {
    @StateObject private var state = AppState()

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
        Button("Open Logs") { NSWorkspace.shared.open(AppState.logsDir) }
        Toggle("Launch at Login", isOn: Binding(
            get: { SMAppService.mainApp.status == .enabled },
            set: { state.setLaunchAtLogin($0) }))
        Divider()
        Button("About ScriptRunner") {
            // LSUIElement app: activate first or the panel opens behind other windows.
            NSApp.activate(ignoringOtherApps: true)
            let centered = NSMutableParagraphStyle()
            centered.alignment = .center
            let credits = NSAttributedString(
                string: "github.com/prule/script-runner",
                attributes: [
                    .link: URL(string: "https://github.com/prule/script-runner")!,
                    .paragraphStyle: centered,
                ])
            var options: [NSApplication.AboutPanelOptionKey: Any] = [.credits: credits]
            // build.sh stamps GitCommit; the panel shows it in brackets after the version.
            let info = Bundle.main.infoDictionary ?? [:]
            if let commit = info["GitCommit"] as? String {
                options[.version] = "\(info["CFBundleVersion"] as? String ?? "?"), \(commit)"
            }
            NSApp.orderFrontStandardAboutPanel(options: options)
        }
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
            case let .script(name, script, args):
                Button(name) { state.run(name: name, script: script, args: args) }
            case let .submenu(name, items):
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
