import SwiftUI

struct WinView: View {
    let stars: Int
    let seconds: Double
    let onDone: () -> Void

    var body: some View {
        ZStack {
            Color(.systemBackground).opacity(0.85).ignoresSafeArea()
            VStack(spacing: 20) {
                Text("Solved!")
                    .font(.system(.title, design: .rounded).weight(.bold))
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { index in
                        Image(systemName: index < stars ? "star.fill" : "star")
                            .font(.system(size: 40))
                            .foregroundStyle(index < stars ? Color.accentColor : Color.secondary)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(String(localized: "\(stars) of 3 stars"))
                Label {
                    Text(verbatim: Self.format(seconds))
                } icon: {
                    Image(systemName: "clock")
                }
                .font(.title3.monospacedDigit())
                .foregroundStyle(.secondary)
                Button(action: onDone) {
                    Text("Done")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: 50)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("win-done")
            }
            .padding(28)
            .frame(maxWidth: 320)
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
