import Foundation

/// The ad unit IDs in use. The live IDs come from `AdUnitIDs.plist` and are
/// only used in the version downloaded from the App Store. Development
/// builds and TestFlight builds use Google's official test units, so nobody
/// taps a live ad while testing. A field left empty in the plist also falls
/// back to the test unit.
struct AdUnitIDs {
    var banner = AdUnitIDs.testBanner
    var interstitial = AdUnitIDs.testInterstitial
    var rewarded = AdUnitIDs.testRewarded

    // Google's public test units for iOS.
    static let testBanner = "ca-app-pub-3940256099942544/2435281174"
    static let testInterstitial = "ca-app-pub-3940256099942544/4411468910"
    static let testRewarded = "ca-app-pub-3940256099942544/1712485313"

    /// True only for the App Store version. TestFlight builds carry a
    /// sandbox receipt; debug builds never go live.
    static var usesLiveAds: Bool {
        #if DEBUG
        return false
        #else
        return Bundle.main.appStoreReceiptURL?.lastPathComponent != "sandboxReceipt"
        #endif
    }

    static func load(from bundle: Bundle = .main) -> AdUnitIDs {
        var ids = AdUnitIDs()
        guard usesLiveAds else { return ids }
        guard let url = bundle.url(forResource: "AdUnitIDs", withExtension: "plist"),
              let values = NSDictionary(contentsOf: url) as? [String: Any] else {
            return ids
        }
        func value(_ key: String) -> String? {
            let text = (values[key] as? String)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return text.isEmpty ? nil : text
        }
        ids.banner = value("Banner") ?? ids.banner
        ids.interstitial = value("Interstitial") ?? ids.interstitial
        ids.rewarded = value("Rewarded") ?? ids.rewarded
        return ids
    }
}
