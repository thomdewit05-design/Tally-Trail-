import XCTest
@testable import TallyTrailCore

final class PathInputTests: XCTestCase {
    private func p(_ row: Int, _ column: Int) -> Position {
        Position(row: row, column: column)
    }

    /// 1 2 3
    /// 4 5 6
    private var session: GameSession {
        GameSession(board: Board(
            rows: 2,
            columns: 3,
            digits: [1, 2, 3, 4, 5, 6],
            solution: [[p(0, 0), p(0, 1), p(0, 2)], [p(1, 0), p(1, 1), p(1, 2)]]
        ))
    }

    private func tap(_ cell: Position?, _ input: inout PathInput, _ session: GameSession) -> [Position]? {
        input.touch(at: cell, in: session)
        return input.touchEnded()
    }

    // MARK: Dragging

    func testDragBuildsPathAndSubmitsOnRelease() {
        var input = PathInput()
        XCTAssertTrue(input.touch(at: p(0, 0), in: session))
        XCTAssertTrue(input.touch(at: p(0, 1), in: session))
        XCTAssertFalse(input.touch(at: p(0, 1), in: session))
        XCTAssertTrue(input.touch(at: p(1, 1), in: session))
        XCTAssertEqual(input.path, [p(0, 0), p(0, 1), p(1, 1)])
        XCTAssertEqual(input.touchEnded(), [p(0, 0), p(0, 1), p(1, 1)])
        XCTAssertTrue(input.path.isEmpty)
    }

    func testDraggingBackRemovesTheLastTile() {
        var input = PathInput()
        input.touch(at: p(0, 0), in: session)
        input.touch(at: p(0, 1), in: session)
        input.touch(at: p(0, 2), in: session)
        input.touch(at: p(0, 1), in: session)
        XCTAssertEqual(input.path, [p(0, 0), p(0, 1)])
    }

    func testDragIgnoresDiagonalsGapsAndVisitedTiles() {
        var input = PathInput()
        input.touch(at: p(0, 0), in: session)
        XCTAssertFalse(input.touch(at: p(1, 1), in: session))
        XCTAssertFalse(input.touch(at: nil, in: session))
        input.touch(at: p(0, 1), in: session)
        input.touch(at: p(1, 1), in: session)
        input.touch(at: p(1, 0), in: session)
        XCTAssertFalse(input.touch(at: p(0, 0), in: session))
        XCTAssertEqual(input.path.count, 4)
    }

    func testDragBackToOneTileSubmitsNothing() {
        var input = PathInput()
        input.touch(at: p(0, 0), in: session)
        input.touch(at: p(0, 1), in: session)
        input.touch(at: p(0, 0), in: session)
        XCTAssertNil(input.touchEnded())
        XCTAssertTrue(input.path.isEmpty)
    }

    func testDragCannotEnterClearedTiles() {
        var played = session
        played.submit([p(0, 0), p(0, 1), p(0, 2)])
        var input = PathInput()
        XCTAssertFalse(input.touch(at: p(0, 0), in: played))
        XCTAssertTrue(input.touch(at: p(1, 0), in: played))
        XCTAssertEqual(input.path, [p(1, 0)])
    }

    // MARK: Tapping

    func testTapsExtendAndTapOnLastTileSubmits() {
        var input = PathInput()
        XCTAssertNil(tap(p(0, 0), &input, session))
        XCTAssertNil(tap(p(0, 1), &input, session))
        XCTAssertNil(tap(p(0, 2), &input, session))
        XCTAssertEqual(input.path, [p(0, 0), p(0, 1), p(0, 2)])
        XCTAssertEqual(tap(p(0, 2), &input, session), [p(0, 0), p(0, 1), p(0, 2)])
        XCTAssertTrue(input.path.isEmpty)
    }

    func testTapOnLoneTileDeselectsIt() {
        var input = PathInput()
        XCTAssertNil(tap(p(0, 0), &input, session))
        XCTAssertNil(tap(p(0, 0), &input, session))
        XCTAssertTrue(input.path.isEmpty)
    }

    func testTapOnPreviousTileStepsBack() {
        var input = PathInput()
        _ = tap(p(0, 0), &input, session)
        _ = tap(p(0, 1), &input, session)
        XCTAssertNil(tap(p(0, 0), &input, session))
        XCTAssertEqual(input.path, [p(0, 0)])
    }

    func testTapOnUnconnectedTileStartsANewPath() {
        var input = PathInput()
        _ = tap(p(0, 0), &input, session)
        _ = tap(p(1, 2), &input, session)
        XCTAssertEqual(input.path, [p(1, 2)])
    }

    func testTapOutsideTilesClearsThePath() {
        var input = PathInput()
        _ = tap(p(0, 0), &input, session)
        XCTAssertNil(tap(nil, &input, session))
        XCTAssertTrue(input.path.isEmpty)
    }

    func testSmallMovementsInsideATileStillCountAsATap() {
        var input = PathInput()
        _ = tap(p(0, 0), &input, session)
        _ = tap(p(0, 1), &input, session)
        input.touch(at: p(0, 1), in: session)
        input.touch(at: p(0, 1), in: session)
        input.touch(at: nil, in: session)
        input.touch(at: p(0, 1), in: session)
        XCTAssertEqual(input.touchEnded(), [p(0, 0), p(0, 1)])
    }

    func testDragCanContinueATappedPath() {
        var input = PathInput()
        _ = tap(p(0, 0), &input, session)
        input.touch(at: p(0, 1), in: session)
        input.touch(at: p(0, 2), in: session)
        XCTAssertEqual(input.touchEnded(), [p(0, 0), p(0, 1), p(0, 2)])
    }
}
