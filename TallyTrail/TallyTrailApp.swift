import SwiftUI

@main
struct TallyTrailApp: App {
    @StateObject private var app = AppModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(app)
                .modifier(PadTextSize())
        }
    }
}
