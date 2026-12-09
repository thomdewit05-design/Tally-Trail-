import XCTest
import TallyTrailCore

final class ProgressTests: XCTestCase {
    private let today = PuzzleDay(year: 2026, month: 12, day: 9)
    private let good = BoardResult(stars: 3, seconds: 42)

    private func solveEasy(_ progress: inout PlayerProgress, daysAgo: Int) {
        progress.recordSolved(.daily(day: today.adding(-daysAgo), difficulty: .easy), result: good)
    }

    // MARK: Days

    func testDayIndexMatchesTheCalendar() {
        XCTAssertEqual(PuzzleDay(year: 1970, month: 1, day: 1).index, 0)
        XCTAssertEqual(PuzzleDay(year: 1969, month: 12, day: 31).index, -1)
        XCTAssertEqual(PuzzleDay(year: 2000, month: 2, day: 29).index, 11_016)
        XCTAssertEqual(today.index, 20_796)
    }

    func testComponentsRoundTrip() {
        for index in stride(from: -800, through: 40_000, by: 37) {
            let parts = PuzzleDay(index: index).components
            XCTAssertEqual(PuzzleDay(year: parts.year, month: parts.month, day: parts.day).index, index)
        }
        let parts = today.components
        XCTAssertEqual([parts.year, parts.month, parts.day], [2026, 12, 9])
    }

    func testPuzzleNumberStartsAtOne() {
        XCTAssertEqual(PuzzleDay.first.number, 1)
        XCTAssertEqual(today.number, 343)
    }

    // MARK: Boards per day

    func testDailyBoardsDependOnDateAndLevelOnly() {
        let first = PuzzleID.daily(day: today, difficulty: .easy).makeBoard()
        let again = PuzzleID.daily(day: PuzzleDay(index: today.index), difficulty: .easy).makeBoard()
        let tomorrow = PuzzleID.daily(day: today.adding(1), difficulty: .easy).makeBoard()
        XCTAssertEqual(first, again)
        XCTAssertNotEqual(first.digits, tomorrow.digits)
        XCTAssertEqual(PuzzleID.daily(day: today, difficulty: .hard).makeBoard().rows, 6)
    }

    func testPracticeLevelsUseTheLevelNumberAndGetHarder() {
        XCTAssertEqual(PuzzleID.practice(level: 7).makeBoard(), BoardGenerator.generate(seed: 7, difficulty: .easy))
        XCTAssertEqual(PracticeLevels.difficulty(forLevel: 1), .easy)
        XCTAssertEqual(PracticeLevels.difficulty(forLevel: 10), .easy)
        XCTAssertEqual(PracticeLevels.difficulty(forLevel: 11), .medium)
        XCTAssertEqual(PracticeLevels.difficulty(forLevel: 30), .medium)
        XCTAssertEqual(PracticeLevels.difficulty(forLevel: 31), .hard)
    }

    func testTutorialBoardsAreValidAndSmall() {
        XCTAssertEqual(TutorialBoards.all.count, 3)
        for board in TutorialBoards.all {
            XCTAssertNil(BoardValidator.firstIssue(in: board))
            XCTAssertLessThanOrEqual(board.tileCount, 9)
            XCTAssertEqual(Set(board.targets).count, board.targets.count)
        }
    }

    func testPuzzleKeysAreDistinct() {
        let keys = [
            PuzzleID.daily(day: today, difficulty: .easy).key,
            PuzzleID.daily(day: today, difficulty: .hard).key,
            PuzzleID.daily(day: today.adding(1), difficulty: .easy).key,
            PuzzleID.practice(level: 1).key,
            PuzzleID.tutorial(index: 1).key
        ]
        XCTAssertEqual(Set(keys).count, keys.count)
    }

    // MARK: Streak

    func testStreakCountsDaysInARow() {
        var progress = PlayerProgress()
        XCTAssertEqual(progress.streak(today: today), 0)
        solveEasy(&progress, daysAgo: 2)
        solveEasy(&progress, daysAgo: 1)
        XCTAssertEqual(progress.streak(today: today), 2, "yesterday's streak is still alive")
        solveEasy(&progress, daysAgo: 0)
        XCTAssertEqual(progress.streak(today: today), 3)
        XCTAssertEqual(progress.streak(today: today.adding(1)), 3)
        XCTAssertEqual(progress.streak(today: today.adding(2)), 0)
    }

    func testOnlyTheEasyBoardCountsForTheStreak() {
        var progress = PlayerProgress()
        progress.recordSolved(.daily(day: today, difficulty: .hard), result: good)
        XCTAssertEqual(progress.streak(today: today), 0)
    }

    func testOneMissedDayCanBeRescuedOnce() {
        var progress = PlayerProgress()
        solveEasy(&progress, daysAgo: 3)
        solveEasy(&progress, daysAgo: 2)
        XCTAssertFalse(progress.canRescueStreak(today: today.adding(-1)), "nothing missed yet")
        XCTAssertTrue(progress.canRescueStreak(today: today))
        XCTAssertEqual(progress.streak(today: today), 0)
        progress.rescueStreak(today: today)
        XCTAssertEqual(progress.streak(today: today), 3)
        XCTAssertFalse(progress.canRescueStreak(today: today))
    }

    func testTwoMissedDaysCannotBeRescued() {
        var progress = PlayerProgress()
        solveEasy(&progress, daysAgo: 3)
        XCTAssertFalse(progress.canRescueStreak(today: today))
        progress.rescueStreak(today: today)
        XCTAssertTrue(progress.rescuedDays.isEmpty)
    }

    func testLongestStreakIncludesRescuedDays() {
        var progress = PlayerProgress()
        for daysAgo in [10, 9, 8, 5, 4, 2] {
            solveEasy(&progress, daysAgo: daysAgo)
        }
        XCTAssertEqual(progress.longestStreak, 3)
        progress.rescuedDays.insert(today.adding(-3).index)
        XCTAssertEqual(progress.longestStreak, 4)
    }

    // MARK: Results

    func testDailyResultKeepsTheFirstOutcome() {
        var progress = PlayerProgress()
        let puzzle = PuzzleID.daily(day: today, difficulty: .medium)
        progress.recordSolved(puzzle, result: BoardResult(stars: 1, seconds: 90))
        progress.recordSolved(puzzle, result: good)
        XCTAssertEqual(progress.result(day: today, difficulty: .medium)?.stars, 1)
        XCTAssertEqual(progress.boardsSolved, 1)
    }

    func testNextDailyBoardSkipsSolvedOnes() {
        var progress = PlayerProgress()
        XCTAssertEqual(progress.nextDailyBoard(day: today, after: .easy), .medium)
        progress.recordSolved(.daily(day: today, difficulty: .medium), result: good)
        XCTAssertEqual(progress.nextDailyBoard(day: today, after: .easy), .hard)
        XCTAssertNil(progress.nextDailyBoard(day: today, after: .hard))
        XCTAssertFalse(progress.isDayComplete(today))
    }

    func testPracticeAndTutorialProgress() {
        var progress = PlayerProgress()
        progress.recordSolved(.practice(level: 1), result: good)
        progress.recordSolved(.practice(level: 2), result: good)
        progress.recordSolved(.practice(level: 1), result: good)
        XCTAssertEqual(progress.practiceLevelsCompleted, 2)
        progress.recordSolved(.tutorial(index: 0), result: good)
        XCTAssertFalse(progress.tutorialCompleted)
        progress.recordSolved(.tutorial(index: 2), result: good)
        XCTAssertTrue(progress.tutorialCompleted)
    }

    func testSolvingRemovesTheSavedGame() {
        var progress = PlayerProgress()
        let puzzle = PuzzleID.practice(level: 3)
        progress.saved[puzzle.key] = GameSession(board: puzzle.makeBoard())
        progress.recordSolved(puzzle, result: good)
        XCTAssertNil(progress.saved[puzzle.key])
    }

    // MARK: Archive and hints

    func testArchiveAccess() {
        var progress = PlayerProgress()
        XCTAssertEqual(progress.archiveAccess(for: today, today: today), .unavailable)
        XCTAssertEqual(progress.archiveAccess(for: today.adding(-1), today: today), .open)
        XCTAssertEqual(progress.archiveAccess(for: today.adding(-2), today: today), .locked)
        XCTAssertEqual(progress.archiveAccess(for: today.adding(-30), today: today), .locked)
        XCTAssertEqual(progress.archiveAccess(for: today.adding(-31), today: today), .unavailable)
        progress.unlockArchiveDay(today.adding(-2))
        XCTAssertEqual(progress.archiveAccess(for: today.adding(-2), today: today), .open)
        solveEasy(&progress, daysAgo: 5)
        XCTAssertEqual(progress.archiveAccess(for: today.adding(-5), today: today), .open, "days already played stay open")
    }

    func testOneFreeHintPerDay() {
        var progress = PlayerProgress()
        XCTAssertEqual(progress.freeHintsLeft(today: today), 1)
        progress.useFreeHint(today: today)
        XCTAssertEqual(progress.freeHintsLeft(today: today), 0)
        XCTAssertEqual(progress.freeHintsLeft(today: today.adding(1)), 1)
        progress.useFreeHint(today: today.adding(1))
        XCTAssertEqual(progress.hintsUsedByDay.count, 1)
    }

    // MARK: Statistics, sharing, storage

    func testStats() {
        var progress = PlayerProgress()
        progress.recordSolved(.daily(day: today, difficulty: .easy), result: BoardResult(stars: 3, seconds: 50))
        progress.recordSolved(.daily(day: today, difficulty: .medium), result: BoardResult(stars: 1, seconds: 120))
        progress.recordSolved(.daily(day: today.adding(-1), difficulty: .easy), result: BoardResult(stars: 2, seconds: 30))
        progress.recordSolved(.practice(level: 1), result: good)
        let stats = progress.stats(today: today)
        XCTAssertEqual(stats.daysPlayed, 2)
        XCTAssertEqual(stats.currentStreak, 2)
        XCTAssertEqual(stats.longestStreak, 2)
        XCTAssertEqual(stats.boardsSolved, 4)
        XCTAssertEqual(stats.starCounts, [1, 1, 1])
        XCTAssertEqual(stats.bestSeconds[Difficulty.easy.rawValue], 30)
        XCTAssertEqual(stats.bestSeconds[Difficulty.medium.rawValue], 120)
        XCTAssertNil(stats.bestSeconds[Difficulty.hard.rawValue])
    }

    func testShareTextHasNoSpoilers() {
        var progress = PlayerProgress()
        progress.recordSolved(.daily(day: today, difficulty: .easy), result: good)
        progress.recordSolved(.daily(day: today, difficulty: .medium), result: BoardResult(stars: 1, seconds: 9))
        let text = ShareText.make(day: today, progress: progress, streak: 12)
        XCTAssertEqual(text, "Tally Trail #343\n4×4 ⭐⭐⭐\n5×5 ⭐\n6×6 —\n🔥 12")
        XCTAssertFalse(ShareText.make(day: today, progress: progress, streak: 0).contains("🔥"))
    }

    func testProgressSurvivesEncoding() throws {
        var progress = PlayerProgress()
        solveEasy(&progress, daysAgo: 1)
        progress.rescuedDays.insert(5)
        progress.unlockArchiveDay(today.adding(-4))
        progress.useFreeHint(today: today)
        var session = GameSession(board: PuzzleID.practice(level: 2).makeBoard())
        session.submit(session.board.solution[0])
        progress.saved["practice-2"] = session
        let data = try JSONEncoder().encode(progress)
        XCTAssertEqual(try JSONDecoder().decode(PlayerProgress.self, from: data), progress)
    }

    func testOlderFilesWithMissingFieldsStillLoad() throws {
        let data = Data(#"{"practiceLevelsCompleted": 4}"#.utf8)
        let progress = try JSONDecoder().decode(PlayerProgress.self, from: data)
        XCTAssertEqual(progress.practiceLevelsCompleted, 4)
        XCTAssertFalse(progress.tutorialCompleted)
        XCTAssertTrue(progress.daily.isEmpty)
    }

    func testConfigDefaultsMatchTheBrief() {
        let config = GameConfig.standard
        XCTAssertEqual(config.freeUndosPerBoard, 3)
        XCTAssertEqual(config.undosPerReward, 3)
        XCTAssertEqual(config.freeHintsPerDay, 1)
        XCTAssertEqual(config.archiveLength, 30)
        XCTAssertEqual(config.freeArchiveDays, 1)
    }
}
