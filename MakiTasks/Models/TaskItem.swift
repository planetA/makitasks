// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import Foundation
import MakiTasksCore
import SwiftData

/// A task. Named `TaskItem` to avoid colliding with Swift Concurrency's `Task`.
@Model
final class TaskItem {
    @Attribute(.unique) var id: UUID
    var title: String
    var notesMarkdown: String
    var createdAt: Date
    var completedAt: Date?
    var deadline: Date?
    /// Reserved for future prioritization UI; unused in v1.
    var priority: Int?

    // Reminder rule, stored decomposed. At most one of the two is non-nil:
    // an absolute reminder time, or an interval counted from the last
    // completed step (falling back to creation time).
    var reminderAbsoluteDate: Date?
    var reminderIntervalAfterLastStep: TimeInterval?

    // Time tracking. Elapsed time of a running timer is never stored — it is
    // always `now - timerStartedAt`, so force-quitting the app loses nothing.
    var accumulatedSeconds: TimeInterval
    var timerStartedAt: Date?

    // Identifiers of externally scheduled artifacts, for idempotent
    // rescheduling and cleanup.
    var reminderNotificationID: String?
    var deadlineNotificationID: String?
    var calendarDeadlineEventID: String?
    var calendarReminderEventID: String?

    @Relationship(deleteRule: .cascade, inverse: \Step.task)
    var steps: [Step] = []

    init(title: String, createdAt: Date = .now) {
        self.id = UUID()
        self.title = title
        self.notesMarkdown = ""
        self.createdAt = createdAt
        self.accumulatedSeconds = 0
    }

    var isCompleted: Bool { completedAt != nil }

    /// Bridge between the decomposed stored fields and the core rule enum.
    /// At most one of the two stored fields is non-nil.
    var reminderRule: ReminderRule? {
        get {
            if let date = reminderAbsoluteDate { return .at(date) }
            if let interval = reminderIntervalAfterLastStep { return .afterLastStep(interval) }
            return nil
        }
        set {
            switch newValue {
            case .at(let date):
                reminderAbsoluteDate = date
                reminderIntervalAfterLastStep = nil
            case .afterLastStep(let interval):
                reminderAbsoluteDate = nil
                reminderIntervalAfterLastStep = interval
            case nil:
                reminderAbsoluteDate = nil
                reminderIntervalAfterLastStep = nil
            }
        }
    }

    /// The computed next reminder — always derived from the rule and the
    /// step completion times, never a stored copy.
    var nextReminder: Date? {
        ReminderEngine.nextReminder(
            rule: reminderRule,
            createdAt: createdAt,
            stepCompletions: steps.compactMap(\.completedAt),
            taskCompletedAt: completedAt,
            now: .now
        )
    }

    /// The first not-yet-completed step, in user order.
    var firstPendingStep: Step? {
        orderedSteps.first { !$0.isCompleted }
    }

    /// The task's next actionable moment, used for list grouping: the earlier
    /// of the computed next reminder and the deadline.
    var relevantDate: Date? {
        [nextReminder, deadline].compactMap { $0 }.min()
    }

    /// Steps in user-defined order.
    var orderedSteps: [Step] {
        steps.sorted { $0.orderIndex < $1.orderIndex }
    }
}
