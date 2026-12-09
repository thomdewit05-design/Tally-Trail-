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

            RunningSumView(sum: model.runningSum, matches: model.matchingTargetIndex != nil)

            BoardView(model: model)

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
    let sum: Int?
    let matches: Bool

    var body: some View {
        HStack(spacing: 8) {
            Text(verbatim: sum.map(String.init) ?? " ")
                .font(.system(size: 40, weight: .bold, design: .rounded).monospacedDigit())
            if matches {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Color.accentColor)
                    .accessibilityHidden(true)
            }
        }
        .frame(height: 48)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sum.map { String(localized: "Sum \($0)") } ?? "")
        .accessibilityIdentifier("running-sum")
    }
}
