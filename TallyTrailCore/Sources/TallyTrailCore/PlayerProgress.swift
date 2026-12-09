public struct BoardResult: Codable, Equatable, Sendable {
    public var stars: Int
    public var seconds: Double

    public init(stars: Int, seconds: Double) {
        self.stars = stars
        self.seconds = seconds
    }
}

public enum ArchiveAccess: Equatable, Sendable {
    case open
    /// Opens after a rewarded video.
    case locked
    /// Not part of the archive (today, the future, or too long ago).
    case unavailable
}

public struct Stats: Equatable, Sendable {
    public var daysPlayed = 0
    public var currentStreak = 0
    public var longestStreak = 0
    public var boardsSolved = 0
    /// Daily boards solved with 1, 2 and 3 stars, at index 0, 1 and 2.
    public var starCounts = [0, 0, 0]
    /// Fastest daily solve per level, keyed by `Difficulty.rawValue`.
    public var bestSeconds: [Int: Double] = [:]
}

/// Everything the game remembers on the device. All rules about streaks,
/// archive access and free hints are answered here, without UI or clock.
public struct PlayerProgress: Codable, Equatable, Sendable {
    /// Day index -> `Difficulty.rawValue` -> first result on that board.
    public var daily: [Int: [Int: BoardResult]] = [:]
    /// Missed days that were repaired with a rewarded video.
    public var rescuedDays: Set<Int> = []
    public var unlockedArchiveDays: Set<Int> = []
    public var practiceLevelsCompleted = 0
    public var tutorialCompleted = false
    public var hintsUsedByDay: [Int: Int] = [:]
    /// Boards solved in total (daily and practice).
    public var boardsSolved = 0
    /// Boards the player left half-way, by `PuzzleID.key`.
    public var saved: [String: GameSession] = [:]
    /// What the advertising rules need to remember.
    public var ads = AdState()
    /// Local counts of boards, ad impressions and reward taps.
    public var metrics = AdMetrics()

    public init() {}

    private enum CodingKeys: String, CodingKey {
        case daily, rescuedDays, unlockedArchiveDays, practiceLevelsCompleted
        case tutorialCompleted, hintsUsedByDay, boardsSolved, saved, ads, metrics
    }

    /// Missing fields fall back to their defaults, so files written by an
    /// older version keep loading after new fields are added.
    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        daily = try values.decodeIfPresent([Int: [Int: BoardResult]].self, forKey: .daily) ?? [:]
        rescuedDays = try values.decodeIfPresent(Set<Int>.self, forKey: .rescuedDays) ?? []
        unlockedArchiveDays = try values.decodeIfPresent(Set<Int>.self, forKey: .unlockedArchiveDays) ?? []
        practiceLevelsCompleted = try values.decodeIfPresent(Int.self, forKey: .practiceLevelsCompleted) ?? 0
        tutorialCompleted = try values.decodeIfPresent(Bool.self, forKey: .tutorialCompleted) ?? false
        hintsUsedByDay = try values.decodeIfPresent([Int: Int].self, forKey: .hintsUsedByDay) ?? [:]
        boardsSolved = try values.decodeIfPresent(Int.self, forKey: .boardsSolved) ?? 0
        saved = try values.decodeIfPresent([String: GameSession].self, forKey: .saved) ?? [:]
        ads = try values.decodeIfPresent(AdState.self, forKey: .ads) ?? AdState()
        metrics = try values.decodeIfPresent(AdMetrics.self, forKey: .metrics) ?? AdMetrics()
    }

    // MARK: Results

    public func result(day: PuzzleDay, difficulty: Difficulty) -> BoardResult? {
        daily[day.index]?[difficulty.rawValue]
    }

    public func isSolved(_ puzzle: PuzzleID) -> Bool {
        switch puzzle {
        case .daily(let day, let difficulty):
            return result(day: day, difficulty: difficulty) != nil
        case .practice(let level):
            return level <= practiceLevelsCompleted
        case .tutorial:
            return tutorialCompleted
        }
    }

    public func isDayComplete(_ day: PuzzleDay) -> Bool {
        Difficulty.allCases.allSatisfy { result(day: day, difficulty: $0) != nil }
    }

    /// Stores the outcome of a solved board. A daily board keeps its first
    /// result, so replaying it cannot polish a shared score. Returns false
    /// for such a replay and for tutorial boards.
    @discardableResult
    public mutating func recordSolved(_ puzzle: PuzzleID, result: BoardResult) -> Bool {
        saved[puzzle.key] = nil
        switch puzzle {
        case .daily(let day, let difficulty):
            metrics.boardsPlayed += 1
            guard self.result(day: day, difficulty: difficulty) == nil else { return false }
            daily[day.index, default: [:]][difficulty.rawValue] = result
            boardsSolved += 1
            return true
        case .practice(let level):
            metrics.boardsPlayed += 1
            practiceLevelsCompleted = max(practiceLevelsCompleted, level)
            boardsSolved += 1
            ads.practiceBoardsSinceInterstitial += 1
            return true
        case .tutorial(let index):
            if index >= TutorialBoards.all.count - 1 {
                tutorialCompleted = true
            }
            return false
        }
    }

    /// The first unsolved daily board of `day` after `difficulty`, if any.
    public func nextDailyBoard(day: PuzzleDay, after difficulty: Difficulty) -> Difficulty? {
        Difficulty.allCases.first { $0.rawValue > difficulty.rawValue && result(day: day, difficulty: $0) == nil }
    }

    // MARK: Streak

    /// A day counts when its easy daily board was solved, or it was rescued.
    public func countsForStreak(_ day: PuzzleDay) -> Bool {
        result(day: day, difficulty: .easy) != nil || rescuedDays.contains(day.index)
    }

    /// Days in a row up to today. Before today's board is solved the streak
    /// that ended yesterday is still shown, because it can still be extended.
    public func streak(today: PuzzleDay) -> Int {
        var day = countsForStreak(today) ? today : today.adding(-1)
        var count = 0
        while countsForStreak(day) {
            count += 1
            day = day.adding(-1)
        }
        return count
    }

    /// True when exactly yesterday was missed and the day before was not:
    /// the one gap a rewarded video may repair.
    public func canRescueStreak(today: PuzzleDay) -> Bool {
        !countsForStreak(today.adding(-1)) && countsForStreak(today.adding(-2))
    }

    public mutating func rescueStreak(today: PuzzleDay) {
        guard canRescueStreak(today: today) else { return }
        rescuedDays.insert(today.adding(-1).index)
    }

    public var longestStreak: Int {
        let easy = daily.filter { $0.value[Difficulty.easy.rawValue] != nil }.map(\.key)
        let days = Set(easy).union(rescuedDays).sorted()
        var longest = 0
        var run = 0
        var previous: Int?
        for day in days {
            run = previous == day - 1 ? run + 1 : 1
            longest = max(longest, run)
            previous = day
        }
        return longest
    }

    // MARK: Archive

    public func archiveAccess(for day: PuzzleDay, today: PuzzleDay, config: GameConfig = .standard) -> ArchiveAccess {
        let age = today.index - day.index
        guard age >= 1, age <= config.archiveLength else { return .unavailable }
        if age <= config.freeArchiveDays || unlockedArchiveDays.contains(day.index) || daily[day.index] != nil {
            return .open
        }
        return .locked
    }

    public mutating func unlockArchiveDay(_ day: PuzzleDay) {
        unlockedArchiveDays.insert(day.index)
    }

    // MARK: Hints

    public func freeHintsLeft(today: PuzzleDay, config: GameConfig = .standard) -> Int {
        max(0, config.freeHintsPerDay - hintsUsedByDay[today.index, default: 0])
    }

    public mutating func useFreeHint(today: PuzzleDay) {
        hintsUsedByDay[today.index, default: 0] += 1
        // Only today matters; drop older counters so the file stays small.
        hintsUsedByDay = hintsUsedByDay.filter { $0.key >= today.index }
    }

    // MARK: Statistics

    public func stats(today: PuzzleDay) -> Stats {
        var stats = Stats()
        stats.daysPlayed = daily.values.filter { !$0.isEmpty }.count
        stats.currentStreak = streak(today: today)
        stats.longestStreak = longestStreak
        stats.boardsSolved = boardsSolved
        for boards in daily.values {
            for (level, result) in boards {
                if (1...3).contains(result.stars) {
                    stats.starCounts[result.stars - 1] += 1
                }
                stats.bestSeconds[level] = min(stats.bestSeconds[level] ?? result.seconds, result.seconds)
            }
        }
        return stats
    }
}

/// The result text behind the share button: no spoilers, no words to
/// translate.
public enum ShareText {
    public static func make(day: PuzzleDay, progress: PlayerProgress, streak: Int, title: String = "Tally Trail") -> String {
        var lines = ["\(title) #\(day.number)"]
        for difficulty in Difficulty.allCases {
            let size = difficulty.spec.size
            let stars = progress.result(day: day, difficulty: difficulty)
                .map { String(repeating: "⭐", count: max(1, min(3, $0.stars))) } ?? "—"
            lines.append("\(size)×\(size) \(stars)")
        }
        if streak > 0 {
            lines.append("🔥 \(streak)")
        }
        return lines.joined(separator: "\n")
    }
}
