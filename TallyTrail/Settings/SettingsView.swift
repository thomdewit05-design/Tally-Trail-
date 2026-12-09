import SwiftUI
import TallyTrailCore

struct SettingsView: View {
    @EnvironmentObject private var app: AppModel

    var body: some View {
        List {
            if app.ads.privacyOptionsRequired {
                Section {
                    Button {
                        app.ads.showPrivacyOptions()
                    } label: {
                        Label {
                            Text("Change privacy choices")
                        } icon: {
                            Image(systemName: "hand.raised")
                        }
                        .frame(minHeight: 44)
                    }
                    .accessibilityIdentifier("privacy-options")
                }
            }

            Section {
                HStack {
                    Text("Version")
                    Spacer()
                    Text(verbatim: Self.version)
                        .foregroundStyle(.secondary)
                }
            }

            #if DEBUG
            // Local measurements, for development builds only.
            Section {
                let metrics = app.progress.metrics
                measurement("Boards per session", String(format: "%.1f", metrics.boardsPerSession))
                ForEach(AdFormat.allCases, id: \.self) { format in
                    measurement("\(format.rawValue) today", String(metrics.impressions(of: format, on: app.today)))
                }
                measurement("Rewarded taps today", String(metrics.rewardedTaps(on: app.today)))
            } header: {
                Text(verbatim: "Measurements")
            }
            #endif
        }
        .navigationTitle(Text("Settings"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    #if DEBUG
    private func measurement(_ name: String, _ value: String) -> some View {
        HStack {
            Text(verbatim: name)
            Spacer()
            Text(verbatim: value)
                .font(.body.monospacedDigit())
                .foregroundStyle(.secondary)
                .accessibilityIdentifier("metric-\(name)")
        }
    }
    #endif
}
