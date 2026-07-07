# Contributing

Thanks for considering a contribution!

## License headers

Every `.swift` file starts with this three-line header:

```swift
// MakiTasks — minimalistic task manager for iPhone
// SPDX-License-Identifier: AGPL-3.0-or-later
// See the LICENSE file in the repository root for full license text.
```

By contributing you agree to license your work under AGPL-3.0-or-later.

## Style

- Format with `swift format` using the repository's `.swift-format`
  configuration: `swift format --in-place --recursive MakiTasks Packages`.
- Keep pure logic (anything computable from plain values) in
  `Packages/MakiTasksCore` so it stays unit-testable on Linux.
- The SwiftData model type is `TaskItem`, never `Task` (it collides with Swift
  Concurrency's `Task`).

## Pull requests

- `swift test --package-path Packages/MakiTasksCore` must pass.
- CI also generates the Xcode project and builds the app on a macOS runner;
  both jobs must be green.
- Keep changes small and focused; UI changes benefit from a screenshot.
