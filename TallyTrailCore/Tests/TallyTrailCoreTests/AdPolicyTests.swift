import XCTest
import TallyTrailCore

final class AdPolicyTests: XCTestCase {
    private let today = PuzzleDay(year: 2026, month: 12, day: 9)
    private let good = BoardResult(stars: 3, seconds: 42)
    private let config = GameConfig.standard

    /// A player who finished the tutorial and solved `boards` practice boards.
    private func player(practiceBoards boards: Int) -> PlayerProgress {
        var progress = PlayerProgress()
        progress.tutorialCompleted = true
        for level in 0..<boards {
            progress.recordSolved(.practice(level: level + 1), result: good)
        }
        return progress
    }

    private func due(_ puzzle: PuzzleID, _ progress: PlayerProgress, now: Double = 1_000, newly: Bool = true) -> Bool {
        AdPolicy.interstitialDue(after: puzzle, newlySolved: newly, progress: progress, today: today, now: now, config: config)
    }

    /// Solves the next practice board and reports whether an interstitial
    /// follows; if so it is recorded as shown.
    private func solveNextPractice(_ progress: inout PlayerProgress, now: Double) -> Bool {
        let puzzle = PuzzleID.practice(level: progress.practiceLevelsCompleted + 1)
        let newly = progress.recordSolved(puzzle, result: good)
        let shown = due(puzzle, progress, now: now, newly: newly)
        if shown {
            progress.noteInterstitialShown(after: puzzle, today: today, now: now)
        }
        return shown
    }

    // MARK: Numbers from the brief

    func testConfigHoldsTheNumbersFromTheBrief() {
        XCTAssertTrue(config.showsBanner)
        XCTAssertEqual(config.adFreeBoardsAfterInstall, 3)
        XCTAssertEqual(config.practiceBoardsPerInterstitial, 2)
        XCTAssertEqual(config.minSecondsBetweenInterstitials, 90)
        XCTAssertEqual(config.dailyInterstitialsPerDay, 1)
    }

    // MARK: Banner

    func testNoBannerInTheTutorial() {
        var progress = player(practiceBoards: 10)
        XCTAssertFalse(AdPolicy.showsBanner(on: .tutorial(index: 0), progress: progress))
        progress.tutorialCompleted = false
        XCTAssertFalse(AdPolicy.showsBanner(on: .practice(level: 11), progress: progress))
    }

    func testNoBannerOnTheFirstThreeBoards() {
        for solved in 0..<3 {
            XCTAssertFalse(AdPolicy.showsBanner(on: .practice(level: solved + 1), progress: player(practiceBoards: solved)))
        }
        XCTAssertTrue(AdPolicy.showsBanner(on: .practice(level: 4), progress: player(practiceBoards: 3)))
        XCTAssertTrue(AdPolicy.showsBanner(on: .daily(day: today, difficulty: .easy), progress: player(practiceBoards: 3)))
    }

    func testBannerCanBeSwitchedOffInTheConfig() {
        var config = GameConfig()
        config.showsBanner = false
        XCTAssertFalse(AdPolicy.showsBanner(on: .practice(level: 4), progress: player(practiceBoards: 3), config: config))
    }

    func testNoBannerAfterThePurchase() {
        var progress = player(practiceBoards: 3)
        progress.ads.adsRemoved = true
        XCTAssertFalse(AdPolicy.showsBanner(on: .practice(level: 4), progress: progress))
    }

    // MARK: Interstitial after practice boards

    func testPracticeInterstitialAfterEverySecondBoardOnceTheFirstThreeAreDone() {
        var progress = player(practiceBoards: 0)
        var shown: [Int] = []
        for board in 1...9 {
            // Far enough apart that the time rule never interferes.
            if solveNextPractice(&progress, now: Double(board) * 1_000) {
                shown.append(board)
            }
        }
        // Boards 1 to 3 are ad-free; then every second board.
        XCTAssertEqual(shown, [4, 6, 8])
    }

    func testPracticeInterstitialWaitsNinetySeconds() {
        var progress = player(practiceBoards: 3)
        XCTAssertTrue(solveNextPractice(&progress, now: 1_000))     // board 4
        XCTAssertFalse(solveNextPractice(&progress, now: 1_020))    // board 5: only one since
        XCTAssertFalse(solveNextPractice(&progress, now: 1_089.9))  // board 6: two since, but too soon
        XCTAssertTrue(solveNextPractice(&progress, now: 1_090))     // board 7: shown as soon as allowed
        XCTAssertFalse(solveNextPractice(&progress, now: 1_500))    // board 8: counter started again
    }

    func testAFailedInterstitialIsNotCounted() {
        var progress = player(practiceBoards: 3)
        let puzzle = PuzzleID.practice(level: 4)
        progress.recordSolved(puzzle, result: good)
        XCTAssertTrue(due(puzzle, progress))
        // Nothing was shown, so nothing is noted: the next board asks again.
        let next = PuzzleID.practice(level: 5)
        progress.recordSolved(next, result: good)
        XCTAssertTrue(due(next, progress, now: 1_001))
    }

    // MARK: Interstitial after the daily set

    private func solveDaily(_ progress: inout PlayerProgress, day: PuzzleDay, _ difficulty: Difficulty, now: Double = 1_000) -> Bool {
        let puzzle = PuzzleID.daily(day: day, difficulty: difficulty)
        let newly = progress.recordSolved(puzzle, result: good)
        let shown = due(puzzle, progress, now: now, newly: newly)
        if shown {
            progress.noteInterstitialShown(after: puzzle, today: today, now: now)
        }
        return shown
    }

    func testDailyInterstitialOnlyAfterTheThirdBoard() {
        var progress = player(practiceBoards: 3)
        XCTAssertFalse(solveDaily(&progress, day: today, .easy))
        XCTAssertFalse(solveDaily(&progress, day: today, .medium))
        XCTAssertTrue(solveDaily(&progress, day: today, .hard))
    }

    func testDailyInterstitialDoesNotDependOnTheOrderOfTheBoards() {
        var progress = player(practiceBoards: 3)
        XCTAssertFalse(solveDaily(&progress, day: today, .hard))
        XCTAssertFalse(solveDaily(&progress, day: today, .easy))
        XCTAssertTrue(solveDaily(&progress, day: today, .medium))
    }

    func testDailyInterstitialOncePerCalendarDay() {
        var progress = player(practiceBoards: 3)
        for difficulty in Difficulty.allCases {
            _ = solveDaily(&progress, day: today, difficulty)
        }
        XCTAssertEqual(progress.ads.dailyInterstitialsShown, 1)
        // An archive day finished on the same calendar day gets none.
        let yesterday = today.adding(-1)
        for difficulty in Difficulty.allCases {
            XCTAssertFalse(solveDaily(&progress, day: yesterday, difficulty))
        }
        // Replaying a solved board gets none either.
        XCTAssertFalse(solveDaily(&progress, day: today, .hard))
    }

    func testDailyInterstitialComesBackTheNextDay() {
        var progress = player(practiceBoards: 3)
        for difficulty in Difficulty.allCases {
            _ = solveDaily(&progress, day: today, difficulty)
        }
        let tomorrow = today.adding(1)
        let puzzle = PuzzleID.daily(day: tomorrow, difficulty: .hard)
        for difficulty in Difficulty.allCases {
            progress.recordSolved(.daily(day: tomorrow, difficulty: difficulty), result: good)
        }
        XCTAssertTrue(AdPolicy.interstitialDue(after: puzzle, newlySolved: true, progress: progress, today: tomorrow, now: 90_000))
    }

    func testNoInterstitialWhenTheDailySetIsTheFirstThreeBoards() {
        var progress = player(practiceBoards: 0)
        XCTAssertFalse(solveDaily(&progress, day: today, .easy))
        XCTAssertFalse(solveDaily(&progress, day: today, .medium))
        XCTAssertFalse(solveDaily(&progress, day: today, .hard))
    }

    // MARK: Never

    func testNoInterstitialAfterTutorialBoardsOrAfterThePurchase() {
        var progress = player(practiceBoards: 5)
        XCTAssertFalse(due(.tutorial(index: 2), progress))
        XCTAssertTrue(due(.practice(level: 5), progress))
        progress.ads.adsRemoved = true
        XCTAssertFalse(due(.practice(level: 5), progress))
    }

    // MARK: Metrics and storage

    func testMetricsCountBoardsImpressionsAndTaps() {
        var progress = player(practiceBoards: 4)
        progress.metrics.noteSession()
        progress.metrics.noteSession()
        XCTAssertEqual(progress.metrics.boardsPerSession, 2)

        progress.metrics.noteImpression(.banner, on: today)
        progress.metrics.noteImpression(.banner, on: today)
        progress.metrics.noteImpression(.rewarded, on: today)
        progress.metrics.noteImpression(.interstitial, on: today)
        progress.metrics.noteRewardedTap("hint", on: today)
        progress.metrics.noteRewardedTap("undos", on: today)
        XCTAssertEqual(progress.metrics.impressions(of: .banner, on: today), 2)
        XCTAssertEqual(progress.metrics.impressions(of: .interstitial, on: today), 1)
        XCTAssertEqual(progress.metrics.impressions(of: .rewarded, on: today), 1)
        XCTAssertEqual(progress.metrics.impressions(of: .banner, on: today.adding(-1)), 0)
        XCTAssertEqual(progress.metrics.rewardedTaps(on: today), 2)

        // Old days are dropped so the file stays small.
        progress.metrics.noteImpression(.banner, on: today.adding(AdMetrics.daysKept))
        XCTAssertEqual(progress.metrics.impressions(of: .banner, on: today), 0)
    }

    func testAdStateSurvivesSavingAndOldFilesStillLoad() throws {
        var progress = player(practiceBoards: 4)
        progress.noteInterstitialShown(after: .practice(level: 4), today: today, now: 77)
        progress.ads.adsRemoved = true
        let data = try JSONEncoder().encode(progress)
        XCTAssertEqual(try JSONDecoder().decode(PlayerProgress.self, from: data), progress)

        let old = try JSONDecoder().decode(PlayerProgress.self, from: Data(#"{"boardsSolved":7}"#.utf8))
        XCTAssertEqual(old.boardsSolved, 7)
        XCTAssertEqual(old.ads, AdState())
        XCTAssertEqual(old.metrics, AdMetrics())
    }
}
