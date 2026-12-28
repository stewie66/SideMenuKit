import SwiftUI
import SideMenuKit

/// A text page with more actions than fit, to show the More button.
/// The text stays in the safe area. Compare its width with the sheet's.
struct PageDemo: View {
    @Environment(DemoSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @State private var menuOpen = false
    @State private var text = "Swipe in from the camera side to show the menu.\n\nOpen and close the phone while typing. This text and the menu should both survive the move."
    @State private var lastAction = "None"

    private let extras = [
        ("Undo", "arrow.uturn.backward"), ("Redo", "arrow.uturn.forward"),
        ("Find", "magnifyingglass"), ("Style", "textformat"),
        ("List", "list.bullet"), ("Outline", "list.bullet.indent"),
        ("Image", "photo"), ("Table", "tablecells"),
        ("Share", "square.and.arrow.up"), ("Info", "info.circle"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TextEditor(text: $text)
                .font(.title3)
                .scrollContentBackground(.hidden)
            Text("Last action: \(lastAction)")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
        .background { Color(.secondarySystemBackground).ignoresSafeArea() }
        .overlay { if settings.showsRegions { RegionOutlines() } }
        .sideMenu(isPresented: $menuOpen, configuration: settings.configuration) {
            SideMenuItem("Back", systemImage: "chevron.backward") { dismiss() }
            for (title, image) in extras {
                SideMenuItem(title, systemImage: image) { lastAction = title }
            }
        }
    }
}
