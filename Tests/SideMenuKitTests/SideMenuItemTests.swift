import SwiftUI
import Testing
@testable import SideMenuKit

@MainActor
struct SideMenuItemTests {
    @Test func menuItemHoldsAMenuAndKeepsItsModifiers() {
        let item = SideMenuItem("Format", systemImage: "paintbrush", id: "format", menu: {
            Text("Bold")
            Text("Italic")
        })
            .shortTitle("Form")
            .disabled()
        #expect(item.menu != nil)
        #expect(item.id == "format" && item.title == "Format" && item.shortTitle == "Form")
        #expect(item.isDisabled)
    }

    @Test func actionItemHasNoMenu() {
        var count = 0
        let item = SideMenuItem("Add", systemImage: "plus") { count += 1 }
        item.action()
        #expect(item.menu == nil && item.shortTitle == nil)
        #expect(count == 1)
    }

    @Test func nextPageButtonIsMoreUnlessRenamed() {
        var configuration = SideMenuConfiguration()
        #expect(configuration.nextPageTitle == "More" && configuration.nextPageSystemImage == "ellipsis")
        configuration.nextPageTitle = "Next"
        #expect(configuration.nextPageTitle == "Next")
    }
}
