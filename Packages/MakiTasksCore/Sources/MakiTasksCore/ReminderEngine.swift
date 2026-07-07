// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import Foundation

/// Pure reminder computation. The single source of truth for "when should
/// this task next ping the user" is (rule, creation time, step completion
/// times, task completion) — never a stored copy of the result.
public enum ReminderEngine {
    /// Minimum lead time when a computed reminder would land in the past:
    /// schedule shortly ahead instead of dropping it or firing into the past.
    public static let pastReminderGrace: TimeInterval = 60

    /// The task's "last activity" anchor: the completion time of the most
    /// recently completed step, or the creation time if no step is completed.
    /// Creation is effectively the task's first step.
    public static func lastActivityDate(createdAt: Date, stepCompletions: [Date]) -> Date {
        stepCompletions.max().map { max($0, createdAt) } ?? createdAt
    }

    /// When the task should next remind the user, or `nil` if it shouldn't.
    ///
    /// - A completed task never reminds.
    /// - `.at(date)`: fires at `date`; unaffected by step progress. Once the
    ///   date is in the past the reminder is considered delivered and no new
    ///   one is computed.
    /// - `.afterLastStep(interval)`: fires at `lastActivityDate + interval`.
    ///   Completing (or un-completing) a step moves the anchor, so the
    ///   reminder reschedules itself relative to the latest progress. If the
    ///   computed moment is already past (the app was not running, or the
    ///   anchor moved backwards), it fires `pastReminderGrace` from now —
    ///   late reminders are delivered, never silently dropped.
    public static func nextReminder(
        rule: ReminderRule?,
        createdAt: Date,
        stepCompletions: [Date],
        taskCompletedAt: Date?,
        now: Date
    ) -> Date? {
        guard taskCompletedAt == nil, let rule else { return nil }
        switch rule {
        case .at(let date):
            return date > now ? date : nil
        case .afterLastStep(let interval):
            let anchor = lastActivityDate(createdAt: createdAt, stepCompletions: stepCompletions)
            let computed = anchor.addingTimeInterval(interval)
            return computed > now ? computed : now.addingTimeInterval(pastReminderGrace)
        }
    }
}
