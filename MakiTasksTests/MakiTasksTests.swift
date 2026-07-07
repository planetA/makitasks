// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import MakiTasksCore
import SwiftData
import XCTest

@testable import MakiTasks

@MainActor
final class MakiTasksTests: XCTestCase {
    private var container: ModelContainer!
    private var timerService: TimerService!

    override func setUp() async throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(for: TaskItem.self, Step.self, configurations: config)
        timerService = TimerService(modelContext: container.mainContext)
    }

    private func makeTask(_ title: String = "Test task") -> TaskItem {
        let task = TaskItem(title: title)
        container.mainContext.insert(task)
        return task
    }

    // MARK: - Timer invariants

    func testStartingATimerStopsAnyOtherRunningTimer() {
        let first = makeTask("first")
        let second = makeTask("second")

        let start = Date.now.addingTimeInterval(-120)
        timerService.start(first, now: start)
        timerService.start(second)

        XCTAssertNil(first.timerStartedAt)
        XCTAssertNotNil(second.timerStartedAt)
        XCTAssertEqual(first.accumulatedSeconds, 120, accuracy: 1)
    }

    func testStopAccumulatesElapsedTime() {
        let task = makeTask()
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        timerService.start(task, now: start)
        timerService.stop(task, now: start.addingTimeInterval(90))

        XCTAssertEqual(task.accumulatedSeconds, 90)
        XCTAssertNil(task.timerStartedAt)

        timerService.start(task, now: start.addingTimeInterval(200))
        timerService.stop(task, now: start.addingTimeInterval(260))
        XCTAssertEqual(task.accumulatedSeconds, 150)
    }

    func testStopWithoutRunningTimerIsANoop() {
        let task = makeTask()
        task.accumulatedSeconds = 42
        timerService.stop(task)
        XCTAssertEqual(task.accumulatedSeconds, 42)
    }

    // MARK: - Reminder rule bridge

    func testReminderRuleBridgeKeepsStoredFieldsExclusive() {
        let task = makeTask()
        let date = Date.now.addingTimeInterval(3600)

        task.reminderRule = .at(date)
        XCTAssertEqual(task.reminderAbsoluteDate, date)
        XCTAssertNil(task.reminderIntervalAfterLastStep)

        task.reminderRule = .afterLastStep(86400)
        XCTAssertNil(task.reminderAbsoluteDate)
        XCTAssertEqual(task.reminderIntervalAfterLastStep, 86400)

        task.reminderRule = nil
        XCTAssertNil(task.reminderAbsoluteDate)
        XCTAssertNil(task.reminderIntervalAfterLastStep)
    }

    func testNextReminderMovesWhenAStepIsCompleted() {
        let task = makeTask()
        task.reminderRule = .afterLastStep(3 * 86400)

        let step = Step(title: "send email", orderIndex: 0)
        step.task = task
        container.mainContext.insert(step)

        let before = task.nextReminder
        step.completedAt = .now
        let after = task.nextReminder

        XCTAssertNotNil(after)
        XCTAssertNotEqual(before, after)
        XCTAssertEqual(
            after!.timeIntervalSinceNow, 3 * 86400,
            accuracy: ReminderEngine.pastReminderGrace + 5
        )
    }

    func testCompletedTaskHasNoReminderAndNoRelevantDate() {
        let task = makeTask()
        task.reminderRule = .at(.now.addingTimeInterval(3600))
        task.deadline = .now.addingTimeInterval(7200)
        task.completedAt = .now

        XCTAssertNil(task.nextReminder)
        // The deadline still contributes to relevantDate, but grouping puts
        // completed tasks in Done regardless.
        XCTAssertEqual(
            TaskGrouping.section(
                relevantDate: task.relevantDate,
                completedAt: task.completedAt,
                now: .now
            ),
            .done
        )
    }

    // MARK: - Notification id round-trip

    func testNotificationIDParsing() {
        let task = makeTask()
        let reminderID = ReminderScheduler.reminderNotificationID(for: task)
        let deadlineID = ReminderScheduler.deadlineNotificationID(for: task)

        XCTAssertEqual(NotificationDelegate.taskID(fromNotificationID: reminderID), task.id)
        XCTAssertEqual(NotificationDelegate.taskID(fromNotificationID: deadlineID), task.id)
        XCTAssertNil(NotificationDelegate.taskID(fromNotificationID: "unrelated"))
    }
}
