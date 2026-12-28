import SwiftUI

/// One button in the side menu.
public struct SideMenuItem: Identifiable {
    public let id: String
    let title: String
    let systemImage: String
    let action: @MainActor () -> Void

    var isSelected = false
    var isDisabled = false
    var isDestructive = false
    var keepsMenuOpen = false
    var badge: Int?
    var shortcut: KeyboardShortcut?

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
    }

    /// Highlights the item, for example the current tab or an active mode.
    public func selected(_ value: Bool = true) -> Self { with { $0.isSelected = value } }
    public func disabled(_ value: Bool = true) -> Self { with { $0.isDisabled = value } }
    public func destructive(_ value: Bool = true) -> Self { with { $0.isDestructive = value } }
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
