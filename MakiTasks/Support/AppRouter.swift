// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import Foundation
import SwiftUI

/// Minimal navigation coordination: tapping a notification asks the list to
/// open the task with this id.
@MainActor
@Observable
final class AppRouter {
    var pendingTaskID: UUID?
}
