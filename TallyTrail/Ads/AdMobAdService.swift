import AppTrackingTransparency
import GoogleMobileAds
import SwiftUI
import TallyTrailCore
import UserMessagingPlatform

/// The only file that knows the Google Mobile Ads and UMP SDKs.
@MainActor
final class AdMobAdService: NSObject, AdService {
    var onImpression: ((TallyTrailCore.AdFormat) -> Void)?

    private let ids: AdUnitIDs
    private var startRequested = false
    private var sdkStarted = false

    private var interstitial: InterstitialAd?
    private var interstitialWanted = false
    private var loadingInterstitial = false
    private var interstitialCompletion: ((Bool) -> Void)?

    private var rewarded: RewardedAd?
    private var loadingRewarded = false
    private var rewardEarned = false
    private var rewardedCompletion: ((RewardedOutcome) -> Void)?

    init(ids: AdUnitIDs = .load()) {
        self.ids = ids
    }

    // MARK: Consent, then start

    func start() {
        guard !startRequested else { return }
        startRequested = true

        // Google asks for this on every launch. In the EU it is followed by
        // the consent form; elsewhere it finishes without showing anything.
        ConsentInformation.shared.requestConsentInfoUpdate(with: RequestParameters()) { [weak self] _ in
            Task { @MainActor in
                // A failed form (for example without network) is not fatal:
                // `canRequestAds` below decides.
                try? await ConsentForm.loadAndPresentIfRequired(from: nil)
                await self?.askTrackingPermission()
                self?.startSDKIfAllowed()
            }
        }

        // Consent from an earlier session is valid straight away, as long as
        // Apple's tracking question was already answered then.
        if ATTrackingManager.trackingAuthorizationStatus != .notDetermined {
            startSDKIfAllowed()
        }
    }

    /// Apple's tracking question, after Google's consent form and before
    /// the first ad request.
    private func askTrackingPermission() async {
        guard ATTrackingManager.trackingAuthorizationStatus == .notDetermined else { return }
        _ = await ATTrackingManager.requestTrackingAuthorization()
    }

    private func startSDKIfAllowed() {
        guard !sdkStarted, ConsentInformation.shared.canRequestAds else { return }
        sdkStarted = true
        MobileAds.shared.start()
        loadRewarded()
        if interstitialWanted {
            loadInterstitial()
        }
    }

    var privacyOptionsRequired: Bool {
        ConsentInformation.shared.privacyOptionsRequirementStatus == .required
    }

    func showPrivacyOptions() {
        Task { @MainActor in
            try? await ConsentForm.presentPrivacyOptionsForm(from: nil)
        }
    }

    // MARK: Banner

    func bannerHeight(width: CGFloat) -> CGFloat {
        largeAnchoredAdaptiveBanner(width: width).size.height
    }

    func makeBanner(width: CGFloat, onFailure: @escaping () -> Void) -> AnyView {
        guard sdkStarted else {
            // No consent (yet): no request, no strip.
            DispatchQueue.main.async(execute: onFailure)
            return AnyView(EmptyView())
        }
        let size = largeAnchoredAdaptiveBanner(width: width)
        return AnyView(
            AdMobBanner(adUnitID: ids.banner, adSize: size, onFailure: onFailure) { [weak self] in
                self?.onImpression?(.banner)
            }
            .frame(width: size.size.width, height: size.size.height)
        )
    }

    // MARK: Interstitial

    func prepareInterstitial() {
        interstitialWanted = true
        loadInterstitial()
    }

    private func loadInterstitial() {
        guard sdkStarted, interstitial == nil, !loadingInterstitial else { return }
        loadingInterstitial = true
        Task { @MainActor in
            defer { loadingInterstitial = false }
            guard let ad = try? await InterstitialAd.load(with: ids.interstitial, request: Request()) else { return }
            ad.fullScreenContentDelegate = self
            interstitial = ad
        }
    }

    func showInterstitial(completion: @escaping (Bool) -> Void) {
        guard let ad = interstitial, interstitialCompletion == nil else {
            loadInterstitial()
            completion(false)
            return
        }
        interstitialCompletion = completion
        ad.present(from: nil)
    }

    // MARK: Rewarded

    private func loadRewarded() {
        guard sdkStarted, rewarded == nil, !loadingRewarded else { return }
        loadingRewarded = true
        Task { @MainActor in
            await fetchRewarded()
            loadingRewarded = false
        }
    }

    private func fetchRewarded() async {
        guard let ad = try? await RewardedAd.load(with: ids.rewarded, request: Request()) else { return }
        ad.fullScreenContentDelegate = self
        rewarded = ad
    }

    func showRewarded(completion: @escaping (RewardedOutcome) -> Void) {
        guard sdkStarted, rewardedCompletion == nil else {
            completion(.unavailable)
            return
        }
        // Hold the slot at once, so a second tap cannot start a second video.
        rewardedCompletion = completion
        Task { @MainActor in
            // A load that is already running gets a few seconds to finish.
            var waited = 0
            while loadingRewarded, waited < 50 {
                try? await Task.sleep(nanoseconds: 100_000_000)
                waited += 1
            }
            if rewarded == nil, !loadingRewarded {
                // Nothing ready: try once now before giving up.
                loadingRewarded = true
                await fetchRewarded()
                loadingRewarded = false
            }
            guard let ad = rewarded else {
                finishRewarded(.unavailable)
                return
            }
            rewardEarned = false
            ad.present(from: nil) { [weak self] in
                self?.rewardEarned = true
            }
        }
    }

    private func finishRewarded(_ outcome: RewardedOutcome) {
        let completion = rewardedCompletion
        rewardedCompletion = nil
        rewarded = nil
        loadRewarded()
        completion?(outcome)
    }

    private func finishInterstitial(shown: Bool) {
        let completion = interstitialCompletion
        interstitialCompletion = nil
        interstitial = nil
        loadInterstitial()
        completion?(shown)
    }
}

extension AdMobAdService: FullScreenContentDelegate {
    func adDidRecordImpression(_ ad: FullScreenPresentingAd) {
        onImpression?(ad is RewardedAd ? .rewarded : .interstitial)
    }

    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        if ad is RewardedAd {
            finishRewarded(.unavailable)
        } else {
            finishInterstitial(shown: false)
        }
    }

    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        if ad is RewardedAd {
            finishRewarded(rewardEarned ? .rewarded : .dismissed)
        } else {
            finishInterstitial(shown: true)
        }
    }
}

/// Wraps Google's banner view for SwiftUI.
private struct AdMobBanner: UIViewRepresentable {
    let adUnitID: String
    let adSize: AdSize
    let onFailure: () -> Void
    let onImpression: () -> Void

    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView(adSize: adSize)
        banner.adUnitID = adUnitID
        banner.delegate = context.coordinator
        banner.load(Request())
        return banner
    }

    func updateUIView(_ uiView: BannerView, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onFailure: onFailure, onImpression: onImpression)
    }

    final class Coordinator: NSObject, BannerViewDelegate {
        private let onFailure: () -> Void
        private let onImpression: () -> Void

        init(onFailure: @escaping () -> Void, onImpression: @escaping () -> Void) {
            self.onFailure = onFailure
            self.onImpression = onImpression
        }

        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) {
            onFailure()
        }

        func bannerViewDidRecordImpression(_ bannerView: BannerView) {
            onImpression()
        }
    }
}
