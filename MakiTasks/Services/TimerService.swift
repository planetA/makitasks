// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import Foundation
import SwiftData
import SwiftUI

/// Owns the single-running-timer invariant: at most one task has a running
/// timer, and starting one stops any other (its time is kept).
@Observable
@MainActor
final class TimerService {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        repairInvariantIfNeeded()
    }

    func toggle(_ task: TaskItem) {
        if task.timerStartedAt != nil {
            stop(task)
        } else {
            start(task)
        }
    }

    func start(_ task: TaskItem, now: Date = .now) {
        for running in runningTasks() where running !== task {
            stop(running, now: now)
        }
        guard task.timerStartedAt == nil else { return }
        task.timerStartedAt = now
    }

    func stop(_ task: TaskItem, now: Date = .now) {
        guard let start = task.timerStartedAt else { return }
        task.accumulatedSeconds += max(0, now.timeIntervalSince(start))
        task.timerStartedAt = nil
    }

    private func runningTasks() -> [TaskItem] {
        let descriptor = FetchDescriptor<TaskItem>(
            predicate: #Predicate { $0.timerStartedAt != nil }
        )
        return (try? modelContext.fetch(descriptor)) ?? []
    }

    /// Defensive: if more than one timer is somehow running (e.g. after a
    /// store merge), keep the most recently started and stop the rest.
    private func repairInvariantIfNeeded() {
        let running = runningTasks().sorted {
            ($0.timerStartedAt ?? .distantPast) > ($1.timerStartedAt ?? .distantPast)
        }
        for task in running.dropFirst() {
            stop(task)
        }
    }
}
