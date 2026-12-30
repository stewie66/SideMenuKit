import SwiftUI
import Testing
@testable import SideMenuKit

struct CameraClearanceTests {
    private let outer = CGSize(width: 466, height: 678)

    @Test func noCameraNeedsNoRoom() {
        for clearance in [CameraClearance(), CameraClearance(camera: .null, size: outer)] {
            #expect(!clearance.isCovered && !clearance.isTrailing && !clearance.isBottom)
            #expect(clearance.leading == 0 && clearance.trailing == 0)
        }
    }

    @Test func cameraOnTheRight() {
        let clearance = CameraClearance(camera: CGRect(x: 394, y: 24, width: 48, height: 48), size: outer)
        #expect(clearance.isTrailing && !clearance.isBottom)
        #expect(clearance.leading == 0 && clearance.trailing == 72)
    }

    @Test func cameraOnTheLeft() {
        let clearance = CameraClearance(
            camera: CGRect(x: 24, y: 24, width: 48, height: 48), size: CGSize(width: 678, height: 466))
        #expect(clearance.isCovered && !clearance.isTrailing)
        #expect(clearance.leading == 72 && clearance.trailing == 0)
    }

    @Test func cameraOutsideTheViewIsIgnored() {
        let bar = CameraClearance(
            camera: CGRect(x: 394, y: -500, width: 48, height: 48), size: CGSize(width: 466, height: 50))
        #expect(!bar.isCovered && bar.trailing == 0)
    }
}

struct FoldPositionTests {
    @Test func foldFromTopToBottomDividesTheView() {
        let fold = FoldPosition(
            fold: CGRect(x: 455, y: 0, width: 40, height: 669), in: CGSize(width: 951, height: 669))
        #expect(fold.isActive)
        #expect(fold.before == 455 && fold.width == 40 && fold.after == 456)
    }

    @Test func otherFoldsDont() {
        let across = FoldPosition(
            fold: CGRect(x: 0, y: 455, width: 669, height: 40), in: CGSize(width: 669, height: 951))
        #expect(!across.isActive)
        #expect(!FoldPosition(fold: .zero, in: CGSize(width: 951, height: 669)).isActive)
    }
}

struct BottomInsetTests {
    @Test func homeIndicatorIsKeptClear() {
        #expect(SideMenuLayout.bottomInset(fullHeight: 678, topInset: 0, safeHeight: 657) == 21)
    }

    /// The keyboard shortens both heights, so nothing more is taken off.
    @Test func keyboardIsNotTakenOffTwice() {
        #expect(SideMenuLayout.bottomInset(fullHeight: 374, topInset: 0, safeHeight: 374) == 0)
        #expect(SideMenuLayout.bottomInset(fullHeight: 374, topInset: 84, safeHeight: 290) == 0)
    }

    @Test func neverNegative() {
        #expect(SideMenuLayout.bottomInset(fullHeight: 300, topInset: 20, safeHeight: 290) == 0)
    }
}
