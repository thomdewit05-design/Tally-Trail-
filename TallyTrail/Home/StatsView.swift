import SwiftUI
import TallyTrailCore

struct StatsView: View {
    @EnvironmentObject private var app: AppModel

    var body: some View {
        let stats = app.progress.stats(today: app.today)
        List {
            Section {
                row("Current streak", value: String(stats.currentStreak), identifier: "stats-streak")
                row("Longest streak", value: String(stats.longestStreak), identifier: "stats-longest")
                row("Days played", value: String(stats.daysPlayed), identifier: "stats-days")
                row("Boards solved", value: String(stats.boardsSolved), identifier: "stats-boards")
            }
            Section {
                ForEach((1...3).reversed(), id: \.self) { stars in
                    HStack {
                        StarsView(stars: stars)
                        Spacer()
                        Text(verbatim: String(stats.starCounts[stars - 1]))
                            .font(.body.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            } header: {
                Text("Daily boards")
            }
            Section {
                ForEach(Difficulty.allCases, id: \.self) { difficulty in
                    HStack {
                        Text(verbatim: difficulty.gridLabel)
                            .font(.body.monospacedDigit().weight(.semibold))
                        Text(difficulty.title)
                        Spacer()
                        Text(verbatim: stats.bestSeconds[difficulty.rawValue].map(WinView.format) ?? "–")
                            .font(.body.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                }
            } header: {
                Text("Best time")
            }
        }
        .navigationTitle(Text("Statistics"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ title: LocalizedStringKey, value: String, identifier: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(verbatim: value)
                .font(.body.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }
}
