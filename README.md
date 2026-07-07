# MakiTasks

A minimalistic task manager for iPhone. Built around one idea: **the least
possible taps for the things you do all day**, with depth available when a task
turns out to be more than a single action.

## Why another task app?

Most tasks are not a single action. You write the email, then you wait for the
reply. MakiTasks models this directly:

- **Steps.** Every task is a small checklist. When a step is completed, the
  task's "last activity" moves forward.
- **Reminders anchored to progress.** A reminder can be absolute ("Tuesday at
  9:00") or relative to the last completed step ("ping me 3 days after the last
  progress"). Complete a step and the relative reminder automatically
  reschedules — no manual fiddling.
- **One-tap time tracking.** Every row in the list has a start/stop timer.
  Starting a timer on one task stops the timer on any other, so the total is
  always honest.
- **Markdown notes.** Each task carries a free-text Markdown description.

## Features

- Quick-add bar pinned to the bottom of the list: type, hit return, keep
  typing. Adding *n* tasks costs *n* returns.
- List grouped into Overdue / Today / Upcoming / Someday / Done.
- Task detail with creation time, next reminder, deadline, time spent (with
  manual correction), Markdown description, and steps.
- Virtual "Created" and "Completed" steps frame the checklist; tapping
  "Completed" finishes the task.
- Local notifications with actions: **Mark step done** (zero taps to record
  progress) and **Snooze 1h**.
- Optional calendar mirroring (see below).

## Calendar privacy

MakiTasks can mirror deadlines and reminders into the system calendar so they
appear alongside the rest of your schedule. This is **off by default** and,
when enabled, MakiTasks **creates its own calendar** ("MakiTasks") and only
ever reads or writes events in that calendar. It never enumerates, reads, or
modifies your other calendars. If you deny calendar access, everything else
works — notifications do not depend on it.

## Building

Requirements: macOS with Xcode 15+, [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```sh
brew install xcodegen
xcodegen generate
open MakiTasks.xcodeproj
```

The `.xcodeproj` is generated from `project.yml` and is not checked in.

Pure logic (reminder computation, time accumulation, list grouping) lives in
the `Packages/MakiTasksCore` Swift package, which builds and tests on any
platform:

```sh
swift test --package-path Packages/MakiTasksCore
```

## License

MakiTasks is free software, licensed under the
[GNU Affero General Public License v3.0 or later](LICENSE).
