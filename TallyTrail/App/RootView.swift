import SwiftUI
import TallyTrailCore

struct RootView: View {
    @EnvironmentObject private var app: AppModel
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Group {
            if app.progress.tutorialCompleted {
                HomeView()
                    .noticeToast(app: app)
                    .fullScreenCover(item: $app.activePuzzle) { puzzle in
                        GameHost(puzzle: puzzle, app: app)
                            .environmentObject(app)
                            .noticeToast(app: app)
                    }
                    .onAppear { app.startAdsIfReady() }
            } else {
                TutorialView(app: app)
            }
        }
        .onChange(of: scenePhase) { phase in
            if phase == .active {
                app.refreshToday()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            app.refreshToday()
        }
    }
}

/// Shows one board full screen and moves on to the next one in place.
struct GameHost: View {
    @EnvironmentObject private var app: AppModel
    @Environment(\.scenePhase) private var scenePhase
    @State private var model: GameViewModel

    init(puzzle: PuzzleID, app: AppModel) {
        _model = State(initialValue: app.makeGame(puzzle))
    }

    var body: some View {
        GameView(
            model: model,
            next: app.puzzle(after: model.puzzle),
            onNext: { puzzle in
                app.leaveResult(of: model.puzzle, interstitialDue: model.takeInterstitialDue()) {
                    model.setActive(false)
                    model = app.makeGame(puzzle)
                    model.setActive(scenePhase == .active)
                }
            },
            onClose: {
                app.leaveResult(of: model.puzzle, interstitialDue: model.takeInterstitialDue()) {
                    app.activePuzzle = nil
                }
            }
        )
        .id(model.puzzle.key)
        .onAppear { model.setActive(scenePhase == .active) }
        .onDisappear { model.setActive(false) }
        .onChange(of: scenePhase) { phase in
            model.setActive(phase == .active)
        }
    }
}

/// The first-run explanation: three mini boards, played one after another,
/// with the next path outlined. No text screens.
struct TutorialView: View {
    @State private var model: GameViewModel
    private let app: AppModel

    init(app: AppModel) {
        self.app = app
        _model = State(initialValue: app.makeGame(.tutorial(index: 0)))
    }

    var body: some View {
        TutorialBoardView(model: model) {
            if let next = app.puzzle(after: model.puzzle) {
                model = app.makeGame(next)
            } else {
                // RootView switches to the home screen.
                app.update { $0.tutorialCompleted = true }
            }
        }
        .id(model.puzzle.key)
    }
}

private struct TutorialBoardView: View {
    @ObservedObject var model: GameViewModel
    let onSolved: () -> Void

    var body: some View {
        GameView(model: model, next: nil, onNext: { _ in }, onClose: {})
            .onChange(of: model.session.isSolved) { solved in
                guard solved else { return }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                    onSolved()
                }
            }
    }
}
