import SwiftUI

@main
struct SideMenuDemoApp: App {
    @State private var settings = DemoSettings()

    var body: some Scene {
        WindowGroup {
            HomeView().environment(settings)
        }
    }
}
