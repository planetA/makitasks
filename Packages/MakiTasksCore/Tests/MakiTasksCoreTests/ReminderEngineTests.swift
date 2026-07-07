// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import XCTest

@testable import MakiTasksCore

final class ReminderEngineTests: XCTestCase {
    private let created = Date(timeIntervalSince1970: 1_800_000_000)
    private var now: Date { created.addingTimeInterval(7 * 86400) }

    private func next(
        rule: ReminderRule?,
        stepCompletions: [Date] = [],
        completedAt: Date? = nil,
        now: Date? = nil
    ) -> Date? {
        ReminderEngine.nextReminder(
            rule: rule,
            createdAt: created,
            stepCompletions: stepCompletions,
            taskCompletedAt: completedAt,
            now: now ?? self.now
        )
    }

    // MARK: - Anchor

    func testAnchorIsCreationWithoutCompletedSteps() {
        XCTAssertEqual(
            ReminderEngine.lastActivityDate(createdAt: created, stepCompletions: []),
            created
        )
    }

    func testAnchorIsLatestStepCompletion() {
        let first = created.addingTimeInterval(3600)
        let second = created.addingTimeInterval(7200)
        XCTAssertEqual(
            ReminderEngine.lastActivityDate(createdAt: created, stepCompletions: [second, first]),
            second
        )
    }

    func testAnchorNeverPredatesCreation() {
        // Defensive: a step completion timestamp before the task's creation
        // (clock change, imported data) must not pull the anchor backwards.
        let odd = created.addingTimeInterval(-3600)
        XCTAssertEqual(
            ReminderEngine.lastActivityDate(createdAt: created, stepCompletions: [odd]),
            created
        )
    }

    // MARK: - No rule / completed task

    func testNoRuleMeansNoReminder() {
        XCTAssertNil(next(rule: nil))
    }

    func testCompletedTaskNeverReminds() {
        XCTAssertNil(
            next(
                rule: .at(now.addingTimeInterval(3600)),
                completedAt: now.addingTimeInterval(-60)
            )
        )
        XCTAssertNil(
            next(
                rule: .afterLastStep(3600),
                completedAt: now.addingTimeInterval(-60)
            )
        )
    }

    // MARK: - Absolute rule

    func testAbsoluteFutureReminderFiresAtItsDate() {
        let date = now.addingTimeInterval(3600)
        XCTAssertEqual(next(rule: .at(date)), date)
    }

    func testAbsolutePastReminderIsConsideredDelivered() {
        XCTAssertNil(next(rule: .at(now.addingTimeInterval(-1))))
    }

    func testAbsoluteReminderIgnoresStepProgress() {
        let date = now.addingTimeInterval(3600)
        XCTAssertEqual(
            next(rule: .at(date), stepCompletions: [now.addingTimeInterval(-60)]),
            date
        )
    }

    // MARK: - After-last-step rule

    func testRelativeReminderAnchorsToCreationInitially() {
        let interval: TimeInterval = 10 * 86400
        XCTAssertEqual(
            next(rule: .afterLastStep(interval)),
            created.addingTimeInterval(interval)
        )
    }

    func testCompletingAStepMovesTheReminderForward() {
        let interval: TimeInterval = 3 * 86400
        let progress = now.addingTimeInterval(-3600)
        XCTAssertEqual(
            next(rule: .afterLastStep(interval), stepCompletions: [progress]),
            progress.addingTimeInterval(interval)
        )
    }

    func testOnlyTheLatestStepCompletionCounts() {
        let interval: TimeInterval = 86400
        let older = now.addingTimeInterval(-7200)
        let latest = now.addingTimeInterval(-60)
        XCTAssertEqual(
            next(rule: .afterLastStep(interval), stepCompletions: [older, latest]),
            latest.addingTimeInterval(interval)
        )
    }

    func testOverdueRelativeReminderFiresShortlyAheadNeverInThePast() {
        // Anchor + interval landed while the app was not running.
        let result = next(rule: .afterLastStep(3600))  // created + 1h << now
        XCTAssertEqual(result, now.addingTimeInterval(ReminderEngine.pastReminderGrace))
    }

    func testUncompletingAStepRecomputesFromEarlierAnchor() {
        // With the latest step completion removed, the anchor falls back to an
        // older one; if that lands in the past the reminder still fires soon.
        let interval: TimeInterval = 86400
        let old = created.addingTimeInterval(3600)
        let result = next(rule: .afterLastStep(interval), stepCompletions: [old])
        XCTAssertEqual(result, now.addingTimeInterval(ReminderEngine.pastReminderGrace))
    }

    func testRelativeReminderExactlyNowFiresWithGrace() {
        let interval: TimeInterval = 3600
        let anchor = now.addingTimeInterval(-interval)
        let result = next(rule: .afterLastStep(interval), stepCompletions: [anchor])
        XCTAssertEqual(result, now.addingTimeInterval(ReminderEngine.pastReminderGrace))
    }
}
