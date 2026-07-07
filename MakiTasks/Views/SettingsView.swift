// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import EventKit
import SwiftData
import SwiftUI
import UIKit

struct SettingsView: View {
    @Environment(CalendarSyncService.self) private var calendarSync
    @Environment(ReminderScheduler.self) private var scheduler
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        Form {
            Section {
                Toggle("Mirror to Calendar", isOn: calendarToggle)
                if calendarSync.isEnabled && calendarSync.authorizationStatus != .fullAccess {
                    Label {
                        Text("Calendar access denied. Enable it in system Settings to mirror deadlines and reminders.")
                    } icon: {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundStyle(.orange)
                    }
                    .font(.callout)
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        Link("Open system Settings", destination: url)
                    }
                }
            } header: {
                Text("Calendar")
            } footer: {
                Text(
                    """
                    When enabled, MakiTasks creates its own “MakiTasks” calendar and mirrors \
                    deadlines and reminders into it. It never reads or modifies your other calendars.
                    """
                )
            }

            Section("About") {
                LabeledContent(
                    "Version",
                    value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
                )
                LabeledContent("License", value: "AGPL-3.0-or-later")
                if let url = URL(string: "https://github.com/planetA/makitasks") {
                    Link("Source code", destination: url)
                }
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var calendarToggle: Binding<Bool> {
        Binding(
            get: { calendarSync.isEnabled },
            set: { enable in
                calendarSync.isEnabled = enable
                guard enable else { return }
                Task {
                    let granted = await calendarSync.requestAccess()
                    if granted {
                        // Push the current state of every open task into the
                        // freshly enabled calendar.
                        scheduler.reconcileAll(in: modelContext)
                    }
                }
            }
        )
    }
}
