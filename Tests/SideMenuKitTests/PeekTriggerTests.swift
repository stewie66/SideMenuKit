import SwiftUI
import Testing
@testable import SideMenuKit

struct PeekTriggerTests {
    @Test func firstAppearanceOnly() {
        var trigger = PeekTrigger()
        let results = [trigger.appeared(), trigger.appeared()]
        #expect(results == [true, false])
    }

    @Test func comingBackFromTheBackground() {
        var trigger = PeekTrigger()
        let results = [ScenePhase.inactive, .background, .inactive, .active, .active].map { trigger.sceneChanged(to: $0) }
        #expect(results == [false, false, false, true, false])
    }

    @Test func controlCenterDoesNotCount() {
        var trigger = PeekTrigger()
        let results = [ScenePhase.active, .inactive, .active].map { trigger.sceneChanged(to: $0) }
        #expect(!results.contains(true))
    }
}
