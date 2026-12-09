import SwiftUI

/// The banner at the bottom of the game screen. It sits in its own strip
/// below the buttons and folds away when no ad could be loaded.
struct BannerStrip: View {
    let ads: AdService
    @State private var failed = false

    var body: some View {
        let width = UIScreen.main.bounds.width
        let height = ads.bannerHeight(width: width)
        if !failed, height > 0 {
            ads.makeBanner(width: width) { failed = true }
                .frame(width: width, height: height)
                .padding(.top, 8)
        }
    }
}
