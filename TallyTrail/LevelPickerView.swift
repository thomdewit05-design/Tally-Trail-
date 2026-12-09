import SwiftUI
import TallyTrailCore

/// Temporary start screen for build phase 2: pick a level and play a board.
/// The daily loop replaces this in phase 3.
struct LevelPickerView: View {
    @State private var game: GameViewModel?

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Text(verbatim: "Tally Trail")
                .font(.system(.largeTitle, design: .rounded).weight(.bold))
            Spacer()
            ForEach(Difficulty.allCases, id: \.self) { difficulty in
                Button {
                    game = GameViewModel(board: BoardGenerator.generate(seed: Self.seed(), difficulty: difficulty))
                } label: {
                    Text(difficulty.title)
                        .font(.title3.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 56)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("start-\(difficulty.rawValue)")
            }
            Spacer()
        }
        .padding(24)
        .fullScreenCover(item: $game) { model in
            GameView(model: model) { game = nil }
        }
    }

    /// UI tests pass `-uitestSeed <n>` so they know which board appears.
    private static func seed() -> UInt64 {
        if let fixed = UserDefaults.standard.string(forKey: "uitestSeed").flatMap(UInt64.init) {
            return fixed
        }
        return UInt64.random(in: 0...UInt64.max)
    }
}

extension Difficulty {
    var title: LocalizedStringKey {
        switch self {
        case .easy: return "Easy"
        case .medium: return "Medium"
        case .hard: return "Hard"
        }
    }
}
