# Tally Trail

A daily number puzzle for iPhone and iPad: drag paths over digit tiles so each path adds up to a target number, until the board is empty.

## Layout

- `TallyTrailCore/` – game logic as a Swift package with no UI code: board model, path rules, seeded generator, solver, session state (undo, hints, score), touch-to-path input, daily puzzle days, streak and stored progress. All tunable numbers live in `GameConfig.swift`.
- `TallyTrail/` – the SwiftUI app. Open `TallyTrail.xcodeproj` in Xcode 26.2 or newer (the minimum of the Google Mobile Ads SDK).
- `TallyTrailUITests/` – UI tests that play the tutorial, a full day, practice levels and the archive, and step through the calendar to check the streak.

## Tests

```bash
swift test --package-path TallyTrailCore
```

The same command runs in GitHub Actions on every push that touches the package. Pushes that touch the app also build it on a macOS runner and run the UI tests in the simulator.

## Advertising

- All ad code sits behind the `AdService` protocol in `TallyTrail/Ads/`. `AdMobAdService.swift` is the only file that imports the Google Mobile Ads and UMP SDKs (added with Swift Package Manager).
- When and how often ads appear is decided by `AdPolicy` in the core package; the numbers are in `GameConfig.swift`.
- The live ad unit IDs are in `TallyTrail/Ads/AdUnitIDs.plist`, the AdMob app ID in the build setting `ADMOB_APP_ID` of the TallyTrail target. The live units are only used in the App Store version; debug builds and TestFlight builds show Google's test ads (`AdUnitIDs.usesLiveAds`).
- Order before the first ad: Google's consent form (UMP, where required), then Apple's tracking question, then the SDK starts. This begins after the tutorial.
- UI tests replace the SDK with `StubAdService` through the launch argument `-uitestAds instant|stub|fail`.

## Languages

English is the base language. The app is also translated into Dutch, Spanish, French, German, Portuguese (Brazil), Italian, Russian, Japanese, Korean, Chinese (Simplified and Traditional), Hindi, Arabic, Indonesian and Turkish. All texts are in `TallyTrail/Localizable.xcstrings`; `Scripts/check_strings.py` checks that none is missing. The board and the targets stay left to right in every language.
