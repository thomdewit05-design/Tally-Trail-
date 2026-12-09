/// Exhaustive search over a board position: can it still be cleared, in how
/// many ways, and which path is a correct next move.
///
/// The search always resolves the most constrained tile first: it lists
/// every path through that tile whose sum is an open target and recurses on
/// what is left. Work is capped by a budget of search steps, so a call never
/// runs away; `isExhausted` tells the caller the answer is incomplete.
public struct Solver {
    public struct OpeningStats: Equatable, Sendable {
        /// Opening moves that were examined.
        public let moves: Int
        /// How many of those leave the board solvable.
        public let good: Int
    }

    public static let defaultBudget = 3_000_000

    private let columns: Int
    private let tileCount: Int
    private let digits: [Int]
    private let neighbours: [[Int]]
    private var memo: [Key: Int] = [:]
    private var budget: Int
    public private(set) var isExhausted = false

    private struct Key: Hashable {
        let mask: UInt64
        let targets: [Int]
    }

    private struct Candidate {
        let mask: UInt64
        let sum: Int
        let path: [Int]
    }

    private struct Enumeration {
        let mask: UInt64
        let maxTarget: Int
        let targetSet: Set<Int>
        let pivot: Int
        var seen = Set<UInt64>()
        var out: [Candidate] = []
        var armA: [Int] = []
        var armB: [Int] = []
    }

    public init(board: Board, budget: Int = Solver.defaultBudget) {
        precondition(board.tileCount <= 64, "solver supports at most 64 tiles")
        columns = board.columns
        tileCount = board.tileCount
        digits = board.digits
        self.budget = budget
        var table: [[Int]] = []
        for index in 0..<board.tileCount {
            let row = index / board.columns
            let column = index % board.columns
            var list: [Int] = []
            if row > 0 { list.append(index - board.columns) }
            if row < board.rows - 1 { list.append(index + board.columns) }
            if column > 0 { list.append(index - 1) }
            if column < board.columns - 1 { list.append(index + 1) }
            table.append(list)
        }
        neighbours = table
    }

    /// Bit mask with one bit per tile of the board, all set.
    public var fullMask: UInt64 {
        tileCount == 64 ? UInt64.max : (UInt64(1) << UInt64(tileCount)) - 1
    }

    /// Number of ways to clear the tiles in `mask` with exactly `targets`
    /// (ascending), counted up to `limit`.
    public mutating func countSolutions(mask: UInt64, targets: [Int], limit: Int) -> Int {
        if mask == 0 { return targets.isEmpty ? 1 : 0 }
        if targets.isEmpty { return 0 }
        if mask.nonzeroBitCount < PathRules.minimumLength * targets.count { return 0 }
        let key = Key(mask: mask, targets: targets)
        if let known = memo[key] { return min(known, limit) }

        var total = 0
        let options = candidates(mask: mask, targets: targets)
        if isExhausted { return total }
        for option in options {
            total += countSolutions(
                mask: mask & ~option.mask,
                targets: removing(option.sum, from: targets),
                limit: limit - total
            )
            if isExhausted { return total }
            if total >= limit { return limit }
        }
        memo[key] = total
        return total
    }

    /// A path that can be played now and keeps the position solvable.
    /// Nil when there is none, or when the budget ran out (`isExhausted`).
    public mutating func firstMove(mask: UInt64, targets: [Int]) -> [Position]? {
        guard mask != 0, !targets.isEmpty else { return nil }
        let options = candidates(mask: mask, targets: targets)
        if isExhausted { return nil }
        for option in options {
            let found = countSolutions(
                mask: mask & ~option.mask,
                targets: removing(option.sum, from: targets),
                limit: 1
            )
            if isExhausted { return nil }
            if found == 1 {
                return option.path.map { Position(row: $0 / columns, column: $0 % columns) }
            }
        }
        return nil
    }

    /// Looks at the opening moves of a fresh board (paths of at most
    /// `maxLength` tiles that match a target) and counts how many keep the
    /// board solvable. A low share means a board full of traps. When there
    /// are more than `sample` openings an evenly spread sample is checked.
    /// Nil when the budget ran out.
    public mutating func openingStats(targets: [Int], maxLength: Int = 7, sample: Int = 120) -> OpeningStats? {
        guard let maxTarget = targets.last else { return OpeningStats(moves: 0, good: 0) }
        let full = fullMask
        let targetSet = Set(targets)
        var seen = Set<UInt64>()
        var openings: [(mask: UInt64, sum: Int)] = []

        for start in 0..<tileCount {
            collectOpenings(
                from: start, used: UInt64(1) << UInt64(start), sum: digits[start], length: 1,
                full: full, maxTarget: maxTarget, maxLength: maxLength, targetSet: targetSet,
                seen: &seen, openings: &openings
            )
            if isExhausted { return nil }
        }
        if openings.count > sample {
            let count = openings.count
            openings = (0..<sample).map { openings[$0 * count / sample] }
        }

        var good = 0
        for opening in openings {
            good += countSolutions(
                mask: full & ~opening.mask,
                targets: removing(opening.sum, from: targets),
                limit: 1
            )
            if isExhausted { return nil }
        }
        return OpeningStats(moves: openings.count, good: good)
    }

    // MARK: Path enumeration

    private mutating func collectOpenings(
        from cell: Int, used: UInt64, sum: Int, length: Int,
        full: UInt64, maxTarget: Int, maxLength: Int, targetSet: Set<Int>,
        seen: inout Set<UInt64>, openings: inout [(mask: UInt64, sum: Int)]
    ) {
        if length >= PathRules.minimumLength, targetSet.contains(sum), seen.insert(used).inserted {
            openings.append((mask: used, sum: sum))
        }
        for next in neighbours[cell] {
            let bit = UInt64(1) << UInt64(next)
            guard full & bit != 0, used & bit == 0 else { continue }
            let total = sum + digits[next]
            if total > maxTarget || length >= maxLength { continue }
            guard spendBudget() else { return }
            collectOpenings(
                from: next, used: used | bit, sum: total, length: length + 1,
                full: full, maxTarget: maxTarget, maxLength: maxLength, targetSet: targetSet,
                seen: &seen, openings: &openings
            )
            if isExhausted { return }
        }
    }

    /// Every distinct set of tiles that forms a path through the pivot tile
    /// with a sum equal to an open target.
    private mutating func candidates(mask: UInt64, targets: [Int]) -> [Candidate] {
        let pivot = pivotCell(in: mask)
        guard pivot >= 0, let maxTarget = targets.last else { return [] }
        var state = Enumeration(mask: mask, maxTarget: maxTarget, targetSet: Set(targets), pivot: pivot)
        state.armA = [pivot]
        extendFirstArm(from: pivot, used: UInt64(1) << UInt64(pivot), sum: digits[pivot], state: &state)
        return state.out
    }

    /// A path through the pivot is two arms leaving it. This grows the first
    /// arm and, at every length, lets the second arm grow from the pivot.
    private mutating func extendFirstArm(from cell: Int, used: UInt64, sum: Int, state: inout Enumeration) {
        extendSecondArm(from: state.pivot, used: used, sum: sum, state: &state)
        for next in neighbours[cell] {
            if isExhausted { return }
            let bit = UInt64(1) << UInt64(next)
            guard state.mask & bit != 0, used & bit == 0 else { continue }
            let total = sum + digits[next]
            if total > state.maxTarget { continue }
            guard spendBudget() else { return }
            state.armA.append(next)
            extendFirstArm(from: next, used: used | bit, sum: total, state: &state)
            state.armA.removeLast()
        }
    }

    private mutating func extendSecondArm(from cell: Int, used: UInt64, sum: Int, state: inout Enumeration) {
        if state.armA.count + state.armB.count >= PathRules.minimumLength,
           state.targetSet.contains(sum),
           state.seen.insert(used).inserted {
            state.out.append(Candidate(mask: used, sum: sum, path: state.armA.reversed() + state.armB))
        }
        for next in neighbours[cell] {
            if isExhausted { return }
            let bit = UInt64(1) << UInt64(next)
            guard state.mask & bit != 0, used & bit == 0 else { continue }
            let total = sum + digits[next]
            if total > state.maxTarget { continue }
            guard spendBudget() else { return }
            state.armB.append(next)
            extendSecondArm(from: next, used: used | bit, sum: total, state: &state)
            state.armB.removeLast()
        }
    }

    /// The remaining tile with the fewest remaining neighbours, or -1 when a
    /// tile has none left (such a tile can never be part of a path).
    private func pivotCell(in mask: UInt64) -> Int {
        var best = -1
        var bestCount = 5
        for index in 0..<tileCount where mask & (UInt64(1) << UInt64(index)) != 0 {
            var count = 0
            for next in neighbours[index] where mask & (UInt64(1) << UInt64(next)) != 0 {
                count += 1
            }
            if count == 0 { return -1 }
            if count < bestCount {
                bestCount = count
                best = index
            }
        }
        return best
    }

    private mutating func spendBudget() -> Bool {
        budget -= 1
        if budget < 0 {
            isExhausted = true
            return false
        }
        return true
    }

    private func removing(_ value: Int, from targets: [Int]) -> [Int] {
        var rest = targets
        if let index = rest.firstIndex(of: value) {
            rest.remove(at: index)
        }
        return rest
    }
}
