#if os(iOS)
import SwiftUI

extension View {
    /// Hides the system bars and offers `items` in a menu that slides in from
    /// the side when someone swipes from the edge.
    ///
    /// Apply it to the content inside a NavigationStack, not around the stack.
    ///
    /// Set `isEnabled` to false to leave the screen's own bars showing. Changing
    /// it keeps the content's state.
    public func sideMenu(
        isPresented: Binding<Bool>,
        isEnabled: Bool = true,
        configuration: SideMenuConfiguration = .init(),
        @SideMenuBuilder items: () -> [SideMenuItem]
    ) -> some View {
        modifier(SideMenuModifier(isPresented: isPresented, isEnabled: isEnabled, configuration: configuration, items: items()))
    }
}

struct SideMenuModifier: ViewModifier {
    @Binding var isPresented: Bool
    let isEnabled: Bool
    let configuration: SideMenuConfiguration
    let items: [SideMenuItem]

    func body(content: Content) -> some View {
        // The branch taken never changes while the app runs, so folding the
        // phone doesn't rebuild the content or lose its state.
        if #available(iOS 27.1, *) {
            VerticalEdgeReader { edge in host(content, systemEdge: edge) }
        } else {
            host(content, systemEdge: nil)
        }
    }

    private func host(_ content: Content, systemEdge: HorizontalEdge?) -> some View {
        SideMenuHost(
            isPresented: $isPresented,
            isEnabled: isEnabled,
            edge: resolvedEdge(systemEdge),
            configuration: configuration,
            items: items,
            content: content
        )
    }

    /// Nil means "use the normal toolbar".
    private func resolvedEdge(_ systemEdge: HorizontalEdge?) -> HorizontalEdge? {
        if let systemEdge { return systemEdge }
        switch configuration.whenBarsAreHorizontal {
        case .sideMenu(let edge): return edge
        case .systemToolbar: return nil
        }
    }
}

/// Reads which side the system would put its own bar on. This already accounts
/// for Split View, where the left-hand app has its controls on the left.
@available(iOS 27.1, *)
private struct VerticalEdgeReader<Content: View>: View {
    @Environment(\.toolbarVerticalEdge) private var edge
    @ViewBuilder let content: (HorizontalEdge?) -> Content

    var body: some View { content(edge) }
}

struct SideMenuHost<Content: View>: View {
    @Binding var isPresented: Bool
    let isEnabled: Bool
    let edge: HorizontalEdge?
    let configuration: SideMenuConfiguration
    let items: [SideMenuItem]
    let content: Content

    @Environment(\.layoutDirection) private var layoutDirection
    /// How far out the panel is while a finger is moving it. Nil when at rest.
    @State private var dragReveal: CGFloat?

    private var usesPanel: Bool { isEnabled && edge != nil }
    private var isRight: Bool {
        ((edge ?? .trailing) == .trailing) == (layoutDirection == .leftToRight)
    }
    private var panelTravel: CGFloat { configuration.itemWidth + 32 }

    var body: some View {
        ZStack {
            // Lets the swipe start in the side strip even if the content stops short of it.
            Color.clear
                .contentShape(Rectangle())
                .ignoresSafeArea()
            content
        }
        .gesture(
            EdgeSwipe(
                isRight: isRight,
                isEnabled: usesPanel && !isPresented,
                onChanged: { dragReveal = min(max($0 / panelTravel, 0), 1) },
                onEnded: { travel, velocity in
                    settle(reveal: travel / panelTravel, velocity: velocity)
                },
                onCancelled: { withAnimation(.snappy) { dragReveal = nil } }
            )
        )
        .overlay {
            if isEnabled, let edge {
                SideMenuOverlay(
                    isPresented: $isPresented,
                    dragReveal: $dragReveal,
                    edge: edge,
                    isRight: isRight,
                    travel: panelTravel,
                    configuration: configuration,
                    items: items,
                    settle: settle
                )
            }
        }
        .background { if isEnabled { shortcuts } }
        .toolbar {
            if isEnabled && !usesPanel {
                ToolbarItemGroup(placement: .bottomBar) { toolbarItems }
            }
        }
        .toolbar(usesPanel ? .hidden : .automatic, for: .navigationBar, .bottomBar, .tabBar)
        .statusBarHidden(usesPanel && configuration.hidesStatusBar)
        .onChange(of: usesPanel) { _, usesPanel in
            if !usesPanel {
                dragReveal = nil
                isPresented = false
            }
        }
    }

    private func settle(reveal: CGFloat, velocity: CGFloat) {
        let open = SideMenuLayout.shouldOpen(reveal: Double(reveal), velocity: Double(velocity))
        withAnimation(.snappy) {
            dragReveal = nil
            isPresented = open
        }
    }

    /// Four direct buttons, then everything else in a menu.
    @ViewBuilder private var toolbarItems: some View {
        let direct = items.count > 5 ? 4 : items.count
        ForEach(items.prefix(direct)) { toolbarButton($0) }
        if items.count > direct {
            Menu("More", systemImage: "ellipsis") {
                ForEach(items.dropFirst(direct)) { toolbarButton($0) }
            }
        }
    }

    @ViewBuilder private func toolbarButton(_ item: SideMenuItem) -> some View {
        if let menu = item.menu {
            Menu(item.title, systemImage: item.systemImage) { menu() }
                .disabled(item.isDisabled)
        } else {
            Button(role: item.isDestructive ? .destructive : nil, action: item.action) {
                Label(item.title, systemImage: item.systemImage)
            }
            .disabled(item.isDisabled)
        }
    }

    /// Invisible buttons, so shortcuts work whichever page or bar is showing.
    private var shortcuts: some View {
        ZStack {
            ForEach(items.filter { $0.shortcut != nil && $0.menu == nil }) { item in
                Button(item.title, action: item.action)
                    .keyboardShortcut(item.shortcut)
                    .disabled(item.isDisabled)
            }
        }
        .opacity(0)
        .accessibilityHidden(true)
    }
}
#endif
