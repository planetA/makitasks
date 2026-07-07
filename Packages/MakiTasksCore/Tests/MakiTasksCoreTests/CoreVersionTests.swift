// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import XCTest

@testable import MakiTasksCore

final class CoreVersionTests: XCTestCase {
    func testVersionIsSet() {
        XCTAssertFalse(CoreVersion.current.isEmpty)
    }
}
