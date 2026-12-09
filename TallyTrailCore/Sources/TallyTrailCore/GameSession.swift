public enum SubmitResult: Equatable, Sendable {
    /// The path matched an unused target; its tiles are now cleared.
    case cleared(targetIndex: Int)
    /// The path is legal but its sum is not an unused target. Nothing changed.
    case noMatch(sum: Int)
    case invalid(PathError)
}

public enum Hint: Equatable, Sendable {
    /// A path that can be played right now and leads to a solved board.
    case path([Position])
    /// The board cannot be solved from here; undo or restart first.
    case undoNeeded
}

public enum Solvability: Equatable, Sendable {
    /// The board can still be cleared; `next` is a correct move.
    case solvable(next: [Position])
    case unsolvable
    /// The search budget ran out before an answer was found.
    case unknown
}

/// The state of one board being played. A value type with no UI or clock
/// dependencies, so it can be saved, restored and unit tested as is.
public struct GameSession: Codable, Equatable, Sendable {
    public struct Move: Codable, Equatable, Sendable {
        public let path: [Position]
        public let targetIndex: Int
    }

    public static let defaultFreeUndos = 3

    public let board: Board
    public private(set) var moves: [Move] = []
    /// How many undos the player may still use.
    public private(set) var undosRemaining: Int
    public private(set) var undosUsed = 0
    public private(set) var hintsUsed = 0
    public private(set) var restarts = 0
    /// Play time, maintained by the caller. Kept for the score, never a limit.
    public var elapsedSeconds: Double = 0

    public init(board: Board, freeUndos: Int = GameSession.defaultFreeUndos) {
        self.board = board
        self.undosRemaining = freeUndos
    }

    // MARK: State

    public var clearedPositions: Set<Position> {
        Set(moves.flatMap(\.path))
    }

    public var usedTargetIndices: Set<Int> {
        Set(moves.map(\.targetIndex))
    }

    public func isCleared(_ position: Position) -> Bool {
        moves.contains { $0.path.contains(position) }
    }

    public func isTargetUsed(at index: Int) -> Bool {
        moves.contains { $0.targetIndex == index }
    }

    /// Won when every tile is gone and every target is used exactly once.
    public var isSolved: Bool {
        moves.count == board.targets.count && clearedPositions.count == board.tileCount
    }

    public var canUndo: Bool {
        !moves.isEmpty && undosRemaining > 0 && !isSolved
    }

    // MARK: Playing

    /// The running sum shown while the player drags.
    public func sum(of path: [Position]) -> Int {
        PathRules.sum(of: path, on: board)
    }

    public func canExtend(_ path: [Position], with position: Position) -> Bool {
        PathRules.canExtend(path, with: position, on: board, cleared: clearedPositions)
    }

    /// Called when the player lifts their finger.
    @discardableResult
    public mutating func submit(_ path: [Position]) -> SubmitResult {
        switch PathRules.validate(path, on: board, cleared: clearedPositions) {
        case .failure(let error):
            return .invalid(error)
        case .success(let sum):
            let used = usedTargetIndices
            guard let index = board.targets.indices.first(where: { board.targets[$0] == sum && !used.contains($0) }) else {
                return .noMatch(sum: sum)
            }
            moves.append(Move(path: path, targetIndex: index))
            return .cleared(targetIndex: index)
        }
    }

    /// Takes back the last cleared path. Returns the move that was undone.
    @discardableResult
    public mutating func undo() -> Move? {
        guard canUndo else { return nil }
        undosRemaining -= 1
        undosUsed += 1
        return moves.removeLast()
    }

    /// Adds undos on top of the free ones (for example after a rewarded ad).
    public mutating func grantUndos(_ count: Int) {
        undosRemaining += max(0, count)
    }

    /// Puts every tile back. Always free, but like an undo it costs the
    /// third star.
    public mutating func restart() {
        guard !moves.isEmpty, !isSolved else { return }
        moves.removeAll()
        restarts += 1
    }

    // MARK: Solving

    /// Whether the board can still be cleared from the current position.
    public func solvability(budget: Int = Solver.defaultBudget) -> Solvability {
        guard !isSolved else { return .unsolvable }
        let cleared = clearedPositions

        // Cheap case: every move so far is part of the stored solution.
        let solutionSets = board.solution.map { Set($0) }
        if moves.allSatisfy({ solutionSets.contains(Set($0.path)) }),
           let next = board.solution.first(where: { path in
               path.first.map { !cleared.contains($0) } ?? false
           }) {
            return .solvable(next: next)
        }

        var solver = Solver(board: board, budget: budget)
        var mask = solver.fullMask
        for position in cleared {
            mask &= ~(UInt64(1) << UInt64(position.row * board.columns + position.column))
        }
        let used = usedTargetIndices
        let open = board.targets.indices.filter { !used.contains($0) }.map { board.targets[$0] }
        if let next = solver.firstMove(mask: mask, targets: open) {
            return .solvable(next: next)
        }
        return solver.isExhausted ? .unknown : .unsolvable
    }

    /// True when it is certain that no sequence of moves clears the board.
    public func isStuck(budget: Int = Solver.defaultBudget) -> Bool {
        !isSolved && solvability(budget: budget) == .unsolvable
    }

    // MARK: Hints

    /// The hint the player would get now, without counting it as used.
    public func peekHint() -> Hint? {
        guard !isSolved else { return nil }
        switch solvability() {
        case .solvable(let next):
            return .path(next)
        case .unsolvable, .unknown:
            return .undoNeeded
        }
    }

    /// Returns a hint and records that one was used, which caps the score at
    /// one star.
    public mutating func useHint() -> Hint? {
        guard let hint = peekHint() else { return nil }
        hintsUsed += 1
        return hint
    }

    // MARK: Score

    /// 3 stars: no hint, undo or restart. 2 stars: no hint. 1 star: with a hint.
    /// Nil while the board is unsolved.
    public var stars: Int? {
        guard isSolved else { return nil }
        if hintsUsed > 0 { return 1 }
        return undosUsed == 0 && restarts == 0 ? 3 : 2
    }
}
