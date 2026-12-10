import SwiftUI

struct WinView: View {
    let stars: Int
    let seconds: Double
    /// Result text for the share sheet; nil hides the share button.
    let shareText: String?
    /// Opens the next board; nil when there is none.
    let onNext: (() -> Void)?
    let onDone: () -> Void

    var body: some View {
        ZStack {
            Color(.systemBackground).opacity(0.85).ignoresSafeArea()
            VStack(spacing: 20) {
                Text("Solved!")
                    .font(.system(.title, design: .rounded).weight(.bold))
                StarsView(stars: stars, size: 40)
                Label {
                    Text(verbatim: Self.format(seconds))
                } icon: {
                    Image(systemName: "clock")
                }
                .font(.title3.monospacedDigit())
                .foregroundStyle(.secondary)

                if let shareText {
                    ShareLink(item: shareText) {
                        Label {
                            Text("Share")
                        } icon: {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 50)
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("win-share")
                }

                if let onNext {
                    Button(action: onNext) {
                        Text("Next")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 50)
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("win-next")
                }

                Button(action: onDone) {
                    Text("Done")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: onNext == nil ? 50 : 44)
                }
                .modifier(DoneButtonStyle(isPrimary: onNext == nil))
                .accessibilityIdentifier("win-done")
            }
            .padding(28)
            .frame(maxWidth: Layout.isPad ? 440 : 320)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .padding(24)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("win-view")
    }

    static func format(_ seconds: Double) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%d:%02d", total / 60, total % 60)
    }
}

private struct DoneButtonStyle: ViewModifier {
    let isPrimary: Bool

    func body(content: Content) -> some View {
        if isPrimary {
            content.buttonStyle(.borderedProminent)
        } else {
            content.buttonStyle(.borderless)
        }
    }
}

/// One to three stars; empty outlines show what was missed, so the score
/// does not depend on colour.
struct StarsView: View {
    let stars: Int
    var size: CGFloat = 18

    var body: some View {
        HStack(spacing: size * 0.2) {
            ForEach(0..<3, id: \.self) { index in
                Image(systemName: index < stars ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(index < stars ? Color.accentColor : Color.secondary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(localized: "\(stars) of 3 stars"))
    }
}
