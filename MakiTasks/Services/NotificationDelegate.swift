// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import Foundation
import SwiftData
import UserNotifications

/// Handles notification actions and taps. Notification identifiers have the
/// form `task-<uuid>-reminder` / `task-<uuid>-deadline`.
final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate {
    private let container: ModelContainer
    private let scheduler: ReminderScheduler
    private let notifications: NotificationService
    private let router: AppRouter

    init(
        container: ModelContainer,
        scheduler: ReminderScheduler,
        notifications: NotificationService,
        router: AppRouter
    ) {
        self.container = container
        self.scheduler = scheduler
        self.notifications = notifications
        self.router = router
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .sound]
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let identifier = response.notification.request.identifier
        await MainActor.run {
            guard let taskID = Self.taskID(fromNotificationID: identifier) else { return }
            handle(actionID: response.actionIdentifier, taskID: taskID, notificationID: identifier)
        }
    }

    static func taskID(fromNotificationID id: String) -> UUID? {
        guard id.hasPrefix("task-") else { return nil }
        let trimmed = id.dropFirst("task-".count)
        guard let suffixStart = trimmed.lastIndex(of: "-") else { return nil }
        return UUID(uuidString: String(trimmed[..<suffixStart]))
    }

    @MainActor
    private func handle(actionID: String, taskID: UUID, notificationID: String) {
        let context = container.mainContext
        let descriptor = FetchDescriptor<TaskItem>(
            predicate: #Predicate { $0.id == taskID }
        )
        guard let task = try? context.fetch(descriptor).first else { return }

        switch actionID {
        case NotificationService.Action.completeStep:
            if let step = task.firstPendingStep {
                step.completedAt = .now
            } else {
                // No steps left — completing the "step" completes the task.
                task.completedAt = .now
            }
            scheduler.reminderDidChange(for: task)
        case NotificationService.Action.snooze1h:
            // One-off re-delivery; the rule itself is untouched.
            notifications.schedule(
                id: notificationID,
                title: task.title,
                body: "Snoozed reminder",
                at: .now.addingTimeInterval(NotificationService.snoozeInterval)
            )
        default:
            // Plain tap on the notification body: open the task.
            router.pendingTaskID = taskID
        }
    }
}
