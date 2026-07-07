// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import Foundation
import UserNotifications

/// Thin wrapper over `UNUserNotificationCenter`: category registration,
/// lazy authorization, and id-addressed scheduling.
@MainActor
@Observable
final class NotificationService {
    enum Category {
        static let taskReminder = "TASK_REMINDER"
    }

    enum Action {
        static let completeStep = "COMPLETE_STEP"
        static let snooze1h = "SNOOZE_1H"
    }

    static let snoozeInterval: TimeInterval = 3600

    private let center = UNUserNotificationCenter.current()
    private var authorizationRequested = false

    func registerCategories() {
        let completeStep = UNNotificationAction(
            identifier: Action.completeStep,
            title: "Mark step done"
        )
        let snooze = UNNotificationAction(
            identifier: Action.snooze1h,
            title: "Snooze 1 hour"
        )
        let category = UNNotificationCategory(
            identifier: Category.taskReminder,
            actions: [completeStep, snooze],
            intentIdentifiers: [],
            options: []
        )
        center.setNotificationCategories([category])
    }

    /// Requests authorization the first time something is actually scheduled,
    /// not at launch.
    private func ensureAuthorization() async {
        guard !authorizationRequested else { return }
        authorizationRequested = true
        _ = try? await center.requestAuthorization(options: [.alert, .sound, .badge])
    }

    func schedule(id: String, title: String, body: String, at date: Date) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.categoryIdentifier = Category.taskReminder

        let interval = max(1, date.timeIntervalSinceNow)
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: interval, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)

        let center = self.center
        Task {
            await ensureAuthorization()
            try? await center.add(request)
        }
    }

    func cancel(ids: [String]) {
        center.removePendingNotificationRequests(withIdentifiers: ids)
        center.removeDeliveredNotifications(withIdentifiers: ids)
    }
}
