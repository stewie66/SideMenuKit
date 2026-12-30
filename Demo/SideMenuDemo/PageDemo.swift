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
    @State private var isBold = false
    @State private var alignment = TextAlignment.leading

    private let extras = [
        ("Undo", "arrow.uturn.backward"), ("Redo", "arrow.uturn.forward"),
        ("Find", "magnifyingglass"),
        ("List", "list.bullet"), ("Outline", "list.bullet.indent"),
        ("Image", "photo"), ("Table", "tablecells"),
        ("Share", "square.and.arrow.up"), ("Info", "info.circle"),
    ]

    var body: some View {
        VStack(spacing: 0) {
            TextEditor(text: $text)
                .font(.title3)
                .bold(isBold)
                .multilineTextAlignment(alignment)
                .scrollContentBackground(.hidden)
                .padding()
            StatusBar(text: "Last action: \(lastAction)")
                .fillsScreenWidth()
        }
        .background { Color(.secondarySystemBackground).ignoresSafeArea() }
        .overlay { if settings.showsRegions { RegionOutlines() } }
        .sideMenu(isPresented: $menuOpen, configuration: configuration) {
            SideMenuItem("Back", systemImage: "chevron.backward") { dismiss() }
            SideMenuItem("Text Style", systemImage: "textformat", menu: {
                Toggle("Bold", isOn: $isBold)
                Picker("Alignment", selection: $alignment) {
                    Text("Left").tag(TextAlignment.leading)
                    Text("Centre").tag(TextAlignment.center)
                    Text("Right").tag(TextAlignment.trailing)
                }
            })
            .shortTitle("Style")
            for (title, image) in extras {
                SideMenuItem(title, systemImage: image) { lastAction = title }
            }
        }
    }

    private var configuration: SideMenuConfiguration {
        var value = settings.configuration
        value.nextPageTitle = "Next"
        value.nextPageSystemImage = "chevron.down"
        return value
    }
}

/// Runs to both sides of the screen, with its text clear of the camera.
private struct StatusBar: View {
    let text: String
    @Environment(\.barInsets) private var barInsets

    var body: some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(.secondary)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal)
            .padding(.vertical, 8)
            .padding(barInsets)
            .background(.bar)
    }
}

#Preview {
    NavigationStack { PageDemo() }.environment(DemoSettings())
}
