// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import SwiftData
import SwiftUI
import UserNotifications

@main
struct MakiTasksApp: App {
    private let container: ModelContainer
    private let notificationDelegate: NotificationDelegate
    @Environment(\.scenePhase) private var scenePhase
    @State private var timerService: TimerService
    @State private var notifications: NotificationService
    @State private var calendarSync: CalendarSyncService
    @State private var scheduler: ReminderScheduler
    @State private var router: AppRouter

    init() {
        do {
            let container = try ModelContainer(for: TaskItem.self, Step.self)
            self.container = container

            let timerService = TimerService(modelContext: container.mainContext)
            let notifications = NotificationService()
            let calendarSync = CalendarSyncService()
            let scheduler = ReminderScheduler(notifications: notifications, calendarSync: calendarSync)
            let router = AppRouter()
            _timerService = State(initialValue: timerService)
            _notifications = State(initialValue: notifications)
            _calendarSync = State(initialValue: calendarSync)
            _scheduler = State(initialValue: scheduler)
            _router = State(initialValue: router)

            notifications.registerCategories()
            notificationDelegate = NotificationDelegate(
                container: container,
                scheduler: scheduler,
                notifications: notifications,
                router: router
            )
            UNUserNotificationCenter.current().delegate = notificationDelegate

            // Notification identifiers are deterministic per task, so
            // re-deriving every schedule at launch is idempotent and heals
            // anything that drifted while the app was not running.
            scheduler.reconcileAll(in: container.mainContext)
        } catch {
            fatalError("Failed to create model container: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            TaskListView()
                .onChange(of: scenePhase) {
                    // Re-derive schedules and mirrored events when coming to
                    // the foreground; heals events deleted in Calendar.app.
                    if scenePhase == .active {
                        scheduler.reconcileAll(in: container.mainContext)
                    }
                }
        }
        .modelContainer(container)
        .environment(timerService)
        .environment(notifications)
        .environment(calendarSync)
        .environment(scheduler)
        .environment(router)
    }
}
