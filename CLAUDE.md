# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build & Run

This is an Xcode project. Use Xcode or `xcodebuild` to build and run.

```bash
# Build
xcodebuild -project counter.xcodeproj -scheme counter -destination 'platform=iOS Simulator,name=iPhone 16' build

# Run unit tests
xcodebuild test -project counter.xcodeproj -scheme counter -destination 'platform=iOS Simulator,name=iPhone 16'

# Run a specific test
xcodebuild test -project counter.xcodeproj -scheme counter -destination 'platform=iOS Simulator,name=iPhone 16' -only-testing:counterTests/counterTests/example
```

## Architecture

This is a default SwiftUI + SwiftData iOS app (Xcode template). The app entry point is `counterApp.swift`, which sets up a `ModelContainer` for persistent storage and injects it into the view hierarchy.

- **`Item.swift`** — SwiftData model with a single `timestamp: Date` property, marked `@Model`
- **`ContentView.swift`** — Main view using `@Query` to fetch `Item` objects from SwiftData; supports add/delete via `modelContext`
- **`counterTests/`** — Unit tests using Swift Testing (`import Testing`)
- **`counterUITests/`** — UI tests using XCTest

SwiftData persistence is on-disk (not in-memory) in production; tests can use `inMemory: true` via `modelContainer(for:inMemory:)` as shown in the `#Preview`.

## Mock UI
Mock UI: @/mockUI/counter_app_mockup.html
UI Requirements: @/mockUI/requirements.txt
