// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import MakiTasksCore
import SwiftUI

/// Rows for choosing a task's reminder rule: none, an absolute time, or an
/// interval counted from the last completed step.
struct ReminderPickerView: View {
    @Bindable var task: TaskItem
    var onChange: () -> Void = {}

    private enum Mode: String, CaseIterable, Identifiable {
        case off = "Off"
        case at = "At a time"
        case afterLastStep = "After last step"

        var id: String { rawValue }
    }

    private static let intervalChoices: [(label: String, value: TimeInterval)] = [
        ("1 hour", 3600),
        ("3 hours", 3 * 3600),
        ("1 day", 86400),
        ("2 days", 2 * 86400),
        ("3 days", 3 * 86400),
        ("1 week", 7 * 86400),
        ("2 weeks", 14 * 86400),
    ]

    @State private var mode: Mode = .off
    @State private var absoluteDate: Date = defaultAbsoluteDate()
    @State private var interval: TimeInterval = 86400

    var body: some View {
        Group {
            Picker("Remind me", selection: $mode) {
                ForEach(Mode.allCases) { mode in
                    Text(mode.rawValue).tag(mode)
                }
            }

            switch mode {
            case .off:
                EmptyView()
            case .at:
                DatePicker(
                    "Remind at",
                    selection: $absoluteDate,
                    displayedComponents: [.date, .hourAndMinute]
                )
            case .afterLastStep:
                Picker("Interval", selection: $interval) {
                    ForEach(Self.intervalChoices, id: \.value) { choice in
                        Text(choice.label).tag(choice.value)
                    }
                }
            }
        }
        .onAppear(perform: readRule)
        .onChange(of: mode) { writeRule() }
        .onChange(of: absoluteDate) { writeRule() }
        .onChange(of: interval) { writeRule() }
    }

    private func readRule() {
        switch task.reminderRule {
        case .at(let date):
            mode = .at
            absoluteDate = date
        case .afterLastStep(let value):
            mode = .afterLastStep
            interval = value
        case nil:
            mode = .off
        }
    }

    private func writeRule() {
        let newRule: ReminderRule?
        switch mode {
        case .off:
            newRule = nil
        case .at:
            newRule = .at(absoluteDate)
        case .afterLastStep:
            newRule = .afterLastStep(interval)
        }
        guard newRule != task.reminderRule else { return }
        task.reminderRule = newRule
        onChange()
    }

    private static func defaultAbsoluteDate() -> Date {
        // Tomorrow at 09:00 — a sensible starting point to adjust.
        let calendar = Calendar.current
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: .now) ?? .now
        return calendar.date(bySettingHour: 9, minute: 0, second: 0, of: tomorrow) ?? tomorrow
    }
}
