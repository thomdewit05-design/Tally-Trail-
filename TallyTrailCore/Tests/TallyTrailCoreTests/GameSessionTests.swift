import XCTest
import TallyTrailCore

final class GameSessionTests: XCTestCase {
    private func p(_ row: Int, _ column: Int) -> Position {
        Position(row: row, column: column)
    }

    /// 1 2 3
    /// 4 5 6
    /// Solution: top row (6), bottom row (15).
    private var board: Board {
        Board(
            rows: 2,
            columns: 3,
            digits: [1, 2, 3, 4, 5, 6],
            solution: [[p(0, 0), p(0, 1), p(0, 2)], [p(1, 0), p(1, 1), p(1, 2)]]
        )
    }

    // MARK: Path rules

    func testTargetsAreSortedPathSums() {
        XCTAssertEqual(board.targets, [6, 15])
        XCTAssertNil(BoardValidator.firstIssue(in: board))
    }

    func testSingleTileIsTooShort() {
        XCTAssertEqual(PathRules.validate([p(0, 0)], on: board), .failure(.tooShort))
    }

    func testDiagonalIsNotAdjacent() {
        XCTAssertEqual(PathRules.validate([p(0, 0), p(1, 1)], on: board), .failure(.notAdjacent))
    }

    func testRepeatedTileIsRejected() {
        XCTAssertEqual(PathRules.validate([p(0, 0), p(0, 1), p(0, 0)], on: board), .failure(.repeatedTile))
    }

    func testOutOfBoundsIsRejected() {
        XCTAssertEqual(PathRules.validate([p(0, 2), p(0, 3)], on: board), .failure(.outOfBounds))
    }

    func testValidPathReturnsSum() {
        XCTAssertEqual(PathRules.validate([p(0, 0), p(1, 0), p(1, 1)], on: board), .success(10))
    }

    func testCanExtendFollowsTheRules() {
        var session = GameSession(board: board)
        XCTAssertTrue(session.canExtend([], with: p(1, 1)))
        XCTAssertTrue(session.canExtend([p(0, 0)], with: p(0, 1)))
        XCTAssertFalse(session.canExtend([p(0, 0)], with: p(1, 1)))
        XCTAssertFalse(session.canExtend([p(0, 0), p(0, 1)], with: p(0, 0)))
        session.submit([p(0, 0), p(0, 1), p(0, 2)])
        XCTAssertFalse(session.canExtend([], with: p(0, 0)))
        XCTAssertEqual(session.sum(of: [p(1, 0), p(1, 1)]), 9)
    }

    // MARK: Submitting

    func testMatchingPathClearsTilesAndTarget() {
        var session = GameSession(board: board)
        XCTAssertEqual(session.submit([p(0, 2), p(0, 1), p(0, 0)]), .cleared(targetIndex: 0))
        XCTAssertTrue(session.isCleared(p(0, 1)))
        XCTAssertFalse(session.isCleared(p(1, 1)))
        XCTAssertTrue(session.isTargetUsed(at: 0))
        XCTAssertFalse(session.isSolved)
        XCTAssertNil(session.stars)
    }

    func testWrongSumChangesNothing() {
        var session = GameSession(board: board)
        XCTAssertEqual(session.submit([p(0, 0), p(0, 1)]), .noMatch(sum: 3))
        XCTAssertTrue(session.moves.isEmpty)
    }

    func testClearedTilesCannotBeReused() {
        var session = GameSession(board: board)
        session.submit([p(0, 0), p(0, 1), p(0, 2)])
        XCTAssertEqual(session.submit([p(0, 0), p(1, 0)]), .invalid(.tileCleared))
    }

    func testEachTargetIsUsedOnce() {
        // 3 3 / 3 3 with two targets of 6.
        let twin = Board(
            rows: 2,
            columns: 2,
            digits: [3, 3, 3, 3],
            solution: [[p(0, 0), p(0, 1)], [p(1, 0), p(1, 1)]]
        )
        var session = GameSession(board: twin)
        XCTAssertEqual(session.submit([p(0, 0), p(1, 0)]), .cleared(targetIndex: 0))
        XCTAssertEqual(session.submit([p(0, 1), p(1, 1)]), .cleared(targetIndex: 1))
        XCTAssertTrue(session.isSolved)
    }

    // MARK: Score and undo

    func testCleanSolveGivesThreeStars() {
        var session = GameSession(board: board)
        session.submit([p(0, 0), p(0, 1), p(0, 2)])
        session.submit([p(1, 0), p(1, 1), p(1, 2)])
        XCTAssertTrue(session.isSolved)
        XCTAssertEqual(session.stars, 3)
    }

    func testUndoGivesTwoStars() {
        var session = GameSession(board: board)
        session.submit([p(0, 0), p(0, 1), p(0, 2)])
        XCTAssertNotNil(session.undo())
        XCTAssertFalse(session.isCleared(p(0, 0)))
        XCTAssertFalse(session.isTargetUsed(at: 0))
        session.submit([p(0, 0), p(0, 1), p(0, 2)])
        session.submit([p(1, 0), p(1, 1), p(1, 2)])
        XCTAssertEqual(session.stars, 2)
    }

    func testHintGivesOneStar() {
        var session = GameSession(board: board)
        XCTAssertEqual(session.useHint(), .path([p(0, 0), p(0, 1), p(0, 2)]))
        session.submit([p(0, 0), p(0, 1), p(0, 2)])
        session.submit([p(1, 0), p(1, 1), p(1, 2)])
        XCTAssertEqual(session.stars, 1)
    }

    func testThreeFreeUndosThenMoreAfterGrant() {
        var session = GameSession(board: board)
        for _ in 0..<3 {
            session.submit([p(0, 0), p(0, 1), p(0, 2)])
            XCTAssertNotNil(session.undo())
        }
        session.submit([p(0, 0), p(0, 1), p(0, 2)])
        XCTAssertFalse(session.canUndo)
        XCTAssertNil(session.undo())
        XCTAssertEqual(session.undosUsed, 3)
        session.grantUndos(3)
        XCTAssertEqual(session.undosRemaining, 3)
        XCTAssertNotNil(session.undo())
    }

    func testUndoWithoutMovesDoesNothing() {
        var session = GameSession(board: board)
        XCTAssertNil(session.undo())
        XCTAssertEqual(session.undosRemaining, 3)
    }

    // MARK: Hints

    func testHintSkipsPathsAlreadyPlayed() {
        var session = GameSession(board: board)
        session.submit([p(0, 2), p(0, 1), p(0, 0)])
        XCTAssertEqual(session.peekHint(), .path([p(1, 0), p(1, 1), p(1, 2)]))
        XCTAssertEqual(session.hintsUsed, 0)
    }

    func testHintFindsAPathAfterLeavingTheStoredSolution() {
        // 1 2 / 2 1: solution is the two rows (3 and 3); the columns also sum to 3.
        let square = Board(
            rows: 2,
            columns: 2,
            digits: [1, 2, 2, 1],
            solution: [[p(0, 0), p(0, 1)], [p(1, 0), p(1, 1)]]
        )
        var session = GameSession(board: square)
        session.submit([p(0, 0), p(1, 0)])
        XCTAssertFalse(session.isStuck())
        guard case .path(let path)? = session.useHint() else {
            return XCTFail("expected a path")
        }
        XCTAssertEqual(Set(path), [p(0, 1), p(1, 1)])
        XCTAssertEqual(session.submit(path), .cleared(targetIndex: 1))
        XCTAssertTrue(session.isSolved)
    }

    // MARK: Dead ends

    /// 1 2 1 2 with targets 3 and 3. Taking the middle pair strands both ends.
    private var strip: Board {
        Board(
            rows: 1,
            columns: 4,
            digits: [1, 2, 1, 2],
            solution: [[p(0, 0), p(0, 1)], [p(0, 2), p(0, 3)]]
        )
    }

    func testDeadEndIsDetected() {
        var session = GameSession(board: strip)
        XCTAssertFalse(session.isStuck())
        XCTAssertEqual(session.submit([p(0, 1), p(0, 2)]), .cleared(targetIndex: 0))
        XCTAssertTrue(session.isStuck())
        XCTAssertEqual(session.solvability(), .unsolvable)
        XCTAssertEqual(session.peekHint(), .undoNeeded)
    }

    func testUndoLeavesTheDeadEnd() {
        var session = GameSession(board: strip)
        session.submit([p(0, 1), p(0, 2)])
        session.undo()
        XCTAssertFalse(session.isStuck())
    }

    func testRestartPutsEverythingBackAndCostsAStar() {
        var session = GameSession(board: strip)
        session.submit([p(0, 1), p(0, 2)])
        session.restart()
        XCTAssertTrue(session.moves.isEmpty)
        XCTAssertEqual(session.restarts, 1)
        XCTAssertEqual(session.undosRemaining, 3)
        session.submit([p(0, 0), p(0, 1)])
        session.submit([p(0, 2), p(0, 3)])
        XCTAssertEqual(session.stars, 2)
    }

    func testRestartOnAFreshBoardIsNotCounted() {
        var session = GameSession(board: strip)
        session.restart()
        XCTAssertEqual(session.restarts, 0)
    }

    func testSolvedBoardIsNotStuck() {
        var session = GameSession(board: strip)
        session.submit([p(0, 0), p(0, 1)])
        session.submit([p(0, 2), p(0, 3)])
        XCTAssertFalse(session.isStuck())
    }

    func testTinyBudgetGivesUnknownInsteadOfAWrongAnswer() {
        var session = GameSession(board: BoardGenerator.generate(seed: 3, difficulty: .hard))
        // Leave the stored solution so the solver has to search.
        let board = session.board
        let pair = board.allPositions.lazy.compactMap { start -> [Position]? in
            let right = Position(row: start.row, column: start.column + 1)
            guard board.contains(right) else { return nil }
            let sum = board.digit(at: start) + board.digit(at: right)
            let isSolutionPath = board.solution.contains { Set($0) == [start, right] }
            return board.targets.contains(sum) && !isSolutionPath ? [start, right] : nil
        }.first
        guard let pair else { return }
        session.submit(pair)
        XCTAssertEqual(session.solvability(budget: 1), .unknown)
        XCTAssertFalse(session.isStuck(budget: 1))
    }

    func testNoHintOnASolvedBoard() {
        var session = GameSession(board: board)
        session.submit([p(0, 0), p(0, 1), p(0, 2)])
        session.submit([p(1, 0), p(1, 1), p(1, 2)])
        XCTAssertNil(session.useHint())
        XCTAssertEqual(session.hintsUsed, 0)
    }

    // MARK: Saving

    func testSessionSurvivesEncoding() throws {
        var session = GameSession(board: BoardGenerator.generate(seed: 7, difficulty: .hard))
        session.submit(session.board.solution[0])
        session.elapsedSeconds = 12.5
        let data = try JSONEncoder().encode(session)
        XCTAssertEqual(try JSONDecoder().decode(GameSession.self, from: data), session)
    }
}
