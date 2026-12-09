import XCTest
@testable import TallyTrailCore

final class GeneratorTests: XCTestCase {
    private func assertThousandSeeds(_ difficulty: Difficulty, file: StaticString = #filePath, line: UInt = #line) {
        let spec = difficulty.spec
        for seed in UInt64(0)..<1000 {
            let board = BoardGenerator.generate(seed: seed, difficulty: difficulty)
            if let issue = BoardValidator.firstIssue(in: board, spec: spec) {
                XCTFail("seed \(seed): \(issue)", file: file, line: line)
                return
            }
            // Playing the stored solution must win the board with full score.
            var session = GameSession(board: board)
            for path in board.solution {
                guard case .cleared = session.submit(path) else {
                    XCTFail("seed \(seed): solution path rejected", file: file, line: line)
                    return
                }
            }
            XCTAssertTrue(session.isSolved, "seed \(seed)", file: file, line: line)
            XCTAssertEqual(session.stars, 3, "seed \(seed)", file: file, line: line)
        }
    }

    func testThousandSeedsEasy() { assertThousandSeeds(.easy) }
    func testThousandSeedsMedium() { assertThousandSeeds(.medium) }
    func testThousandSeedsHard() { assertThousandSeeds(.hard) }

    func testSameSeedGivesSameBoard() {
        for difficulty in Difficulty.allCases {
            let first = BoardGenerator.generate(seed: 20_261_209, difficulty: difficulty)
            let second = BoardGenerator.generate(seed: 20_261_209, difficulty: difficulty)
            XCTAssertEqual(first, second)
        }
    }

    func testDifferentSeedsGiveDifferentBoards() {
        let boards = (UInt64(0)..<50).map { BoardGenerator.generate(seed: $0, difficulty: .medium).digits }
        XCTAssertGreaterThan(Set(boards).count, 45)
    }

    func testEasyBoardsNeverRepeatATarget() {
        for seed in UInt64(1000)..<1500 {
            let targets = BoardGenerator.generate(seed: seed, difficulty: .easy).targets
            XCTAssertEqual(Set(targets).count, targets.count, "seed \(seed)")
        }
    }

    func testPathCountsCoverTheWholeRange() {
        for difficulty in Difficulty.allCases {
            let counts = Set((UInt64(0)..<300).map {
                BoardGenerator.generate(seed: $0, difficulty: difficulty).solution.count
            })
            XCTAssertEqual(counts, Set(difficulty.spec.pathCount), "\(difficulty)")
        }
    }

    func testLargeSeedsWork() {
        let board = BoardGenerator.generate(seed: .max, difficulty: .hard)
        XCTAssertNil(BoardValidator.firstIssue(in: board, spec: Difficulty.hard.spec))
    }

    func testSplitMixReferenceValues() {
        var rng = SeededRandom(seed: 0)
        XCTAssertEqual(rng.next(), 0xE220_A839_7B1D_CDAF)
        XCTAssertEqual(rng.next(), 0x6E78_9E6A_A1B9_65F4)
        XCTAssertEqual(rng.next(), 0x06C4_5D18_8009_454F)
    }

    func testBoundedIntStaysInRange() {
        var rng = SeededRandom(seed: 42)
        var seen = Set<Int>()
        for _ in 0..<2000 {
            let value = rng.int(in: 1...9)
            XCTAssertTrue((1...9).contains(value))
            seen.insert(value)
        }
        XCTAssertEqual(seen.count, 9)
    }
}
