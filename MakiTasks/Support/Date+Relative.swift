// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import Foundation

extension Date {
    /// Compact human date for list badges: "14:30" today, "Tue" within a week,
    /// "12 Jul" otherwise.
    var compactBadge: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(self) {
            return formatted(date: .omitted, time: .shortened)
        }
        if let weekAway = calendar.date(byAdding: .day, value: 6, to: .now),
            self < weekAway, self > .now
        {
            return formatted(.dateTime.weekday(.abbreviated))
        }
        return formatted(.dateTime.day().month(.abbreviated))
    }

    /// Full timestamp for detail fields.
    var fieldLabel: String {
        formatted(date: .abbreviated, time: .shortened)
    }
}
