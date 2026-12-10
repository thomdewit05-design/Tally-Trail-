import SwiftUI

/// The banner at the bottom of the game screen. It sits in its own strip
/// below the buttons and folds away when no ad could be loaded. Its width
/// follows the window, so it also fits an iPad in split view.
struct BannerStrip: View {
    let ads: AdService
    @State private var failed = false
    @State private var width: CGFloat = 0

    var body: some View {
        VStack(spacing: 0) {
            // Measures the width that is available to the strip.
            Color.clear
                .frame(maxWidth: .infinity)
                .frame(height: 0)
                .background(
                    GeometryReader { proxy in
                        Color.clear
                            .onAppear { width = proxy.size.width }
                            .onChange(of: proxy.size.width) { width = $0 }
                    }
                )
            let height = width > 0 ? ads.bannerHeight(width: width) : 0
            if !failed, height > 0 {
                ads.makeBanner(width: width) { failed = true }
                    .frame(width: width, height: height)
                    .padding(.top, 8)
                    // A new size (rotation, split view) asks for a new banner.
                    .id(width)
            }
        }
    }
}
