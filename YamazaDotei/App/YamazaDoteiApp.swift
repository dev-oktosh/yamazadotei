import SwiftUI
import GoogleMobileAds

@main
struct YamazaDoteiApp: App {

    init() {
        GADMobileAds.sharedInstance().start()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
