/// Every tunable number of the game in one place, so limits can be adjusted
/// after launch without touching the code that uses them.
public struct GameConfig: Sendable {
    // MARK: Boards

    /// Undos a player gets for free on every board.
    public var freeUndosPerBoard = 3
    /// Undos granted by one rewarded video once the free ones are gone.
    public var undosPerReward = 3
    /// Hints per calendar day that need no rewarded video.
    public var freeHintsPerDay = 1

    // MARK: Daily loop

    /// True: a new daily puzzle starts at midnight in the player's own time
    /// zone. False: at midnight UTC for everyone. Either way the same
    /// calendar date gives the same boards on every device.
    public var dailyUsesLocalDate = true
    /// How many past days the archive shows.
    public var archiveLength = 30
    /// Most recent past days that open without a rewarded video (1 = yesterday).
    public var freeArchiveDays = 1

    public static let standard = GameConfig()

    public init() {}
}
