import XCTest
import TallyTrailCore

/// Fixed boards for a fixed seed. The daily puzzle only works when every
/// device and every app version produces the same board for the same day.
///
/// If one of these fails, the generator's output changed. Either undo the
/// change, or raise `BoardGenerator.version` and update the values here in
/// the same commit, knowing that every daily board changes with it.
final class GoldenBoardTests: XCTestCase {
    private let seed: UInt64 = 20_261_209

    func testGeneratorVersion() {
        XCTAssertEqual(BoardGenerator.version, 1)
    }

    func testEasy() {
        let board = BoardGenerator.generate(seed: seed, difficulty: .easy)
        XCTAssertEqual(board.digits, [4, 2, 1, 2, 9, 8, 6, 1, 4, 2, 6, 2, 8, 9, 5, 2])
        XCTAssertEqual(board.targets, [7, 12, 13, 17, 22])
    }

    func testMedium() {
        let board = BoardGenerator.generate(seed: seed, difficulty: .medium)
        XCTAssertEqual(board.digits, [4, 6, 2, 4, 5, 8, 6, 5, 6, 2, 6, 2, 5, 1, 4, 2, 8, 5, 2, 9, 4, 8, 4, 3, 6])
        XCTAssertEqual(board.targets, [7, 7, 12, 17, 17, 18, 18, 21])
    }

    func testHard() {
        let board = BoardGenerator.generate(seed: seed, difficulty: .hard)
        XCTAssertEqual(board.digits, [
            3, 5, 7, 6, 9, 8, 3, 1, 5, 8, 8, 7, 9, 1, 5, 7, 3, 8,
            6, 2, 4, 8, 3, 5, 7, 3, 6, 9, 1, 4, 7, 4, 6, 7, 5, 3
        ])
        XCTAssertEqual(board.targets, [9, 18, 18, 22, 28, 29, 32, 37])
    }
}
