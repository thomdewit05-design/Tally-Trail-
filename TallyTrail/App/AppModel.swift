import SwiftUI
import TallyTrailCore

/// App-wide state: the stored progress, which day it is, and which board is
/// open. Views read it from the environment.
@MainActor
final class AppModel: ObservableObject {
    @Published private(set) var progress: PlayerProgress
    @Published private(set) var today: PuzzleDay
    /// The board shown full screen, or nil when the player is in the menus.
    @Published var activePuzzle: PuzzleID?

    let config: GameConfig
    let rewards: RewardGate

    private let file: ProgressFile
    private let fixedDay: PuzzleDay?

    init(options: LaunchOptions = .current, config: GameConfig = .standard, rewards: RewardGate? = nil) {
        self.config = config
        self.rewards = rewards ?? InstantRewardGate()
        file = ProgressFile()
        fixedDay = options.fixedDay
        if options.resetProgress {
            file.delete()
        }
        var loaded = file.load()
        if options.skipTutorial {
            loaded.tutorialCompleted = true
        }
        progress = loaded
        today = options.fixedDay ?? Self.currentDay(config: config)
    }

    // MARK: Calendar

    /// Call when the app becomes active or the date changes.
    func refreshToday() {
        let day = fixedDay ?? Self.currentDay(config: config)
        if day != today {
            today = day
        }
    }

    private static func currentDay(config: GameConfig) -> PuzzleDay {
        var calendar = Calendar(identifier: .gregorian)
        if !config.dailyUsesLocalDate, let utc = TimeZone(identifier: "UTC") {
            calendar.timeZone = utc
        }
        let parts = calendar.dateComponents([.year, .month, .day], from: Date())
        return PuzzleDay(year: parts.year ?? 1970, month: parts.month ?? 1, day: parts.day ?? 1)
    }

    /// The calendar date of a puzzle day, for display.
    static func date(of day: PuzzleDay) -> Date {
        let parts = day.components
        let calendar = Calendar(identifier: .gregorian)
        return calendar.date(from: DateComponents(year: parts.year, month: parts.month, day: parts.day, hour: 12)) ?? Date()
    }

    // MARK: PlayerProgress

    func update(_ change: (inout PlayerProgress) -> Void) {
        var copy = progress
        change(&copy)
        guard copy != progress else { return }
        progress = copy
        file.save(copy)
    }

    var streak: Int {
        progress.streak(today: today)
    }

    var freeHintsLeft: Int {
        progress.freeHintsLeft(today: today, config: config)
    }

    var nextPracticeLevel: Int {
        progress.practiceLevelsCompleted + 1
    }

    var shareText: String {
        ShareText.make(day: today, progress: progress, streak: streak)
    }

    // MARK: Boards

    func makeGame(_ puzzle: PuzzleID) -> GameViewModel {
        GameViewModel(puzzle: puzzle, app: self)
    }

    /// Where the "next" button on the win screen leads, if anywhere.
    func puzzle(after puzzle: PuzzleID) -> PuzzleID? {
        switch puzzle {
        case .daily(let day, let difficulty):
            return progress.nextDailyBoard(day: day, after: difficulty).map { .daily(day: day, difficulty: $0) }
        case .practice(let level):
            return .practice(level: level + 1)
        case .tutorial(let index):
            return index + 1 < TutorialBoards.all.count ? .tutorial(index: index + 1) : nil
        }
    }

    // MARK: Rewards

    func rescueStreak() {
        guard progress.canRescueStreak(today: today) else { return }
        rewards.request(.streakRescue) { [weak self] granted in
            guard granted, let self else { return }
            self.update { $0.rescueStreak(today: self.today) }
        }
    }

    func unlockArchiveDay(_ day: PuzzleDay, then open: @escaping () -> Void) {
        rewards.request(.archiveDay) { [weak self] granted in
            guard granted, let self else { return }
            self.update { $0.unlockArchiveDay(day) }
            open()
        }
    }
}
