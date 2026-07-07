// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import MakiTasksCore
import SwiftUI

/// Sheet for manually correcting a task's accumulated time. The running
/// timer, if any, is stopped first so the correction has a stable base.
struct TimeSpentEditor: View {
    @Environment(TimerService.self) private var timerService
    @Environment(\.dismiss) private var dismiss
    @Bindable var task: TaskItem

    @State private var hours = 0
    @State private var minutes = 0

    var body: some View {
        NavigationStack {
            Form {
                Section("Time spent") {
                    Stepper(value: $hours, in: 0...999) {
                        LabeledContent("Hours", value: "\(hours)")
                    }
                    Stepper(value: $minutes, in: 0...59) {
                        LabeledContent("Minutes", value: "\(minutes)")
                    }
                }
                Section {
                    Button("Reset to zero", role: .destructive) {
                        hours = 0
                        minutes = 0
                    }
                }
            }
            .navigationTitle("Adjust time")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        task.accumulatedSeconds = TimeInterval(hours * 3600 + minutes * 60)
                        dismiss()
                    }
                }
            }
            .onAppear {
                timerService.stop(task)
                let total = Int(max(0, task.accumulatedSeconds))
                hours = total / 3600
                minutes = (total % 3600) / 60
            }
        }
        .presentationDetents([.medium])
    }
}
