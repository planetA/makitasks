// swift-tools-version: 5.9
// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.

import PackageDescription

let package = Package(
    name: "MakiTasksCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "MakiTasksCore", targets: ["MakiTasksCore"])
    ],
    targets: [
        .target(name: "MakiTasksCore"),
        .testTarget(name: "MakiTasksCoreTests", dependencies: ["MakiTasksCore"]),
    ]
)
