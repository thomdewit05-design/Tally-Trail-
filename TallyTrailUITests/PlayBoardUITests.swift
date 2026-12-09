import XCTest
import TallyTrailCore

/// Plays one board of every level from start to win screen by tapping the
/// generator's own solution.
final class PlayBoardUITests: XCTestCase {
    private let seed: UInt64 = 42

    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testEveryLevelIsPlayableToTheEnd() {
        let app = XCUIApplication()
        app.launchArguments += ["-uitestSeed", String(seed)]
        app.launch()

        for difficulty in Difficulty.allCases {
            app.buttons["start-\(difficulty.rawValue)"].tap()
            let board = BoardGenerator.generate(seed: seed, difficulty: difficulty)

            for (index, path) in board.solution.enumerated() {
                for position in path {
                    tile(position, in: app).tap()
                }
                if index == 0 {
                    saveScreenshot(named: "level-\(difficulty.rawValue)-path")
                }
                // A second tap on the last tile submits the path.
                tile(path[path.count - 1], in: app).tap()
            }

            let win = app.descendants(matching: .any)["win-view"]
            XCTAssertTrue(win.waitForExistence(timeout: 5), "level \(difficulty.rawValue) was not solved")
            saveScreenshot(named: "level-\(difficulty.rawValue)-win")
            app.buttons["win-done"].tap()
        }
    }

    @MainActor
    func testUndoPutsTilesBack() {
        let app = XCUIApplication()
        app.launchArguments += ["-uitestSeed", String(seed)]
        app.launch()
        app.buttons["start-0"].tap()

        let path = BoardGenerator.generate(seed: seed, difficulty: .easy).solution[0]
        for position in path {
            tile(position, in: app).tap()
        }
        let undo = app.buttons["undo"]
        XCTAssertFalse(undo.isEnabled)
        tile(path[path.count - 1], in: app).tap()
        XCTAssertTrue(undo.isEnabled)
        XCTAssertEqual(undo.value as? String, "3 left")

        undo.tap()
        XCTAssertFalse(undo.isEnabled)
        XCTAssertEqual(undo.value as? String, "2 left")

        // The tiles are back: the same path can be played again.
        for position in path {
            tile(position, in: app).tap()
        }
        tile(path[path.count - 1], in: app).tap()
        XCTAssertTrue(undo.isEnabled)
    }

    /// Plays a move that makes the board unsolvable and expects the warning,
    /// then starts over and expects it to go away.
    @MainActor
    func testDeadEndShowsWarningUntilStartOver() throws {
        let board = BoardGenerator.generate(seed: seed, difficulty: .easy)
        guard let trap = Self.trapMove(on: board) else {
            throw XCTSkip("this board has no dead-end opening of two tiles")
        }
        let app = XCUIApplication()
        app.launchArguments += ["-uitestSeed", String(seed)]
        app.launch()
        app.buttons["start-0"].tap()

        let warning = app.descendants(matching: .any)["stuck-message"]
        XCTAssertFalse(warning.exists)
        for position in trap {
            tile(position, in: app).tap()
        }
        tile(trap[trap.count - 1], in: app).tap()
        XCTAssertTrue(warning.waitForExistence(timeout: 3))
        saveScreenshot(named: "dead-end")

        app.buttons["restart"].tap()
        XCTAssertFalse(warning.waitForExistence(timeout: 1))
        XCTAssertFalse(app.buttons["restart"].isEnabled)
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

    @MainActor
    private func tile(_ position: Position, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any)["tile-\(position.row)-\(position.column)"]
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
