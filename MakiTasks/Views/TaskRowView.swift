// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import MakiTasksCore
import SwiftUI

struct TaskRowView: View {
    @Environment(TimerService.self) private var timerService
    @Bindable var task: TaskItem
    let onCompletionToggle: (TaskItem) -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button {
                onCompletionToggle(task)
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .imageScale(.large)
                    .foregroundStyle(task.isCompleted ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(task.isCompleted ? "Reopen task" : "Complete task")

            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .secondary : .primary)
                    .lineLimit(2)
                if !task.isCompleted {
                    HStack(spacing: 8) {
                        if let deadline = task.deadline {
                            Label(deadline.compactBadge, systemImage: "flag")
                                .foregroundStyle(
                                    deadline < .now ? AnyShapeStyle(.red) : AnyShapeStyle(.secondary))
                        }
                        if let reminder = task.nextReminder {
                            Label(reminder.compactBadge, systemImage: "bell")
                                .foregroundStyle(.secondary)
                        }
                    }
                    .font(.caption)
                }
            }

            Spacer(minLength: 8)

            if !task.isCompleted {
                timerCapsule
            }
        }
        .contentShape(Rectangle())
    }

    /// The time-spent "tumbler": one tap starts the stopwatch, one tap stops it.
    private var timerCapsule: some View {
        Button {
            timerService.toggle(task)
        } label: {
            Group {
                if task.timerStartedAt != nil {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        capsuleLabel(
                            text: DurationFormatting.ticking(
                                TimeAccumulation.total(
                                    accumulated: task.accumulatedSeconds,
                                    runningSince: task.timerStartedAt,
                                    now: context.date
                                )
                            ),
                            running: true
                        )
                    }
                } else {
                    capsuleLabel(
                        text: DurationFormatting.compact(task.accumulatedSeconds),
                        running: false
                    )
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(task.timerStartedAt != nil ? "Stop timer" : "Start timer")
    }

    private func capsuleLabel(text: String, running: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: running ? "pause.fill" : "play.fill")
                .font(.caption2)
            Text(text)
                .font(.caption.monospacedDigit())
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            running ? AnyShapeStyle(.tint.opacity(0.18)) : AnyShapeStyle(.quaternary.opacity(0.5)),
            in: Capsule()
        )
        .foregroundStyle(running ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
    }
}
