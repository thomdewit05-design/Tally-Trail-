import SwiftUI
import TallyTrailCore

@MainActor
final class GameViewModel: ObservableObject, Identifiable {
    @Published private(set) var session: GameSession
    @Published private(set) var input = PathInput()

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
    }

    private func submit(_ path: [Position]) {
        let result = withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            session.submit(path)
        }
        switch result {
        case .cleared:
            if session.isSolved {
                session.elapsedSeconds = Date().timeIntervalSince(startedAt)
            }
            Haptics.success()
        case .noMatch, .invalid:
            Haptics.rejected()
        }
    }
}
