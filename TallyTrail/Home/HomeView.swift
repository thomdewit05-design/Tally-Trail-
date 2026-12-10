import SwiftUI
import TallyTrailCore

struct HomeView: View {
    @EnvironmentObject private var app: AppModel
    @State private var path = NavigationPath()

    enum Destination: Hashable {
        case archive
        case stats
        case settings
        case day(PuzzleDay)
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 24) {
                    StreakView(streak: app.streak)

                    if app.progress.canRescueStreak(today: app.today) {
                        rescueCard
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        HStack(alignment: .firstTextBaseline) {
                            Text("Today")
                                .font(.title2.weight(.bold))
                            Spacer()
                            Text(verbatim: "#\(app.today.number)")
                                .font(.headline.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        DayBoardsView(day: app.today)
                        if app.progress.daily[app.today.index] != nil {
                            ShareLink(item: app.shareText) {
                                Label {
                                    Text("Share")
                                } icon: {
                                    Image(systemName: "square.and.arrow.up")
                                }
                                .font(.headline)
                                .frame(maxWidth: .infinity, minHeight: 48)
                            }
                            .buttonStyle(.bordered)
                            .accessibilityIdentifier("share")
                        }
                    }

                    Button {
                        app.activePuzzle = .practice(level: app.nextPracticeLevel)
                    } label: {
                        HStack {
                            Image(systemName: "infinity")
                            Text("Practice")
                            Spacer()
                            Text("Level \(app.nextPracticeLevel)")
                                .foregroundStyle(.secondary)
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .font(.headline)
                        .padding(.horizontal, 16)
                        .frame(minHeight: 60)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("practice")

                    HStack(spacing: 12) {
                        menuButton(title: "Archive", icon: "calendar", destination: .archive, identifier: "archive")
                        menuButton(title: "Statistics", icon: "chart.bar", destination: .stats, identifier: "stats")
                    }
                }
                .padding(20)
                .frame(maxWidth: Layout.contentWidth)
                .frame(maxWidth: .infinity)
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(value: Destination.settings) {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel(Text("Settings"))
                    .accessibilityIdentifier("settings")
                }
            }
            .navigationDestination(for: Destination.self) { destination in
                switch destination {
                case .archive:
                    ArchiveView(path: $path)
                case .stats:
                    StatsView()
                case .settings:
                    SettingsView()
                case .day(let day):
                    DayDetailView(day: day)
                }
            }
        }
    }

    private var rescueCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("You missed yesterday.")
                .font(.headline)
            Button {
                app.rescueStreak()
            } label: {
                Label {
                    Text("Restore streak")
                } icon: {
                    Image(systemName: "play.rectangle")
                }
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("streak-rescue")
        }
        .padding(16)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func menuButton(title: LocalizedStringKey, icon: String, destination: Destination, identifier: String) -> some View {
        NavigationLink(value: destination) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }
}

/// The streak, shown large at the top of the home screen.
struct StreakView: View {
    let streak: Int

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 10) {
                Image(systemName: streak > 0 ? "flame.fill" : "flame")
                    .font(.system(size: 44))
                    .foregroundStyle(streak > 0 ? Color.accentColor : Color.secondary)
                Text(verbatim: String(streak))
                    .font(.system(size: 72, weight: .bold, design: .rounded).monospacedDigit())
            }
            Text("Day streak")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Day streak"))
        .accessibilityValue(String(streak))
        .accessibilityIdentifier("home-streak")
    }
}

/// The three boards of one day with their status.
struct DayBoardsView: View {
    @EnvironmentObject private var app: AppModel
    let day: PuzzleDay

    var body: some View {
        VStack(spacing: 10) {
            ForEach(Difficulty.allCases, id: \.self) { difficulty in
                let result = app.progress.result(day: day, difficulty: difficulty)
                Button {
                    app.activePuzzle = .daily(day: day, difficulty: difficulty)
                } label: {
                    HStack(spacing: 14) {
                        Text(verbatim: difficulty.gridLabel)
                            .font(.system(.title3, design: .rounded).weight(.bold).monospacedDigit())
                            .frame(width: 56, height: 44)
                            .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        Text(difficulty.title)
                            .font(.headline)
                        Spacer()
                        if let result {
                            StarsView(stars: result.stars)
                        } else {
                            Image(systemName: "play.fill")
                                .foregroundStyle(Color.accentColor)
                                .accessibilityHidden(true)
                        }
                    }
                    .padding(.horizontal, 14)
                    .frame(minHeight: 64)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
                .accessibilityValue(
                    result.map { String(localized: "\($0.stars) of 3 stars") } ?? String(localized: "Not played")
                )
                .accessibilityIdentifier("daily-\(difficulty.rawValue)")
            }
        }
    }
}
