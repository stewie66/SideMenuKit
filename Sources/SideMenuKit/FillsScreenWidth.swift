import SwiftUI

extension View {
    /// Runs a bar's background to both edges of the screen, and gives the bar `barInsets`
    /// to keep its content clear of the camera.
    ///
    /// Does nothing unless `isActive`, which can change without rebuilding the view.
    public func fillsScreenWidth(_ isActive: Bool = true) -> some View {
        modifier(FillsScreenWidth(isActive: isActive))
    }
}

extension EnvironmentValues {
    /// How far a bar's content stays from the screen's sides, beyond its usual padding.
    /// Set by `fillsScreenWidth(_:)`.
    @Entry public var barInsets = EdgeInsets()
    /// Whether the bar fills the screen's width, so that the lowest one can run its
    /// background to the bottom too. Set by `fillsScreenWidth(_:)`.
    @Entry public var barFillsScreen = false
}

private struct FillsScreenWidth: ViewModifier {
    let isActive: Bool
    @State private var clearance = CameraClearance()

    private var insets: EdgeInsets {
        guard isActive else { return EdgeInsets() }
        return EdgeInsets(top: 0, leading: clearance.leading, bottom: 0, trailing: clearance.trailing)
    }

    func body(content: Content) -> some View {
        content
            .environment(\.barFillsScreen, isActive)
            .environment(\.barInsets, insets)
            .onGeometryChange(for: CameraClearance.self) { CameraClearance($0) } action: { clearance = $0 }
            .ignoresSafeArea(.container, edges: isActive ? .horizontal : [])
    }
}
