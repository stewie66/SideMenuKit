import SwiftUI
import SideMenuKit

@Observable
final class DemoSettings {
    var autoHides = true
    var peeks = true
    var showsTitles = true
    var showsHandle = true
    var hidesStatusBar = true
    var usesToolbarInPortrait = false
    var showsRegions = false

    var configuration: SideMenuConfiguration {
        var value = SideMenuConfiguration()
        value.autoHideAfter = autoHides ? 4 : nil
        value.peeksWhenOpened = peeks
        value.showsTitles = showsTitles
        value.showsHandle = showsHandle
        value.hidesStatusBar = hidesStatusBar
        value.whenBarsAreHorizontal = usesToolbarInPortrait ? .systemToolbar : .sideMenu(.trailing)
        return value
    }
}

/// Uses the normal system bars, for comparison with the two demo screens.
struct HomeView: View {
    @Environment(DemoSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        NavigationStack {
            Form {
                Section("Demos") {
                    NavigationLink("Sheet (6 actions)") { SheetDemo() }
                    NavigationLink("Page (11 actions)") { PageDemo() }
                }
                Section("Menu") {
                    Toggle("Hide after 4 seconds", isOn: $settings.autoHides)
                    Toggle("Show briefly when opened", isOn: $settings.peeks)
                    Toggle("Titles under icons", isOn: $settings.showsTitles)
                    Toggle("Edge handle", isOn: $settings.showsHandle)
                    Toggle("Hide status bar", isOn: $settings.hidesStatusBar)
                    Toggle("Normal toolbar when bars are horizontal", isOn: $settings.usesToolbarInPortrait)
                }
                Section("Testing") {
                    Toggle("Outline camera and fold", isOn: $settings.showsRegions)
                }
                Section("About") {
                    LabeledContent("Version", value: Bundle.main.versionAndBuild)
                }
            }
            .navigationTitle("Side Menu")
        }
    }
}

private extension Bundle {
    /// Such as "1.0 (1)", from the app's Info.plist.
    var versionAndBuild: String {
        let version = object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "–"
        let build = object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "–"
        return "\(version) (\(build))"
    }
}
