// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import Foundation

/// The sections of the main task list, in display order.
public enum ListSection: Int, CaseIterable, Comparable, Sendable {
    case overdue
    case today
    case upcoming
    case someday
    case done

    public var title: String {
        switch self {
        case .overdue: return "Overdue"
        case .today: return "Today"
        case .upcoming: return "Upcoming"
        case .someday: return "Someday"
        case .done: return "Done"
        }
    }

    public static func < (lhs: ListSection, rhs: ListSection) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

public enum TaskGrouping {
    /// Places a task into a list section.
    ///
    /// - Parameters:
    ///   - relevantDate: the task's next actionable moment — the earlier of its
    ///     computed next reminder and its deadline; `nil` when it has neither.
    ///   - completedAt: when the task was completed, `nil` while open.
    ///   - now: the current instant.
    ///   - calendar: calendar used for day boundaries.
    public static func section(
        relevantDate: Date?,
        completedAt: Date?,
        now: Date,
        calendar: Calendar = .current
    ) -> ListSection {
        if completedAt != nil {
            return .done
        }
        guard let date = relevantDate else {
            return .someday
        }
        if date < now {
            return .overdue
        }
        if calendar.isDate(date, inSameDayAs: now) {
            return .today
        }
        return .upcoming
    }
}
