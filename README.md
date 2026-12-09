# Tally Trail

A daily number puzzle for iPhone: drag paths over digit tiles so each path adds up to a target number, until the board is empty.

## Layout

- `TallyTrailCore/` – game logic as a Swift package with no UI code: board model, path rules, seeded generator, solver, session state (undo, hints, score), touch-to-path input, daily puzzle days, streak and stored progress. All tunable numbers live in `GameConfig.swift`.
- `TallyTrail/` – the SwiftUI app. Open `TallyTrail.xcodeproj` in Xcode 16 or newer.
- `TallyTrailUITests/` – UI tests that play the tutorial, a full day, practice levels and the archive, and step through the calendar to check the streak.

## Tests

```bash
swift test --package-path TallyTrailCore
```

The same command runs in GitHub Actions on every push that touches the package. Pushes that touch the app also build it on a macOS runner and run the UI tests in the simulator.
