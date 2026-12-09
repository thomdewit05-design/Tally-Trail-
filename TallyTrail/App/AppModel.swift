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

    /// A short message shown on top of the current screen, then cleared.
    @Published var notice: Notice?

    enum Notice: Equatable {
        case noVideo
    }

    let config: GameConfig
    let ads: AdService
    private(set) lazy var rewards: RewardGate = AdRewardGate(
        ads: ads,
        onTap: { [weak self] kind in
            guard let self else { return }
            let today = self.today
            self.update { $0.metrics.noteRewardedTap(kind.rawValue, on: today) }
        },
        onUnavailable: { [weak self] in
            self?.notice = .noVideo
        }
    )

    private let file: ProgressFile
    private let fixedDay: PuzzleDay?

    init(options: LaunchOptions = .current, config: GameConfig = .standard, ads: AdService? = nil) {
        self.config = config
        self.ads = ads ?? options.stubAds.map { StubAdService(mode: $0) } ?? AdMobAdService()
        file = ProgressFile()
        fixedDay = options.fixedDay
        if options.resetProgress {
            file.delete()
        }
        var loaded = file.load()
        if options.skipTutorial {
            loaded.tutorialCompleted = true
        }
        if let boards = options.boardsSolved {
            loaded.boardsSolved = max(loaded.boardsSolved, boards)
        }
        loaded.metrics.noteSession()
        progress = loaded
        today = options.fixedDay ?? Self.currentDay(config: config)
        file.save(loaded)
        self.ads.onImpression = { [weak self] format in
            guard let self else { return }
            let today = self.today
            self.update { $0.metrics.noteImpression(format, on: today) }
        }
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
        if !progress.ads.adsRemoved, progress.tutorialCompleted,
           progress.boardsSolved >= config.adFreeBoardsAfterInstall {
            // The board about to be played may be followed by an interstitial.
            ads.prepareInterstitial()
        }
        return GameViewModel(puzzle: puzzle, app: self)
    }

    // MARK: Advertising

    /// Consent and ad loading start once the tutorial is behind the player,
    /// so the first minutes of the game stay free of questions.
    func startAdsIfReady() {
        if progress.tutorialCompleted {
            ads.start()
        }
    }

    func showsBanner(on puzzle: PuzzleID) -> Bool {
        AdPolicy.showsBanner(on: puzzle, progress: progress, config: config)
    }

    func interstitialDue(after puzzle: PuzzleID, newlySolved: Bool) -> Bool {
        AdPolicy.interstitialDue(
            after: puzzle, newlySolved: newlySolved, progress: progress,
            today: today, now: Date().timeIntervalSince1970, config: config
        )
    }

    /// Called when the player leaves a result screen. Shows the interstitial
    /// that was due, if one is ready, and then carries on in any case.
    func leaveResult(of puzzle: PuzzleID, interstitialDue: Bool, then proceed: @escaping () -> Void) {
        guard interstitialDue else {
            proceed()
            return
        }
        ads.showInterstitial { [weak self] shown in
            if shown, let self {
                let today = self.today
                self.update { $0.noteInterstitialShown(after: puzzle, today: today, now: Date().timeIntervalSince1970) }
            }
            proceed()
        }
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
