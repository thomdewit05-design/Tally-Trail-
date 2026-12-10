import UIKit
import XCTest
import TallyTrailCore

/// Drives the real app in the simulator. Boards are played by tapping the
/// generator's own solution; the calendar is stepped with `-uitestDay`.
final class PlayBoardUITests: XCTestCase {
    /// A fixed "today" (13 December 2026) whose easy board has a known dead end.
    private let baseDay = 20_800

    override func setUp() {
        continueAfterFailure = false
    }

    // MARK: Tests

    @MainActor
    func testTutorialLeadsToHomeScreen() {
        let app = launch(day: baseDay, reset: true, skipTutorial: false)
        for (index, board) in TutorialBoards.all.enumerated() {
            XCTAssertTrue(element("board-tutorial-\(index)", in: app).waitForExistence(timeout: 5))
            if index == 2 {
                saveScreenshot(named: "tutorial")
            }
            play(board, in: app)
        }
        XCTAssertTrue(element("home-streak", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(element("board-tutorial-2", in: app).exists)
    }

    /// A full day of three boards, then the calendar moves on: new boards,
    /// a growing streak, a rescue after one missed day, a reset after more.
    @MainActor
    func testDailyLoopAndStreakAcrossDays() {
        var app = launch(day: baseDay, reset: true)
        XCTAssertEqual(streak(in: app), "0")
        saveScreenshot(named: "home-new")

        let today = PuzzleDay(index: baseDay)
        element("daily-0", in: app).tap()
        for difficulty in Difficulty.allCases {
            let puzzle = PuzzleID.daily(day: today, difficulty: difficulty)
            XCTAssertTrue(element("board-\(puzzle.key)", in: app).waitForExistence(timeout: 10))
            if difficulty == .hard {
                saveScreenshot(named: "board-hard")
            }
            play(puzzle.makeBoard(), in: app)
            XCTAssertTrue(element("win-view", in: app).waitForExistence(timeout: 5), "\(difficulty) not solved")
            if difficulty != .hard {
                XCTAssertFalse(element("win-share", in: app).exists)
                element("win-next", in: app).tap()
            }
        }
        XCTAssertTrue(element("win-share", in: app).exists, "sharing is offered after the third board")
        XCTAssertFalse(element("win-next", in: app).exists)
        saveScreenshot(named: "win-day-complete")
        element("win-done", in: app).tap()
        XCTAssertEqual(streak(in: app), "1")
        XCTAssertTrue(element("share", in: app).exists)
        XCTAssertEqual(element("daily-2", in: app).value as? String, "3 of 3 stars")
        saveScreenshot(named: "home-day-complete")

        // Next day: fresh boards, yesterday's streak still alive.
        app = launch(day: baseDay + 1, reset: false)
        XCTAssertEqual(streak(in: app), "1")
        XCTAssertEqual(element("daily-0", in: app).value as? String, "Not played")
        XCTAssertFalse(element("share", in: app).exists)
        element("daily-0", in: app).tap()
        let nextEasy = PuzzleID.daily(day: today.adding(1), difficulty: .easy)
        XCTAssertTrue(element("board-\(nextEasy.key)", in: app).waitForExistence(timeout: 10))
        play(nextEasy.makeBoard(), in: app)
        XCTAssertTrue(element("win-view", in: app).waitForExistence(timeout: 5))
        element("win-done", in: app).tap()
        XCTAssertEqual(streak(in: app), "2")

        // One day missed: streak gone, but it can be restored once.
        app = launch(day: baseDay + 3, reset: false)
        XCTAssertEqual(streak(in: app), "0")
        saveScreenshot(named: "home-streak-rescue")
        element("streak-rescue", in: app).tap()
        // Two days played plus the restored one.
        XCTAssertEqual(streak(in: app), "3")
        XCTAssertFalse(element("streak-rescue", in: app).exists)

        // Several days missed: nothing to restore.
        app = launch(day: baseDay + 7, reset: false)
        XCTAssertEqual(streak(in: app), "0")
        XCTAssertFalse(element("streak-rescue", in: app).exists)
    }

    /// Undo, a saved game that survives closing the board, the dead-end
    /// warning and starting over.
    @MainActor
    func testUndoSavedGameDeadEndAndStartOver() throws {
        let puzzle = PuzzleID.daily(day: PuzzleDay(index: baseDay), difficulty: .easy)
        let board = puzzle.makeBoard()
        let app = launch(day: baseDay, reset: true)
        element("daily-0", in: app).tap()
        XCTAssertTrue(element("board-\(puzzle.key)", in: app).waitForExistence(timeout: 10))

        let undo = element("undo", in: app)
        XCTAssertFalse(undo.isEnabled)
        play(path: board.solution[0], in: app)
        XCTAssertTrue(undo.isEnabled)
        XCTAssertEqual(undo.value as? String, "3 left")

        // Leave and come back: the move is still there.
        element("game-close", in: app).tap()
        element("daily-0", in: app).tap()
        XCTAssertTrue(element("board-\(puzzle.key)", in: app).waitForExistence(timeout: 10))
        XCTAssertTrue(element("undo", in: app).isEnabled)

        element("undo", in: app).tap()
        XCTAssertFalse(element("undo", in: app).isEnabled)
        XCTAssertEqual(element("undo", in: app).value as? String, "2 left")

        guard let trap = Self.trapMove(on: board) else {
            throw XCTSkip("this board has no dead-end opening of two tiles")
        }
        let warning = element("stuck-message", in: app)
        XCTAssertFalse(warning.exists)
        play(path: trap, in: app)
        XCTAssertTrue(warning.waitForExistence(timeout: 3))
        saveScreenshot(named: "dead-end")

        element("restart", in: app).tap()
        XCTAssertFalse(warning.waitForExistence(timeout: 1))
        XCTAssertFalse(element("restart", in: app).isEnabled)
    }

    @MainActor
    func testHintOutlinesAPathAndTheFreeOneIsUsedUp() {
        let puzzle = PuzzleID.daily(day: PuzzleDay(index: baseDay), difficulty: .easy)
        let board = puzzle.makeBoard()
        let app = launch(day: baseDay, reset: true)
        element("daily-0", in: app).tap()
        XCTAssertTrue(element("board-\(puzzle.key)", in: app).waitForExistence(timeout: 10))

        let hint = element("hint", in: app)
        XCTAssertEqual(hint.value as? String, "Free")
        hint.tap()
        for position in board.solution[0] {
            XCTAssertEqual(tile(position, in: app).value as? String, "Hint")
        }
        XCTAssertEqual(hint.value as? String, "After a video")
        saveScreenshot(named: "hint")

        play(board, in: app)
        XCTAssertTrue(element("win-view", in: app).waitForExistence(timeout: 5))
        element("win-done", in: app).tap()
        XCTAssertEqual(element("daily-0", in: app).value as? String, "1 of 3 stars")
    }

    @MainActor
    func testPracticeLevelsFollowEachOther() {
        let app = launch(day: baseDay, reset: true)
        element("practice", in: app).tap()
        XCTAssertTrue(element("board-practice-1", in: app).waitForExistence(timeout: 10))
        play(PuzzleID.practice(level: 1).makeBoard(), in: app)
        XCTAssertTrue(element("win-view", in: app).waitForExistence(timeout: 5))
        element("win-next", in: app).tap()
        XCTAssertTrue(element("board-practice-2", in: app).waitForExistence(timeout: 10))
        element("game-close", in: app).tap()
        XCTAssertTrue(element("practice", in: app).label.contains("2"))
    }

    @MainActor
    func testArchiveOpensYesterdayAndUnlocksOlderDays() {
        let app = launch(day: baseDay, reset: true)
        element("archive", in: app).tap()
        XCTAssertTrue(element("archive-1", in: app).waitForExistence(timeout: 5))
        XCTAssertEqual(element("archive-2", in: app).value as? String, "Opens after a video")
        saveScreenshot(named: "archive")

        element("archive-1", in: app).tap()
        XCTAssertTrue(element("daily-0", in: app).waitForExistence(timeout: 5))
        app.navigationBars.buttons.firstMatch.tap()

        element("archive-2", in: app).tap()
        XCTAssertTrue(element("daily-0", in: app).waitForExistence(timeout: 5))
        element("daily-0", in: app).tap()
        let older = PuzzleID.daily(day: PuzzleDay(index: baseDay - 2), difficulty: .easy)
        XCTAssertTrue(element("board-\(older.key)", in: app).waitForExistence(timeout: 10))
    }

    // MARK: Languages

    /// Starts the app in every language it ships in, checks that the home
    /// screen and a board appear with translated text, and keeps a
    /// screenshot of each. In Arabic (right to left) a whole board is
    /// played, to prove the board itself is not mirrored.
    @MainActor
    func testEveryLanguageShowsHomeAndBoard() {
        let languages = ["nl", "es", "fr", "de", "pt-BR", "it", "ru", "ja", "ko", "zh-Hans", "zh-Hant", "hi", "ar", "id", "tr"]
        let puzzle = PuzzleID.practice(level: 1)
        for language in languages {
            let app = launch(day: baseDay, reset: true, language: language)
            let practice = element("practice", in: app)
            XCTAssertTrue(practice.waitForExistence(timeout: 10), "\(language): no home screen")
            XCTAssertFalse(practice.label.contains("Practice"), "\(language): home screen is still English")
            saveScreenshot(named: "language-\(language)-home")
            practice.tap()
            XCTAssertTrue(element("board-\(puzzle.key)", in: app).waitForExistence(timeout: 10), "\(language): no board")
            XCTAssertFalse(element("undo", in: app).label.contains("Undo"), "\(language): board is still English")
            saveScreenshot(named: "language-\(language)-board")
            if language == "ar" {
                let first = tile(Position(row: 0, column: 0), in: app)
                let last = tile(Position(row: 0, column: 3), in: app)
                XCTAssertLessThan(first.frame.minX, last.frame.minX, "board is mirrored in Arabic")
                play(puzzle.makeBoard(), in: app)
                XCTAssertTrue(element("win-view", in: app).waitForExistence(timeout: 5), "Arabic board not solved")
                saveScreenshot(named: "language-ar-win")
            }
            app.terminate()
        }
    }

    // MARK: iPad

    /// On an iPad in landscape the whole board and the buttons must still
    /// fit on screen, and a board must be playable. Skipped on iPhone,
    /// which is portrait only.
    @MainActor
    func testIPadLandscapeKeepsTheBoardPlayable() throws {
        guard UIDevice.current.userInterfaceIdiom == .pad else {
            throw XCTSkip("iPad only")
        }
        XCUIDevice.shared.orientation = .landscapeLeft
        defer { XCUIDevice.shared.orientation = .portrait }
        let puzzle = PuzzleID.daily(day: PuzzleDay(index: baseDay), difficulty: .hard)
        let app = launch(day: baseDay, reset: true, ads: "stub", boardsSolved: 3)
        element("daily-2", in: app).tap()
        let board = element("board-\(puzzle.key)", in: app)
        XCTAssertTrue(board.waitForExistence(timeout: 10))
        let window = app.windows.firstMatch.frame
        XCTAssertGreaterThan(window.width, window.height, "not in landscape")
        let banner = element("ad-banner", in: app)
        XCTAssertTrue(banner.waitForExistence(timeout: 5))
        for part in [board, element("undo", in: app), element("target-0", in: app), banner] {
            XCTAssertTrue(window.contains(part.frame), "\(part.identifier) falls outside the screen: \(part.frame)")
        }
        XCTAssertGreaterThanOrEqual(banner.frame.minY, element("undo", in: app).frame.maxY)
        XCTAssertGreaterThan(tile(Position(row: 0, column: 0), in: app).frame.width, 40, "tiles too small to tap")
        saveScreenshot(named: "ipad-landscape-board")
        play(puzzle.makeBoard(), in: app)
        XCTAssertTrue(element("win-view", in: app).waitForExistence(timeout: 5))
        saveScreenshot(named: "ipad-landscape-win")
    }

    // MARK: Store screenshots

    /// Takes the pictures for the App Store page in every language: a board
    /// in play, the hardest board, the result, the home screen after a full
    /// day with a three-day streak, and the archive. Only runs when
    /// TT_STORE_SHOTS is set; it is not a test of the app.
    @MainActor
    func testStoreScreenshots() throws {
        guard ProcessInfo.processInfo.environment["TT_STORE_SHOTS"] != nil else {
            throw XCTSkip("Only for making App Store pictures")
        }
        var languages = ["en", "nl", "es", "fr", "de", "pt-BR", "it", "ru", "ja", "ko", "zh-Hans", "zh-Hant", "hi", "ar", "id", "tr"]
        // TT_STORE_LANGUAGES=it,ru redoes only those languages.
        if let only = ProcessInfo.processInfo.environment["TT_STORE_LANGUAGES"], !only.isEmpty {
            languages = only.split(separator: ",").map(String.init)
        }
        let today = PuzzleDay(index: baseDay)
        for language in languages {
            // Two earlier days, so today's home screen shows a streak of three.
            for daysAgo in [2, 1] {
                let app = launch(day: baseDay - daysAgo, reset: daysAgo == 2, language: language)
                XCTAssertTrue(element("daily-0", in: app).waitForExistence(timeout: 15), "\(language): no home screen")
                element("daily-0", in: app).tap()
                for difficulty in Difficulty.allCases {
                    let puzzle = PuzzleID.daily(day: today.adding(-daysAgo), difficulty: difficulty)
                    XCTAssertTrue(element("board-\(puzzle.key)", in: app).waitForExistence(timeout: 10))
                    play(puzzle.makeBoard(), in: app)
                    XCTAssertTrue(element("win-view", in: app).waitForExistence(timeout: 5))
                    element(difficulty == .hard ? "win-done" : "win-next", in: app).tap()
                }
                XCTAssertTrue(element("home-streak", in: app).waitForExistence(timeout: 5))
                app.terminate()
            }

            let app = launch(day: baseDay, reset: false, language: language)
            XCTAssertTrue(element("daily-0", in: app).waitForExistence(timeout: 15))
            element("daily-0", in: app).tap()
            for difficulty in Difficulty.allCases {
                let puzzle = PuzzleID.daily(day: today, difficulty: difficulty)
                XCTAssertTrue(element("board-\(puzzle.key)", in: app).waitForExistence(timeout: 10))
                let solution = puzzle.makeBoard().solution
                if difficulty == .easy {
                    play(solution, in: app)
                } else {
                    // Clear part of the board, then leave a path half drawn.
                    let cleared = difficulty == .medium ? solution.count / 2 : 1
                    play(Array(solution[..<cleared]), in: app)
                    for position in solution[cleared] {
                        tile(position, in: app).tap()
                    }
                    saveScreenshot(named: "\(language)-\(difficulty == .medium ? "board" : "hard")")
                    tile(solution[cleared][solution[cleared].count - 1], in: app).tap()
                    play(Array(solution[(cleared + 1)...]), in: app)
                }
                XCTAssertTrue(element("win-view", in: app).waitForExistence(timeout: 5), "\(language): \(difficulty) not solved")
                if difficulty == .hard {
                    saveScreenshot(named: "\(language)-win")
                    // The tap is sometimes lost while the result slides in.
                    for _ in 0..<5 where element("win-view", in: app).exists {
                        element("win-done", in: app).tap()
                        sleep(1)
                    }
                    XCTAssertFalse(element("win-view", in: app).exists, "\(language): result screen stays open")
                } else {
                    element("win-next", in: app).tap()
                }
            }
            XCTAssertEqual(streak(in: app), "3")
            saveScreenshot(named: "\(language)-home")
            element("archive", in: app).tap()
            XCTAssertTrue(element("archive-1", in: app).waitForExistence(timeout: 5))
            saveScreenshot(named: "\(language)-archive")
            app.terminate()
        }
    }

    // MARK: Advertising

    /// No ads in the tutorial and on the first three boards; then a banner
    /// under the buttons and an interstitial after every second practice
    /// board, never within ninety seconds of the previous one.
    @MainActor
    func testBannerAndPracticeInterstitialFollowTheLimits() {
        let app = launch(day: baseDay, reset: true, skipTutorial: false, ads: "stub")
        for (index, board) in TutorialBoards.all.enumerated() {
            XCTAssertTrue(element("board-tutorial-\(index)", in: app).waitForExistence(timeout: 5))
            XCTAssertFalse(element("ad-banner", in: app).exists, "banner in the tutorial")
            play(board, in: app)
        }
        XCTAssertTrue(element("practice", in: app).waitForExistence(timeout: 5))
        element("practice", in: app).tap()

        let banner = element("ad-banner", in: app)
        let interstitial = element("ad-interstitial", in: app)
        for level in 1...3 {
            XCTAssertTrue(element("board-practice-\(level)", in: app).waitForExistence(timeout: 10))
            XCTAssertFalse(banner.exists, "banner on board \(level)")
            solvePractice(level, in: app)
            element("win-next", in: app).tap()
            XCTAssertFalse(interstitial.waitForExistence(timeout: 1), "interstitial after board \(level)")
        }

        // Fourth board: the banner is there, below the buttons and the board.
        XCTAssertTrue(element("board-practice-4", in: app).waitForExistence(timeout: 10))
        XCTAssertTrue(banner.waitForExistence(timeout: 5))
        XCTAssertGreaterThanOrEqual(banner.frame.minY, element("undo", in: app).frame.maxY)
        XCTAssertGreaterThanOrEqual(banner.frame.minY, element("board-practice-4", in: app).frame.maxY)
        saveScreenshot(named: "banner")

        // The interstitial waits for the player to leave the result screen.
        solvePractice(4, in: app)
        XCTAssertFalse(interstitial.exists, "interstitial over the result screen")
        element("win-next", in: app).tap()
        XCTAssertTrue(interstitial.waitForExistence(timeout: 5))
        saveScreenshot(named: "interstitial")
        element("ad-close", in: app).tap()

        // Board 5: only one board since the last interstitial.
        solvePractice(5, in: app)
        element("win-next", in: app).tap()
        XCTAssertFalse(interstitial.waitForExistence(timeout: 1))

        // Board 6: two boards since, but less than ninety seconds.
        solvePractice(6, in: app)
        element("win-next", in: app).tap()
        XCTAssertFalse(interstitial.waitForExistence(timeout: 1))
        XCTAssertTrue(element("board-practice-7", in: app).waitForExistence(timeout: 10))
    }

    /// One interstitial after the third daily board, and only once the
    /// result screen is left.
    @MainActor
    func testDailyInterstitialComesAfterTheThirdBoardAndTheResultScreen() {
        let app = launch(day: baseDay, reset: true, ads: "stub", boardsSolved: 3)
        let today = PuzzleDay(index: baseDay)
        let interstitial = element("ad-interstitial", in: app)
        element("daily-0", in: app).tap()
        for difficulty in Difficulty.allCases {
            let puzzle = PuzzleID.daily(day: today, difficulty: difficulty)
            XCTAssertTrue(element("board-\(puzzle.key)", in: app).waitForExistence(timeout: 10))
            XCTAssertFalse(interstitial.exists, "interstitial before or during a board")
            play(puzzle.makeBoard(), in: app)
            XCTAssertTrue(element("win-view", in: app).waitForExistence(timeout: 5))
            XCTAssertFalse(interstitial.exists, "interstitial over the result screen")
            if difficulty != .hard {
                element("win-next", in: app).tap()
                XCTAssertFalse(interstitial.waitForExistence(timeout: 1), "interstitial after \(difficulty)")
            }
        }
        element("win-done", in: app).tap()
        XCTAssertTrue(interstitial.waitForExistence(timeout: 5))
        element("ad-close", in: app).tap()
        XCTAssertEqual(streak(in: app), "1")

        // The settings screen reopens the privacy choices.
        element("settings", in: app).tap()
        XCTAssertTrue(element("privacy-options", in: app).waitForExistence(timeout: 5))
        saveScreenshot(named: "settings")
        element("privacy-options", in: app).tap()
        XCTAssertTrue(element("ad-privacy", in: app).waitForExistence(timeout: 5))
        element("ad-close", in: app).tap()
    }

    /// Hint, extra undos, streak rescue and an archive day each play a
    /// rewarded video first and give the reward after it.
    @MainActor
    func testRewardedVideosGiveTheirRewards() {
        let puzzle = PuzzleID.daily(day: PuzzleDay(index: baseDay), difficulty: .easy)
        let board = puzzle.makeBoard()
        var app = launch(day: baseDay, reset: true, ads: "stub")
        let rewarded = element("ad-rewarded", in: app)
        element("daily-0", in: app).tap()
        XCTAssertTrue(element("board-\(puzzle.key)", in: app).waitForExistence(timeout: 10))

        // Hint: the first one today is free, the second needs a video.
        element("hint", in: app).tap()
        XCTAssertFalse(rewarded.exists)
        play(path: board.solution[0], in: app)
        XCTAssertEqual(hintedTiles(in: app), 0)
        element("hint", in: app).tap()
        XCTAssertTrue(rewarded.waitForExistence(timeout: 5))
        XCTAssertEqual(hintedTiles(in: app), 0, "hint shown before the video ended")
        saveScreenshot(named: "rewarded")
        element("ad-close", in: app).tap()
        XCTAssertTrue(element("hint", in: app).waitForExistence(timeout: 5))
        XCTAssertGreaterThan(hintedTiles(in: app), 0)

        // Undo: three free ones, then three more after a video.
        let undo = element("undo", in: app)
        undo.tap()
        for _ in 0..<2 {
            play(path: board.solution[0], in: app)
            undo.tap()
        }
        play(path: board.solution[0], in: app)
        XCTAssertEqual(undo.value as? String, "3 more after a video")
        undo.tap()
        XCTAssertTrue(rewarded.waitForExistence(timeout: 5))
        element("ad-close", in: app).tap()
        XCTAssertTrue(undo.waitForExistence(timeout: 5))
        XCTAssertEqual(undo.value as? String, "3 left")
        play(Array(board.solution.dropFirst()), in: app)
        XCTAssertTrue(element("win-view", in: app).waitForExistence(timeout: 5))
        element("win-done", in: app).tap()

        // Archive: a day older than yesterday opens after a video.
        element("archive", in: app).tap()
        XCTAssertTrue(element("archive-2", in: app).waitForExistence(timeout: 5))
        element("archive-2", in: app).tap()
        XCTAssertTrue(element("ad-rewarded", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(element("daily-0", in: app).exists)
        element("ad-close", in: app).tap()
        XCTAssertTrue(element("daily-0", in: app).waitForExistence(timeout: 5))

        // Streak rescue, two days later.
        app = launch(day: baseDay + 2, reset: false, ads: "stub")
        XCTAssertEqual(streak(in: app), "0")
        element("streak-rescue", in: app).tap()
        XCTAssertTrue(element("ad-rewarded", in: app).waitForExistence(timeout: 5))
        element("ad-close", in: app).tap()
        XCTAssertEqual(streak(in: app), "2")
    }

    /// Without a network no ad loads: the game carries on, and a rewarded
    /// button gives a short message and no reward.
    @MainActor
    func testGameCarriesOnWhenAdsFailToLoad() {
        let puzzle = PuzzleID.daily(day: PuzzleDay(index: baseDay), difficulty: .easy)
        let board = puzzle.makeBoard()
        let app = launch(day: baseDay, reset: true, ads: "fail", boardsSolved: 5)
        element("daily-0", in: app).tap()
        XCTAssertTrue(element("board-\(puzzle.key)", in: app).waitForExistence(timeout: 10))
        XCTAssertFalse(element("ad-banner", in: app).exists)

        element("hint", in: app).tap()
        play(path: board.solution[0], in: app)
        element("hint", in: app).tap()
        XCTAssertTrue(element("notice", in: app).waitForExistence(timeout: 5))
        XCTAssertEqual(hintedTiles(in: app), 0, "reward given without a video")
        saveScreenshot(named: "no-video")

        play(Array(board.solution.dropFirst()), in: app)
        XCTAssertTrue(element("win-view", in: app).waitForExistence(timeout: 5))
        element("win-done", in: app).tap()
        XCTAssertEqual(streak(in: app), "1")

        element("archive", in: app).tap()
        XCTAssertTrue(element("archive-2", in: app).waitForExistence(timeout: 5))
        element("archive-2", in: app).tap()
        XCTAssertTrue(element("notice", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(element("daily-0", in: app).exists, "archive day opened without a video")
    }

    /// Launches with the real ad SDK: consent request, Apple's tracking
    /// question, SDK start. The app must stay playable whatever the ad
    /// servers answer.
    @MainActor
    func testRealAdSDKStartsAndTheGameStaysPlayable() {
        let app = launch(day: baseDay, reset: true, ads: nil, boardsSolved: 3)
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        XCTAssertTrue(element("home-streak", in: app).waitForExistence(timeout: 10))
        // In this order: Google's own explanation (shown for the test app
        // ID), then Apple's tracking question. Answer each as it shows up.
        let practice = element("practice", in: app)
        var explained = false
        var asked = false
        let deadline = Date().addingTimeInterval(45)
        while Date() < deadline, !asked {
            let explanation = app.webViews.buttons["Continue"]
            if !explained, explanation.exists {
                saveScreenshot(named: "consent-explanation")
                explanation.tap()
                explained = true
                continue
            }
            let candidates = [
                springboard.buttons["Ask App Not to Track"],
                app.buttons["Ask App Not to Track"],
                springboard.alerts.buttons.firstMatch,
                app.alerts.buttons.firstMatch
            ]
            if let button = candidates.first(where: { $0.exists }) {
                saveScreenshot(named: "tracking-question")
                button.tap()
                asked = true
            } else {
                Thread.sleep(forTimeInterval: 0.5)
            }
        }
        print("TT-ATT explanation shown: \(explained)")
        print("TT-ATT tracking question answered: \(asked)")
        if !practice.isHittable {
            saveScreenshot(named: "real-sdk-blocked")
            print("TT-DEBUG app: \(app.debugDescription.suffix(3000))")
            print("TT-DEBUG springboard alerts: \(springboard.alerts.count), buttons: \(springboard.buttons.allElementsBoundByIndex.prefix(12).map(\.label))")
        }
        XCTAssertTrue(element("home-streak", in: app).waitForExistence(timeout: 10))
        element("practice", in: app).tap()
        solvePractice(1, in: app)
        saveScreenshot(named: "real-sdk-board")
        element("win-done", in: app).tap()
        XCTAssertTrue(element("home-streak", in: app).waitForExistence(timeout: 10))
    }

    // MARK: Helpers

    /// `ads` picks the stand-in for the ad SDK (`instant`, `stub`, `fail`);
    /// nil runs the real SDK. `boardsSolved` skips the ad-free start.
    @MainActor
    private func launch(
        day: Int, reset: Bool, skipTutorial: Bool = true, ads: String? = "instant", boardsSolved: Int? = nil,
        language: String? = nil
    ) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-uitestDay", String(day),
            "-uitestReset", reset ? "YES" : "NO",
            "-uitestSkipTutorial", skipTutorial ? "YES" : "NO"
        ]
        if let ads {
            app.launchArguments += ["-uitestAds", ads]
        }
        if let language {
            app.launchArguments += ["-AppleLanguages", "(\(language))"]
        }
        if let boardsSolved {
            app.launchArguments += ["-uitestBoardsSolved", String(boardsSolved)]
        }
        app.launch()
        return app
    }

    /// Solves a practice level and leaves the result screen showing.
    @MainActor
    private func solvePractice(_ level: Int, in app: XCUIApplication) {
        XCTAssertTrue(element("board-practice-\(level)", in: app).waitForExistence(timeout: 10), "level \(level) not shown")
        play(PuzzleID.practice(level: level).makeBoard(), in: app)
        XCTAssertTrue(element("win-view", in: app).waitForExistence(timeout: 5), "level \(level) not solved")
    }

    @MainActor
    private func hintedTiles(in app: XCUIApplication) -> Int {
        app.descendants(matching: .any).matching(NSPredicate(format: "value == %@", "Hint")).count
    }

    @MainActor
    private func element(_ identifier: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(identifier: identifier).firstMatch
    }

    @MainActor
    private func tile(_ position: Position, in app: XCUIApplication) -> XCUIElement {
        element("tile-\(position.row)-\(position.column)", in: app)
    }

    @MainActor
    private func streak(in app: XCUIApplication) -> String? {
        let streak = element("home-streak", in: app)
        XCTAssertTrue(streak.waitForExistence(timeout: 10))
        return streak.value as? String
    }

    @MainActor
    private func play(_ board: Board, in app: XCUIApplication) {
        play(board.solution, in: app)
    }

    @MainActor
    private func play(_ paths: [[Position]], in app: XCUIApplication) {
        for path in paths {
            play(path: path, in: app)
        }
    }

    /// Taps the tiles in order; a second tap on the last one submits the path.
    @MainActor
    private func play(path: [Position], in app: XCUIApplication) {
        for position in path {
            tile(position, in: app).tap()
        }
        tile(path[path.count - 1], in: app).tap()
    }

    /// A pair of neighbouring tiles that matches a target but strands the rest.
    private static func trapMove(on board: Board) -> [Position]? {
        for start in board.allPositions {
            let neighbours = [
                Position(row: start.row, column: start.column + 1),
                Position(row: start.row + 1, column: start.column)
            ]
            for next in neighbours where board.contains(next) {
                var session = GameSession(board: board)
                if case .cleared = session.submit([start, next]), session.isStuck() {
                    return [start, next]
                }
            }
        }
        return nil
    }

    /// Attaches a screenshot to the test report and, when TT_SHOT_DIR is set,
    /// also writes it there so CI can upload it.
    @MainActor
    private func saveScreenshot(named name: String) {
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)

        guard let directory = ProcessInfo.processInfo.environment["TT_SHOT_DIR"] else { return }
        let folder = URL(fileURLWithPath: directory, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? screenshot.pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
    }
}
