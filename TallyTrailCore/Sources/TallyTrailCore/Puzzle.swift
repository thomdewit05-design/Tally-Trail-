/// A calendar date, stored as the number of days since 1 January 1970.
/// Deliberately free of time zones: the app decides which date "today" is.
public struct PuzzleDay: Hashable, Comparable, Codable, Sendable {
    public let index: Int

    /// The date of daily puzzle number 1.
    public static let first = PuzzleDay(year: 2026, month: 1, day: 1)

    public init(index: Int) {
        self.index = index
    }

    public init(year: Int, month: Int, day: Int) {
        let y = month <= 2 ? year - 1 : year
        let era = (y >= 0 ? y : y - 399) / 400
        let yearOfEra = y - era * 400
        let dayOfYear = (153 * (month > 2 ? month - 3 : month + 9) + 2) / 5 + day - 1
        let dayOfEra = yearOfEra * 365 + yearOfEra / 4 - yearOfEra / 100 + dayOfYear
        index = era * 146_097 + dayOfEra - 719_468
    }

    public var components: (year: Int, month: Int, day: Int) {
        let z = index + 719_468
        let era = (z >= 0 ? z : z - 146_096) / 146_097
        let dayOfEra = z - era * 146_097
        let yearOfEra = (dayOfEra - dayOfEra / 1460 + dayOfEra / 36_524 - dayOfEra / 146_096) / 365
        let dayOfYear = dayOfEra - (365 * yearOfEra + yearOfEra / 4 - yearOfEra / 100)
        let monthIndex = (5 * dayOfYear + 2) / 153
        let day = dayOfYear - (153 * monthIndex + 2) / 5 + 1
        let month = monthIndex < 10 ? monthIndex + 3 : monthIndex - 9
        let year = yearOfEra + era * 400 + (month <= 2 ? 1 : 0)
        return (year, month, day)
    }

    /// The number shown to players and in shared results.
    public var number: Int {
        index - PuzzleDay.first.index + 1
    }

    public func adding(_ days: Int) -> PuzzleDay {
        PuzzleDay(index: index + days)
    }

    public static func < (lhs: PuzzleDay, rhs: PuzzleDay) -> Bool {
        lhs.index < rhs.index
    }
}

/// Identifies one board the player can open.
public enum PuzzleID: Hashable, Identifiable, Sendable {
    case daily(day: PuzzleDay, difficulty: Difficulty)
    case practice(level: Int)
    case tutorial(index: Int)

    public var id: String { key }

    /// Stable text form, used as storage key.
    public var key: String {
        switch self {
        case .daily(let day, let difficulty):
            return "daily-\(day.index)-\(difficulty.rawValue)"
        case .practice(let level):
            return "practice-\(level)"
        case .tutorial(let index):
            return "tutorial-\(index)"
        }
    }

    public func makeBoard() -> Board {
        switch self {
        case .daily(let day, let difficulty):
            return BoardGenerator.generate(seed: DailyPuzzle.seed(for: day), difficulty: difficulty)
        case .practice(let level):
            return BoardGenerator.generate(seed: UInt64(max(level, 0)), difficulty: PracticeLevels.difficulty(forLevel: level))
        case .tutorial(let index):
            return TutorialBoards.all[min(max(index, 0), TutorialBoards.all.count - 1)]
        }
    }
}

public enum DailyPuzzle {
    /// The seed comes from the date alone; the generator mixes in the level.
    /// The offset keeps daily boards apart from practice levels, whose seed
    /// is the level number.
    public static func seed(for day: PuzzleDay) -> UInt64 {
        0xDA11_0000_0000 &+ UInt64(bitPattern: Int64(day.index))
    }
}

public enum PracticeLevels {
    /// Levels get harder as the number goes up.
    public static func difficulty(forLevel level: Int) -> Difficulty {
        switch level {
        case ...10: return .easy
        case 11...30: return .medium
        default: return .hard
        }
    }
}

/// Three hand-made mini boards that teach the game by playing: a straight
/// pair, two targets, and a path that turns.
public enum TutorialBoards {
    public static let all: [Board] = [
        Board(rows: 1, columns: 2, digits: [3, 4], solution: [
            [Position(row: 0, column: 0), Position(row: 0, column: 1)]
        ]),
        Board(rows: 2, columns: 2, digits: [2, 5, 1, 3], solution: [
            [Position(row: 0, column: 0), Position(row: 0, column: 1)],
            [Position(row: 1, column: 0), Position(row: 1, column: 1)]
        ]),
        Board(rows: 3, columns: 3, digits: [1, 2, 6, 4, 3, 2, 5, 1, 1], solution: [
            [Position(row: 0, column: 0), Position(row: 0, column: 1), Position(row: 1, column: 1)],
            [Position(row: 1, column: 0), Position(row: 2, column: 0)],
            [Position(row: 0, column: 2), Position(row: 1, column: 2), Position(row: 2, column: 2), Position(row: 2, column: 1)]
        ])
    ]
}
