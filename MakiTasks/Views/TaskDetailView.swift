// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import MakiTasksCore
import SwiftData
import SwiftUI

struct TaskDetailView: View {
    @Environment(ReminderScheduler.self) private var scheduler
    @Bindable var task: TaskItem
    @State private var showTimeEditor = false

    var body: some View {
        Form {
            Section {
                TextField("Title", text: $task.title, axis: .vertical)
                    .font(.title3.weight(.semibold))
            }

            Section("Details") {
                LabeledContent("Created", value: task.createdAt.fieldLabel)

                ReminderPickerView(task: task) {
                    scheduler.reminderDidChange(for: task)
                }

                if let nextReminder = task.nextReminder {
                    LabeledContent("Next reminder", value: nextReminder.fieldLabel)
                }

                deadlineRow

                timeSpentRow
            }

            Section {
                MarkdownDescriptionView(task: task)
            }

            StepListSection(task: task) {
                scheduler.reminderDidChange(for: task)
            }
        }
        .navigationTitle(task.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showTimeEditor) {
            TimeSpentEditor(task: task)
        }
    }

    private var timeSpentRow: some View {
        Button {
            showTimeEditor = true
        } label: {
            LabeledContent("Time spent") {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    Text(
                        DurationFormatting.compact(
                            TimeAccumulation.total(
                                accumulated: task.accumulatedSeconds,
                                runningSince: task.timerStartedAt,
                                now: context.date
                            )
                        )
                    )
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint("Tap to adjust time spent")
    }

    @ViewBuilder
    private var deadlineRow: some View {
        if let deadline = task.deadline {
            DatePicker(
                "Deadline",
                selection: Binding(
                    get: { deadline },
                    set: {
                        task.deadline = $0
                        scheduler.reminderDidChange(for: task)
                    }
                ),
                displayedComponents: [.date, .hourAndMinute]
            )
            Button("Remove deadline", role: .destructive) {
                task.deadline = nil
                scheduler.reminderDidChange(for: task)
            }
        } else {
            Button("Set deadline") {
                // Default: tomorrow at 09:00 — a sensible starting point to adjust.
                let tomorrow9 = Calendar.current.date(
                    bySettingHour: 9, minute: 0, second: 0,
                    of: Calendar.current.date(byAdding: .day, value: 1, to: .now) ?? .now
                )
                task.deadline = tomorrow9
                scheduler.reminderDidChange(for: task)
            }
        }
    }
}
