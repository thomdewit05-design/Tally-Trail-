import Foundation
import TallyTrailCore

/// Switches that UI tests pass on the command line, for example
/// `-uitestDay 20800 -uitestReset YES`. All are off in normal use.
struct LaunchOptions {
    /// Pretend today is this day, so tests can step through the calendar.
    var fixedDay: PuzzleDay?
    /// Start from an empty progress file.
    var resetProgress = false
    /// Start as if the tutorial was already played.
    var skipTutorial = false
    /// Replace the ad SDK by a stand-in: `instant`, `stub` or `fail`.
    var stubAds: StubAdService.Mode?
    /// Pretend this many boards were already solved, to skip the ad-free start.
    var boardsSolved: Int?

    static var current: LaunchOptions {
        let defaults = UserDefaults.standard
        var options = LaunchOptions()
        if let day = defaults.string(forKey: "uitestDay").flatMap(Int.init) {
            options.fixedDay = PuzzleDay(index: day)
        }
        options.resetProgress = defaults.bool(forKey: "uitestReset")
        options.skipTutorial = defaults.bool(forKey: "uitestSkipTutorial")
        options.stubAds = defaults.string(forKey: "uitestAds").flatMap(StubAdService.Mode.init(rawValue:))
        options.boardsSolved = defaults.string(forKey: "uitestBoardsSolved").flatMap(Int.init)
        return options
    }
}
