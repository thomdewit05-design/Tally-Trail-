import SwiftUI
import TallyTrailCore

struct GameView: View {
    @ObservedObject var model: GameViewModel
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel(Text("Close"))
                .accessibilityIdentifier("game-close")
                Spacer()
            }

            TargetsRow(model: model)

            RunningSumView(
                sum: model.runningSum ?? model.rejectedSum,
                mark: model.runningSum == nil && model.rejectedSum != nil
                    ? .rejected
                    : (model.matchingTargetIndex != nil ? .match : .plain)
            )
            .modifier(Shake(animatableData: CGFloat(model.rejectionCount)))

            BoardView(model: model)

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

            HStack(spacing: 24) {
                undoButton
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

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .overlay {
            if model.session.isSolved {
                WinView(stars: model.session.stars ?? 1, seconds: model.session.elapsedSeconds, onDone: onClose)
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }
        }
    }
}

extension GameView {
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
            Text(verbatim: String(model.session.undosRemaining))
                .font(.caption.weight(.bold).monospacedDigit())
                .padding(6)
                .background(Color(.systemBackground), in: Circle())
                .overlay(Circle().strokeBorder(Color.secondary, lineWidth: 1))
                .offset(x: 10, y: -10)
                .accessibilityHidden(true)
        }
        .disabled(!model.session.canUndo)
        .accessibilityValue(String(localized: "\(model.session.undosRemaining) left"))
        .accessibilityIdentifier("undo")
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
                    .frame(maxWidth: 52, minHeight: 44)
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
