import Foundation

/// The ad unit IDs in use. They come from `AdUnitIDs.plist`; a field left
/// empty there falls back to Google's official test unit, so the app never
/// shows live ads by accident during development.
struct AdUnitIDs {
    var banner = AdUnitIDs.testBanner
    var interstitial = AdUnitIDs.testInterstitial
    var rewarded = AdUnitIDs.testRewarded

    // Google's public test units for iOS.
    static let testBanner = "ca-app-pub-3940256099942544/2435281174"
    static let testInterstitial = "ca-app-pub-3940256099942544/4411468910"
    static let testRewarded = "ca-app-pub-3940256099942544/1712485313"

    static func load(from bundle: Bundle = .main) -> AdUnitIDs {
        var ids = AdUnitIDs()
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
