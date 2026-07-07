// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import SwiftData
import SwiftUI

struct TaskDetailView: View {
    @Bindable var task: TaskItem

    var body: some View {
        Form {
            Section {
                TextField("Title", text: $task.title, axis: .vertical)
                    .font(.title3.weight(.semibold))
            }

            Section("Details") {
                LabeledContent("Created", value: task.createdAt.fieldLabel)

                if let nextReminder = task.nextReminder {
                    LabeledContent("Next reminder", value: nextReminder.fieldLabel)
                }

                deadlineRow
            }

            Section {
                MarkdownDescriptionView(task: task)
            }

            StepListSection(task: task)
        }
        .navigationTitle(task.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var deadlineRow: some View {
        if let deadline = task.deadline {
            DatePicker(
                "Deadline",
                selection: Binding(
                    get: { deadline },
                    set: { task.deadline = $0 }
                ),
                displayedComponents: [.date, .hourAndMinute]
            )
            Button("Remove deadline", role: .destructive) {
                task.deadline = nil
            }
        } else {
            Button("Set deadline") {
                // Default: tomorrow at 09:00 — a sensible starting point to adjust.
                let tomorrow9 = Calendar.current.date(
                    bySettingHour: 9, minute: 0, second: 0,
                    of: Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now
                )
                task.deadline = tomorrow9
            }
        }
    }
}
