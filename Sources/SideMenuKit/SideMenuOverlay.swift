import SwiftUI

/// Works out where the panel can go, then draws the handle and the panel there.
struct SideMenuOverlay: View {
    @Binding var isPresented: Bool
    @Binding var dragReveal: CGFloat?
    let edge: HorizontalEdge
    let isRight: Bool
    let travel: CGFloat
    let configuration: SideMenuConfiguration
    let items: [SideMenuItem]
    let settle: (CGFloat, CGFloat) -> Void

    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver
    @Environment(\.accessibilitySwitchControlEnabled) private var switchControl
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var page = 0
    /// Changes on every tap in the panel, which restarts the auto-hide countdown.
    @State private var activity = 0

    private let gap: CGFloat = 8
    private let padding: CGFloat = 6
    private let spacing: CGFloat = 2

    private var reveal: CGFloat { dragReveal ?? (isPresented ? 1 : 0) }

    private struct Countdown: Equatable {
        let isRunning: Bool
        let activity: Int
    }

    private var countdown: Countdown {
        Countdown(
            isRunning: isPresented && dragReveal == nil && !voiceOver && !switchControl,
            activity: activity
        )
    }

    var body: some View {
        GeometryReader { safe in
            let insets = safe.safeAreaInsets
            GeometryReader { full in
                let span = freeSpan(full, topInset: insets.top, bottomInset: insets.bottom)
                ZStack(alignment: edge == .trailing ? .trailing : .leading) {
                    if isPresented {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture { close() }
                            .accessibilityHidden(true)
                    }
                    Group {
                        if configuration.showsHandle { handle }
                        panel(height: span.upperBound - span.lowerBound)
                    }
                    .padding(.top, span.lowerBound)
                    .padding(.bottom, max(0, full.size.height - span.upperBound))
                }
                .frame(width: full.size.width, height: full.size.height,
                       alignment: edge == .trailing ? .trailing : .leading)
            }
            // The keyboard still counts, so the panel moves up to clear it.
            .ignoresSafeArea(.container)
        }
        .task(id: countdown) {
            guard countdown.isRunning, let seconds = configuration.autoHideAfter else { return }
            try? await Task.sleep(for: .seconds(seconds))
            if !Task.isCancelled { close() }
        }
        .onChange(of: isPresented) { _, open in
            if open { page = 0 }
        }
    }

    // MARK: Placement

    /// The tallest clear stretch of the side strip, avoiding the camera and any active fold.
    private func freeSpan(_ proxy: GeometryProxy, topInset: CGFloat, bottomInset: CGFloat) -> ClosedRange<CGFloat> {
        let size = proxy.size
        let column = CGRect(
            x: edge == .trailing ? size.width - travel : 0, y: 0,
            width: travel, height: size.height
        )
        var blocked: [ClosedRange<Double>] = []
        if #available(iOS 27.1, *) {
            let regions = proxy.reservedRegions(kind: .occlusion) + proxy.reservedRegions(kind: .division)
            blocked = regions
                .map(\.frame)
                .filter { $0.intersects(column) }
                .map { Double($0.minY)...Double($0.maxY) }
        }
        let top = max(topInset, gap) + configuration.extraTopClearance
        let bottom = max(top, size.height - max(bottomInset, gap))
        let span = SideMenuLayout.largestFreeSpan(in: Double(top)...Double(bottom), avoiding: blocked)
        return CGFloat(span.lowerBound)...CGFloat(span.upperBound)
    }

    // MARK: Handle

    private var handle: some View {
        Button(action: open) {
            Capsule()
                .fill(.secondary)
                .frame(width: 4, height: 44)
                .padding(.horizontal, 5)
                .padding(.vertical, 10)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(1 - reveal)
        .allowsHitTesting(!isPresented)
        .accessibilityLabel("Show menu")
        .accessibilityHidden(isPresented)
    }

    // MARK: Panel

    private func panel(height: CGFloat) -> some View {
        let capacity = SideMenuLayout.capacity(
            height: Double(height), itemHeight: Double(configuration.itemHeight),
            spacing: Double(spacing), padding: Double(padding)
        )
        let pages = SideMenuLayout.pages(itemCount: items.count, capacity: capacity)
        // Folding the phone can leave fewer pages than before.
        let current = pages.isEmpty ? 0 : min(page, pages.count - 1)
        let visible = pages.isEmpty ? [] : Array(items[pages[current]])

        return VStack(spacing: spacing) {
            ForEach(visible) { item in
                Button(role: item.isDestructive ? .destructive : nil) {
                    choose(item)
                } label: {
                    cell(item.title, systemImage: item.systemImage, item: item)
                }
                .disabled(item.isDisabled)
                .accessibilityAddTraits(item.isSelected ? .isSelected : [])
                .accessibilityValue(badgeText(item).map { Text($0) } ?? Text(verbatim: ""))
            }
            if pages.count > 1 {
                Button {
                    activity += 1
                    page = (current + 1) % pages.count
                } label: {
                    cell("More", systemImage: "ellipsis", item: nil)
                }
                .accessibilityValue(Text("Page \(current + 1) of \(pages.count)"))
            }
        }
        .buttonStyle(.plain)
        .padding(padding)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(reveal > 0 ? 0.18 : 0), radius: 12, y: 3)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .padding(edge == .trailing ? .trailing : .leading, gap)
        .offset(x: reduceMotion ? 0 : (1 - reveal) * travel * (isRight ? 1 : -1))
        // Never fully transparent. Otherwise VoiceOver can't touch the buttons after
        // the handle opens the panel. When closed it's off screen, or too faint to see.
        .opacity(reduceMotion ? max(reveal, 0.02) : 1)
        .allowsHitTesting(isPresented)
        .accessibilityElement(children: .contain)
        .accessibilityHidden(!isPresented)
        .accessibilityAction(.escape) { close() }
        .highPriorityGesture(pushBack)
    }

    private func cell(_ title: String, systemImage: String, item: SideMenuItem?) -> some View {
        VStack(spacing: 3) {
            Image(systemName: systemImage)
                .font(.system(size: 20))
                .frame(height: 24)
                .overlay(alignment: .topTrailing) {
                    if let item, let text = badgeText(item) {
                        Text(text)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 4)
                            .background(.red, in: Capsule())
                            .offset(x: 9, y: -5)
                    }
                }
            if configuration.showsTitles {
                Text(title)
                    .font(.caption2)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
        }
        .foregroundStyle(cellColor(item))
        .frame(width: configuration.itemWidth, height: configuration.itemHeight)
        .background {
            if item?.isSelected == true {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.accentColor.opacity(0.15))
            }
        }
        .opacity(item?.isDisabled == true ? 0.35 : 1)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityShowsLargeContentViewer {
            Label(title, systemImage: systemImage)
        }
    }

    private func cellColor(_ item: SideMenuItem?) -> Color {
        guard let item else { return .primary }
        if item.isDestructive { return .red }
        return item.isSelected ? .accentColor : .primary
    }

    private func badgeText(_ item: SideMenuItem) -> String? {
        guard let count = item.badge, count > 0 else { return nil }
        return count > 99 ? "99+" : "\(count)"
    }

    /// Push the panel back towards the edge to close it.
    private var pushBack: some Gesture {
        DragGesture(minimumDistance: 12, coordinateSpace: .global)
            .onChanged { value in
                let outward = value.translation.width * (isRight ? 1 : -1)
                dragReveal = min(max(1 - outward / travel, 0), 1)
            }
            .onEnded { value in
                let direction: CGFloat = isRight ? 1 : -1
                let outward = value.translation.width * direction
                settle(1 - outward / travel, -value.velocity.width * direction)
            }
    }

    // MARK: Actions

    private func choose(_ item: SideMenuItem) {
        activity += 1
        if !item.keepsMenuOpen { close() }
        item.action()
    }

    private func open() {
        withAnimation(.snappy) { isPresented = true }
    }

    private func close() {
        withAnimation(.snappy) {
            dragReveal = nil
            isPresented = false
        }
    }
}
