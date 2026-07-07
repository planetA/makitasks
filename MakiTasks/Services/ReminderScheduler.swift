// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import Foundation
import SwiftData

/// The single choke point between task mutations and the outside world
/// (local notifications, and the mirrored calendar once enabled). Every
/// change that can move a reminder — rule edited, step completed or
/// un-completed, deadline changed, task completed, reopened, or deleted —
/// must be followed by `reminderDidChange(for:)`.
@MainActor
@Observable
final class ReminderScheduler {
    private let notifications: NotificationService
    private let calendarSync: CalendarSyncService

    init(notifications: NotificationService, calendarSync: CalendarSyncService) {
        self.notifications = notifications
        self.calendarSync = calendarSync
    }

    static func reminderNotificationID(for task: TaskItem) -> String {
        "task-\(task.id.uuidString)-reminder"
    }

    static func deadlineNotificationID(for task: TaskItem) -> String {
        "task-\(task.id.uuidString)-deadline"
    }

    func reminderDidChange(for task: TaskItem) {
        rescheduleReminderNotification(for: task)
        rescheduleDeadlineNotification(for: task)
        calendarSync.sync(task)
    }

    /// Cancels everything scheduled for a task. Call before deleting it.
    func willDelete(_ task: TaskItem) {
        notifications.cancel(
            ids: [
                task.reminderNotificationID,
                task.deadlineNotificationID,
            ].compactMap { $0 }
        )
        task.reminderNotificationID = nil
        task.deadlineNotificationID = nil
        calendarSync.removeEvents(for: task)
    }

    /// Re-derives all schedules from the store, e.g. at launch. Notification
    /// identifiers are deterministic per task, so this is idempotent.
    func reconcileAll(in context: ModelContext) {
        let descriptor = FetchDescriptor<TaskItem>(
            predicate: #Predicate { $0.completedAt == nil }
        )
        for task in (try? context.fetch(descriptor)) ?? [] {
            reminderDidChange(for: task)
        }
    }

    private func rescheduleReminderNotification(for task: TaskItem) {
        if let existing = task.reminderNotificationID {
            notifications.cancel(ids: [existing])
            task.reminderNotificationID = nil
        }
        guard let fireDate = task.nextReminder else { return }
        let id = Self.reminderNotificationID(for: task)
        notifications.schedule(
            id: id,
            title: task.title,
            body: reminderBody(for: task),
            at: fireDate
        )
        task.reminderNotificationID = id
    }

    private func rescheduleDeadlineNotification(for task: TaskItem) {
        if let existing = task.deadlineNotificationID {
            notifications.cancel(ids: [existing])
            task.deadlineNotificationID = nil
        }
        guard !task.isCompleted, let deadline = task.deadline, deadline > .now else { return }
        let id = Self.deadlineNotificationID(for: task)
        notifications.schedule(
            id: id,
            title: task.title,
            body: "Deadline now",
            at: deadline
        )
        task.deadlineNotificationID = id
    }

    private func reminderBody(for task: TaskItem) -> String {
        if let step = task.firstPendingStep {
            return "Next step: \(step.title)"
        }
        return "Time to continue"
    }
}
