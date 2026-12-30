import SwiftUI

/// Decides when the menu shows itself for a moment.
struct PeekTrigger {
    /// Seconds the menu waits, so that the screen has finished sliding in.
    static let delay = 0.6
    /// Seconds the menu stays out.
    static let duration = 1.5

    private var hasAppeared = false
    private var wasInBackground = false

    /// True the first time only, not on coming back from a screen pushed on top.
    mutating func appeared() -> Bool {
        defer { hasAppeared = true }
        return !hasAppeared
    }

    /// True on coming back from the background, but not after Control Center or a notification,
    /// which only make the app inactive.
    mutating func sceneChanged(to phase: ScenePhase) -> Bool {
        switch phase {
        case .background:
            wasInBackground = true
            return false
        case .active:
            defer { wasInBackground = false }
            return wasInBackground
        default:
            return false
        }
    }
}
