// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import SwiftData
import SwiftUI

/// Text field pinned to the bottom of the task list. Submitting creates a
/// task and keeps focus, so adding n tasks costs n returns.
struct QuickAddBar: View {
    @Environment(\.modelContext) private var modelContext
    @State private var title = ""
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "plus.circle.fill")
                .foregroundStyle(.tint)
                .imageScale(.large)
            TextField("Add a task…", text: $title)
                .focused($focused)
                .submitLabel(.done)
                .onSubmit(addTask)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.bar)
        .onTapGesture { focused = true }
    }

    private func addTask() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        modelContext.insert(TaskItem(title: trimmed))
        title = ""
        focused = true
    }
}
