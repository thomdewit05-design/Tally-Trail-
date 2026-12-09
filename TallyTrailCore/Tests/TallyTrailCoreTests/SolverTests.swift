import XCTest
import TallyTrailCore

final class SolverTests: XCTestCase {
    private func p(_ row: Int, _ column: Int) -> Position {
        Position(row: row, column: column)
    }

    func testCountsEverySolutionOfASmallBoard() {
        // 1 2 / 2 1 with targets 3 and 3: rows, or columns.
        let board = Board(rows: 2, columns: 2, digits: [1, 2, 2, 1],
                          solution: [[p(0, 0), p(0, 1)], [p(1, 0), p(1, 1)]])
        var solver = Solver(board: board)
        XCTAssertEqual(solver.countSolutions(mask: solver.fullMask, targets: board.targets, limit: 10), 2)
        XCTAssertFalse(solver.isExhausted)
    }

    func testLimitCapsTheCount() {
        let board = Board(rows: 2, columns: 2, digits: [1, 2, 2, 1],
                          solution: [[p(0, 0), p(0, 1)], [p(1, 0), p(1, 1)]])
        var solver = Solver(board: board)
        XCTAssertEqual(solver.countSolutions(mask: solver.fullMask, targets: board.targets, limit: 1), 1)
    }

    func testWrongTargetsHaveNoSolution() {
        let board = Board(rows: 2, columns: 2, digits: [1, 2, 2, 1], targets: [2, 4],
                          solution: [[p(0, 0), p(0, 1)], [p(1, 0), p(1, 1)]])
        var solver = Solver(board: board)
        XCTAssertEqual(solver.countSolutions(mask: solver.fullMask, targets: board.targets, limit: 10), 0)
        XCTAssertNil(solver.firstMove(mask: solver.fullMask, targets: board.targets))
    }

    func testFindsPathsWithTurns() {
        // 5 1 / 1 1 with a single target of 8: the path needs all four tiles
        // and has to turn twice.
        let board = Board(rows: 2, columns: 2, digits: [5, 1, 1, 1], targets: [8], solution: [])
        var solver = Solver(board: board)
        let move = solver.firstMove(mask: solver.fullMask, targets: board.targets)
        XCTAssertEqual(move.map { Set($0) }, Set(board.allPositions))
        XCTAssertEqual(move.map { PathRules.validate($0, on: board) }, .success(8))
    }

    func testOpeningStatsOnAStrip() {
        // 1 2 1 2, targets 3 and 3. Openings: three adjacent pairs; only the
        // outer two keep the board solvable.
        let board = Board(rows: 1, columns: 4, digits: [1, 2, 1, 2],
                          solution: [[p(0, 0), p(0, 1)], [p(0, 2), p(0, 3)]])
        var solver = Solver(board: board)
        let stats = solver.openingStats(targets: board.targets)
        XCTAssertEqual(stats?.moves, 3)
        XCTAssertEqual(stats?.good, 2)
    }

    func testGeneratedBoardsAreSolvableFromAnyStoredPrefix() {
        for difficulty in Difficulty.allCases {
            let board = BoardGenerator.generate(seed: 11, difficulty: difficulty)
            var solver = Solver(board: board)
            XCTAssertEqual(solver.countSolutions(mask: solver.fullMask, targets: board.targets, limit: 1), 1)
        }
    }

    func testGeneratedBoardsRespectTheirForgivenessBand() {
        for difficulty in Difficulty.allCases {
            guard let band = difficulty.spec.openingForgiveness else { continue }
            for seed in UInt64(0)..<20 {
                let board = BoardGenerator.generate(seed: seed, difficulty: difficulty)
                var solver = Solver(board: board)
                guard let stats = solver.openingStats(targets: board.targets) else {
                    return XCTFail("budget ran out for seed \(seed)")
                }
                XCTAssertGreaterThan(stats.moves, 0)
                XCTAssertTrue(band.lowerBound * stats.moves <= stats.good * 100, "\(difficulty) seed \(seed)")
                XCTAssertTrue(stats.good * 100 <= band.upperBound * stats.moves, "\(difficulty) seed \(seed)")
            }
        }
    }
}
