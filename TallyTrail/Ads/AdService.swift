import SwiftUI
import TallyTrailCore

/// How a rewarded video ended.
enum RewardedOutcome {
    /// Watched to the end: give the reward.
    case rewarded
    /// Closed early: no reward, no message.
    case dismissed
    /// No video could be loaded or shown: no reward, a short message.
    case unavailable
}

/// Everything the game knows about advertising. The rest of the app only
/// talks to this protocol; which SDK is behind it is decided in one place.
@MainActor
protocol AdService: AnyObject {
    /// Called once for every ad that was really displayed.
    var onImpression: ((AdFormat) -> Void)? { get set }

    /// Asks for consent where needed, then starts loading ads. Safe to call
    /// more than once. No ad is requested before this has finished.
    func start()

    /// Height of the banner strip for a screen of this width.
    func bannerHeight(width: CGFloat) -> CGFloat
    /// A banner of that size. `onFailure` is called when nothing could be
    /// loaded, so the strip can be folded away.
    func makeBanner(width: CGFloat, onFailure: @escaping () -> Void) -> AnyView

    /// Loads an interstitial ahead of time, so it can be shown without delay.
    func prepareInterstitial()
    /// Shows an interstitial if one is ready. Reports whether it was shown;
    /// either way the game carries on.
    func showInterstitial(completion: @escaping (Bool) -> Void)

    /// Shows a rewarded video. Only call this from a tap by the player.
    func showRewarded(completion: @escaping (RewardedOutcome) -> Void)

    /// True when the player must be able to reopen the consent form.
    var privacyOptionsRequired: Bool { get }
    func showPrivacyOptions()
}
