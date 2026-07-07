// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import Foundation

/// How a task wants to be reminded.
public enum ReminderRule: Equatable, Sendable {
    /// At an absolute moment, independent of progress on steps.
    case at(Date)
    /// A fixed interval after the task's last activity — the completion of
    /// its most recently completed step, or its creation if no step is
    /// completed yet. Completing a step moves the reminder forward.
    case afterLastStep(TimeInterval)
}
