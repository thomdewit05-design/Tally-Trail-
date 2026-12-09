public enum PathError: Error, Equatable, Sendable {
    /// A path needs at least two tiles.
    case tooShort
    case outOfBounds
    /// The tile was already cleared by an earlier path.
    case tileCleared
    case repeatedTile
    /// Two consecutive tiles do not share an edge.
    case notAdjacent
}

public enum PathRules {
    public static let minimumLength = 2

    /// Checks a complete path and returns the sum of its digits.
    public static func validate(
        _ path: [Position],
        on board: Board,
        cleared: Set<Position> = []
    ) -> Result<Int, PathError> {
        guard path.count >= minimumLength else { return .failure(.tooShort) }
        var seen = Set<Position>()
        var sum = 0
        for (index, position) in path.enumerated() {
            guard board.contains(position) else { return .failure(.outOfBounds) }
            guard !cleared.contains(position) else { return .failure(.tileCleared) }
            guard seen.insert(position).inserted else { return .failure(.repeatedTile) }
            if index > 0, !path[index - 1].isAdjacent(to: position) {
                return .failure(.notAdjacent)
            }
            sum += board.digit(at: position)
        }
        return .success(sum)
    }

    /// Whether `position` may be appended to a path that is being dragged.
    /// An empty path accepts any tile that is still on the board.
    public static func canExtend(
        _ path: [Position],
        with position: Position,
        on board: Board,
        cleared: Set<Position> = []
    ) -> Bool {
        guard board.contains(position), !cleared.contains(position), !path.contains(position) else {
            return false
        }
        guard let last = path.last else { return true }
        return last.isAdjacent(to: position)
    }

    /// Running sum for a path in progress. Does not validate the path.
    public static func sum(of path: [Position], on board: Board) -> Int {
        path.reduce(0) { $0 + board.digit(at: $1) }
    }
}
