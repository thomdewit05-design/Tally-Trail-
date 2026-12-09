/// Turns touches on tiles into a path. Supports two ways of playing:
///
/// - Dragging: the path follows the finger and is submitted on release.
/// - Tapping: each tap on an adjacent tile extends the path, a tap on the
///   last tile submits it. This is what VoiceOver users rely on.
///
/// The view only reports which tile is under the finger; all rules live here
/// so they can be unit tested without a UI.
public struct PathInput: Equatable, Sendable {
    public private(set) var path: [Position] = []

    private var isTouching = false
    private var startCell: Position?
    private var currentCell: Position?
    private var pathAtStart: [Position] = []
    private var movedDuringTouch = false

    public init() {}

    /// Reports the tile under the finger, or nil when it is between tiles.
    /// Call for the first touch and for every movement.
    /// Returns true when the path changed.
    @discardableResult
    public mutating func touch(at cell: Position?, in session: GameSession) -> Bool {
        let cell = cell.flatMap { session.canExtend([], with: $0) ? $0 : nil }
        if isTouching {
            return moved(to: cell, in: session)
        }
        return began(at: cell, in: session)
    }

    /// Call when the finger lifts. Returns a path to submit, if any.
    public mutating func touchEnded() -> [Position]? {
        guard isTouching else { return nil }
        isTouching = false

        if movedDuringTouch {
            let dragged = path
            path = []
            return dragged.count >= PathRules.minimumLength ? dragged : nil
        }
        guard let cell = startCell else {
            path = []
            return nil
        }
        if pathAtStart.last == cell {
            // A tap on the last tile confirms the path, or deselects a lone tile.
            path = []
            return pathAtStart.count >= PathRules.minimumLength ? pathAtStart : nil
        }
        if pathAtStart.count >= 2, pathAtStart[pathAtStart.count - 2] == cell {
            path.removeLast()
        }
        return nil
    }

    public mutating func reset() {
        self = PathInput()
    }

    private mutating func began(at cell: Position?, in session: GameSession) -> Bool {
        isTouching = true
        movedDuringTouch = false
        startCell = cell
        currentCell = cell
        pathAtStart = path
        guard let cell else { return false }

        if path.last == cell || isSecondToLast(cell) {
            return false
        }
        if !path.isEmpty, session.canExtend(path, with: cell) {
            path.append(cell)
        } else {
            path = [cell]
        }
        return true
    }

    private mutating func moved(to cell: Position?, in session: GameSession) -> Bool {
        guard let cell, cell != currentCell else { return false }
        currentCell = cell

        if path.last == cell {
            return false
        }
        if isSecondToLast(cell) {
            path.removeLast()
        } else if path.isEmpty {
            path = [cell]
        } else if session.canExtend(path, with: cell) {
            path.append(cell)
        } else {
            return false
        }
        movedDuringTouch = true
        return true
    }

    private func isSecondToLast(_ cell: Position) -> Bool {
        path.count >= 2 && path[path.count - 2] == cell
    }
}
