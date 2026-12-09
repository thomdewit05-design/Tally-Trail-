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

    // MARK: Helpers

    @MainActor
    private func launch(day: Int, reset: Bool, skipTutorial: Bool = true) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-uitestDay", String(day),
            "-uitestReset", reset ? "YES" : "NO",
            "-uitestSkipTutorial", skipTutorial ? "YES" : "NO"
        ]
        app.launch()
        return app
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
        for path in board.solution {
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
