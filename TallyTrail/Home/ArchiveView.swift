import SwiftUI
import TallyTrailCore

/// The daily puzzles of the past weeks. Yesterday is free; older days open
/// after a rewarded video.
struct ArchiveView: View {
    @EnvironmentObject private var app: AppModel
    @Binding var path: NavigationPath

    private var days: [PuzzleDay] {
        (1...max(app.config.archiveLength, 1)).map { app.today.adding(-$0) }
    }

    var body: some View {
        List(days, id: \.self) { day in
            let access = app.progress.archiveAccess(for: day, today: app.today, config: app.config)
            Button {
                open(day, access: access)
            } label: {
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(AppModel.date(of: day), format: .dateTime.weekday(.wide).day().month())
                            .font(.headline)
                        Text(verbatim: "#\(day.number)")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    if access == .locked {
                        // Says up front that a video opens this day.
                        HStack(spacing: 4) {
                            Image(systemName: "lock.fill")
                            Image(systemName: "play.rectangle")
                        }
                        .foregroundStyle(.secondary)
                    } else {
                        Text(verbatim: "\(starTotal(day))/9")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(.secondary)
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityValue(access == .locked ? String(localized: "Opens after a video") : "")
            .accessibilityIdentifier("archive-\(app.today.index - day.index)")
        }
        .navigationTitle(Text("Archive"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func starTotal(_ day: PuzzleDay) -> Int {
        app.progress.daily[day.index]?.values.reduce(0) { $0 + $1.stars } ?? 0
    }

    private func open(_ day: PuzzleDay, access: ArchiveAccess) {
        switch access {
        case .open:
            path.append(HomeView.Destination.day(day))
        case .locked:
            app.unlockArchiveDay(day) {
                path.append(HomeView.Destination.day(day))
            }
        case .unavailable:
            break
        }
    }
}

struct DayDetailView: View {
    let day: PuzzleDay

    var body: some View {
        ScrollView {
            DayBoardsView(day: day)
                .padding(20)
                .frame(maxWidth: Layout.contentWidth)
                .frame(maxWidth: .infinity)
        }
        .navigationTitle(Text(AppModel.date(of: day), format: .dateTime.day().month(.wide)))
        .navigationBarTitleDisplayMode(.inline)
    }
}
