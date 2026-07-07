// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import XCTest

@testable import MakiTasksCore

final class DurationFormattingTests: XCTestCase {
    func testCompact() {
        XCTAssertEqual(DurationFormatting.compact(0), "0m")
        XCTAssertEqual(DurationFormatting.compact(59), "0m")
        XCTAssertEqual(DurationFormatting.compact(60), "1m")
        XCTAssertEqual(DurationFormatting.compact(12 * 60), "12m")
        XCTAssertEqual(DurationFormatting.compact(3600 + 5 * 60), "1h 05m")
        XCTAssertEqual(DurationFormatting.compact(27 * 3600 + 12 * 60), "27h 12m")
        XCTAssertEqual(DurationFormatting.compact(-10), "0m")
    }

    func testTicking() {
        XCTAssertEqual(DurationFormatting.ticking(0), "0:00")
        XCTAssertEqual(DurationFormatting.ticking(7), "0:07")
        XCTAssertEqual(DurationFormatting.ticking(12 * 60 + 34), "12:34")
        XCTAssertEqual(DurationFormatting.ticking(3600 + 2 * 60 + 3), "1:02:03")
        XCTAssertEqual(DurationFormatting.ticking(-5), "0:00")
    }
}
