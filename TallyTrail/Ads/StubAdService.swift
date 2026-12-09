import SwiftUI
import TallyTrailCore

/// A stand-in for the ad SDK, chosen with `-uitestAds`. UI tests use it to
/// check where ads appear and what happens when none can be loaded.
@MainActor
final class StubAdService: AdService {
    enum Mode: String {
        /// Rewards are granted at once and nothing is displayed.
        case instant
        /// Recognisable fake ads that are closed with a button.
        case stub
        /// Every ad fails to load, as without a network connection.
        case fail
    }

    var onImpression: ((AdFormat) -> Void)?
    private let mode: Mode

    init(mode: Mode) {
        self.mode = mode
    }

    func start() {}

    func bannerHeight(width: CGFloat) -> CGFloat {
        mode == .stub ? 60 : 0
    }

    func makeBanner(width: CGFloat, onFailure: @escaping () -> Void) -> AnyView {
        guard mode == .stub else {
            DispatchQueue.main.async(execute: onFailure)
            return AnyView(EmptyView())
        }
        return AnyView(
            Text(verbatim: "Test banner")
                .font(.footnote)
                .frame(width: width, height: 60)
                .background(Color(.tertiarySystemFill))
                .accessibilityIdentifier("ad-banner")
                .onAppear { [weak self] in self?.onImpression?(.banner) }
        )
    }

    func prepareInterstitial() {}

    func showInterstitial(completion: @escaping (Bool) -> Void) {
        switch mode {
        case .instant, .fail:
            completion(false)
        case .stub:
            onImpression?(.interstitial)
            present(title: "Test interstitial", identifier: "ad-interstitial") {
                completion(true)
            }
        }
    }

    func showRewarded(completion: @escaping (RewardedOutcome) -> Void) {
        switch mode {
        case .instant:
            completion(.rewarded)
        case .fail:
            completion(.unavailable)
        case .stub:
            onImpression?(.rewarded)
            present(title: "Test rewarded video", identifier: "ad-rewarded") {
                completion(.rewarded)
            }
        }
    }

    var privacyOptionsRequired: Bool { mode == .stub }

    func showPrivacyOptions() {
        present(title: "Test privacy choices", identifier: "ad-privacy") {}
    }

    /// Puts a full-screen fake ad on top of whatever is showing.
    private func present(title: String, identifier: String, onClose: @escaping () -> Void) {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        guard var top = scenes.flatMap(\.windows).first(where: \.isKeyWindow)?.rootViewController else {
            onClose()
            return
        }
        while let presented = top.presentedViewController {
            top = presented
        }
        let host = UIHostingController(rootView: StubAdView(title: title, identifier: identifier) { [weak top] in
            top?.dismiss(animated: false, completion: onClose)
        })
        host.modalPresentationStyle = .fullScreen
        top.present(host, animated: false)
    }
}

private struct StubAdView: View {
    let title: String
    let identifier: String
    let close: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            Text(verbatim: title)
                .font(.title2.weight(.bold))
                .accessibilityIdentifier(identifier)
            Button(action: close) {
                Text(verbatim: "Close")
                    .font(.headline)
                    .frame(minWidth: 160, minHeight: 50)
            }
            .buttonStyle(.borderedProminent)
            .accessibilityIdentifier("ad-close")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}
