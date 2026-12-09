import SwiftUI
import TallyTrailCore

@MainActor
final class GameViewModel: ObservableObject, Identifiable {
    @Published private(set) var session: GameSession
    @Published private(set) var input = PathInput()
    /// True when no sequence of moves can clear the board any more.
    @Published private(set) var isStuck = false
    /// The sum of the last path that matched no target, shown briefly.
    @Published private(set) var rejectedSum: Int?
    /// Goes up on every rejected path; drives the shake animation.
    @Published private(set) var rejectionCount = 0

    private let startedAt = Date()

    init(board: Board) {
        session = GameSession(board: board)
    }

    var board: Board { session.board }
    var path: [Position] { input.path }

    /// The sum of the path being built, or nil when nothing is selected.
    var runningSum: Int? {
        path.isEmpty ? nil : session.sum(of: path)
    }

    /// Index of the unused target the current path would clear, if any.
    var matchingTargetIndex: Int? {
        guard path.count >= PathRules.minimumLength, let sum = runningSum else { return nil }
        return board.targets.indices.first { board.targets[$0] == sum && !session.isTargetUsed(at: $0) }
    }

    // MARK: Input

    func touch(at cell: Position?) {
        guard !session.isSolved else { return }
        if input.touch(at: cell, in: session) {
            rejectedSum = nil
            Haptics.tile()
        }
    }

    func touchEnded() {
        if let path = input.touchEnded() {
            submit(path)
        }
    }

    /// A single tap, as VoiceOver sends it.
    func activate(_ cell: Position) {
        touch(at: cell)
        touchEnded()
    }

    func undo() {
        input.reset()
        let undone = withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            session.undo()
        }
        if undone != nil {
            Haptics.tile()
        }
        rejectedSum = nil
        isStuck = session.isStuck(budget: Self.stuckCheckBudget)
    }

    func restart() {
        input.reset()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            session.restart()
        }
        rejectedSum = nil
        isStuck = false
    }

    var canRestart: Bool {
        !session.moves.isEmpty && !session.isSolved
    }

    /// Kept small so the check after a move never causes a visible pause. If
    /// it runs out the board is simply not reported as stuck.
    private static let stuckCheckBudget = 400_000

    private func submit(_ path: [Position]) {
        let result = withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            session.submit(path)
        }
        switch result {
        case .cleared:
            if session.isSolved {
                session.elapsedSeconds = Date().timeIntervalSince(startedAt)
            }
            isStuck = session.isStuck(budget: Self.stuckCheckBudget)
            Haptics.success()
        case .noMatch(let sum):
            rejectedSum = sum
            withAnimation(.linear(duration: 0.35)) {
                rejectionCount += 1
            }
            Haptics.rejected()
        case .invalid:
            Haptics.rejected()
        }
    }
}
