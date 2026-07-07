// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import XCTest

@testable import MakiTasksCore

final class TimeAccumulationTests: XCTestCase {
    private let reference = Date(timeIntervalSince1970: 1_800_000_000)

    func testStoppedTimerReturnsAccumulated() {
        XCTAssertEqual(
            TimeAccumulation.total(accumulated: 750, runningSince: nil, now: reference),
            750
        )
    }

    func testRunningTimerAddsElapsed() {
        let start = reference.addingTimeInterval(-90)
        XCTAssertEqual(
            TimeAccumulation.total(accumulated: 600, runningSince: start, now: reference),
            690
        )
    }

    func testKillSurvivalMath() {
        // Timer started, app force-quit, relaunched much later: the total is
        // derived purely from the persisted start date and wall-clock now.
        let start = reference.addingTimeInterval(-3600 * 5)
        XCTAssertEqual(
            TimeAccumulation.total(accumulated: 0, runningSince: start, now: reference),
            3600 * 5
        )
    }

    func testFutureStartContributesNothing() {
        let start = reference.addingTimeInterval(600)
        XCTAssertEqual(
            TimeAccumulation.total(accumulated: 120, runningSince: start, now: reference),
            120
        )
    }

    func testNegativeAccumulatedClampsToZero() {
        XCTAssertEqual(
            TimeAccumulation.total(accumulated: -50, runningSince: nil, now: reference),
            0
        )
    }
}
