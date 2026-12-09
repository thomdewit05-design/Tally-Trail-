public enum BoardIssue: Error, Equatable, Sendable {
    case digitOutOfRange
    case invalidSolutionPath(index: Int, PathError)
    case solutionDoesNotCoverBoard
    case targetsDoNotMatchSolution
    case targetsNotSorted
    case wrongSize
    case pathCountOutOfRange(Int)
    case pathLengthOutOfRange(Int)
    case duplicateTargets
}

public enum BoardValidator {
    /// Checks that the stored solution really clears the board and uses every
    /// target exactly once. Returns the first problem found, or nil.
    public static func firstIssue(in board: Board) -> BoardIssue? {
        guard board.digits.allSatisfy({ (1...9).contains($0) }) else { return .digitOutOfRange }

        var covered = Set<Position>()
        var sums: [Int] = []
        for (index, path) in board.solution.enumerated() {
            switch PathRules.validate(path, on: board, cleared: covered) {
            case .success(let sum):
                sums.append(sum)
                covered.formUnion(path)
            case .failure(let error):
                return .invalidSolutionPath(index: index, error)
            }
        }
        guard covered.count == board.tileCount else { return .solutionDoesNotCoverBoard }
        guard board.targets == board.targets.sorted() else { return .targetsNotSorted }
        guard board.targets == sums.sorted() else { return .targetsDoNotMatchSolution }
        return nil
    }

    /// As `firstIssue(in:)`, plus the size, path count, path length and
    /// distinct-target rules of a difficulty level.
    public static func firstIssue(in board: Board, spec: DifficultySpec) -> BoardIssue? {
        if let issue = firstIssue(in: board) { return issue }
        guard board.rows == spec.size, board.columns == spec.size else { return .wrongSize }
        guard spec.pathCount.contains(board.solution.count) else {
            return .pathCountOutOfRange(board.solution.count)
        }
        for path in board.solution where !spec.pathLength.contains(path.count) {
            return .pathLengthOutOfRange(path.count)
        }
        if spec.requiresDistinctTargets, Set(board.targets).count != board.targets.count {
            return .duplicateTargets
        }
        return nil
    }
}
