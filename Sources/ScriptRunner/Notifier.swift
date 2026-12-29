#if os(macOS)
    import UserNotifications

    /// Posts banners. Needs the app bundle: `UNUserNotificationCenter` crashes in a bare test process.
    @MainActor
    final class Notifier: NSObject, UNUserNotificationCenterDelegate {
        override init() {
            super.init()
            let center = UNUserNotificationCenter.current()
            center.delegate = self
            center.requestAuthorization(options: [.alert, .sound]) { _, _ in }
        }

        func post(title: String, body: String) {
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
    }
#endif
