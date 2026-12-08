#if os(macOS)
    import AppKit
    import ScriptRunnerCore
    import SwiftUI

    /// The Send Feedback window. An AppKit window rather than a SwiftUI `Window` scene,
    /// because on macOS 13 a scene would open at launch in this menu-bar-only app.
    @MainActor
    enum FeedbackWindow {
        private static var window: NSWindow?

        static func show() {
            NSApp.activate(ignoringOtherApps: true)
            if let window {
                window.makeKeyAndOrderFront(nil)
                return
            }
            let window = NSWindow(contentViewController: NSHostingController(rootView: FeedbackView { close() }))
            window.title = "Send Feedback"
            window.styleMask = [.titled, .closable]
            // Kept after a manual close, so a half-written message is still there next time.
            window.isReleasedWhenClosed = false
            window.center()
            window.makeKeyAndOrderFront(nil)
            self.window = window
        }

        static func close() {
            window?.close()
            window = nil
        }
    }

    struct FeedbackView: View {
        let onDone: @MainActor () -> Void

        @State private var message = ""
        @State private var email = ""
        @State private var status = Status.editing

        enum Status: Equatable {
            case editing
            case sending
            case failed(String)
            case sent
        }

        var body: some View {
            VStack(alignment: .leading, spacing: 10) {
                if status == .sent {
                    Text("Thanks, your feedback was sent.")
                    HStack {
                        Spacer()
                        Button("Close", action: onDone).keyboardShortcut(.defaultAction)
                    }
                } else {
                    Text("What's working, what isn't, and what would you like to see?")
                    TextEditor(text: $message)
                        .font(.body)
                        .frame(minHeight: 120)
                        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.secondary.opacity(0.4)))
                        .accessibilityLabel("Message")
                    TextField("Email, if you'd like a reply (optional)", text: $email)
                    Text("Your message, email and the app version go to a Google Form.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if case .failed(let reason) = status {
                        Text("Your feedback couldn't be sent: \(reason)")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                    HStack {
                        Spacer()
                        Button("Cancel", action: onDone).keyboardShortcut(.cancelAction)
                        Button("Send") { Task { await send() } }
                            .keyboardShortcut(.defaultAction)
                            .disabled(message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || status == .sending)
                    }
                }
            }
            .padding()
            .frame(width: 420)
        }

        private func send() async {
            status = .sending
            let info = Bundle.main.infoDictionary ?? [:]
            let feedback = Feedback(
                app: info["CFBundleName"] as? String ?? "ScriptRunner",
                version: info["CFBundleShortVersionString"] as? String ?? "unknown",
                build: info["CFBundleVersion"] as? String ?? "unknown",
                message: message,
                email: email)
            var request = URLRequest(url: Feedback.formURL)
            request.httpMethod = "POST"
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            request.httpBody = Data(feedback.formBody.utf8)
            do {
                let (_, response) = try await URLSession.shared.data(for: request)
                let code = (response as? HTTPURLResponse)?.statusCode ?? 0
                // On failure the message and email stay in the form, so nothing typed is lost.
                status = (200..<300).contains(code) ? .sent : .failed("the form answered HTTP \(code)")
            } catch {
                status = .failed(error.localizedDescription)
            }
        }
    }
#endif
