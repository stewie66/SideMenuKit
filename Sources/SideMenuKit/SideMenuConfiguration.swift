import SwiftUI

public struct SideMenuConfiguration {

    /// What to do where the system has no side bar: the inner display in
    /// portrait, other iPhones, and anything before iOS 27.1.
    public enum HorizontalBarBehavior: Hashable {
        /// Keep using the hidden side menu, on this edge.
        case sideMenu(HorizontalEdge)
        /// Show the same actions in a normal bottom toolbar instead.
        /// The view must be inside a NavigationStack.
        case systemToolbar
    }

    /// Seconds before the open menu hides itself. Nil means it stays until dismissed.
    /// Ignored while VoiceOver or Switch Control is running.
    public var autoHideAfter: Double? = 4
    /// Slides the menu out for a moment when the screen opens and when the app comes back from
    /// the background, so people know it's there. Taps elsewhere still reach the content.
    /// Doesn't happen while VoiceOver or Switch Control is running.
    public var peeksWhenOpened = true
    public var whenBarsAreHorizontal: HorizontalBarBehavior = .sideMenu(.trailing)
    /// Shows small labels under the icons.
    public var showsTitles = true
    /// The thin tab at the screen edge that hints at the menu. Tapping it also opens the menu.
    public var showsHandle = true
    public var hidesStatusBar = true
    /// Extra room to keep clear at the top of the side strip. Useful if you show the status bar.
    public var extraTopClearance: CGFloat = 0
    public var itemWidth: CGFloat = 64
    public var itemHeight: CGFloat = 54
    /// The button that steps through the pages when the items don't all fit. Change it
    /// if the app has a More item of its own.
    public var nextPageTitle = "More"
    public var nextPageSystemImage = "ellipsis"

    public init() {}
}
