// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import SwiftData
import SwiftUI

@main
struct MakiTasksApp: App {
    private let container: ModelContainer
    @State private var timerService: TimerService

    init() {
        do {
            let container = try ModelContainer(for: TaskItem.self, Step.self)
            self.container = container
            _timerService = State(initialValue: TimerService(modelContext: container.mainContext))
        } catch {
            fatalError("Failed to create model container: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            TaskListView()
        }
        .modelContainer(container)
        .environment(timerService)
    }
}
