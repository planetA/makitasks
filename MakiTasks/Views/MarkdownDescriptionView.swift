// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import SwiftUI

/// Free-text Markdown description with an edit / preview toggle.
struct MarkdownDescriptionView: View {
    @Bindable var task: TaskItem
    @State private var editing = false
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Notes")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Button(editing ? "Preview" : "Edit") {
                    editing.toggle()
                    focused = editing
                }
                .font(.subheadline)
            }
            if editing {
                TextEditor(text: $task.notesMarkdown)
                    .focused($focused)
                    .frame(minHeight: 120)
                    .font(.body.monospaced())
                    .scrollContentBackground(.hidden)
            } else if task.notesMarkdown.isEmpty {
                Text("No notes. Tap Edit to add a Markdown description.")
                    .font(.callout)
                    .foregroundStyle(.tertiary)
                    .onTapGesture {
                        editing = true
                        focused = true
                    }
            } else {
                Text(renderedMarkdown)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled)
            }
        }
    }

    private var renderedMarkdown: AttributedString {
        (try? AttributedString(
            markdown: task.notesMarkdown,
            options: AttributedString.MarkdownParsingOptions(
                interpretedSyntax: .inlineOnlyPreservingWhitespace
            )
        )) ?? AttributedString(task.notesMarkdown)
    }
}
