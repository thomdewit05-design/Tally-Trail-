import SwiftUI
import UIKit
import TallyTrailCore

struct GameView: View {
    @EnvironmentObject private var app: AppModel
    @ObservedObject var model: GameViewModel
    /// The board the win screen offers next, if any.
    let next: PuzzleID?
    let onNext: (PuzzleID) -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            board
            if model.showsBanner {
                // A fixed strip under the buttons: never over the board.
                BannerStrip(ads: app.ads)
            }
        }
    }

    private var board: some View {
        VStack(spacing: 20) {
            header

            // Targets and board keep the same left-to-right layout in every
            // language, so a puzzle looks the same everywhere.
            TargetsRow(model: model)
                .environment(\.layoutDirection, .leftToRight)

            RunningSumView(
                sum: model.runningSum ?? model.rejectedSum,
                mark: model.runningSum == nil && model.rejectedSum != nil
                    ? .rejected
                    : (model.matchingTargetIndex != nil ? .match : .plain)
            )
            .modifier(Shake(animatableData: CGFloat(model.rejectionCount)))

            BoardView(model: model)
                .environment(\.layoutDirection, .leftToRight)
                .frame(maxWidth: model.isTutorial ? 260 : .infinity)

            if model.isStuck {
                Label {
                    Text("This can't be solved from here. Undo or start over.")
                } icon: {
                    Image(systemName: "exclamationmark.triangle")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.leading)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("stuck-message")
                .transition(.opacity)
            }

            if !model.isTutorial {
                HStack(spacing: 24) {
                    undoButton
                    restartButton
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        // On an iPad the board stays a comfortable size instead of filling
        // the whole screen.
        .frame(maxWidth: Layout.contentWidth)
        .frame(maxWidth: .infinity)
        .overlay {
            if model.session.isSolved {
                if model.isTutorial {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 96))
                        .foregroundStyle(Color.accentColor)
                        .transition(.scale.combined(with: .opacity))
                        .accessibilityHidden(true)
                } else {
                    WinView(
                        stars: model.session.stars ?? 1,
                        seconds: model.session.elapsedSeconds,
                        shareText: shareText,
                        onNext: nextAction,
                        onDone: onClose
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
                }
            }
        }
    }

    private var nextAction: (() -> Void)? {
        guard let next else { return nil }
        return { onNext(next) }
    }

    /// Sharing is offered once the whole daily set of today is done.
    private var shareText: String? {
        guard case .daily(let day, _) = model.puzzle, day == app.today, app.progress.isDayComplete(day) else {
            return nil
        }
        return app.shareText
    }

    @ViewBuilder
    private var header: some View {
        if model.isTutorial {
            Color.clear.frame(height: 44)
        } else {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(Text("Close"))
                .accessibilityIdentifier("game-close")

                Spacer()
                PuzzleTitle(puzzle: model.puzzle)
                Spacer()

                Button {
                    model.requestHint()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "lightbulb")
                        if model.hintNeedsReward {
                            Image(systemName: "play.rectangle")
                                .font(.caption)
                        }
                    }
                    .font(.body.weight(.semibold))
                    .frame(minWidth: 44, minHeight: 44)
                }
                .disabled(model.isStuck || model.session.isSolved)
                .accessibilityLabel(Text("Hint"))
                .accessibilityValue(
                    model.hintNeedsReward ? String(localized: "After a video") : String(localized: "Free")
                )
                .accessibilityIdentifier("hint")
            }
        }
    }

    private var undoButton: some View {
        Button {
            model.undo()
        } label: {
            Label {
                Text("Undo")
            } icon: {
                Image(systemName: "arrow.uturn.backward")
            }
            .font(.headline)
            .frame(minHeight: 44)
            .padding(.horizontal, 12)
        }
        .buttonStyle(.bordered)
        .overlay(alignment: .topTrailing) {
            Group {
                if model.undoNeedsReward {
                    // Says up front what the video gives.
                    HStack(spacing: 2) {
                        Image(systemName: "play.rectangle")
                        Text(verbatim: "+\(app.config.undosPerReward)")
                    }
                } else {
                    Text(verbatim: String(model.session.undosRemaining))
                }
            }
            .font(.caption.weight(.bold).monospacedDigit())
            .padding(6)
            .background(Color(.systemBackground), in: Capsule())
            .overlay(Capsule().strokeBorder(Color.secondary, lineWidth: 1))
            .offset(x: 10, y: -10)
            .accessibilityHidden(true)
        }
        .disabled(!model.session.canUndo && !model.undoNeedsReward)
        .accessibilityValue(
            model.undoNeedsReward
                ? String(localized: "\(app.config.undosPerReward) more after a video")
                : String(localized: "\(model.session.undosRemaining) left")
        )
        .accessibilityIdentifier("undo")
    }

    private var restartButton: some View {
        Button {
            model.restart()
        } label: {
            Label {
                Text("Start over")
            } icon: {
                Image(systemName: "arrow.counterclockwise")
            }
            .font(.headline)
            .frame(minHeight: 44)
            .padding(.horizontal, 12)
        }
        .buttonStyle(.bordered)
        .disabled(!model.canRestart)
        .accessibilityIdentifier("restart")
    }
}

enum Layout {
    static let isPad = UIDevice.current.userInterfaceIdiom == .pad
    /// Widest the content gets on large screens.
    static let contentWidth: CGFloat = isPad ? 820 : 620
}

/// On an iPad the screen is held further away, so text starts two steps
/// larger than the size the player chose in Settings.
struct PadTextSize: ViewModifier {
    @Environment(\.dynamicTypeSize) private var size

    func body(content: Content) -> some View {
        if Layout.isPad {
            content.environment(\.dynamicTypeSize, Self.raised(size))
        } else {
            content
        }
    }

    static func raised(_ size: DynamicTypeSize) -> DynamicTypeSize {
        let all = DynamicTypeSize.allCases
        guard let index = all.firstIndex(of: size) else { return size }
        return all[min(index + 2, all.count - 1)]
    }
}

/// Names the board in the header: its size plus the day number or level.
struct PuzzleTitle: View {
    let puzzle: PuzzleID

    var body: some View {
        switch puzzle {
        case .daily(let day, let difficulty):
            VStack(spacing: 2) {
                Text(difficulty.title).font(.headline)
                Text(verbatim: "#\(day.number)").font(.caption).foregroundStyle(.secondary)
            }
        case .practice(let level):
            Text("Level \(level)").font(.headline)
        case .tutorial:
            EmptyView()
        }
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

    /// Language-free label such as 4×4.
    var gridLabel: String {
        "\(spec.size)×\(spec.size)"
    }
}

/// The target numbers above the board. Used targets are struck through and
/// dimmed; the one the current path would clear gets a heavier outline.
struct TargetsRow: View {
    @ObservedObject var model: GameViewModel

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Array(model.board.targets.enumerated()), id: \.offset) { index, target in
                let isUsed = model.session.isTargetUsed(at: index)
                let isMatch = model.matchingTargetIndex == index
                Text(verbatim: String(target))
                    .font(.system(.title3, design: .rounded).weight(.bold).monospacedDigit())
                    .strikethrough(isUsed)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: Layout.isPad ? 72 : 52, minHeight: Layout.isPad ? 56 : 44)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(isMatch ? Color.accentColor : Color.secondary.opacity(0.5), lineWidth: isMatch ? 3 : 1)
                    )
                    .opacity(isUsed ? 0.35 : 1)
                    .accessibilityLabel(
                        isUsed ? String(localized: "Target \(target), used") : String(localized: "Target \(target)")
                    )
                    .accessibilityIdentifier("target-\(index)")
            }
        }
    }
}

struct RunningSumView: View {
    enum Mark {
        case plain
        /// The path being built adds up to an open target.
        case match
        /// The last path matched no target.
        case rejected
    }

    let sum: Int?
    let mark: Mark

    var body: some View {
        HStack(spacing: 8) {
            Text(verbatim: sum.map(String.init) ?? " ")
                .font(.system(size: 40, weight: .bold, design: .rounded).monospacedDigit())
                .foregroundStyle(mark == .rejected ? Color.secondary : Color.primary)
            switch mark {
            case .plain:
                EmptyView()
            case .match:
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Color.accentColor)
                    .accessibilityHidden(true)
            case .rejected:
                Image(systemName: "xmark.circle")
                    .font(.title2)
                    .foregroundStyle(Color.secondary)
                    .accessibilityHidden(true)
            }
        }
        .frame(height: 48)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityIdentifier("running-sum")
    }

    private var label: String {
        guard let sum else { return "" }
        return mark == .rejected
            ? String(localized: "Sum \(sum), no matching target")
            : String(localized: "Sum \(sum)")
    }
}

/// A short sideways shake; advance `animatableData` by one to play it.
struct Shake: GeometryEffect {
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(translationX: 8 * sin(animatableData * .pi * 4), y: 0))
    }
}
