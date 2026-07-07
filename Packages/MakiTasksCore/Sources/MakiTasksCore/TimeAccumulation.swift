// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import Foundation

public enum TimeAccumulation {
    /// Total time spent on a task.
    ///
    /// Elapsed time of a running timer is never persisted — it is always
    /// derived as `now - runningSince`, so a crash or force-quit loses
    /// nothing and the value is correct whenever it is next computed.
    ///
    /// - Parameters:
    ///   - accumulated: sum of all finished timer runs plus manual corrections.
    ///   - runningSince: start of the currently running timer, `nil` if stopped.
    ///   - now: the current instant.
    public static func total(
        accumulated: TimeInterval,
        runningSince: Date?,
        now: Date
    ) -> TimeInterval {
        guard let start = runningSince else { return max(0, accumulated) }
        // A start time in the future (clock adjustment) contributes nothing
        // rather than going negative.
        let running = max(0, now.timeIntervalSince(start))
        return max(0, accumulated) + running
    }
}
