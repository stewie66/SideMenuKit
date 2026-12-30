import SwiftUI

/// One button in the side menu.
public struct SideMenuItem: Identifiable {
    public let id: String
    let title: String
    let systemImage: String
    let action: @MainActor () -> Void
    /// Set for an item that opens a native menu instead of performing an action.
    let menu: (@MainActor () -> AnyView)?

    var isSelected = false
    var isDisabled = false
    var isDestructive = false
    var keepsMenuOpen = false
    var badge: Int?
    var shortcut: KeyboardShortcut?
    var shortTitle: String?

    /// - Parameter id: Defaults to the title. Pass your own if two items share a title.
    public init(
        _ title: String,
        systemImage: String,
        id: String? = nil,
        action: @escaping @MainActor () -> Void
    ) {
        self.id = id ?? title
        self.title = title
        self.systemImage = systemImage
        self.action = action
        menu = nil
    }

    /// An item that opens a native menu, which can hold submenus, pickers and toggles.
    /// The side menu stays out while the native menu is open.
    ///
    /// Write out the `menu:` label. Swift takes a trailing closure of several views for the
    /// other initialiser's `action`, with only a warning that the views are unused.
    ///
    /// - Parameter id: Defaults to the title. Pass your own if two items share a title.
    public init<MenuContent: View>(
        _ title: String,
        systemImage: String,
        id: String? = nil,
        @ViewBuilder menu: @escaping @MainActor () -> MenuContent
    ) {
        self.id = id ?? title
        self.title = title
        self.systemImage = systemImage
        action = {}
        self.menu = { AnyView(menu()) }
    }

    /// Highlights the item, for example the current tab or an active mode.
    public func selected(_ value: Bool = true) -> Self { with { $0.isSelected = value } }
    public func disabled(_ value: Bool = true) -> Self { with { $0.isDisabled = value } }
    public func destructive(_ value: Bool = true) -> Self { with { $0.isDestructive = value } }
    /// Shown under the icon in place of a title too long for it. VoiceOver still reads the title.
    public func shortTitle(_ value: String?) -> Self { with { $0.shortTitle = value } }
    /// Zero or nil hides the badge.
    public func badge(_ count: Int?) -> Self { with { $0.badge = count } }
    /// Leaves the menu out after a tap, for things people press repeatedly such as Undo.
    public func keepsMenuOpen(_ value: Bool = true) -> Self { with { $0.keepsMenuOpen = value } }
    /// Works even while the menu is hidden.
    public func keyboardShortcut(_ key: KeyEquivalent, modifiers: EventModifiers = .command) -> Self {
        with { $0.shortcut = KeyboardShortcut(key, modifiers: modifiers) }
    }

    private func with(_ change: (inout Self) -> Void) -> Self {
        var copy = self
        change(&copy)
        return copy
    }
}

@resultBuilder
public enum SideMenuBuilder {
    public static func buildExpression(_ item: SideMenuItem) -> [SideMenuItem] { [item] }
    public static func buildExpression(_ items: [SideMenuItem]) -> [SideMenuItem] { items }
    public static func buildBlock(_ parts: [SideMenuItem]...) -> [SideMenuItem] { parts.flatMap { $0 } }
    public static func buildOptional(_ part: [SideMenuItem]?) -> [SideMenuItem] { part ?? [] }
    public static func buildEither(first part: [SideMenuItem]) -> [SideMenuItem] { part }
    public static func buildEither(second part: [SideMenuItem]) -> [SideMenuItem] { part }
    public static func buildArray(_ parts: [[SideMenuItem]]) -> [SideMenuItem] { parts.flatMap { $0 } }
}
