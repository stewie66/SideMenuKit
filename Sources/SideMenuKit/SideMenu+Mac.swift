#if os(macOS)
import SwiftUI

extension View {
    /// Does nothing on the Mac, so that code shared with iPhone can use it.
    /// The Mac keeps its own toolbar and menus.
    public func sideMenu(
        isPresented: Binding<Bool>,
        isEnabled: Bool = true,
        configuration: SideMenuConfiguration = .init(),
        @SideMenuBuilder items: () -> [SideMenuItem]
    ) -> some View {
        self
    }
}
#endif
