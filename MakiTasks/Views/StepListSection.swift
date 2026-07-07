// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import SwiftData
import SwiftUI

/// The task's checklist: a muted virtual "Created" row on top, the user's
/// steps in order, a virtual "Completed" row at the bottom (tapping it
/// completes the task), and an inline add-step field.
struct StepListSection: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(TimerService.self) private var timerService
    @Bindable var task: TaskItem
    /// Called after any change that can move the reminder anchor.
    var onProgressChange: () -> Void = {}

    @State private var newStepTitle = ""
    @FocusState private var addFieldFocused: Bool

    var body: some View {
        Section("Steps") {
            // Virtual first step: creation.
            HStack(spacing: 12) {
                Image(systemName: "smallcircle.filled.circle")
                    .imageScale(.large)
                    .foregroundStyle(.tertiary)
                Text("Created")
                    .foregroundStyle(.secondary)
                Spacer()
                Text(task.createdAt.compactBadge)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }

            ForEach(task.orderedSteps) { step in
                stepRow(step)
            }
            .onMove(perform: moveSteps)
            .onDelete(perform: deleteSteps)

            addStepRow

            // Virtual last step: completion. Tapping toggles the whole task.
            Button {
                withAnimation {
                    if task.isCompleted {
                        task.completedAt = nil
                    } else {
                        timerService.stop(task)
                        task.completedAt = .now
                    }
                }
                onProgressChange()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle.dotted")
                        .imageScale(.large)
                        .foregroundStyle(task.isCompleted ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
                    Text("Completed")
                        .foregroundStyle(task.isCompleted ? .primary : .secondary)
                    Spacer()
                    if let completedAt = task.completedAt {
                        Text(completedAt.compactBadge)
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(task.isCompleted ? "Reopen task" : "Complete task")
        }
    }

    private func stepRow(_ step: Step) -> some View {
        HStack(spacing: 12) {
            Button {
                withAnimation {
                    step.completedAt = step.isCompleted ? nil : .now
                }
                onProgressChange()
            } label: {
                Image(systemName: step.isCompleted ? "checkmark.circle.fill" : "circle")
                    .imageScale(.large)
                    .foregroundStyle(step.isCompleted ? AnyShapeStyle(.tint) : AnyShapeStyle(.secondary))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(step.isCompleted ? "Mark step not done" : "Mark step done")

            VStack(alignment: .leading, spacing: 2) {
                Text(step.title)
                    .strikethrough(step.isCompleted)
                    .foregroundStyle(step.isCompleted ? .secondary : .primary)
                if let completedAt = step.completedAt {
                    Text(completedAt.compactBadge)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }

    private var addStepRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "plus.circle")
                .imageScale(.large)
                .foregroundStyle(.tertiary)
            TextField("Add a step…", text: $newStepTitle)
                .focused($addFieldFocused)
                .submitLabel(.done)
                .onSubmit(addStep)
        }
    }

    private func addStep() {
        let trimmed = newStepTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let nextIndex = (task.orderedSteps.last?.orderIndex ?? -1) + 1
        let step = Step(title: trimmed, orderIndex: nextIndex)
        step.task = task
        modelContext.insert(step)
        newStepTitle = ""
        addFieldFocused = true
    }

    private func moveSteps(from source: IndexSet, to destination: Int) {
        var ordered = task.orderedSteps
        ordered.move(fromOffsets: source, toOffset: destination)
        for (index, step) in ordered.enumerated() {
            step.orderIndex = index
        }
    }

    private func deleteSteps(at offsets: IndexSet) {
        let ordered = task.orderedSteps
        for offset in offsets {
            modelContext.delete(ordered[offset])
        }
        onProgressChange()
    }
}
