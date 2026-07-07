// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import XCTest

@testable import MakiTasksCore

final class TaskGroupingTests: XCTestCase {
    private var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "UTC")!
        return cal
    }

    // Wednesday 2026-07-08 12:00:00 UTC
    private var noon: Date {
        DateComponents(
            calendar: calendar, year: 2026, month: 7, day: 8, hour: 12
        ).date!
    }

    func testCompletedTaskIsDoneRegardlessOfDates() {
        let section = TaskGrouping.section(
            relevantDate: noon.addingTimeInterval(-3600),
            completedAt: noon,
            now: noon,
            calendar: calendar
        )
        XCTAssertEqual(section, .done)
    }

    func testNoRelevantDateIsSomeday() {
        let section = TaskGrouping.section(
            relevantDate: nil, completedAt: nil, now: noon, calendar: calendar)
        XCTAssertEqual(section, .someday)
    }

    func testPastDateIsOverdue() {
        let section = TaskGrouping.section(
            relevantDate: noon.addingTimeInterval(-60),
            completedAt: nil,
            now: noon,
            calendar: calendar
        )
        XCTAssertEqual(section, .overdue)
    }

    func testYesterdayIsOverdue() {
        let section = TaskGrouping.section(
            relevantDate: noon.addingTimeInterval(-86400),
            completedAt: nil,
            now: noon,
            calendar: calendar
        )
        XCTAssertEqual(section, .overdue)
    }

    func testLaterTodayIsToday() {
        let section = TaskGrouping.section(
            relevantDate: noon.addingTimeInterval(4 * 3600),
            completedAt: nil,
            now: noon,
            calendar: calendar
        )
        XCTAssertEqual(section, .today)
    }

    func testTomorrowIsUpcoming() {
        let section = TaskGrouping.section(
            relevantDate: noon.addingTimeInterval(86400),
            completedAt: nil,
            now: noon,
            calendar: calendar
        )
        XCTAssertEqual(section, .upcoming)
    }

    func testEndOfTodayIsStillToday() {
        let endOfDay = DateComponents(
            calendar: calendar, year: 2026, month: 7, day: 8,
            hour: 23, minute: 59
        ).date!
        let section = TaskGrouping.section(
            relevantDate: endOfDay, completedAt: nil, now: noon, calendar: calendar)
        XCTAssertEqual(section, .today)
    }

    func testSectionsAreOrdered() {
        XCTAssertLessThan(ListSection.overdue, .today)
        XCTAssertLessThan(ListSection.today, .upcoming)
        XCTAssertLessThan(ListSection.upcoming, .someday)
        XCTAssertLessThan(ListSection.someday, .done)
    }
}
