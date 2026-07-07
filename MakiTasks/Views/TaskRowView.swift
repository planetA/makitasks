// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import SwiftUI

struct TaskRowView: View {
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
                if let deadline = task.deadline, !task.isCompleted {
                    Label(deadline.compactBadge, systemImage: "flag")
                        .font(.caption)
                        .foregroundStyle(deadline < .now ? AnyShapeStyle(.red) : AnyShapeStyle(.secondary))
                }
            }

            Spacer(minLength: 8)
        }
        .contentShape(Rectangle())
    }
}
