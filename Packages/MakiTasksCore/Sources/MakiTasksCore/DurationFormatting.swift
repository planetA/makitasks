// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import Foundation

public enum DurationFormatting {
    /// Compact display for list badges: "0m", "12m", "1h 05m", "27h 12m".
    /// Sub-minute detail is noise in a list; hours never wrap into days.
    public static func compact(_ interval: TimeInterval) -> String {
        let totalMinutes = Int(max(0, interval)) / 60
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours == 0 {
            return "\(minutes)m"
        }
        return String(format: "%dh %02dm", hours, minutes)
    }

    /// Ticking display for a running timer: "12:34", "1:02:03".
    public static func ticking(_ interval: TimeInterval) -> String {
        let total = Int(max(0, interval))
        let hours = total / 3600
        let minutes = (total % 3600) / 60
        let seconds = total % 60
        if hours == 0 {
            return String(format: "%d:%02d", minutes, seconds)
        }
        return String(format: "%d:%02d:%02d", hours, minutes, seconds)
    }
}
