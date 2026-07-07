// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import Foundation
import SwiftData

/// One step of a task's checklist. The virtual "Created" and "Completed"
/// steps shown in the UI are not stored — only user-defined steps are.
@Model
final class Step {
    @Attribute(.unique) var id: UUID
    var title: String
    /// SwiftData to-many relationships are unordered; explicit index, gaps allowed.
    var orderIndex: Int
    var createdAt: Date
    /// Completion timestamp; feeds reminder computation (`.afterLastStep`).
    var completedAt: Date?
    var task: TaskItem?

    init(title: String, orderIndex: Int, createdAt: Date = .now) {
        self.id = UUID()
        self.title = title
        self.orderIndex = orderIndex
        self.createdAt = createdAt
    }

    var isCompleted: Bool { completedAt != nil }
}
