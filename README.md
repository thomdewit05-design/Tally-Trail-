# Tally Trail

A daily number puzzle for iPhone: drag paths over digit tiles so each path adds up to a target number, until the board is empty.

## Layout

- `TallyTrailCore/` – game logic as a Swift package with no UI code: board model, path rules, seeded generator, session state (undo, hints, score).

## Tests

```bash
swift test --package-path TallyTrailCore
```

The same command runs in GitHub Actions on every push that touches the package.
