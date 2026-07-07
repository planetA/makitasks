// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import EventKit
import Foundation

/// Mirrors deadlines and computed reminders into a calendar that the app
/// creates and owns. Strictly one-way (app → calendar) and strictly scoped:
/// the app never enumerates, reads, or modifies events outside its own
/// calendar. Everything here is a silent no-op until the user opts in and
/// grants access — the rest of the app never depends on it.
@MainActor
@Observable
final class CalendarSyncService {
    private static let calendarIDKey = "makitasksCalendarID"
    private static let enabledKey = "makitasksCalendarSyncEnabled"
    private static let calendarTitle = "MakiTasks"

    private let store = EKEventStore()

    private(set) var authorizationStatus: EKAuthorizationStatus = EKEventStore.authorizationStatus(
        for: .event)

    var isEnabled: Bool = UserDefaults.standard.bool(forKey: enabledKey) {
        didSet { UserDefaults.standard.set(isEnabled, forKey: Self.enabledKey) }
    }

    var isAvailable: Bool {
        isEnabled && authorizationStatus == .fullAccess
    }

    /// Asks for full calendar access (needed to read back and update the
    /// app's own events). Called when the user flips the toggle, never at
    /// launch.
    func requestAccess() async -> Bool {
        let granted = (try? await store.requestFullAccessToEvents()) ?? false
        authorizationStatus = EKEventStore.authorizationStatus(for: .event)
        return granted
    }

    // MARK: - Event mirroring

    /// Creates, moves, or removes the mirrored events for a task so the
    /// calendar matches the task's current deadline and computed reminder.
    func sync(_ task: TaskItem) {
        guard isAvailable else { return }
        guard let calendar = ensureCalendar() else { return }

        let deadline = task.isCompleted ? nil : task.deadline
        task.calendarDeadlineEventID = upsertEvent(
            id: task.calendarDeadlineEventID,
            in: calendar,
            title: "⏰ \(task.title)",
            // A 30-minute block ending at the deadline reads as "finish by".
            start: deadline?.addingTimeInterval(-30 * 60),
            end: deadline
        )

        let reminder = task.nextReminder
        task.calendarReminderEventID = upsertEvent(
            id: task.calendarReminderEventID,
            in: calendar,
            title: "🔔 \(task.title)",
            start: reminder,
            end: reminder?.addingTimeInterval(15 * 60)
        )
    }

    /// Removes both mirrored events. Call before deleting a task.
    func removeEvents(for task: TaskItem) {
        guard authorizationStatus == .fullAccess else { return }
        for id in [task.calendarDeadlineEventID, task.calendarReminderEventID] {
            if let id, let event = store.event(withIdentifier: id) {
                try? store.remove(event, span: .thisEvent, commit: false)
            }
        }
        try? store.commit()
        task.calendarDeadlineEventID = nil
        task.calendarReminderEventID = nil
    }

    // MARK: - Internals

    /// Creates/updates/removes one mirrored event; returns the surviving
    /// event identifier. `start == nil` means "no event should exist".
    private func upsertEvent(
        id: String?,
        in calendar: EKCalendar,
        title: String,
        start: Date?,
        end: Date?
    ) -> String? {
        // Only ever touch events we created, found by stored identifier, and
        // only if they still live in our calendar.
        let existing = id.flatMap { store.event(withIdentifier: $0) }
        let owned = existing.flatMap { $0.calendar?.calendarIdentifier == calendar.calendarIdentifier ? $0 : nil }

        guard let start, let end else {
            if let owned {
                try? store.remove(owned, span: .thisEvent)
            }
            return nil
        }

        let event = owned ?? EKEvent(eventStore: store)
        event.calendar = calendar
        event.title = title
        event.startDate = start
        event.endDate = end
        if !(event.alarms?.isEmpty == false) {
            event.addAlarm(EKAlarm(relativeOffset: 0))
        }
        try? store.save(event, span: .thisEvent)
        return event.eventIdentifier
    }

    /// The app-owned calendar, created on first use and re-created if the
    /// user deleted it. Identified by a stored identifier, never by title.
    private func ensureCalendar() -> EKCalendar? {
        if let id = UserDefaults.standard.string(forKey: Self.calendarIDKey),
            let calendar = store.calendar(withIdentifier: id)
        {
            return calendar
        }
        let calendar = EKCalendar(for: .event, eventStore: store)
        calendar.title = Self.calendarTitle
        calendar.source =
            store.defaultCalendarForNewEvents?.source
            ?? store.sources.first { $0.sourceType == .calDAV }
            ?? store.sources.first { $0.sourceType == .local }
        guard calendar.source != nil, (try? store.saveCalendar(calendar, commit: true)) != nil else {
            return nil
        }
        UserDefaults.standard.set(calendar.calendarIdentifier, forKey: Self.calendarIDKey)
        return calendar
    }
}
