import SwiftUI
import SideMenuKit

/// A grid that uses the whole width. The menu slides over it, so the cells never move.
struct SheetDemo: View {
    @Environment(DemoSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss
    @State private var menuOpen = false
    @State private var selected = "B2"
    @State private var bold: Set<String> = []
    @State private var values: [String: Int] = [:]

    private let columns = (0..<14).map { String(UnicodeScalar(UInt8(65 + $0))) }

    var body: some View {
        ScrollView([.horizontal, .vertical]) {
            Grid(horizontalSpacing: 0, verticalSpacing: 0) {
                GridRow {
                    header("")
                    ForEach(columns, id: \.self) { header($0) }
                }
                ForEach(1..<41, id: \.self) { row in
                    GridRow {
                        header("\(row)")
                        ForEach(columns, id: \.self) { cell("\($0)\(row)") }
                    }
                }
            }
        }
        .ignoresSafeArea(.container, edges: .horizontal)
        .overlay { if settings.showsRegions { RegionOutlines() } }
        .sideMenu(isPresented: $menuOpen, configuration: settings.configuration) {
            SideMenuItem("Back", systemImage: "chevron.backward") { dismiss() }
            SideMenuItem("Add 1", systemImage: "plus") { values[selected, default: 0] += 1 }
                .keepsMenuOpen()
                .keyboardShortcut("=")
            SideMenuItem("Bold", systemImage: "bold") { bold.formSymmetricDifference([selected]) }
                .selected(bold.contains(selected))
                .keyboardShortcut("b")
            SideMenuItem("Fill 9", systemImage: "square.fill.on.square") { values[selected] = 9 }
            SideMenuItem("Filled", systemImage: "number") {}
                .badge(values.count)
                .disabled(values.isEmpty)
            SideMenuItem("Clear", systemImage: "trash") { values[selected] = nil }
                .destructive()
        }
    }

    private func header(_ text: String) -> some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .frame(width: 72, height: 32)
            .background(Color(.secondarySystemBackground))
            .border(Color(.separator), width: 0.5)
    }

    private func cell(_ name: String) -> some View {
        Text(values[name].map(String.init) ?? "")
            .fontWeight(bold.contains(name) ? .bold : .regular)
            .frame(width: 72, height: 32)
            .background(selected == name ? Color.accentColor.opacity(0.2) : Color(.systemBackground))
            .border(Color(.separator), width: 0.5)
            .contentShape(Rectangle())
            .onTapGesture { selected = name }
    }
}
