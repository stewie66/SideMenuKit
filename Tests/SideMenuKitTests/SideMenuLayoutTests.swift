import XCTest
@testable import SideMenuKit

final class SideMenuLayoutTests: XCTestCase {

    func testNothingBlockedUsesWholeHeight() {
        XCTAssertEqual(SideMenuLayout.largestFreeSpan(in: 8...400, avoiding: []), 8...400)
    }

    func testPanelGoesBelowCameraCorner() {
        XCTAssertEqual(SideMenuLayout.largestFreeSpan(in: 8...400, avoiding: [0...84]), 84...400)
    }

    func testPanelGoesAboveCameraWhenPhoneIsUpsideDown() {
        XCTAssertEqual(SideMenuLayout.largestFreeSpan(in: 8...400, avoiding: [316...400]), 8...316)
    }

    func testFoldAndCameraTogether() {
        XCTAssertEqual(
            SideMenuLayout.largestFreeSpan(in: 0...700, avoiding: [340...360, 0...84]), 360...700)
    }

    func testOverlappingAndOutsideRegions() {
        XCTAssertEqual(
            SideMenuLayout.largestFreeSpan(in: 10...300, avoiding: [-50...5, 0...60, 40...90, 310...400]),
            90...300)
    }

    func testFullyBlockedGivesEmptySpan() {
        let span = SideMenuLayout.largestFreeSpan(in: 10...300, avoiding: [0...400])
        XCTAssertEqual(span.upperBound - span.lowerBound, 0)
    }

    func testCapacity() {
        // 6 buttons need 6 * 54 + 5 * 2 + 2 * 6 = 346
        XCTAssertEqual(SideMenuLayout.capacity(height: 346, itemHeight: 54, spacing: 2, padding: 6), 6)
        XCTAssertEqual(SideMenuLayout.capacity(height: 345, itemHeight: 54, spacing: 2, padding: 6), 5)
        XCTAssertEqual(SideMenuLayout.capacity(height: 0, itemHeight: 54, spacing: 2, padding: 6), 2)
    }

    func testPagesCoverEveryItemOnce() {
        XCTAssertEqual(SideMenuLayout.pages(itemCount: 0, capacity: 5), [])
        XCTAssertEqual(SideMenuLayout.pages(itemCount: 5, capacity: 5), [0..<5])
        XCTAssertEqual(SideMenuLayout.pages(itemCount: 6, capacity: 5), [0..<4, 4..<6])
        for count in 1...30 {
            for capacity in 2...8 {
                let pages = SideMenuLayout.pages(itemCount: count, capacity: capacity)
                XCTAssertEqual(pages.flatMap(Array.init), Array(0..<count))
                let slots = (pages.map(\.count).max() ?? 0) + (pages.count > 1 ? 1 : 0)
                XCTAssertLessThanOrEqual(slots, capacity)
            }
        }
    }

    func testSettling() {
        XCTAssertTrue(SideMenuLayout.shouldOpen(reveal: 0.6, velocity: 0))
        XCTAssertFalse(SideMenuLayout.shouldOpen(reveal: 0.2, velocity: 0))
        XCTAssertTrue(SideMenuLayout.shouldOpen(reveal: 0.1, velocity: 900))
        XCTAssertFalse(SideMenuLayout.shouldOpen(reveal: 0.9, velocity: -900))
    }
}
