import SwiftUI
import TallyTrailCore

@MainActor
final class GameViewModel: ObservableObject {
    let puzzle: PuzzleID

    @Published private(set) var session: GameSession
    @Published private(set) var input = PathInput()
    /// True when no sequence of moves can clear the board any more.
    @Published private(set) var isStuck = false
    /// The sum of the last path that matched no target, shown briefly.
    @Published private(set) var rejectedSum: Int?
    /// Goes up on every rejected path; drives the shake animation.
    @Published private(set) var rejectionCount = 0
    /// A correct path to outline on the board, after a hint or in the tutorial.
    @Published private(set) var hintPath: [Position] = []
    /// Decided once when the board opens, so the banner never appears or
    /// disappears half-way through a board.
    let showsBanner: Bool
    /// An interstitial follows when the player leaves the result screen.
    private(set) var interstitialDue = false

    private unowned let app: AppModel
    private var activeSince: Date?

    /// Kept small so the check after a move never causes a visible pause. If
    /// it runs out the board is simply not reported as stuck.
    private static let stuckCheckBudget = 400_000

    init(puzzle: PuzzleID, app: AppModel) {
        self.puzzle = puzzle
        self.app = app
        showsBanner = app.showsBanner(on: puzzle)
        if let saved = app.progress.saved[puzzle.key], !saved.isSolved {
            session = saved
        } else {
            session = GameSession(board: puzzle.makeBoard(), freeUndos: app.config.freeUndosPerBoard)
        }
        isStuck = session.isStuck(budget: Self.stuckCheckBudget)
        showTutorialGuide()
    }

    var board: Board { session.board }
    var path: [Position] { input.path }

    var isTutorial: Bool {
        if case .tutorial = puzzle { return true }
        return false
    }

    /// The sum of the path being built, or nil when nothing is selected.
    var runningSum: Int? {
        path.isEmpty ? nil : session.sum(of: path)
    }

    /// Index of the unused target the current path would clear, if any.
    var matchingTargetIndex: Int? {
        guard path.count >= PathRules.minimumLength, let sum = runningSum else { return nil }
        return board.targets.indices.first { board.targets[$0] == sum && !session.isTargetUsed(at: $0) }
    }

    var canRestart: Bool {
        !session.moves.isEmpty && !session.isSolved
    }

    /// The free undos are gone but there is a move to take back.
    var undoNeedsReward: Bool {
        session.undosRemaining == 0 && !session.moves.isEmpty && !session.isSolved
    }

    var hintNeedsReward: Bool {
        app.freeHintsLeft == 0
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

    private func submit(_ path: [Position]) {
        let result = withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            session.submit(path)
        }
        switch result {
        case .cleared:
            hintPath = []
            Haptics.success()
            if session.isSolved {
                finish()
            } else {
                isStuck = session.isStuck(budget: Self.stuckCheckBudget)
                showTutorialGuide()
                save()
            }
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

    // MARK: Undo, start over, hint

    /// Takes back the last move, or asks for a rewarded video first when the
    /// free undos are used up.
    func undo() {
        if undoNeedsReward {
            app.rewards.request(.undos) { [weak self] granted in
                guard granted, let self else { return }
                self.session.grantUndos(self.app.config.undosPerReward)
                self.save()
            }
            return
        }
        input.reset()
        let undone = withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            session.undo()
        }
        guard undone != nil else { return }
        Haptics.tile()
        afterBoardChange()
    }

    func restart() {
        input.reset()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            session.restart()
        }
        afterBoardChange()
    }

    /// Outlines one correct path. The first hint of the day is free, later
    /// ones go through the reward gate. A stuck board has no correct path;
    /// the warning under the board already says so.
    func requestHint() {
        guard !session.isSolved, hintPath.isEmpty, case .path? = session.peekHint() else { return }
        if app.freeHintsLeft > 0 {
            let today = app.today
            app.update { $0.useFreeHint(today: today) }
            revealHint()
        } else {
            app.rewards.request(.hint) { [weak self] granted in
                if granted {
                    self?.revealHint()
                }
            }
        }
    }

    private func revealHint() {
        guard case .path(let path)? = session.useHint() else { return }
        input.reset()
        withAnimation(.easeInOut(duration: 0.25)) {
            hintPath = path
        }
        save()
    }

    private func afterBoardChange() {
        rejectedSum = nil
        hintPath = []
        isStuck = session.isStuck(budget: Self.stuckCheckBudget)
        showTutorialGuide()
        save()
    }

    /// Tutorial boards always outline the next path of their solution.
    private func showTutorialGuide() {
        guard isTutorial, case .path(let path)? = session.peekHint() else { return }
        hintPath = path
    }

    // MARK: Time and storage

    /// Play time only runs while the board is on screen and the app is active.
    func setActive(_ active: Bool) {
        if active {
            if activeSince == nil, !session.isSolved {
                activeSince = Date()
            }
        } else if activeSince != nil {
            bankTime()
            save()
        }
    }

    private func bankTime() {
        if let since = activeSince {
            session.elapsedSeconds += Date().timeIntervalSince(since)
            activeSince = nil
        }
    }

    private func save() {
        guard !isTutorial, !session.isSolved else { return }
        var snapshot = session
        if let since = activeSince {
            snapshot.elapsedSeconds += Date().timeIntervalSince(since)
        }
        let key = puzzle.key
        app.update { $0.saved[key] = snapshot.moves.isEmpty && snapshot.hintsUsed == 0 ? nil : snapshot }
    }

    private func finish() {
        bankTime()
        isStuck = false
        // The tutorial is marked done by its own screen, after the last board.
        guard !isTutorial else { return }
        let result = BoardResult(stars: session.stars ?? 1, seconds: session.elapsedSeconds)
        let solved = self.puzzle
        var newlySolved = false
        app.update { newlySolved = $0.recordSolved(solved, result: result) }
        interstitialDue = app.interstitialDue(after: solved, newlySolved: newlySolved)
    }

    /// Hands out the pending interstitial once, so a double tap on the
    /// result screen cannot show two.
    func takeInterstitialDue() -> Bool {
        defer { interstitialDue = false }
        return interstitialDue
    }
}
