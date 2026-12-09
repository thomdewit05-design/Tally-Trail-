/// A tile location on the board. Row 0 is the top row.
public struct Position: Hashable, Codable, Sendable {
    public let row: Int
    public let column: Int

    public init(row: Int, column: Int) {
        self.row = row
        self.column = column
    }

    /// True when the two positions share an edge (no diagonals).
    public func isAdjacent(to other: Position) -> Bool {
        abs(row - other.row) + abs(column - other.column) == 1
    }
}

public enum Difficulty: Int, CaseIterable, Codable, Sendable {
    case easy = 0
    case medium = 1
    case hard = 2

    public var spec: DifficultySpec {
        switch self {
        case .easy:
            return DifficultySpec(
                size: 4, pathCount: 5...6, pathLength: 2...4,
                requiresDistinctTargets: true, openingForgiveness: 35...100
            )
        case .medium:
            return DifficultySpec(
                size: 5, pathCount: 6...8, pathLength: 2...5,
                requiresDistinctTargets: false, openingForgiveness: 20...45
            )
        case .hard:
            return DifficultySpec(
                size: 6, pathCount: 8...10, pathLength: 3...6,
                requiresDistinctTargets: false, openingForgiveness: 0...62
            )
        }
    }
}

public struct DifficultySpec: Equatable, Sendable {
    /// The board is `size` x `size`.
    public let size: Int
    public let pathCount: ClosedRange<Int>
    public let pathLength: ClosedRange<Int>
    /// When true, no two target numbers on a board may be equal.
    public let requiresDistinctTargets: Bool
    /// Accepted share (in percent) of opening moves that keep the board
    /// solvable, as measured by `Solver.openingStats`. A high share means a
    /// forgiving board, a low share a board full of traps. Nil skips the
    /// check. These bands are a first estimate; retune them after playtests.
    public let openingForgiveness: ClosedRange<Int>?

    public init(
        size: Int,
        pathCount: ClosedRange<Int>,
        pathLength: ClosedRange<Int>,
        requiresDistinctTargets: Bool,
        openingForgiveness: ClosedRange<Int>? = nil
    ) {
        self.size = size
        self.pathCount = pathCount
        self.pathLength = pathLength
        self.requiresDistinctTargets = requiresDistinctTargets
        self.openingForgiveness = openingForgiveness
    }
}

/// An immutable puzzle: the digits, the target numbers and one known solution.
public struct Board: Codable, Equatable, Sendable {
    public let rows: Int
    public let columns: Int
    /// Digits 1...9 in row-major order.
    public let digits: [Int]
    /// Target numbers in ascending order. Duplicates are allowed.
    public let targets: [Int]
    /// One set of paths that clears the board. Used by the hint function.
    public let solution: [[Position]]

    public init(rows: Int, columns: Int, digits: [Int], targets: [Int], solution: [[Position]]) {
        precondition(rows > 0 && columns > 0, "board must not be empty")
        precondition(digits.count == rows * columns, "digit count must match the grid")
        self.rows = rows
        self.columns = columns
        self.digits = digits
        self.targets = targets
        self.solution = solution
    }

    /// Builds a board from digits and a solution; targets are the path sums.
    public init(rows: Int, columns: Int, digits: [Int], solution: [[Position]]) {
        precondition(digits.count == rows * columns, "digit count must match the grid")
        let sums = solution.map { path in
            path.reduce(0) { $0 + digits[$1.row * columns + $1.column] }
        }
        self.init(rows: rows, columns: columns, digits: digits, targets: sums.sorted(), solution: solution)
    }

    public var tileCount: Int { rows * columns }

    public func contains(_ position: Position) -> Bool {
        position.row >= 0 && position.row < rows && position.column >= 0 && position.column < columns
    }

    public func digit(at position: Position) -> Int {
        digits[position.row * columns + position.column]
    }

    public var allPositions: [Position] {
        (0..<rows).flatMap { row in
            (0..<columns).map { Position(row: row, column: $0) }
        }
    }
}
