/// Builds boards backwards: the grid is first split into connected paths,
/// then digits are placed and every path sum becomes a target. The paths are
/// kept as the solution, so every board is solvable by construction. Boards
/// that are too forgiving or too full of traps for their level are rerolled.
public enum BoardGenerator {
    /// Part of every seed. Any change to the generator that alters its output
    /// must raise this number, because the daily puzzle depends on all
    /// devices producing the same board. `GoldenBoardTests` guards this.
    public static let version: UInt64 = 1

    public static func generate(seed: UInt64, difficulty: Difficulty) -> Board {
        generate(seed: seed, spec: difficulty.spec, stream: version * 16 + UInt64(difficulty.rawValue))
    }

    public static func generate(seed: UInt64, spec: DifficultySpec, stream: UInt64 = 0) -> Board {
        var rng = SeededRandom(seed: seed, stream: stream)
        let size = spec.size
        let order = randomHamiltonianPath(size: size, rng: &rng)
        let lengths = segmentLengths(total: order.count, spec: spec, rng: &rng)

        // Any run of consecutive tiles on a Hamiltonian path is itself a
        // valid path, so cutting it into segments partitions the grid.
        var paths: [[Position]] = []
        var start = 0
        for length in lengths {
            paths.append(Array(order[start..<(start + length)]))
            start += length
        }

        while true {
            var digits = [Int](repeating: 0, count: size * size)
            for index in digits.indices {
                digits[index] = rng.int(in: 1...9)
            }
            let sums = paths.map { path in
                path.reduce(0) { $0 + digits[$1.row * size + $1.column] }
            }
            if spec.requiresDistinctTargets, Set(sums).count != sums.count {
                continue
            }
            let board = Board(rows: size, columns: size, digits: digits, targets: sums.sorted(), solution: paths)
            if let band = spec.openingForgiveness {
                var solver = Solver(board: board)
                guard let stats = solver.openingStats(targets: board.targets),
                      band.lowerBound * stats.moves <= stats.good * 100,
                      stats.good * 100 <= band.upperBound * stats.moves else {
                    continue
                }
            }
            return board
        }
    }

    /// A random path that visits every tile once. Starts from a snake pattern
    /// and shuffles it with "backbite" moves, each of which keeps the path
    /// Hamiltonian.
    static func randomHamiltonianPath(size: Int, rng: inout SeededRandom) -> [Position] {
        var path: [Position] = []
        for row in 0..<size {
            let columns = row % 2 == 0 ? Array(0..<size) : Array((0..<size).reversed())
            for column in columns {
                path.append(Position(row: row, column: column))
            }
        }
        guard path.count > 2 else { return path }

        let last = path.count - 1
        for _ in 0..<(path.count * 24) {
            let useTail = rng.int(below: 2) == 0
            let end = useTail ? path[last] : path[0]
            let linked = useTail ? path[last - 1] : path[1]
            let candidates = neighbours(of: end, size: size).filter { $0 != linked }
            guard !candidates.isEmpty else { continue }
            let pick = candidates[rng.int(below: candidates.count)]
            guard let index = path.firstIndex(of: pick) else { continue }
            if useTail {
                path[(index + 1)...].reverse()
            } else {
                path[..<index].reverse()
            }
        }
        return path
    }

    /// Splits `total` tiles into a random number of path lengths that all
    /// respect the difficulty spec.
    static func segmentLengths(total: Int, spec: DifficultySpec, rng: inout SeededRandom) -> [Int] {
        let minimum = spec.pathLength.lowerBound
        let maximum = spec.pathLength.upperBound
        let counts = spec.pathCount.filter { $0 * minimum <= total && total <= $0 * maximum }
        precondition(!counts.isEmpty, "difficulty spec cannot fill the grid")
        let count = counts[rng.int(below: counts.count)]

        var lengths = [Int](repeating: minimum, count: count)
        var remaining = total - count * minimum
        while remaining > 0 {
            let growable = lengths.indices.filter { lengths[$0] < maximum }
            lengths[growable[rng.int(below: growable.count)]] += 1
            remaining -= 1
        }
        return lengths
    }

    private static func neighbours(of position: Position, size: Int) -> [Position] {
        [
            Position(row: position.row - 1, column: position.column),
            Position(row: position.row + 1, column: position.column),
            Position(row: position.row, column: position.column - 1),
            Position(row: position.row, column: position.column + 1)
        ].filter { $0.row >= 0 && $0.row < size && $0.column >= 0 && $0.column < size }
    }
}
