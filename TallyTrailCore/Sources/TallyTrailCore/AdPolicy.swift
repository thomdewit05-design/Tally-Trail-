/// The three kinds of advertisement the game shows.
public enum AdFormat: String, Codable, CaseIterable, Sendable {
    case banner
    case interstitial
    case rewarded
}

/// What the advertising rules remember between boards and launches.
public struct AdState: Codable, Equatable, Sendable {
    /// Clock reading (seconds) when the last interstitial was shown.
    public var lastInterstitialAt: Double?
    public var practiceBoardsSinceInterstitial = 0
    /// Calendar day of the last interstitial after a daily set, and how many
    /// were shown on that day.
    public var dailyInterstitialDay: Int?
    public var dailyInterstitialsShown = 0
    /// Set by the one purchase: no banner and no interstitials any more.
    /// Rewarded videos stay, because the player chooses those.
    public var adsRemoved = false

    public init() {}

    private enum CodingKeys: String, CodingKey {
        case lastInterstitialAt, practiceBoardsSinceInterstitial
        case dailyInterstitialDay, dailyInterstitialsShown, adsRemoved
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        lastInterstitialAt = try values.decodeIfPresent(Double.self, forKey: .lastInterstitialAt)
        practiceBoardsSinceInterstitial = try values.decodeIfPresent(Int.self, forKey: .practiceBoardsSinceInterstitial) ?? 0
        dailyInterstitialDay = try values.decodeIfPresent(Int.self, forKey: .dailyInterstitialDay)
        dailyInterstitialsShown = try values.decodeIfPresent(Int.self, forKey: .dailyInterstitialsShown) ?? 0
        adsRemoved = try values.decodeIfPresent(Bool.self, forKey: .adsRemoved) ?? false
    }
}

/// Counts kept on the device only: boards per session, impressions per
/// format per day and taps on rewarded buttons per day.
public struct AdMetrics: Codable, Equatable, Sendable {
    public var sessions = 0
    /// Boards solved since counting started (daily replays included).
    public var boardsPlayed = 0
    /// Day index -> `AdFormat.rawValue` -> impressions.
    public var impressions: [Int: [String: Int]] = [:]
    /// Day index -> reward name -> taps on its button.
    public var rewardedTaps: [Int: [String: Int]] = [:]

    /// Days of detail that are kept.
    public static let daysKept = 60

    public init() {}

    private enum CodingKeys: String, CodingKey {
        case sessions, boardsPlayed, impressions, rewardedTaps
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        sessions = try values.decodeIfPresent(Int.self, forKey: .sessions) ?? 0
        boardsPlayed = try values.decodeIfPresent(Int.self, forKey: .boardsPlayed) ?? 0
        impressions = try values.decodeIfPresent([Int: [String: Int]].self, forKey: .impressions) ?? [:]
        rewardedTaps = try values.decodeIfPresent([Int: [String: Int]].self, forKey: .rewardedTaps) ?? [:]
    }

    public var boardsPerSession: Double {
        sessions == 0 ? 0 : Double(boardsPlayed) / Double(sessions)
    }

    public func impressions(of format: AdFormat, on day: PuzzleDay) -> Int {
        impressions[day.index]?[format.rawValue] ?? 0
    }

    public func rewardedTaps(on day: PuzzleDay) -> Int {
        rewardedTaps[day.index]?.values.reduce(0, +) ?? 0
    }

    public mutating func noteSession() {
        sessions += 1
    }

    public mutating func noteImpression(_ format: AdFormat, on day: PuzzleDay) {
        impressions[day.index, default: [:]][format.rawValue, default: 0] += 1
        trim(today: day)
    }

    public mutating func noteRewardedTap(_ reward: String, on day: PuzzleDay) {
        rewardedTaps[day.index, default: [:]][reward, default: 0] += 1
        trim(today: day)
    }

    private mutating func trim(today: PuzzleDay) {
        let oldest = today.index - Self.daysKept
        impressions = impressions.filter { $0.key > oldest }
        rewardedTaps = rewardedTaps.filter { $0.key > oldest }
    }
}

/// When a banner or interstitial may be shown. Pure rules: no SDK, no
/// clock; the caller passes the time and the day. Rewarded videos are not
/// decided here, because they only ever start from a tap by the player.
public enum AdPolicy {
    /// True while the player is still inside the ad-free start: the tutorial
    /// and the first boards after install.
    public static func isInAdFreeStart(_ progress: PlayerProgress, config: GameConfig = .standard) -> Bool {
        !progress.tutorialCompleted || progress.boardsSolved < config.adFreeBoardsAfterInstall
    }

    /// Whether the banner strip under the board is shown while `puzzle` is
    /// being played.
    public static func showsBanner(on puzzle: PuzzleID, progress: PlayerProgress, config: GameConfig = .standard) -> Bool {
        guard config.showsBanner, !progress.ads.adsRemoved else { return false }
        if case .tutorial = puzzle { return false }
        return !isInAdFreeStart(progress, config: config)
    }

    /// Whether an interstitial follows the result screen of `puzzle`. Ask
    /// after `recordSolved`, passing what it returned as `newlySolved`.
    /// There is no rule that allows one before or during a board.
    public static func interstitialDue(
        after puzzle: PuzzleID,
        newlySolved: Bool,
        progress: PlayerProgress,
        today: PuzzleDay,
        now: Double,
        config: GameConfig = .standard
    ) -> Bool {
        guard newlySolved, !progress.ads.adsRemoved, progress.tutorialCompleted else { return false }
        // The board just solved must not be one of the ad-free first boards.
        guard progress.boardsSolved > config.adFreeBoardsAfterInstall else { return false }
        switch puzzle {
        case .tutorial:
            return false
        case .practice:
            guard config.practiceBoardsPerInterstitial > 0,
                  progress.ads.practiceBoardsSinceInterstitial >= config.practiceBoardsPerInterstitial else {
                return false
            }
            if let last = progress.ads.lastInterstitialAt, now >= last,
               now - last < config.minSecondsBetweenInterstitials {
                return false
            }
            return true
        case .daily(let day, _):
            guard progress.isDayComplete(day) else { return false }
            let shownToday = progress.ads.dailyInterstitialDay == today.index ? progress.ads.dailyInterstitialsShown : 0
            return shownToday < config.dailyInterstitialsPerDay
        }
    }
}

extension PlayerProgress {
    /// Call when an interstitial was really shown after `puzzle`.
    public mutating func noteInterstitialShown(after puzzle: PuzzleID, today: PuzzleDay, now: Double) {
        ads.lastInterstitialAt = now
        switch puzzle {
        case .practice:
            ads.practiceBoardsSinceInterstitial = 0
        case .daily:
            if ads.dailyInterstitialDay != today.index {
                ads.dailyInterstitialDay = today.index
                ads.dailyInterstitialsShown = 0
            }
            ads.dailyInterstitialsShown += 1
        case .tutorial:
            break
        }
    }
}
