// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import MakiTasksCore
import SwiftData
import SwiftUI

struct TaskListView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(TimerService.self) private var timerService
    @Environment(ReminderScheduler.self) private var scheduler
    @Environment(AppRouter.self) private var router
    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
    @State private var showDone = false
    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {
            List {
                ForEach(groupedTasks, id: \.section) { group in
                    if group.section == .done {
                        doneSection(group.tasks)
                    } else {
                        Section(group.section.title) {
                            ForEach(group.tasks) { task in
                                row(for: task)
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Tasks")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                }
            }
            .overlay {
                if tasks.isEmpty {
                    ContentUnavailableView(
                        "No tasks yet",
                        systemImage: "checkmark.circle",
                        description: Text("Add your first task below.")
                    )
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                QuickAddBar()
            }
            .navigationDestination(for: TaskItem.self) { task in
                TaskDetailView(task: task)
            }
            .onChange(of: router.pendingTaskID) {
                guard let id = router.pendingTaskID,
                    let task = tasks.first(where: { $0.id == id })
                else { return }
                router.pendingTaskID = nil
                path.append(task)
            }
        }
    }

    private func row(for task: TaskItem) -> some View {
        NavigationLink(value: task) {
            TaskRowView(task: task, onCompletionToggle: toggleCompletion)
        }
        .swipeActions(edge: .leading, allowsFullSwipe: true) {
            Button {
                toggleCompletion(task)
            } label: {
                Label(
                    task.isCompleted ? "Reopen" : "Done",
                    systemImage: task.isCompleted ? "arrow.uturn.backward" : "checkmark"
                )
            }
            .tint(.green)
        }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                delete(task)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }

    @ViewBuilder
    private func doneSection(_ doneTasks: [TaskItem]) -> some View {
        Section {
            if showDone {
                ForEach(doneTasks) { task in
                    row(for: task)
                }
            }
        } header: {
            Button {
                withAnimation { showDone.toggle() }
            } label: {
                HStack {
                    Text("Done (\(doneTasks.count))")
                    Image(systemName: showDone ? "chevron.down" : "chevron.right")
                        .font(.caption2)
                }
            }
            .buttonStyle(.plain)
        }
    }

    private struct TaskGroup {
        let section: ListSection
        let tasks: [TaskItem]
    }

    private var groupedTasks: [TaskGroup] {
        let now = Date.now
        var buckets: [ListSection: [TaskItem]] = [:]
        for task in tasks {
            let section = TaskGrouping.section(
                relevantDate: task.relevantDate,
                completedAt: task.completedAt,
                now: now
            )
            buckets[section, default: []].append(task)
        }
        return
            buckets
            .map { section, tasks in
                TaskGroup(
                    section: section,
                    tasks: tasks.sorted {
                        if section == .done {
                            return ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast)
                        }
                        let lhs = $0.relevantDate ?? $0.createdAt
                        let rhs = $1.relevantDate ?? $1.createdAt
                        return lhs < rhs
                    }
                )
            }
            .sorted { $0.section < $1.section }
    }

    private func toggleCompletion(_ task: TaskItem) {
        withAnimation {
            if task.isCompleted {
                task.completedAt = nil
            } else {
                timerService.stop(task)
                task.completedAt = .now
            }
        }
        scheduler.reminderDidChange(for: task)
    }

    private func delete(_ task: TaskItem) {
        scheduler.willDelete(task)
        withAnimation {
            modelContext.delete(task)
        }
    }
}
